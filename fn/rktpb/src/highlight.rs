use std::io;

use syntect::highlighting::{Theme, ThemeSet};
use syntect::parsing::{SyntaxDefinition, SyntaxSet};

// Menu order: common formats first, then the remaining extensions.
pub const HIGHLIGHT_EXTS: &[&str] = &[
    "txt",
    "nix",
    "sh",
    "py",
    "rs",
    "cpp",
    "c",
    "js",
    "json",
    "md",
    "html",
    "css",
    "yaml",
    "go",
    "java",
    "sql",
    "lua",
    "rb",
    "php",
    "bash",
    "Appfile",
    "Appraisals",
    "Berksfile",
    "Brewfile",
    "C",
    "Cheffile",
    "DOT",
    "Deliverfile",
    "Emakefile",
    "Fastfile",
    "GNUmakefile",
    "Gemfile",
    "Guardfile",
    "M",
    "Makefile",
    "OCamlMakefile",
    "PL",
    "R",
    "Rakefile",
    "Rantfile",
    "Rprofile",
    "S",
    "SConscript",
    "SConstruct",
    "Scanfile",
    "Sconstruct",
    "Snakefile",
    "Snapfile",
    "Thorfile",
    "Vagrantfile",
    "adp",
    "applescript",
    "as",
    "asa",
    "asp",
    "bat",
    "bib",
    "bsh",
    "build",
    "builder",
    "c++",
    "capfile",
    "cc",
    "cgi",
    "cl",
    "clisp",
    "clj",
    "cls",
    "cmd",
    "config.ru",
    "cp",
    "cpy",
    "cs",
    "css.erb",
    "css.liquid",
    "csx",
    "cxx",
    "d",
    "ddl",
    "di",
    "diff",
    "dml",
    "dot",
    "dpr",
    "dtml",
    "el",
    "emakefile",
    "erb",
    "erbsql",
    "erl",
    "fasl",
    "fcgi",
    "fish",
    "gemspec",
    "gradle",
    "groovy",
    "gv",
    "gvy",
    "gyp",
    "gypi",
    "h",
    "h++",
    "haml",
    "hh",
    "hpp",
    "hrl",
    "hs",
    "htc",
    "htm",
    "html.erb",
    "hxx",
    "inc",
    "inl",
    "ipp",
    "irbrc",
    "jbuilder",
    "js.erb",
    "jsp",
    "l",
    "lhs",
    "lisp",
    "lsp",
    "ltx",
    "m",
    "mak",
    "make",
    "makefile",
    "markdn",
    "markdown",
    "matlab",
    "mdown",
    "mk",
    "ml",
    "mli",
    "mll",
    "mly",
    "mm",
    "mud",
    "opml",
    "p",
    "pas",
    "patch",
    "php3",
    "php4",
    "php5",
    "php7",
    "phps",
    "phpt",
    "phtml",
    "pl",
    "pm",
    "pod",
    "podspec",
    "prawn",
    "properties",
    "pxd",
    "pxd.in",
    "pxi",
    "pxi.in",
    "py3",
    "pyi",
    "pyw",
    "pyx",
    "pyx.in",
    "r",
    "rabl",
    "rails",
    "rake",
    "rbx",
    "rd",
    "re",
    "rest",
    "rhtml",
    "rjs",
    "rpy",
    "rss",
    "rst",
    "ruby.rail",
    "rxml",
    "s",
    "sass",
    "sbt",
    "scala",
    "scm",
    "sconstruct",
    "script editor",
    "shtml",
    "simplecov",
    "sql.erb",
    "ss",
    "sty",
    "svg",
    "t",
    "tcl",
    "tex",
    "textile",
    "thor",
    "tld",
    "tmpl",
    "tpl",
    "wscript",
    "xhtml",
    "xml",
    "xsd",
    "xslt",
    "yaws",
    "yml",
    "zsh",
];

pub struct Highlighter {
    theme: Theme,
    syntaxes: SyntaxSet,
}

impl Highlighter {
    pub fn default() -> Option<Self> {
        let mut reader = io::Cursor::new(include_str!("../static/GitHub.tmtheme"));
        let mut syntaxes = SyntaxSet::load_defaults_newlines().into_builder();
        syntaxes.add(SyntaxDefinition::load_from_str(
            include_str!("../syntaxes/Nix.sublime-syntax"), true, Some("Nix"),
        ).ok()?);
        Some(Highlighter {
            theme: ThemeSet::load_from_reader(&mut reader).ok()?,
            syntaxes: syntaxes.build(),
        })
    }

    pub fn contains(ext: &str) -> bool {
        HIGHLIGHT_EXTS.contains(&ext)
    }

    pub fn highlight(&self, code: &str, lang: &str) -> io::Result<String> {
        let syntax = self
            .syntaxes
            .find_syntax_by_token(lang)
            .unwrap_or_else(|| self.syntaxes.find_syntax_plain_text());
        syntect::html::highlighted_html_for_string(code, &self.syntaxes, syntax, &self.theme)
            .map_err(io::Error::other)
    }

    pub fn highlight_body(&self, source: &str, lang: &str) -> io::Result<String> {
        use syntect::{easy::HighlightLines, html::{append_highlighted_html_for_styled_line, IncludeBackground}, util::LinesWithEndings};
        let syntax = self.syntaxes.find_syntax_by_token(lang).unwrap_or_else(|| self.syntaxes.find_syntax_plain_text());
        let mut highlighter = HighlightLines::new(syntax, &self.theme);
        let mut html = String::new();
        for line in LinesWithEndings::from(source) {
            let spans = highlighter.highlight_line(line, &self.syntaxes).map_err(io::Error::other)?;
            append_highlighted_html_for_styled_line(&spans, IncludeBackground::No, &mut html).map_err(io::Error::other)?;
        }
        Ok(html)
    }

    pub fn render_markdown(&self, markdown: &str) -> io::Result<String> {
        let mut options = comrak::Options::default();
        options.extension.strikethrough = true;
        options.extension.table = true;
        options.extension.autolink = true;
        options.extension.tasklist = true;
        options.extension.superscript = true;
        options.extension.footnotes = true;
        options.extension.front_matter_delimiter = Some("---".into());
        options.extension.header_id_prefix = Some(String::new());
        options.render.github_pre_lang = true;
        let mut plugins = comrak::options::Plugins::default();
        for &ext in HIGHLIGHT_EXTS {
            plugins
                .render
                .codefence_renderers
                .insert(ext.to_owned(), self);
        }
        let arena = comrak::Arena::new();
        let root = comrak::parse_document(&arena, markdown, &options);
        let mut output = String::new();
        comrak::format_html_with_plugins(root, &options, &mut output, &plugins)
            .map_err(io::Error::other)?;
        Ok(output)
    }
}

impl comrak::adapters::CodefenceRendererAdapter for Highlighter {
    fn write(
        &self,
        out: &mut dyn std::fmt::Write,
        fence: &comrak::adapters::CodefenceMeta<'_>,
    ) -> std::fmt::Result {
        out.write_str(
            &self
                .highlight(fence.code, fence.lang)
                .map_err(|_| std::fmt::Error)?,
        )
    }
}
