{ config, lib, pkgs, ... }:

{
  imports =
    [
      ./user.nix
    ];

  system.stateVersion = "26.05";

}