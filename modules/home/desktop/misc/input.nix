{ flake, pkgs, ... }:

{
  i18n = {
    # defaultLocale = "en_US.UTF-8";

    inputMethod = {
      enable = true;
      type = "fcitx5";

      fcitx5 = {
        addons = with pkgs; [
          fcitx5-gtk
          kdePackages.fcitx5-qt

          # language support
          fcitx5-hangul
          fcitx5-mozc

          # auto-conversion
          # Prism Type starts with every feature off. Turn on auto-conversion
          # once in `prism-type-gui`; its settings live in ~/.config/prism-type.
          flake.inputs.prism-type.packages.${pkgs.stdenv.hostPlatform.system}.default

          # theme and config
          fcitx5-nord
          qt6Packages.fcitx5-configtool
        ];

        waylandFrontend = true;
        ignoreUserConfig = false;

        settings = {
          addons = {
            classicui.globalSection.Theme = "Nord-Light";
          };

          inputMethod = {
            GroupOrder."0" = "AUTO";
            GroupOrder."1" = "EN-ONLY";

            # Auto-conversion group: Eng, Hangul, Mozc
            "Groups/0" = {
              Name = "AUTO";
              "Default Layout" = "us";
              DefaultIM = "hangul";
            };
            "Groups/0/Items/0".Name = "keyboard-us";
            "Groups/0/Items/1" = {
              Name = "hangul";
              Layout = "us";
            };
            "Groups/0/Items/2" = {
              Name = "mozc";
              Layout = "us";
            };

            # English-only group
            "Groups/1" = {
              Name = "EN-ONLY";
              "Default Layout" = "us";
              DefaultIM = "keyboard-us";
            };
            "Groups/1/Items/0".Name = "keyboard-us";
          };

          globalOptions = {
            Behavior = {
              ActiveByDefault = "False";
            };

            Hotkey = {
              EnumerateWithTriggerKeys = "False";
              EnumerateSkipFirst = "True";
              ModifierOnlyKeyTimeout = "250";
            };

            # RAlt -> toggle English and the last language
            "Hotkey/TriggerKeys"."0" = "Hangul";

            # RCtrl -> hangul <-> mozc
            "Hotkey/EnumerateForwardKeys"."0" = "Hangul_Hanja";

            # Shift+RCtrl -> AUTO <-> EN-ONLY
            "Hotkey/EnumerateGroupForwardKeys"."0" = "Shift+Hangul_Hanja";
          };
        };
      };
    };
  };
}
