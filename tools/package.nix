{ pkgs, ... }: pkgs.stdenv.mkDerivation {
  pname = "huskyos-tools";
  version = "0";

  nativeBuildInputs = [ pkgs.makeWrapper ];

  src = "${./.}";
  phases = [ "installPhase" ]; # Removes all phases except installPhase
  installPhase = ''
    mkdir -p $out/bin
    cp $src/huskyos-update.sh $out/bin/huskyos-update
    chmod +x $out/bin/*
  '';
}