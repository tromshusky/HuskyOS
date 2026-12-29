{ config, lib, pkgs, ... }:
{
  imports =
    [
     ./bind-mounts.nix
     ./filesystems.nix ./flathub.nix 
     ./gnome.nix
     ./hardware-configuration.nix ./huskyos-options.nix ./huskyos-update.nix  ./nosudo.nix  ./uki.nix  ./user.nix  ./zram.nix
    ];

  nix.settings.experimental-features = [ "nix-command flakes" ];

  environment.systemPackages = [ pkgs.efibootmgr ];

  environment.etc.huskyos.source = huskyos.flakeFolder;

  users.users.root.password = "huskyos";

  services.desktopManager.gnome.enable = true;
  services.displayManager.gdm.enable = true;
  services.gnome.core-apps.enable = false;

  system.stateVersion = "26.05";

}
