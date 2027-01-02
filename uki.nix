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

  systemd.user.services.huskyos-recovery-visual.after = [ "graphical-session.target" ];
  systemd.user.services.huskyos-recovery-visual.wantedBy = [ "graphical-session.target" ];
  systemd.user.services.huskyos-recovery-visual.script = ''
    export PATH=$PATH:/run/current-system/sw/bin:${pkgs.libnotify}/bin
    export XDG_RUNTIME_DIR="/run/user/$(id --user)"
    bootctl --quiet | grep Stub:. | grep -i /efi/boot/bootx64.efi &&
    sleep 5 &&
    notify-send --urgency=critical --app-name=HuskyOS "Recovery" "You are booted into the recovery"
  '';
}
