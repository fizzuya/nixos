{ pkgs, ... }:

let
  fetchurl = pkgs.fetchurl;
  appimageTools = pkgs.appimageTools;

  version = "3.0.2";
  pname = "hookshot";

  src = fetchurl {
    url = "https://git.notrexed.dev/Hookshot/Hookshot/releases/download/v${version}/Hookshot-v${version}-x86_64.AppImage";
    hash = "sha256-XUzZqxpvBwSdi4hXcQ65VKbwR6bAZ5S1SfTOwaTo7qg=";
  };

  appimageContents = appimageTools.extract { inherit pname version src; };
in

appimageTools.wrapType2 {
  inherit pname version src;

  extraPkgs = pkgs: (appimageTools.defaultFhsEnvArgs.multiPkgs pkgs) ++ (with pkgs; [
    
  ]);
    extraInstallCommands = ''
        # installing the thing
        install -m 444 -D ${appimageContents}/*.desktop $out/share/applications/${pname}.desktop

        chmod +w $out/share/applications/${pname}.desktop
        sed -i 's|^Exec=.*|Exec=${pname}|g' $out/share/applications/${pname}.desktop

        # icons
        cp -r ${appimageContents}/usr/share/icons $out/share

        # unless linked, the binary is placed in $out/bin/pname-version
        # ln -s $out/bin/${pname}-${version} $out/bin/${pname}
      '';

    dieWithParent = false;
}


