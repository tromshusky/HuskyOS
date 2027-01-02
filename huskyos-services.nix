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
            action.lookup("unit") == "huskyos-reset-flatpak.service" ||
            action.lookup("unit") == "huskyos-boot-recovery.service" ||
            action.lookup("unit").startsWith("huskyos-rebase@")
        )) {
          return polkit.Result.YES;
        }
    });
  '';

  systemd.services."huskyos-boot-recovery" = oneshot "${pkgs.efibootmgr}/bin/efibootmgr -N";
  systemd.services."huskyos-rebase@" = oneshot "${rebase} %i";
  systemd.services."huskyos-reset-userfiles" = oneshot "${pkgs.btrfs-progs}/bin/btrfs subvolume delete /@huskyos/@userfiles";
  systemd.services."huskyos-reset-systemdata" = oneshot "${pkgs.btrfs-progs}/bin/btrfs subvolume delete /@huskyos/@systemdata";
  systemd.services."huskyos-reset-flatpak" = oneshot "${pkgs.btrfs-progs}/bin/btrfs subvolume delete /@huskyos/@flatpak";

  environment.systemPackages = [
    (pkgs.writeShellScriptBin "huskyos-boot-recovery" "printf 'system will reboot. confirm...' && read && systemctl start huskyos-boot-recovery && reboot")
    (pkgs.writeShellScriptBin "huskyos-rebase" "printf 'system will reboot afterwards. confirm...' && read && systemctl start huskyos-rebase@$1 && reboot")
    (pkgs.writeShellScriptBin "huskyos-update" "printf 'system will reboot afterwards. confirm...' && read && systemctl start huskyos-rebase@${config.networking.hostName} && reboot")
    (pkgs.writeShellScriptBin "huskyos-reset-userfiles" "printf 'will remove files like Downloads. system will reboot afterwards. confirm...' && read && systemctl start huskyos-reset-userfiles && reboot")
    (pkgs.writeShellScriptBin "huskyos-reset-systemdata" "printf 'will reset all apps, wifi networks and bluetooth devices. system will reboot afterwards. confirm please...' && read && systemctl start huskyos-reset-systemdata && reboot")
    (pkgs.writeShellScriptBin "huskyos-remove-apps" "printf 'will remove all apps but keep their userdata. system will reboot afterwards. confirm...' && read && systemctl start huskyos-reset-flatpak && reboot")
  ];
}
