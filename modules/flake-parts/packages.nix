{ config, ... }:

let
  flakeConfig = config;
in
{
  perSystem =
    {
      pkgs,
      lib,
      system,
      ...
    }:
    let
      proton = flakeConfig.flake.lib.proton-runtime { inherit lib pkgs; };
    in
    {
      packages = {
        neovim = import ../../packages/neovim/nix/package.nix { inherit pkgs lib; };
        zsh-startup = pkgs.callPackage ../../packages/zsh-startup/package.nix { };
        tms = pkgs.callPackage ../home/shell/tmux/session/package.nix { };
      }
      // lib.optionalAttrs (system == "x86_64-linux") {
        win-run = pkgs.callPackage ../home/programs/win-run/package.nix {
          protonRuntime = proton.package.steamcompattool;
        };
      };
    };
}
