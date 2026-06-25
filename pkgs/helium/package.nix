{
  pkgs,
  lib,
  fetchurl,
  appimageTools,
  makeWrapper,
  libva,
  stdenv,
  commandLineArgs ? [ ],
  enableFeatures ? [ ],
  libvaSupport ? stdenv.hostPlatform.isLinux,
}:

let
  # the update script changes these two values together
  version = "0.13.4.1";
  hash = "sha256-z23up+T6bj6F+cQslmI92bEksIAw1OQHRIrmQSaaxY8=";
  pname = "helium";
  features = enableFeatures ++ lib.optionals libvaSupport [ "VaapiVideoDecoder" ];
in
appimageTools.wrapType2 rec {
  inherit pname version;

  src = fetchurl {
    url = "https://github.com/imputnet/helium-linux/releases/download/v${version}/${pname}-${version}-x86_64.AppImage";
    inherit hash;
  };

  # appimages bring most of their own dependencies
  # libva is added separately so video acceleration can use the host gpu
  extraPkgs = pkgs: lib.optionals libvaSupport [ libva ];
  # helium uses appimage's bubblewrap sandbox
  # exposing chromium policy keeps system browser policies available
  extraBwrapArgs = [ "--ro-bind-try /etc/chromium /etc/chromium" ];
  nativeBuildInputs = [ makeWrapper ];

  extraInstallCommands =
    let
      # i need the extracted appimage for its desktop file and icons
      contents = appimageTools.extract { inherit pname version src; };
    in
    ''
      wrapProgram $out/bin/${pname} \
        ${
          lib.optionalString (
            features != [ ]
          ) "--add-flags \"--enable-features=${lib.concatStringsSep "," features}\""
        } \
        ${lib.optionalString (
          commandLineArgs != [ ]
        ) "--add-flags \"${lib.concatStringsSep " " commandLineArgs}\""}
      install -m 444 -D ${contents}/${pname}.desktop -t $out/share/applications
      substituteInPlace $out/share/applications/${pname}.desktop \
        --replace-fail 'Exec=AppRun' 'Exec=${pname}'
      cp -r ${contents}/usr/share/icons $out/share
    '';
}
