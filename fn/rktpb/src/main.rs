#[macro_use]
extern crate rocket;

mod attachment;
mod config;
mod cors;
mod highlight;
mod os_header;
mod paste_id;
mod preview;

use rocket::tokio::{fs, io};
use rocket_dyn_templates::{Template, context};

use rocket::State;
use rocket::data::Capped;
use rocket::fairing::AdHoc;
use rocket::form::Form;
use rocket::fs::{FileServer, TempFile};
use rocket::http::Status;
use rocket::request::FlashMessage;
use rocket::response::Redirect;

use config::Config;
use cors::Cors;
use highlight::{HIGHLIGHT_EXTS, Highlighter};
use os_header::ClientOs;
use paste_id::PasteId;

#[derive(Debug, FromForm)]
struct PasteForm<'r> {
    content: Option<Capped<TempFile<'r>>>,
    attachment: Option<Capped<TempFile<'r>>>,
    ext: Option<&'r str>,
}

// A paste becomes visible only after all bytes have reached the dedicated filesystem.
async fn publish<'a>(
    paste: &mut TempFile<'_>,
    ext: Option<&'a str>,
    config: &Config,
) -> io::Result<PasteId<'a>> {
    let stage = tempfile::tempdir_in(config.upload_dir.relative())?;
    let file = stage.path().join("body");
    paste.persist_to(&file).await?;
    // ext4 delayed allocation can report ENOSPC only on flush.
    fs::File::open(&file).await?.sync_data().await?;
    for _ in 0..16 {
        let id = PasteId::with_ext(config, ext);
        match fs::hard_link(&file, id.file_path(config)).await {
            Ok(()) => return Ok(id),
            Err(e) if e.kind() == io::ErrorKind::AlreadyExists => continue,
            Err(e) => return Err(e),
        }
    }
    Err(io::Error::other("could not allocate a paste ID"))
}

#[post("/", data = "<paste>")]
async fn upload(mut paste: Capped<TempFile<'_>>, config: &Config) -> io::Result<(Status, String)> {
    let id = publish(&mut paste, None, config).await?;

    let paste_uri = uri!(config.server_url.clone(), get(id));
    let status = match paste.is_complete() {
        true => Status::Created,
        false => Status::PartialContent,
    };

    Ok((status, paste_uri.to_string()))
}

#[post("/web", data = "<form>")]
async fn web_form_submit(form: Form<PasteForm<'_>>, config: &Config) -> Result<rocket::Either<Template, Redirect>, Status> {
    let PasteForm { content, attachment, ext } = form.into_inner();
    let content = content.filter(|field| !field.is_empty());
    // Browsers submit an empty filename when the file picker has no selection.
    let attachment = attachment.filter(|field| !field.is_empty() || attachment::name(field).is_some());
    let (mut body, filename, ext) = match (content, attachment) {
        (None, Some(file)) => {
            let name = attachment::name(&file).unwrap_or("download").to_owned();
            (file, Some(name), None)
        }
        (Some(text), None) => {
            let ext = ext.filter(|e| Highlighter::contains(e)).ok_or(Status::UnprocessableEntity)?;
            (text, None, Some(ext))
        }
        _ => return Err(Status::UnprocessableEntity),
    };
    if !body.is_complete() || body.len() > config.paste_limit.as_u64() {
        return Err(Status::PayloadTooLarge);
    }
    let id = publish(&mut body, ext, config).await.map_err(|error| {
        error!("Could not publish web upload: {error}");
        Status::InternalServerError
    })?;
    Ok(match filename {
        Some(name) => {
            let url = uri!(config.server_url.clone(), attachment::open(id, name)).to_string();
            rocket::Either::Left(Template::render("file.html", context! { url }))
        }
        None => rocket::Either::Right(Redirect::to(uri!(get(id)))),
    })
}

