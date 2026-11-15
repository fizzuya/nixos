{ config, pkgs, username, ... }:

{
    environment.systemPackages = with pkgs; [
      vesktop
    ];
}
