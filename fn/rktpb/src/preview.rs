use std::io;
use std::path::PathBuf;

use rocket::http::{ContentType, Header};
use rocket::tokio::{fs::File, io::AsyncReadExt};
use rocket_dyn_templates::{Template, context};

use crate::{Highlighter, PasteId};

#[derive(Responder)]
pub enum Preview {
    Page(Template),
    Stream(File, ContentType, Header<'static>, Header<'static>),
    Bytes(Vec<u8>, ContentType, Header<'static>, Header<'static>),
}

fn disposition(value: &'static str) -> Header<'static> {
    Header::new("Content-Disposition", value)
}

fn nosniff() -> Header<'static> {
    Header::new("X-Content-Type-Options", "nosniff")
}

fn text(bytes: &[u8]) -> Option<&str> {
    let source = std::str::from_utf8(bytes).ok()?;
    (!source.chars().any(|c| c.is_control() && !matches!(c, '\t' | '\r' | '\n'))).then_some(source)
}

pub async fn serve(path: PathBuf, id: &PasteId<'_>, ext: Option<&str>, highlighter: &Highlighter) -> io::Result<Option<Preview>> {
    let mut file = match File::open(path).await {
        Ok(file) => file,
        Err(e) if e.kind() == io::ErrorKind::NotFound => return Ok(None),
        Err(e) => return Err(e),
    };
    let ext = ext.filter(|s| !s.is_empty());
    let lower = ext.unwrap_or_default().to_ascii_lowercase();
    let lang = ext.filter(|s| Highlighter::contains(s)).unwrap_or(&lower);
    if let Some(mime) = crate::attachment::media_type(&lower) {
        return Ok(Some(Preview::Stream(file, mime, disposition("inline"), nosniff())));
    }
    let download = |bytes| Preview::Bytes(bytes, ContentType::Binary, disposition("attachment"), nosniff());
    let active = matches!(lower.as_str(), "svg" | "html" | "htm" | "xhtml" | "shtml");
    if ext.is_some() && (active || !Highlighter::contains(lang)) {
        return Ok(Some(Preview::Stream(file, ContentType::Binary, disposition("attachment"), nosniff())));
    }
    let mut bytes = Vec::new();
    file.read_to_end(&mut bytes).await?;
    let Some(source) = text(&bytes) else { return Ok(Some(download(bytes))); };
    if ext.is_none() {
        return Ok(Some(Preview::Bytes(bytes, ContentType::Plain, disposition("inline"), nosniff())));
    }
    let markdown = matches!(lower.as_str(), "md" | "markdown" | "mdown" | "markdn");
    let page = if markdown {
        highlighter.render_markdown(source).map(|content| Template::render("markdown.html", context! { id, content, source }))
    } else {
        highlighter.highlight_body(source, lang).map(|content| {
            use std::fmt::Write;
            // The gutter is outside the copyable source; both columns use the same line height.
            let mut numbers = String::from("1");
            let mut n = 1;
            for _ in source.strip_suffix('\n').unwrap_or(source).match_indices('\n') {
                n += 1;
                write!(numbers, "\n{n}").expect("writing to String");
            }
            Template::render("code.html", context! { id, content, numbers })
        })
    };
    Ok(Some(match page { Ok(page) => Preview::Page(page), Err(_) => download(bytes) }))
}
