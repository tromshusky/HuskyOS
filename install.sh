nixos-generate-config --show-hardware-config --root /mnt || { echo please prepare /mnt ; exit 1 ; }
nix build .#nixosConfigurations.huskyos.config.system.build.{uki,toplevel} --no-write-lock-file --print-out-paths --no-link --store /mnt
