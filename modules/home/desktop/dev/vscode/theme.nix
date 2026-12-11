{ pkgs, ... }:

{
  programs.vscode.profiles.default = {
    extensions = with pkgs.vscode-extensions; [
      arcticicestudio.nord-visual-studio-code
    ];

    userSettings = {
      "workbench.experimental.modernUI" = true;

      # -- Nord theme

      "workbench.colorTheme" = "Nord";
      "workbench.preferredDarkColorTheme" = "Nord";
      "window.autoDetectColorScheme" = false;

      # Keep Nord semantic highlighting.
      "editor.semanticHighlighting.enabled" = true;

      # Ghostty configuration disables ligatures.
      "editor.fontLigatures" = false;

      # Preserve the theme's ANSI colors instead of increasing contrast.
      "terminal.integrated.minimumContrastRatio" = 1;
      "terminal.integrated.fontFamily" = "'Sarasa Mono K', monospace";
      "terminal.integrated.fontSize" = 14;
      "terminal.integrated.stickyScroll.enabled" = false;

      # Match packages/neovim:
      #   vim.g.nord_italic = false
      "editor.tokenColorCustomizations" = {
        "[Nord]" = {
          comments = {
            fontStyle = "";
          };

          textMateRules = [
            {
              name = "Disable Nord italics";
              scope = [
                "emphasis"
                "text.html.basic constant.other.inline-data"
                "text.html.markdown markup.italic"
                "source.css.scss variable.interpolation"
                "text.xml string.unquoted.cdata"
                "text.xml string.unquoted.cdata punctuation.definition.string"
              ];
              settings = {
                fontStyle = "";
              };
            }
          ];
        };
      };
    };
  };
}
