{ config, pkgs, ... }:
let
  oneshot = command : { enable = true; serviceConfig.Type = "oneshot"; serviceConfig.ExecStart = command; };

  bin = name: cmd: pkgs.writeShellScriptBin name cmd;

  rebase = pkgs.writeShellScript "huskyos-rebase" ''
    set -euo pipefail
    PATH=$PATH:${pkgs.nix}/bin
    uki=$( nix build /etc/huskyos#nixosConfigurations.$1.config.system.build.uki --no-write-lock-file --print-out-paths --out-link /nix/var/nix/gcroots/next-system-uki )/nixos.efi &&
    nix build /etc/huskyos#nixosConfigurations.$1.config.system.build.toplevel --no-write-lock-file --print-out-paths --out-link /nix/var/nix/gcroots/next-system &&
    cp $uki /boot/efi/boot/HUSKYOS.EFI &&
    reboot
  '';

in
{
  # allow all users to invoke an update
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
        if (action.id == "org.freedesktop.systemd1.manage-units" && (
            action.lookup("unit") == "huskyos-update.service" ||
            action.lookup("unit") == "huskyos-reset-userfiles.service" ||
            action.lookup("unit") == "huskyos-reset-systemdata.service" ||
            action.lookup("unit").startsWith("huskyos-rebase@")
        )) {
          return polkit.Result.YES;
        }
    });
  '';

  systemd.services."huskyos-rebase@" = oneshot "${rebase} %i";
  systemd.services."huskyos-reset-userfiles" = oneshot "${pkgs.btrfs-progs}/bin/btrfs subvolume delete /@huskyos/@userfiles";
  systemd.services."huskyos-reset-systemdata" = oneshot "${pkgs.btrfs-progs}/bin/btrfs subvolume delete /@huskyos/@systemdata";

  environment.systemPackages = [
    (pkgs.writeShellScriptBin "huskyos-rebase" "systemctl start huskyos-rebase@$1")
    (pkgs.writeShellScriptBin "huskyos-update" "systemctl start huskyos-rebase@${config.networking.hostName}")
    (pkgs.writeShellScriptBin "huskyos-reset-userfiles" "systemctl start huskyos-reset-userfiles")
    (pkgs.writeShellScriptBin "huskyos-reset-systemdata" "systemctl start huskyos-reset-systemdata")
  ];
}
