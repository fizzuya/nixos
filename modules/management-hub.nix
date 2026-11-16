{ config, pkgs, inputs, username, ... }:

{
    imports = [
        ./system
        ./desktop
        ./peripherals

        ./apps

        ./home
    ];
}