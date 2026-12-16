{
  flake,
  lib,
  pkgs,
  ...
}:

let
  inherit (flake.self.lib.zenwritten) liftedChannels;

  # Zenwritten ships in the zenbones collection, which nixpkgs does not package.
  zenbonesUpstream = pkgs.vscode-utils.extensionFromVscodeMarketplace {
    publisher = "rpbritton";
    name = "zenbones";
    version = "0.0.3";
    hash = "sha256-YwOlDLcooUu79n4rcv832Pa+bBGrYMOKl5cUdEnrOwo=";
  };

  darkThemePath = "share/vscode/extensions/${zenbonesUpstream.vscodeExtUniqueId}/themes/zenwritten_dark_default.json";

  # Replaces each RGB channel of every "#RRGGBB" or "#RRGGBBAA" string and keeps the alpha suffix.
  liftHexStrings = ''
    walk(
      if type == "string" and test("^#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?$") then
        "#" + ([.[1:3], .[3:5], .[5:7]] | map($channels[ascii_upcase]) | join("")) + .[7:]
      else
        .
      end
    )
  '';

  # Zenwritten Dark uses the lifted colors of lib/zenwritten.nix, as in Zed.
  # The build step rewrites the theme, so evaluation does not need to read it.
  zenbones = zenbonesUpstream.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.jq ];

    postInstall = ''
      themeFile="$out/${darkThemePath}"
      jq --argjson channels ${lib.escapeShellArg (builtins.toJSON liftedChannels)} \
        ${lib.escapeShellArg liftHexStrings} "$themeFile" > lifted-theme.json
      mv lifted-theme.json "$themeFile"
    '';
  });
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
