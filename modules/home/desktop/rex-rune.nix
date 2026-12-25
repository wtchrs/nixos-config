{ flake, pkgs, ... }:

let
  inherit (flake.self.lib.colors) terminal ui;

  tomlFormat = pkgs.formats.toml { };

  # Rex Rune adjusts interface colors that lack contrast, but not terminal colors.
  # `ground` and `terminal.background` must match to join the interface and the panes.
  # The sidebar color is unset, because a lighter one looks hazy in the translucent window.
  nordBlack = {
    name = "Nord Black";
    appearance = "dark";

    # Surfaces
    ground = terminal.background;
    popover = ui.background;
    surface_raised = ui.surface;
    border_subtle = ui.surface;
    border_strong = ui.faint;

    # Text and accents
    ink = ui.foregroundBright;
    inherit (ui) muted;
    accent = ui.accentBright;
    on_accent = ui.background;
    accent2 = terminal.magenta;
    terminal_selection = ui.surfaceAlt;

    # Status
    live = terminal.green;
    warning = terminal.yellow;
    danger = terminal.red;

    terminal = {
      inherit (terminal) background foreground cursor;

      ansi = [
        terminal.black
        terminal.red
        terminal.green
        terminal.yellow
        terminal.blue
        terminal.magenta
        terminal.cyan
        terminal.white

        terminal.brightBlack
        terminal.brightRed
        terminal.brightGreen
        terminal.brightYellow
        terminal.brightBlue
        terminal.brightMagenta
        terminal.brightCyan
        terminal.brightWhite
      ];
    };
  };
in
{
  # Rex-compatible client
  home.packages = [
    flake.inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # Rex Rune owns workspace.json, which stores the selected theme.
  # Select this theme in Settings > Interface > Theme.
  xdg.configFile."rex-rune/themes/nord-black.toml".source =
    tomlFormat.generate "rex-rune-nord-black.toml" nordBlack;
}
