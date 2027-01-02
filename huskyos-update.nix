{ pkgs, lib, config, ... } : let
  updatescript = with pkgs; with config.huskyos; ''
    #!/usr/bin/env -S /bin/sh -c 'export PATH=/run/current-system/sw/bin; cat $0 | unshare -m'

    set -euo pipefail

    VERSION=$HOSTNAME

    mount -t tmpfs tmpfs /tmp
    cp /etc/huskyos/BTR /tmp/
    cp /etc/huskyos/EFI /tmp/
    cp /etc/huskyos/flake.nix /tmp/
    cp /etc/huskyos/hardware-configuration.nix /tmp/
    ${pkgs.git}/bin/git clone https://github.com/tromshusky/huskyos /tmp/huskyos
    uki=$(nix build /etc/huskyos#nixosConfigurations.$VERSION.config.system.build.uki --no-write-lock-file --print-out-paths --out-link /mnt/nix/var/nix/gcroots/backup-uki)/nixos.efi &&
    nix build /etc/huskyos#nixosConfigurations.$VERSION.config.system.build.uki --no-write-lock-file --print-out-paths --out-link /mnt/nix/var/nix/gcroots/backup-system &&
    cp $uki /boot/efi/boot/HuskyOS.efi &&
    echo updated successfully || exit 1;
    du -s /nix/ | awk '$1 >= 12345678 {system("nix-collect-garbage --delete-older-than 30d")}'; # clean if above 11.8GB
    set +u;
    exit 0;
  '';
in
{
#  environment.systemPackages = [ (pkgs.writeScriptBin "huskyos-update" updatescript) ];
  system.tools.nixos-rebuild.enable = false;
  system.autoUpgrade.enable = true;
  system.build.nixos-rebuild = lib.mkForce (pkgs.writeScriptBin "nixos-rebuild" updatescript);
}
