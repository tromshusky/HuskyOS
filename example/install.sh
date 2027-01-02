#!/usr/bin/env bash
set -euo pipefail

VERSION=huskyos

git --version >/dev/null || { echo git is not availiable; exit 1; }
btrfs --version >/dev/null || { echo btrfs(-progs) is not availiable; exit 1; }

fsMnt=$(df --output=source /mnt | tail -n1)
fsBot=$(df --output=source /mnt/boot | tail -n1)
fsNix=$(df --output=source /mnt/nix | tail -n1)

[ "$fsMnt" == "fsMnt" ] || { echo /mnt is not tmpfs; exit 1; }
echo "$fsBot" | grep "/dev/" || { echo /mnt/boot is not in /dev; exit 1; }
echo "$fsNix" | grep "/dev/" || { echo /mnt/nix is not in /dev; exit 1; }
btrfs subvolume show /mnt/nix >/dev/null || { echo /mnt/nix is not btrfs; exit 1; }

mkdir -p /mnt/etc/huskyos /mnt/btr /mnt/boot/efi/boot
mount "$fsNix" -o subvol=/ /mnt/btr
btrfs subvolume create /mnt/btr/@huskyos /mnt/btr/@huskyos/@nix /mnt/btr/@huskyos/@userfiles /mnt/btr/@huskyos/@systemdata /mnt/btr/@huskyos/@flatpak 2>/dev/null
mount "$fsNix" -o subvol=@huskyos/@nix /mnt/nix


git clone https://github.com/tromshusky/huskyos /mnt/etc/huskyos/huskyos
echo "$fsBot" > /mnt/etc/huskyos/EFI
echo "$fsNix" > /mnt/etc/huskyos/BTR
nixos-generate-config --show-hardware-config --no-filesystems --root /mnt > /mnt/etc/huskyos/hardware-configuration.nix || { echo please prepare /mnt ; exit 1 ; }
cp /mnt/etc/huskyos/huskyos/example/flake.nix /mnt/etc/huskyos/flake.nix

uki=$(nix build /etc/huskyos#nixosConfigurations.$VERSION.config.system.build.uki --no-write-lock-file --print-out-paths --out-link /mnt/nix/var/nix/gcroots/backup-uki)/nixos.efi &&
nix build /etc/huskyos#nixosConfigurations.$VERSION.config.system.build.toplevel --no-write-lock-file --print-out-paths --out-link /mnt/nix/var/nix/gcroots/backup-system &&
cp /mnt$uki /mnt/boot/efi/boot/BOOTX64.EFI
cp /mnt/boot/efi/boot/BOOTX64.efi /mnt/boot/efi/boot/HuskyOS.efi
efibootmgr -C -d "$fsBot" -l "\efi\boot\huskyos.efi" -L HuskyOS 
