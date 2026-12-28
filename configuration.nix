{ config, lib, pkgs, ... }:
let
  ff = "${./.}";
in
{
  imports =
    [
      ./flathub.nix  ./hardware-configuration.nix ./huskyos-options.nix ./huskyos-update.nix  ./nosudo.nix  ./uki.nix  ./user.nix  ./zram.nix
    ];

  boot.loader.grub.enable = false;

  environment.etc.huskyos.source = ff;
  huskyos.flakeFolder = ff;

  users.users.root.password = "huskyos";

  services.desktopManager.gnome.enable = true;
  services.displayManager.gdm.enable = true;
  services.gnome.core-apps.enable = false;

  system.stateVersion = "26.05";

}
