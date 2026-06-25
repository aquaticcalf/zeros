{
  lib,
  stdenvNoCC,
  fetchurl,
  version ? "0.141.0",
  hash ? "sha256-8eK/n6C6brghGdYhtrcbw47dM8BtwoZ7MaAnBSNYlX0=",
}:

let
  pname = "codex";
  system = stdenvNoCC.hostPlatform.system;

  # github names the archive after the rust target instead of the nix system
  targets = {
    "x86_64-linux" = "x86_64-unknown-linux-musl";
    "aarch64-linux" = "aarch64-unknown-linux-musl";
  };
  target = targets.${system} or (throw "codex: unsupported system ${system}");
in
stdenvNoCC.mkDerivation {
  # this is already a static binary, so there is nothing to compile
  inherit pname version;

  src = fetchurl {
    url = "https://github.com/openai/codex/releases/download/rust-v${version}/${pname}-${target}.tar.gz";
    inherit hash;
  };

  sourceRoot = ".";
  installPhase = ''
    install -Dm755 ${pname}-${target} $out/bin/${pname}
  '';

  meta = {
    description = "OpenAI Codex coding agent";
    homepage = "https://github.com/openai/codex";
    license = lib.licenses.asl20;
    platforms = builtins.attrNames targets;
    mainProgram = pname;
  };
}
