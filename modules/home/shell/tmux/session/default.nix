{ flake, pkgs, ... }:

let
  inherit (pkgs.stdenv.hostPlatform) system;
  tms = flake.self.packages.${system}.tms;
in
{
  home.packages = [ tms ];

  programs.tmux.extraConfig = ''
    bind s run-shell '${tms}/bin/tms'
    bind S choose-tree -Zs
  '';
}
