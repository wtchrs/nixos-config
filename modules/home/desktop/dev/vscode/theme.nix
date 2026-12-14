{
  flake,
  lib,
  pkgs,
  ...
}:

let
  inherit (flake.self.lib.zenwritten) lift;

  # Zenwritten ships in the zenbones collection, which nixpkgs does not package.
  zenbonesUpstream = pkgs.vscode-utils.extensionFromVscodeMarketplace {
    publisher = "rpbritton";
    name = "zenbones";
    version = "0.0.3";
    hash = "sha256-YwOlDLcooUu79n4rcv832Pa+bBGrYMOKl5cUdEnrOwo=";
  };

  darkThemePath = "share/vscode/extensions/${zenbonesUpstream.vscodeExtUniqueId}/themes/zenwritten_dark_default.json";

  liftHexStrings =
    value:
    if builtins.isAttrs value then
      lib.mapAttrs (_: liftHexStrings) value
    else if builtins.isList value then
      map liftHexStrings value
    else if
      builtins.isString value && builtins.match "#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?" value != null
    then
      lift value
    else
      value;

  # Reading the upstream theme needs the extension at evaluation time.
  upstreamDarkTheme = builtins.fromJSON (builtins.readFile "${zenbonesUpstream}/${darkThemePath}");
  liftedDarkTheme = pkgs.writeText "zenwritten_dark_default.json" (
    builtins.toJSON (liftHexStrings upstreamDarkTheme)
  );

  # Zenwritten Dark uses the lifted colors of lib/zenwritten.nix, as in Zed.
  zenbones = zenbonesUpstream.overrideAttrs {
    postInstall = ''
      cp ${liftedDarkTheme} "$out/${darkThemePath}"
    '';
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
