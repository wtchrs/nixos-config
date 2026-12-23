{ flake, ... }:

{
  imports = [ flake.inputs.rex.homeManagerModules.default ];
  services.rex.enable = true;
}
