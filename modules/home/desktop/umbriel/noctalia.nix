{
  config,
  lib,
  pkgs,
  ...
}:

let
  noctalia = lib.getExe config.programs.noctalia.package;
  msg = command: "spawn ${noctalia} msg ${command}";

  whenLocked = command: {
    action = msg command;
    allow_when_locked = true;
  };
in
{
  # DMS and Noctalia both own org.freedesktop.Notifications, so only Noctalia runs in Umbriel.
  # Umbriel publishes XDG_CURRENT_DESKTOP to the user manager before graphical-session.target.
  systemd.user.services.dms.Unit.ConditionEnvironment = "!XDG_CURRENT_DESKTOP=umbriel";

  # The upstream unit, enabled for the Umbriel session only.
  systemd.user.services.noctalia = {
    Unit = {
      Description = "Noctalia Wayland desktop shell";
      Documentation = "https://docs.noctalia.dev/";
      PartOf = [ "graphical-session.target" ];
      After = [ "umbriel.service" ];
      # Readiness waits for the tray host, so tray apps ordered after tray.target find it.
      Before = [
        "graphical-session.target"
        "tray.target"
      ];
    };

    Service = {
      Type = "notify";
      ExecStart = noctalia;
      Restart = "on-failure";
    };

    Install.WantedBy = [ "umbriel-session.target" ];
  };

  programs.noctalia = {
    enable = true;
    package = pkgs.noctalia;

    # The unit above replaces the module's unit, which binds to every graphical session.
    systemd.enable = false;

    # config.toml is a read-only store link. The settings window saves its changes to settings.toml.
    settings = {
      shell = {
        # DMS registers the polkit agent in the other sessions.
        polkit_agent = true;
        umbriel_overview_type_to_launch_enabled = true;
        umbriel_overview_close_on_launch_enabled = true;
      };

      # Writes Umbriel colors from the active palette to umbriel/noctalia.toml.
      theme.templates.builtin_ids = [ "umbriel" ];

      weather.enabled = true;
      location.auto_locate = true;

      # Noctalia does not separate battery and AC timeouts, so the shorter battery
      # timeouts apply without the suspend step.
      idle.behavior = {
        lock = {
          enabled = true;
          action = "lock";
          timeout = 5 * 60;
        };
        screen-off = {
          enabled = true;
          action = "screen_off";
          timeout = 10 * 60;
        };
      };
    };
  };

  programs.umbriel.settings = {
    # The theme template writes this file when the palette changes. Its apply script
    # rewrites config.toml unless noctalia.toml is the last optional include, and
    # config.toml is read-only.
    include.optional.files = [ "noctalia.toml" ];

    # Noctalia animates its own surfaces, so compositor layer animations stay off.
    animation.layers.enabled = false;

    window_rule = [
      {
        match.app_id = "^dev.noctalia.Noctalia$";
        default_floating = true;
        default_floating_size_px = {
          width = 1020;
          height = 900;
        };
      }
    ];

    layer_rule = [
      {
        match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
        blur = true;
        blur_ignore_alpha = 0.5;
        blur_popups = true;
      }
      # Surfaces that open over windows blur the live content behind them.
      {
        match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
        blur_optimized = false;
      }
    ];

    # Shell binds. Mod+Alt marks shell state toggles, as in the niri session.
    keybinds = {
      # Tap Mod alone to open the launcher; Mod+Space keeps the niri bind.
      "Mod" = msg "panel-toggle launcher";
      "Mod+Space" = {
        action = msg "panel-toggle launcher";
        repeat = false;
      };
      "Mod+S" = {
        action = msg "panel-toggle control-center";
        repeat = false;
      };
      "Mod+N" = {
        action = msg "panel-toggle control-center notifications";
        repeat = false;
      };
      "Mod+M" = {
        action = msg "panel-toggle control-center system";
        repeat = false;
      };
      "Mod+X" = {
        action = msg "panel-toggle session";
        repeat = false;
      };
      "Mod+Shift+E" = {
        action = msg "panel-toggle session";
        repeat = false;
      };
      "Ctrl+Alt+Delete" = {
        action = msg "panel-toggle session";
        repeat = false;
      };

      "Mod+Alt+L" = {
        action = msg "session lock";
        repeat = false;
      };
      # dpms-off waits for the lock screen before it turns the outputs off.
      "Mod+Shift+P" = {
        action = "spawn ${noctalia} msg session lock && ${noctalia} msg dpms-off";
        repeat = false;
      };
      "Mod+Alt+N" = (whenLocked "nightlight-force-toggle") // {
        repeat = false;
      };
      "Mod+Alt+V" = {
        action = msg "panel-toggle clipboard";
        repeat = false;
      };
      "Mod+Alt+Comma" = {
        action = msg "settings-toggle";
        repeat = false;
      };

      "Alt+Tab" = msg "window-switcher hold";
      "Alt+Shift+Tab" = msg "window-switcher hold reverse";

      # Screenshots
      "Mod+Shift+S" = msg "screenshot-region";
      "Print" = msg "screenshot-region";
      "Ctrl+Print" = msg "screenshot-fullscreen";
      "Alt+Print" = msg "screenshot-window";

      # Media keys go through Noctalia, so its OSD shows.
      "XF86AudioRaiseVolume" = whenLocked "volume-up 1";
      "XF86AudioLowerVolume" = whenLocked "volume-down 1";
      "XF86AudioMute" = (whenLocked "volume-mute") // {
        repeat = false;
      };
      "XF86AudioMicMute" = (whenLocked "mic-mute") // {
        repeat = false;
      };
      "XF86AudioPlay" = (whenLocked "media toggle") // {
        repeat = false;
      };
      "XF86AudioPause" = (whenLocked "media pause") // {
        repeat = false;
      };
      "XF86AudioNext" = whenLocked "media next";
      "XF86AudioPrev" = whenLocked "media previous";
      "XF86MonBrightnessUp" = whenLocked "brightness-up";
      "XF86MonBrightnessDown" = whenLocked "brightness-down";
    };
  };
}
