{ config, pkgs, inputs, username, ... }:

{   
    # antra and llauncher are still in .nix files bc they're appimages that are imported as pkgs and i don't want to bother with it rn 
    imports = [
        # big gaming
        ./gaming.nix # llauncher here

        ./grimoire-deadlock
        ./lutris
        ./mangohud

        # utils part
        ./media.nix # antra here
        ./utils.nix

        ./ai-slop
        ./virtualisation
        ./browser
        ./discord
        ./steam
        ./vpns
        ./terminal # is going to be called from flake i think. maybe m-hub? adding it here with a comment so i dont forget whats up
    ];
}