#[delete("/<id>")]
async fn delete(id: PasteId<'_>, config: &Config) -> io::Result<Option<&'static str>> {
    match fs::remove_file(id.file_path(config)).await {
        Ok(()) => Ok(Some("deleted\n")),
        Err(e) if e.kind() == io::ErrorKind::NotFound => Ok(None),
        Err(e) => Err(e),
    }
}

#[get("/<id>")]
async fn get(
    id: PasteId<'_>,
    highlighter: &State<Highlighter>,
    config: &Config,
) -> io::Result<Option<preview::Preview>> {
    preview::serve(id.file_path(config), &id, id.ext(), highlighter).await
}

#[get("/")]
fn index(config: &Config, os: Option<ClientOs>) -> Template {
    let (os, cmd) = match os.map(|os| os.name()) {
        Some(os @ "windows") => (os, "PowerShell"),
        Some(os @ ("linux" | "darwin")) => (os, "cURL"),
        _ => ("unix", "cURL"),
    };

    Template::render("index.html", context! { config, cmd, os })
}

#[get("/web")]
fn web_form(config: &Config, flash: Option<FlashMessage<'_>>) -> Template {
    Template::render(
        "new.html",
        context! {
            config,
            extensions: HIGHLIGHT_EXTS,
            error: flash.as_ref().map(FlashMessage::message),
        },
    )
}

#[rocket::launch]
fn rocket() -> _ {
    app(Config::figment())
}

fn app(settings: rocket::figment::Figment) -> rocket::Rocket<rocket::Build> {
    rocket::custom(settings)
        .mount(
            "/",
            routes![index, upload, get, delete, web_form, web_form_submit, attachment::open, attachment::remove],
        )
        .mount("/", FileServer::from("static").rank(-20))
        .manage(Highlighter::default().expect("failed to load syntax highlighter"))
        .attach(rocket_dyn_templates::Templating::new())
        .attach(AdHoc::config::<Config>())
        .attach(Cors::fairing())
}

#[cfg(test)]
mod tests {
    use super::*;
    use rocket::http::ContentType;
    use rocket::local::asynchronous::Client;

    #[rocket::async_test]
    async fn oversized_raw_upload_preserves_upstream_partial_response() {
        let dir = tempfile::tempdir().unwrap();
        let settings = Config::figment()
            .merge(("upload_dir", dir.path()))
            .merge(("temp_dir", dir.path()))
            .merge(("limits.file", "4 B"));
        let client = Client::tracked(app(settings)).await.unwrap();
        let response = client.post("/").body("12345").dispatch().await;
        assert_eq!(response.status(), Status::PartialContent);
        let url = response.into_string().await.unwrap();
        let path = format!("/{}", url.rsplit('/').next().unwrap());
        assert_eq!(
            client
                .get(path)
                .dispatch()
                .await
                .into_string()
                .await
                .as_deref(),
            Some("1234")
        );
    }

    #[rocket::async_test]
    async fn web_attachment_link_preserves_bytes_and_disposition() {
        let dir = tempfile::tempdir().unwrap();
        let settings = Config::figment()
            .merge(("upload_dir", dir.path()))
            .merge(("temp_dir", dir.path()));
        let client = Client::tracked(app(settings)).await.unwrap();
        for (filename, mime, disposition) in [
            ("example.png", "image/png", "inline"),
            ("archive.zzz", "application/octet-stream", "attachment"),
            ("document.svg", "application/octet-stream", "attachment"),
        ] {
            let body = format!(
                "--boundary\r\nContent-Disposition: form-data; name=\"attachment\"; filename=\"{filename}\"\r\nContent-Type: application/octet-stream\r\n\r\n\0sample\r\n--boundary--\r\n"
            );
            let result = client.post("/web")
                .header(ContentType::parse_flexible("multipart/form-data; boundary=boundary").unwrap())
                .body(body).dispatch().await;
            assert_eq!(result.status(), Status::Ok);
            let page = result.into_string().await.unwrap();
            assert!(page.contains(filename));
            let entry = std::fs::read_dir(dir.path()).unwrap().next().unwrap().unwrap();
            let path = format!("/file/{}/{filename}", entry.file_name().to_str().unwrap());
            let response = client.get(&path).dispatch().await;
            assert_eq!(response.status(), Status::Ok);
            assert_eq!(response.headers().get_one("Content-Type"), Some(mime));
            assert_eq!(response.headers().get_one("Content-Disposition"), Some(disposition));
            assert_eq!(response.into_bytes().await.unwrap(), b"\0sample");
            assert_eq!(client.delete(&path).dispatch().await.status(), Status::Ok);
            assert_eq!(client.get(&path).dispatch().await.status(), Status::NotFound);
        }
    }


    #[rocket::async_test]
    async fn raw_and_preview_keep_binary_out_of_text_views() {
        let dir = tempfile::tempdir().unwrap();
        let client = Client::tracked(app(Config::figment().merge(("upload_dir", dir.path()))))
            .await.unwrap();
        let source = "<b>one</b>\n\nthree\n";
        fs::write(dir.path().join("example"), source).await.unwrap();
        for path in ["/example", "/file/example/README"] {
            let response = client.get(path).dispatch().await;
            assert_eq!(response.content_type(), Some(ContentType::Plain));
            assert_eq!(response.headers().get_one("X-Content-Type-Options"), Some("nosniff"));
            assert_eq!(response.into_string().await.as_deref(), Some(source));
        }
        for path in ["/example.txt", "/file/example/sample.txt"] {
            let html = client.get(path).dispatch().await.into_string().await.unwrap();
            assert!(html.contains("data-lines=\"1\n2\n3\""));
            assert!(html.contains("&lt;b&gt;"));
            assert!(!html.contains("<b>one</b>"));
        }
        for path in ["/example.unknown", "/file/example/page.html"] {
            let response = client.get(path).dispatch().await;
            assert_eq!(response.headers().get_one("Content-Disposition"), Some("attachment"));
            assert_eq!(response.into_string().await.as_deref(), Some(source));
        }
        let bytes: &[u8] = b"abc\0\xff";
        fs::write(dir.path().join("example"), bytes).await.unwrap();
        for path in ["/example", "/example.rs", "/example.md", "/file/example/README"] {
            let response = client.get(path).dispatch().await;
            assert_eq!(response.content_type(), Some(ContentType::Binary));
            assert_eq!(response.headers().get_one("Content-Disposition"), Some("attachment"));
            assert_eq!(response.into_bytes().await.unwrap(), bytes);
        }
    }

    #[rocket::async_test]
    async fn paste_lifecycle() {
        let dir = tempfile::tempdir().unwrap();
        let settings = Config::figment().merge(("upload_dir", dir.path()));
        let client = Client::tracked(app(settings)).await.unwrap();
        let response = client.post("/").body("# hello").dispatch().await;
        assert_eq!(response.status(), Status::Created);
        let url = response.into_string().await.unwrap();
        let id = url.rsplit('/').next().unwrap();
        let path = format!("/{id}");
        assert_eq!(
            client
                .get(&path)
                .dispatch()
                .await
                .into_string()
                .await
                .as_deref(),
            Some("# hello")
        );
        for (ext, expected) in [("md", "<h1"), ("rs", "<span")] {
            let response = client.get(format!("{path}.{ext}")).dispatch().await;
            assert_eq!(response.status(), Status::Ok);
            assert!(response.into_string().await.unwrap().contains(expected));
        }
        assert_eq!(client.get("/").dispatch().await.status(), Status::Ok);
        assert_eq!(client.get("/web").dispatch().await.status(), Status::Ok);
        assert_eq!(
            client
                .post("/web")
                .header(ContentType::Form)
                .body("content=from+web&ext=txt")
                .dispatch()
                .await
                .status(),
            Status::SeeOther
        );
        assert_eq!(client.delete(&path).dispatch().await.status(), Status::Ok);
        assert_eq!(
            client.delete(&path).dispatch().await.status(),
            Status::NotFound
        );
        assert_eq!(
            client.get(&path).dispatch().await.status(),
            Status::NotFound
        );
    }
}
