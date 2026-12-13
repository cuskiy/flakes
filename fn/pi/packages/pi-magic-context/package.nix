{
  lib,
  srcOnly,
  stdenvNoCC,
  fetchurl,
}:
let
  version = "0.49.137";
  tokenizer = fetchurl {
    url = "https://registry.npmjs.org/ai-tokenizer/-/ai-tokenizer-1.0.6.tgz";
    hash = "sha512-GaakQFxen0pRH/HIA4v68ZM40llCH27HUYUSBLK+gVuZ57e53pYJe1xFvSTj4sJJjbWU92m1X6NjPWyeWkFDow==";
  };
in
srcOnly {
  stdenv = stdenvNoCC;
  pname = "pi-magic-context";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/@cortexkit/pi-magic-context/-/pi-magic-context-${version}.tgz";
    hash = "sha512-WLjy5oHJgUipZy7oaXaUZsSwEoZi5BHW5NvSASpMTKXDK9eagcwgPmGTY7p/XsWd8plEOb24sbhIxwFDkrx2sg==";
  };

  postPatch = ''
    # The published bundle loads the tokenizer and its encoding with createRequire.
    mkdir -p node_modules/ai-tokenizer
    tar -xzf ${tokenizer} -C node_modules/ai-tokenizer --strip-components=1

    # The plugin loads before Pi resolves project trust. Use only the managed
    # user config; never migrate a repository's files or enable memory from it.
    config=$(grep -l '^function loadPiConfigDetailed(' dist/*.js)
    substituteInPlace "$config" \
      --replace-fail 'legacySources: legacy.project,' 'legacySources: [],' \
      --replace-fail 'const projectReadPath = projectPath ?? projectLegacyFallback?.path;' \
        'const projectReadPath = undefined;'
  '';

  meta = {
    description = "Background context management for Pi";
    homepage = "https://github.com/cortexkit/magic-context/tree/master/packages/pi-plugin";
    license = lib.licenses.mit;
  };
}
