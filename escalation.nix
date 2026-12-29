{ config, ... }:{
  # allow all users to invoke an update
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
        if (action.id == "org.freedesktop.systemd1.manage-units" &&
            action.lookup("unit") == "huskyos-update.service") {
            return polkit.Result.YES;
        }
    });
  '';

  systemd.services."huskyos-rebase@".enable = true;
  systemd.services."huskyos-rebase@".serviceConfig.Type = "oneshot";
  systemd.services."huskyos-rebase@".serviceConfig.ExecStart = "nix build /etc/huskyos#nixosConfigurations.%i.config.system.build.{uki,toplevel} --no-write-lock-file --print-out-paths --no-link";
}