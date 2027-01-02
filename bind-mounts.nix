{ pkgs, ... }:{
  systemd.services.huskyos-bind-mounts.wantedBy = [ "basic.target" ]; 
  systemd.services.huskyos-bind-mounts.script = ''
    PATH=$PATH:${pkgs.util-linux}/bin:${pkgs.btrfs-progs}/bin

    btrfs subvolume create /@huskyos/@systemdata /@huskyos/@flatpak /@huskyos/@userfiles 2>/dev/null || true;

    for dir in  var/lib/flatpak  var/lib/bluetooth  etc/NetworkManager  root ; do
      mkdir -p       /@huskyos/@systemdata/$dir /$dir;
      mount --bind   /@huskyos/@systemdata/$dir /$dir;
    done;
    chmod 0700       /@huskyos/@systemdata/root /root;

    mkdir -p         /@huskyos/@flatpak /var/lib/flatpak;
    mount --bind     /@huskyos/@flatpak /var/lib/flatpak;
    chmod 0755       /@huskyos/@flatpak /var/lib/flatpak;

    for dir in  home/user/.cache  home/user/.config  home/user/.local  home/user/.var ; do
      mkdir -p       /@huskyos/@systemdata/$dir /$dir;
      chown 1000:100 /@huskyos/@systemdata/$dir /$dir;
      chmod 0700     /@huskyos/@systemdata/$dir /$dir;
      mount --bind   /@huskyos/@systemdata/$dir /$dir;
    done;

    for dir in  Desktop  Documents  Downloads  Music  Pictures  Projects  Public  Templates  Videos ; do
      mkdir -p       /@huskyos/@userfiles/home/user/$dir /home/user/$dir;
      chown 1000:100 /@huskyos/@userfiles/home/user/$dir /home/user/$dir;
      chmod 0700     /@huskyos/@userfiles/home/user/$dir /home/user/$dir;
      mount --bind   /@huskyos/@userfiles/home/user/$dir /home/user/$dir;
    done;
    chown 1000:100   /@huskyos/@userfiles/home/user      /home/user;
    chmod 0700       /@huskyos/@userfiles/home/user      /home/user;
  '';
}
