{
  lib,
  srcOnly,
  stdenvNoCC,
  fetchurl,
}:
srcOnly {
  stdenv = stdenvNoCC;
  pname = "pi-nested-agents-md";
  version = "0.1.1";

  src = fetchurl {
    name = "pi-nested-agents-md.tar.gz";
    url = "https://codeload.github.com/code-yeongyu/pi-nested-agents-md/tar.gz/2b2652f0123b36450150e9a653f4f23ed9223228";
    hash = "sha256-5JmTp3wrR0fyWJazvKrqeP3+WqUw43ICL02RzID6cx8=";
  };

  postPatch = ''
    substituteInPlace src/index.ts \
      --replace-fail 'if (!isReadToolResult(event) || event.isError)' \
        'if (!isReadToolResult(event) || event.isError || !ctx.isProjectTrusted())'
  '';

  meta = {
    description = "Load nested AGENTS.md instructions when Pi reads project files";
    homepage = "https://github.com/code-yeongyu/pi-nested-agents-md";
    license = lib.licenses.mit;
  };
}
