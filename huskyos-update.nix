{ pkgs, lib, config, ... } : let
  updatescript = with pkgs; with config.huskyos; ''
    #!/usr/bin/env -S /bin/sh -c 'export PATH=/run/current-system/sw/bin; cat $0 | unshare -m'

    set -euo pipefail

    systemctl start huskyos-rebase@${config.networking.hostName} && exit 0 || exit 1;


    
    PATH=/run/current-system/sw/bin:${nix}/bin:${sbctl}/bin;
    next=HUSKYOS.EFI
    flakeFolder=/etc/huskyos


    echo starting system update script...
    mkdir --parents /boot/sbctl /var/lib/sbctl &&
    mount --bind /boot/sbctl /var/lib/sbctl &&
    [ -d /boot/efi/boot ] &&
    echo ...building uki &&
    uki=$(nix build ${flakeFolder}#nixosConfigurations.${config.networking.hostName}.config.system.build.{uki,toplevel} --no-write-lock-file --print-out-paths --out-link /nix/var/nix/gcroots/next-system | head -n1)/nixos.efi &&
    echo ...installing uki &&
    cd /boot/efi/boot &&
    if [ -e BOOTX64-unsigned.EFI ]; then rm BOOTX64-unsigned.EFI; fi &&
    cp $uki BOOTX64-unsigned.EFI &&
    { sbctl sign BOOTX64-unsigned.EFI || sbctl create-keys ; } &&
    mv --verbose --force --no-target-directory BOOTX64-unsigned.EFI $next ;
    echo ...done &&
    sleep 5 &&
    echo collecting some garbage... &&
    nix-collect-garbage --delete-older-than 3d || { EX="$?"; set +u; exit $EX; };
    set +u; # suppressing: /etc/bash_logout: line 4: __ETC_BASHLOGOUT_SOURCED: unbound variable
    exit 0;
  '';
in
{
#  environment.systemPackages = [ (pkgs.writeScriptBin "huskyos-update" updatescript) ];
  system.tools.nixos-rebuild.enable = false;
  system.autoUpgrade.enable = true;
  system.build.nixos-rebuild = lib.mkForce (pkgs.writeScriptBin "nixos-rebuild" updatescript);
}
