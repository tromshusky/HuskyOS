#!/usr/bin/env bash
nix build .#nixosConfigurations.huskyos.config.system.build.{uki,toplevel} --no-write-lock-file --print-out-paths --no-link --extra-experimental-features "nix-command flakes" || { echo no; exit 1; }
