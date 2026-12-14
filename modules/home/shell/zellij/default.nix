{
  flake,
  lib,
  pkgs,
  ...
}:

let
  colors = flake.self.lib.colors;

  # config.kdl refers to each value as @name@, such as @zjstatus@ or @foreground@.
  substitutions = {
    zjstatus = "${pkgs.zellijPlugins.zjstatus}";
    hostname = "${pkgs.net-tools}/bin/hostname";
  }
  // colors.ui;
  placeholders = map (name: "@${name}@") (builtins.attrNames substitutions);
  values = builtins.attrValues substitutions;
in
{
  programs.zellij = {
    enable = true;
    extraConfig = lib.replaceStrings placeholders values (builtins.readFile ./kdl/config.kdl);
    layouts.default = ./kdl/layout.kdl;
  };
}
