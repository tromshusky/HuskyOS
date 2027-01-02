#!/usr/bin/env cat
VERSION=huskyos
nixos-generate-config --show-hardware-config --root /mnt || { echo please prepare /mnt ; exit 1 ; }
uki=$(nix build /etc/huskyos#nixosConfigurations.$VERSION.config.system.build.{uki,toplevel} --no-write-lock-file --print-out-paths --out-link /nix/var/nix/gcroots/backup-system | head -n1)/nixos.efi &&
mkdir -p /mnt/boot/efi/boot
cp /mnt$uki /mnt/boot/efi/boot/BOOTX64.EFI
efibootmgr -C ...
