{ pkgs, ... }:

let
  # Zenwritten ships in the zenbones collection, which nixpkgs does not package.
  zenbones = pkgs.vscode-utils.extensionFromVscodeMarketplace {
    publisher = "rpbritton";
    name = "zenbones";
    version = "0.0.3";
    hash = "sha256-YwOlDLcooUu79n4rcv832Pa+bBGrYMOKl5cUdEnrOwo=";
  };
in
{
  programs.vscode.profiles.default = {
    extensions = [ zenbones ];

    userSettings = {
      "workbench.experimental.modernUI" = true;

      # -- Zenwritten theme

      "workbench.colorTheme" = "Zenbones Zenwritten Dark";
      "workbench.preferredDarkColorTheme" = "Zenbones Zenwritten Dark";
      "workbench.preferredLightColorTheme" = "Zenbones Zenwritten Light";
      "window.autoDetectColorScheme" = false;

      # The theme leaves semantic highlighting off. Semantic tokens fall back to its TextMate colors.
      "editor.semanticHighlighting.enabled" = true;

      # Ghostty configuration disables ligatures.
      "editor.fontLigatures" = false;

      # Preserve the theme's ANSI colors instead of increasing contrast.
      "terminal.integrated.minimumContrastRatio" = 1;
      "terminal.integrated.fontFamily" = "'Sarasa Mono K', monospace";
      "terminal.integrated.fontSize" = 14;
      "terminal.integrated.stickyScroll.enabled" = false;
    };
  };
}
