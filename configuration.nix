{ config, lib, pkgs, ... }:
{
  imports =
    [
     ./bind-mounts.nix
     ./escalation.nix
     ./filesystems.nix ./flathub.nix 
     ./gnome.nix
     ./huskyos-options.nix
     ./huskyos-tools.nix
     ./huskyos-update.nix  ./nosudo.nix  ./uki.nix  ./user.nix  ./zram.nix
    ];

  nix.settings.experimental-features = [ "nix-command flakes" ];

  environment.systemPackages = [ pkgs.efibootmgr ];

  environment.etc.huskyos.source = config.huskyos.flakeFolder;

  users.users.root.password = "huskyos";

  services.desktopManager.gnome.enable = true;
  services.displayManager.gdm.enable = true;
  services.gnome.core-apps.enable = false;

  system.stateVersion = "26.05";

}
