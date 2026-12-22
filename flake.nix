{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { nixpkgs, ... }: {
    nixosConfigurations.Delta = nixpkgs.lib.nixosSystem {
      modules = [
        ./hosts/delta
      ];
    };
  };
}
