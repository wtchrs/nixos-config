{ flake, ... }:

let
  colors = flake.self.lib.colors;
in
{
  home.sessionVariables.TERMINAL = "ghostty";

  programs.ghostty = {
    enable = true;

    settings = {
      theme = "custom";

      cursor-style = "block";
      cursor-style-blink = true;

      # Prevent Ghostty shell integration from forcing a bar cursor at
      # the shell prompt. Terminal applications may still explicitly
      # request their own cursor shape.
      shell-integration-features = "no-cursor";

      adjust-cursor-thickness = 1;

      # Ghostty has its own nerd font support
      font-family = "Sarasa Mono K";
      font-size = 12;
      font-feature = [
        "-calt"
        "-liga"
        "-dlig"
      ];

      adjust-cell-height = 1;
      adjust-font-baseline = -1;

      window-padding-x = 4;
      window-padding-y = 4;
      window-padding-balance = false;

      unfocused-split-opacity = 0.8;

      clipboard-read = "allow";
      clipboard-write = "allow";
      #copy-on-select = "clipboard";

      mouse-scroll-multiplier = 1;

      window-inherit-working-directory = false;
      gtk-single-instance = false;
    };

    themes = {
      custom = {
        background = colors.terminal.background;
        foreground = colors.terminal.foreground;
        cursor-color = colors.terminal.cursor;
        background-opacity = 0.65;

        palette = [
          # black
          "0=${colors.terminal.black}"
          "8=${colors.terminal.brightBlack}"
          # red
          "1=${colors.terminal.red}"
          "9=${colors.terminal.brightRed}"
          # green
          "2=${colors.terminal.green}"
          "10=${colors.terminal.brightGreen}"
          # yellow
          "3=${colors.terminal.yellow}"
          "11=${colors.terminal.brightYellow}"
          # blue
          "4=${colors.terminal.blue}"
          "12=${colors.terminal.brightBlue}"
          # magenta
          "5=${colors.terminal.magenta}"
          "13=${colors.terminal.brightMagenta}"
          # cyan
          "6=${colors.terminal.cyan}"
          "14=${colors.terminal.brightCyan}"
          # white
          "7=${colors.terminal.white}"
          "15=${colors.terminal.brightWhite}"
        ];
      };
    };
  };
}
