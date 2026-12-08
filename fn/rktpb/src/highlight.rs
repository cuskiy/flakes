use std::io;

use syntect::highlighting::{Theme, ThemeSet};
use syntect::parsing::SyntaxSet;

pub const HIGHLIGHT_EXTS: &[&str] = &[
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
    "bash",
    "bat",
    "bib",
    "bsh",
    "build",
    "builder",
    "c",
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
    "cpp",
    "cpy",
    "cs",
    "css",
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
    "go",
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
    "html",
    "html.erb",
    "hxx",
    "inc",
    "inl",
    "ipp",
    "irbrc",
    "java",
    "jbuilder",
    "js",
    "js.erb",
    "json",
    "jsp",
    "l",
    "lhs",
    "lisp",
    "lsp",
    "ltx",
    "lua",
    "m",
    "mak",
    "make",
    "makefile",
    "markdn",
    "markdown",
    "matlab",
    "md",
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
    "php",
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
    "py",
    "py3",
    "pyi",
    "pyw",
    "pyx",
    "pyx.in",
    "r",
    "rabl",
    "rails",
    "rake",
    "rb",
    "rbx",
    "rd",
    "re",
    "rest",
    "rhtml",
    "rjs",
    "rpy",
    "rs",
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
    "sh",
    "shtml",
    "simplecov",
    "sql",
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
    "txt",
    "wscript",
    "xhtml",
    "xml",
    "xsd",
    "xslt",
    "yaml",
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
        Some(Highlighter {
            theme: ThemeSet::load_from_reader(&mut reader).ok()?,
            syntaxes: SyntaxSet::load_defaults_newlines(),
        })
    }

    pub fn contains(ext: &str) -> bool {
        HIGHLIGHT_EXTS.binary_search(&ext).is_ok()
    }

    pub fn highlight(&self, code: &str, lang: &str) -> io::Result<String> {
        let syntax = self
            .syntaxes
            .find_syntax_by_token(lang)
            .unwrap_or_else(|| self.syntaxes.find_syntax_plain_text());
        syntect::html::highlighted_html_for_string(code, &self.syntaxes, syntax, &self.theme)
            .map_err(io::Error::other)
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
