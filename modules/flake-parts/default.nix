{ inputs, ... }:

{
  imports = [
    inputs.nixos-unified.flakeModules.default
    inputs.treefmt-nix.flakeModule

    ./modules.nix
    ./packages.nix
    ./configurations.nix
    ./devShells.nix
    ./checks.nix
  ];
}
