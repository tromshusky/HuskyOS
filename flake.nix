{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  outputs = { self, nixpkgs }: {
    nixosConfigurations.huskyos = nixpkgs.lib.nixosSystem {
      modules = [ 
        ./huskyos/configuration.nix
        { huskyos.flakeFolder = self.outPath; }
        { networking.hostName = "huskyos"; }
      ];
    };
    nixosConfigurations.huskyos-nvidia580 = nixpkgs.lib.nixosSystem {
      modules = [
        ./huskyos/configuration.nix
        ./huskyos/optional/nvidia580.nix
        { huskyos.flakeFolder = self.outPath; }
        { networking.hostName = "huskyos-nvidia580"; }
      ];
    };
  };
}
