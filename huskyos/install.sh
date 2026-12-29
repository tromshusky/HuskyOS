#!/usr/bin/env cat
nixos-generate-config --show-hardware-config --root /mnt || { echo please prepare /mnt ; exit 1 ; }
nix build ..#nixosConfigurations.huskyos.config.system.build.{uki,toplevel} --no-write-lock-file --print-out-paths --no-link --store /mnt --extra-experimental-features "nix-command flakes" || { echo no; exit 1; }
asd=$(nix build ..#nixosConfigurations.huskyos.config.system.build.uki --no-write-lock-file --print-out-paths --no-link --store /mnt --extra-experimental-features "nix-command flakes")
mkdir -p /mnt/boot/efi/boot
cp /mnt$asd /mnt/boot/efi/boot/BOOTX64.EFI
efibootmgr -C ...
