use std::{io, path::Path};

use rocket::fs::TempFile;
use rocket::http::{ContentType, Header};
use rocket::tokio::fs::File;

use crate::{Config, PasteId};

// The basename is a URL label, never a storage path or response header value.
pub fn name<'a>(file: &'a TempFile<'_>) -> Option<&'a str> {
    let name = file.raw_name()?.dangerous_unsafe_unsanitized_raw().as_str();
    name.rsplit(['/', '\\']).next().map(str::trim).filter(|s| {
        !s.is_empty() && *s != "." && *s != ".." && !s.chars().any(char::is_control)
    })
}

fn presentation(name: &str) -> (ContentType, &'static str) {
    let extension = Path::new(name).extension().and_then(|s| s.to_str()).unwrap_or_default();
    let mime = match extension.to_ascii_lowercase().as_str() {
        "png" => "image/png",
        "jpg" | "jpeg" => "image/jpeg",
        "gif" => "image/gif",
        "webp" => "image/webp",
        "avif" => "image/avif",
        "bmp" => "image/bmp",
        "ico" => "image/x-icon",
        "pdf" => "application/pdf",
        "mp3" => "audio/mpeg",
        "wav" => "audio/wav",
        "ogg" => "audio/ogg",
        "mp4" => "video/mp4",
        "webm" => "video/webm",
        "txt" => return (ContentType::Plain, "inline"),
        _ => return (ContentType::Binary, "attachment"),
    };
    (ContentType::parse_flexible(mime).expect("static MIME type"), "inline")
}

#[derive(Responder)]
pub struct Attachment(File, ContentType, Header<'static>, Header<'static>);

#[get("/file/<id>/<filename>")]
pub async fn open(id: PasteId<'_>, filename: &str, config: &Config) -> io::Result<Option<Attachment>> {
    let file = match File::open(id.file_path(config)).await {
        Ok(file) => file,
        Err(e) if e.kind() == io::ErrorKind::NotFound => return Ok(None),
        Err(e) => return Err(e),
    };
    let (content_type, disposition) = presentation(filename);
    Ok(Some(Attachment(file, content_type, Header::new("Content-Disposition", disposition), Header::new("X-Content-Type-Options", "nosniff"))))
}

#[delete("/file/<id>/<_filename>")]
pub async fn remove(id: PasteId<'_>, _filename: &str, config: &Config) -> io::Result<Option<&'static str>> {
    crate::delete(id, config).await
}
