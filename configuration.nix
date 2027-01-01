{ config, lib, pkgs, ... }:
{
  imports =
    [
#     "${config.huskyos.flakeFolder}/hardware-configuration-no-filesystems.nix" # cant use config inside imports
     ./bind-mounts.nix
     ./escalation.nix
     ./filesystems.nix
     ./flathub.nix 
     ./gnome.nix
     ./huskyos-options.nix
     ./huskyos-tools.nix
     ./huskyos-update.nix
     ./nosudo.nix
     ./uki.nix
     ./user.nix
     ./zram.nix
    ];

  boot.plymouth.enable = true;

  system.tools.nixos-rebuild.enable = false;

  nix.settings.experimental-features = [ "nix-command flakes" ];

  environment.systemPackages = [ pkgs.efibootmgr ];

  environment.etc.huskyos.source = config.huskyos.flakeFolder;

  users.users.root.password = "huskyos";

  services.desktopManager.gnome.enable = true;
  services.displayManager.gdm.enable = true;
  services.gnome.core-apps.enable = false;

  system.stateVersion = "26.05";

}
