{
  perSystem =
    { pkgs, lib, ... }:
    {
      packages = {
        neovim = import ../../packages/neovim/nix/package.nix { inherit pkgs lib; };
        zsh-startup = pkgs.callPackage ../../packages/zsh-startup/package.nix { };
        tms = pkgs.callPackage ../home/shell/tmux/session/package.nix { };
      };
    };
}
