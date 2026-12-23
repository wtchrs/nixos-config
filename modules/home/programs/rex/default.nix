{ flake, ... }:

{
  imports = [ flake.inputs.rex.homeManagerModules.default ];

  programs.rex.config = ./init.lua;
  services.rex.enable = true;
}
