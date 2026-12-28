{ lib, ... }: {
  options.huskyos.flakeFolder = lib.mkOption { type = lib.types.path; };
}
