{ config, pkgs, inputs, username, ... }:

{
    imports = [
        ./system
        ./desktop

        ./apps

        ./home
    ];
}