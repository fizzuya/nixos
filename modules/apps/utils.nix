{ config, pkgs, username, ... }:

{
    environment.systemPackages = with pkgs; [
        git
        home-manager

#         vscode-fhs # wrapped version of vscode that doesnt explode bc its running in nix
        vscodium-fhs # wrapped version of vscodium that doesnt explode bc its running in nix
        (python314.withPackages (ps: with ps; # Python Set to ensure all is from one package
            [
                tkinter
                pyqt6
                pillow
                ffmpeg-python
            ]
        ))
        gcc # The GNU Compiler Collection includes compiler front ends for C, C++, Objective-C, Fortran, OpenMP for C/C++/Fortran, and Ada, as well as libraries for these languages (libstdc++, libgomp,…).

        gnumake
        dotnetCorePackages.sdk_10_0-bin # to run vintagestory natively in lutris
        coreutils
        nodejs

        # pkgsCross.mingw32.buildPackages.gcc # i needed these for something specific but don't remember what it was. maybe not needed. not gonna bother checking. maybe i was trying to make spore work?
        # pkgsCross.mingwW64.buildPackages.gcc # replaced by other packages. turning off cuz i'm not sure i even need them

        # for formatting usbs
        exfatprogs
        kdePackages.partitionmanager

        gnugrep
        pciutils # pci devices database type shit idk sth along the lines
        lshw
        wget
        busybox # a fuck ton of unix utils
                # lspci # is in there too which i need
        dmidecode # Tool that reads information about your system's hardware from the BIOS

        # thunar bc its gtk and firefox is gtk so i have an actual filepicker
        # that works well in both system and firefox portal filepicker call
        thunar

        # cant be bothered with managing kde right now so ill just throw some bullshit in here idc
        # TODO: replace these with non-kde variants that don't require to install an entire god damn DE
        kdePackages.kcalc
        kdePackages.kamoso
        kdePackages.kdenlive
        kdePackages.kate
        konsave
        libreoffice

#         btop # removed bc having it here fucks up custom wrapper in terminal.nix that gives path to the gpu akin to a command below:
                # ; LD_LIBRARY_PATH=/run/opengl-driver/lib btop
        caligula # image burning util so no need for dd if= of=
        switcheroo # image format converter
        _7zip-zstd
        unrar
        qdirstat # graphical disk usage visualizer

        onlyoffice-desktopeditors

        nethogs # network usage by processes
    ];

    environment.sessionVariables = {
        DOTNET_ROOT = "${pkgs.dotnetCorePackages.runtime_10_0-bin}/share/dotnet"; # for vintagestory, dont forget to set custom in lutris game conf if running via wine
    };
}
