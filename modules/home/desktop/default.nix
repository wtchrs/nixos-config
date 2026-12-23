{
  flake,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./niri
    ./labwc
    ./umbriel
    ./desktopShell.nix
    ./ghostty.nix

    ./misc/fonts.nix
    ./misc/input.nix
    ./misc/cursor.nix
    ./misc/gtk.nix
    ./misc/clipboard.nix
    ./misc/portal.nix
  ];

  home = {
    packages =
      with pkgs;
      [
        # D-Bus prompt service for pinentry-gnome3 outside GNOME.
        gcr_3

        # Control brightness
        brightnessctl

        # Control wlroots
        wlrctl

        # Set theme for QT apps
        kdePackages.qt6ct

        # Manage JetBrains IDEs
        jetbrains-toolbox

        # Intercept and debug HTTP(S) traffic
        httptoolkit

        # browser
        flake.inputs.zen-browser.packages.${stdenv.hostPlatform.system}.default
        chromium

        # file manager
        nautilus

        # file archive
        file-roller
        unar
        _7zz

        # file sharing
        # Open TCP/UDP port 53317 if you can't receive files
        localsend

        # image viewer
        loupe

        # video player
        celluloid

        # screenshot
        grim
        slurp

        # efficient learning using flashcards
        anki

        # CLI music player
        cliamp

        # Rex-compatible client
        flake.inputs.rex-rune.packages.${stdenv.hostPlatform.system}.default
      ]
      ++ lib.optional (lib.meta.availableOn pkgs.stdenv.hostPlatform spotify) spotify;

    sessionPath = [
      "$HOME/.local/share/JetBrains/Toolbox/scripts"
    ];

    sessionVariables = {
      QT_QPA_PLATFORMTHEME = "qt6ct";
      # nixpkgs Electron and Chromium wrappers read this to enable Wayland and the Wayland IME.
      NIXOS_OZONE_WL = "1";
    };
  };

  programs = {
    vesktop.enable = true;
    obsidian.enable = true;
  };

  xdg.terminal-exec = {
    enable = true;
    settings = {
      default = [ "com.mitchellh.ghostty.desktop" ];
      niri = [ "com.mitchellh.ghostty.desktop" ];
    };
  };

  services = {
    gpg-agent.pinentry.package = pkgs.pinentry-gnome3;
    tailscale-systray.enable = true;
  };
}
