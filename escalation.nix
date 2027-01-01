{ config, pkgs, ... }:
let
  oneshot = command : { enable = true; serviceConfig.Type = "oneshot"; serviceConfig.ExecStart = command; };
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

  systemd.services."huskyos-rebase@" = oneshot "nix build /etc/huskyos#nixosConfigurations.%i.config.system.build.{uki,toplevel} --no-write-lock-file --print-out-paths --no-link";
  systemd.services."huskyos-reset-userfiles" = oneshot "${pkgs.btrfs-progs}/bin/btrfs subvolume delete /btr/@huskyos/@userfiles";
  systemd.services."huskyos-reset-systemdata" = oneshot "${pkgs.btrfs-progs}/bin/btrfs subvolume delete /btr/@huskyos/@systemdata";
}
