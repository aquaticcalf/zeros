{
  lib,
  stdenv,
  fetchurl,
  version ? "1.0.9",
  hash ? "sha256-zYD4X0O1Kzide0mNZ4T4MW1Xqcxi6uI9hAxd42j5xNU=",
}:

let
  pname = "antigravity";
  system = stdenv.hostPlatform.system;

  # the release uses its own architecture names
  # this maps nix's system name to the correct download
  archives = {
    "x86_64-linux" = "agy_cli_linux_x64.tar.gz";
    "aarch64-linux" = "agy_cli_linux_arm64.tar.gz";
  };
  archive = archives.${system} or (throw "antigravity: unsupported system ${system}");
in
stdenv.mkDerivation {
  # github gives me a ready-made binary, so installation is just copying it
  inherit pname version;

  src = fetchurl {
    url = "https://github.com/google-antigravity/antigravity-cli/releases/download/${version}/${archive}";
    inherit hash;
  };

  sourceRoot = ".";
  installPhase = ''
    install -Dm755 antigravity $out/bin/agy
  '';

  meta = {
    description = "Google Antigravity CLI";
    homepage = "https://github.com/google-antigravity/antigravity-cli";
    license = lib.licenses.asl20;
    platforms = builtins.attrNames archives;
    mainProgram = "agy";
  };
}
