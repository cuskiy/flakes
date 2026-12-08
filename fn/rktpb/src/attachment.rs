use std::{io, path::Path};

use rocket::fs::TempFile;
use rocket::http::ContentType;
use rocket::State;

use crate::{Config, PasteId};

// The basename is a URL label, never a storage path or response header value.
pub fn name<'a>(file: &'a TempFile<'_>) -> Option<&'a str> {
    let name = file.raw_name()?.dangerous_unsafe_unsanitized_raw().as_str();
    name.rsplit(['/', '\\']).next().map(str::trim).filter(|s| {
        !s.is_empty() && *s != "." && *s != ".." && !s.chars().any(char::is_control)
    })
}

pub fn media_type(extension: &str) -> Option<ContentType> {
    let mime = match extension {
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
        _ => return None,
    };
    ContentType::parse_flexible(mime)
}

#[get("/file/<id>/<filename>")]
pub async fn open(id: PasteId<'_>, filename: &str, config: &Config, highlighter: &State<crate::Highlighter>) -> io::Result<Option<crate::preview::Preview>> {
    let ext = Path::new(filename).extension().and_then(|s| s.to_str());
    crate::preview::serve(id.file_path(config), &id, ext, highlighter).await
}

#[delete("/file/<id>/<_filename>")]
pub async fn remove(id: PasteId<'_>, _filename: &str, config: &Config) -> io::Result<Option<&'static str>> {
    crate::delete(id, config).await
}
