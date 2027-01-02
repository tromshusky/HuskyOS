{ pkgs, ... }: {
  boot.loader.grub.enable = false;
  systemd.services.huskyos-flag-boot-success.after = [ "multi-user.target" ];
  systemd.services.huskyos-flag-boot-success.wantedBy = [ "multi-user.target" ];
  systemd.services.huskyos-flag-boot-success.script = ''
    set -euo pipefail
    PATH=$PATH:${pkgs.efibootmgr}/bin
    NEXT_NUM=$(efibootmgr | grep -oP "^Boot\K.{4}(?=..HuskyOS)") # filter it by its Label
    efibootmgr -n $NEXT_NUM
  '';
  systemd.user.services.recovery-visual.after = [ "graphical-session-pre.target" ];
  systemd.user.services.recovery-visual.wantedBy = [ "graphical-session.target" ];
  systemd.user.services.recovery-visual.script = ''
    /run/current-system/sw/bin/bootctl --quiet | grep Stub:. | grep -i /efi/boot/bootx64.efi &&
    ${pkgs.libnotify}/bin/notify-send --urgency=critical --app-name=HuskyOS "Recovery" "You are booted into the recovery"
  '';
}
