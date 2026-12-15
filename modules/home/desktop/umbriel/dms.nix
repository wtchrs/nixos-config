{
  config,
  lib,
  ...
}:

let
  dms = lib.getExe config.programs.dank-material-shell.package;
  ipc = command: "spawn ${dms} ipc call ${command}";

  whenLocked = command: {
    action = ipc command;
    allow_when_locked = true;
  };
in
{
  # DMS runs in the Umbriel session through its own systemd unit in desktopShell.nix.
  # It detects Umbriel from UMBRIEL_SOCKET, which Umbriel publishes to the user manager
  # before graphical-session.target.
  programs.umbriel.settings = {
    # DMS animates its own surfaces, so compositor layer animations stay off.
    animation.layers.enabled = false;

    window_rule = [
      # DMS seeds this floating rule itself only on niri, Hyprland, and MangoWC.
      {
        match.app_id = "^dev\\.duxlabs\\.shell";
        default_floating = true;
      }
    ];

    layer_rule = [
      {
        match.namespace = "^dms:";
        blur = true;
        blur_ignore_alpha = 0.5;
        blur_popups = true;
        # Most DMS surfaces open over windows, so they blur the live content behind them.
        blur_optimized = false;
      }
      # Surfaces that only cover the wallpaper keep the cheaper optimized blur.
      {
        match.namespace = [
          "^dms:bar$"
          "^dms:desktop-widget:"
        ];
        blur_optimized = true;
      }
    ];

    # Shell binds. Mod+Alt marks shell state toggles, as in the niri session.
    keybinds = {
      # Tap Mod alone to open the launcher; Mod+Space keeps the niri bind.
      "Mod" = ipc "spotlight toggle";
      "Mod+Space" = {
        action = ipc "spotlight toggle";
        repeat = false;
      };
      "Mod+S" = {
        action = ipc "control-center toggle";
        repeat = false;
      };
      "Mod+N" = {
        action = ipc "notifications toggle";
        repeat = false;
      };
      "Mod+M" = {
        action = ipc "processlist toggle";
        repeat = false;
      };
      "Mod+X" = {
        action = ipc "powermenu toggle";
        repeat = false;
      };
      "Mod+Shift+E" = {
        action = ipc "powermenu toggle";
        repeat = false;
      };
      "Ctrl+Alt+Delete" = {
        action = ipc "powermenu toggle";
        repeat = false;
      };

      "Mod+Alt+L" = {
        action = ipc "lock lock";
        repeat = false;
      };
      "Mod+Shift+P" = {
        action = ipc "lock lockAndOutputsOff";
        repeat = false;
      };
      "Mod+Alt+N" = (whenLocked "night toggle") // {
        repeat = false;
      };
      "Mod+Alt+V" = {
        action = ipc "clipboard toggle";
        repeat = false;
      };
      "Mod+Alt+Comma" = {
        action = ipc "settings toggle";
        repeat = false;
      };

      # Screenshots. DMS has no window capture for Umbriel.
      "Mod+Shift+S" = "spawn ${dms} screenshot";
      "Print" = "spawn ${dms} screenshot";
      "Ctrl+Print" = "spawn ${dms} screenshot full";

      # Media keys go through DMS, so its OSD shows.
      "XF86AudioRaiseVolume" = whenLocked "audio increment 1";
      "XF86AudioLowerVolume" = whenLocked "audio decrement 1";
      "XF86AudioMute" = (whenLocked "audio mute") // {
        repeat = false;
      };
      "XF86AudioMicMute" = (whenLocked "audio micmute") // {
        repeat = false;
      };
      "XF86AudioPlay" = (whenLocked "mpris playPause") // {
        repeat = false;
      };
      "XF86AudioPause" = (whenLocked "mpris pause") // {
        repeat = false;
      };
      "XF86AudioNext" = whenLocked "mpris next";
      "XF86AudioPrev" = whenLocked "mpris previous";
      # The empty argument selects the default device.
      "XF86MonBrightnessUp" = whenLocked "brightness increment 1 ''";
      "XF86MonBrightnessDown" = whenLocked "brightness decrement 1 ''";
    };
  };
}
