{ pkgs, ... }:

let
  fetchurl = pkgs.fetchurl;
  appimageTools = pkgs.appimageTools;

  commit = "49cbefe"; # no idea how to pull that from github :/ and i do not currently care either
  version = "0.2.4";
  pname = "splatoon-spr-recomp";

  src = fetchurl {
    url = "https://github.com/Elie-0066/SPR-Recomp-Project/releases/download/v${version}/SPR-Setup-${version}+${commit}-x86_64.AppImage";
    hash = "sha256-gVrs/GUuD9G4pe5F6uvRrx8HlmYrkwRms3SQQkj06t4=";
  };
  appimageContents = appimageTools.extract { inherit pname version src; };
in

appimageTools.wrapType2 {
  inherit pname version src;

  extraPkgs = pkgs: (appimageTools.defaultFhsEnvArgs.multiPkgs pkgs) ++ (with pkgs; [ libdecor ]);
    extraInstallCommands = ''
        # installing the thing
        install -m 444 -D ${appimageContents}/*.desktop $out/share/applications/${pname}.desktop

        chmod +w $out/share/applications/${pname}.desktop
        sed -i 's|^Exec=.*|Exec=${pname}|g' $out/share/applications/${pname}.desktop

        # icons
        # cp -r ${appimageContents}/usr/share/icons $out/share

        # unless linked, the binary is placed in $out/bin/pname-version
        # ln -s $out/bin/${pname}-${version} $out/bin/${pname}
      '';

    dieWithParent = false;
}


