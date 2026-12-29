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

#  systemd.services.huskyos-update.wants = [ "network-online.target" ];
#  systemd.services.huskyos-update.after = [ "network-online.target" ];
#  systemd.services.huskyos-update.wantedBy = [ "network-online.target" ];
#  systemd.services.huskyos-update.enable = true;
#  systemd.services.huskyos-update.script = ''
#    PATH=$PATH:${pkgs.flatpak}/bin
#    doneFile=/var/lib/flatpak/INITIALIZE    touch $doneFile;
#  '';
}