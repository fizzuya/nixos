{ pkgs, ... }:

let
  version = "0.7";
  pname = "bbport-bloodborne";

  src = pkgs.fetchurl {
    url = "https://github.com/deadinside28/bloodborne_pc/releases/download/${version}/Bloodborne-bbport-${version}-x86_64.AppImage";
    hash = "sha256-iD9VQ+SP8u37B38EeO6hQh21cUjxvbXg32gOiK1xFGw=";
  };

  appimageContents = pkgs.appimageTools.extract { inherit pname version src; };
  entrypoint = "/nix/store/vs559v703w0kvd0dldi4sv4byy9l3bn7-bbport-0.1/bin/bbport";
in

pkgs.stdenvNoCC.mkDerivation {
  inherit pname version;
  dontUnpack = true;

  installPhase = ''
    mkdir -p $out/bin
    cat >$out/bin/${pname} <<EOF
    #!${pkgs.runtimeShell}
    set -euo pipefail

    STORE_BINDS=()

    # 1. Bind every entry from the AppImage's bundled /nix/store
    for p in ${appimageContents}/nix/store/*; do
      name="\$(basename "\$p")"
      STORE_BINDS+=(--ro-bind "\$p" "/nix/store/\$name")
    done

    # 2. Bind the host's graphics-drivers and all underlying NVIDIA store paths
    if [ -L /run/opengl-driver ]; then
      DRIVER_ROOT="\$(readlink -f /run/opengl-driver)"
      if [ -e "\$DRIVER_ROOT" ]; then
        STORE_BINDS+=(--ro-bind "\$DRIVER_ROOT" "\$DRIVER_ROOT")
      fi

      for target in \$(find -L /run/opengl-driver -maxdepth 3 -exec readlink -f {} + 2>/dev/null | grep -oE '^/nix/store/[^/]+' | sort -u); do
        if [ -e "\$target" ]; then
          STORE_BINDS+=(--ro-bind "\$target" "\$target")
        fi
      done
    fi

    # 3. Expose NVIDIA Vulkan ICD and libraries
    if [ -z "''${BB_NVIDIA_LIB_DIR:-}" ] && [ -d /run/opengl-driver/lib ]; then
      export BB_NVIDIA_LIB_DIR=/run/opengl-driver/lib
    fi
    if [ -d /run/opengl-driver/lib ]; then
      export LD_LIBRARY_PATH="/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
    fi
    if [ -z "''${VK_DRIVER_FILES:-}" ] && [ -z "''${VK_ICD_FILENAMES:-}" ] \
      && [ -r /run/opengl-driver/share/vulkan/icd.d/nvidia_icd.x86_64.json ]; then
      export VK_DRIVER_FILES=/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.x86_64.json
    fi

    # 4. Force NVIDIA PRIME offload on hybrid laptops
    export __NV_PRIME_RENDER_OFFLOAD=1
    export __NV_PRIME_RENDER_OFFLOAD_PROVIDER=NVIDIA-G0
    export __GLX_VENDOR_LIBRARY_NAME=nvidia
    export __VK_LAYER_NV_optimus=NVIDIA_only

    exec ${pkgs.bubblewrap}/bin/bwrap \
      --ro-bind / / \
      --dev-bind /dev /dev \
      --proc /proc \
      --bind "\$HOME" "\$HOME" \
      --bind /run /run \
      --bind /tmp /tmp \
      --tmpfs /nix/store \
      "\''${STORE_BINDS[@]}" \
      --chdir "\$PWD" \
      ${entrypoint} "\$@"
    EOF
    chmod 555 $out/bin/${pname}

    install -m 444 -D ${appimageContents}/*.desktop $out/share/applications/${pname}.desktop
    chmod +w $out/share/applications/${pname}.desktop
    sed -i 's|^Exec=.*|Exec=${pname}|g' $out/share/applications/${pname}.desktop
    cp -r ${appimageContents}/usr/share/icons $out/share
  '';

}
