{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.umbriel;
  tomlFormat = pkgs.formats.toml { };

  rawConfig = tomlFormat.generate "umbriel-config.toml" cfg.settings;

  openGhosttyCwd = pkgs.writeShellApplication {
    name = "umbriel-open-ghostty-cwd";
    runtimeInputs = with pkgs; [
      coreutils
      jq
      procps
    ];
    text = builtins.readFile ./scripts/umbriel-open-ghostty-cwd.sh;
  };
in
{
  imports = [
    ./keybinds.nix
    ./dms.nix
  ];

  # Home Manager has no Umbriel module. This option has the shape of the upstream
  # Umbriel module and lets several modules contribute to one config.toml:
  # keybind tables merge and rule lists concatenate.
  options.programs.umbriel.settings = lib.mkOption {
    inherit (tomlFormat) type;
    default = { };
    description = "Umbriel configuration written to $XDG_CONFIG_HOME/umbriel/config.toml.";
  };

  config = {
    # The NixOS programs.umbriel module provides the Umbriel package and session units.
    home.packages = [ openGhosttyCwd ];

    xdg.configFile."umbriel/config.toml".source =
      pkgs.runCommand "umbriel-config.toml" { nativeBuildInputs = [ pkgs.umbriel ]; }
        ''
          umbriel config validate -c ${rawConfig}
          cp ${rawConfig} $out
        '';

    programs.umbriel.settings = {
      general = {
        # The keybind table lists the binds, and Mod+Shift+/ opens the cheatsheet on demand.
        show_cheatsheet = false;

        # Commands run once at session start and do not receive an activation token.
        autostart = [
          "vesktop"
          # The spotify wrapper only unsets DISPLAY under NIXOS_OZONE_WL; it does not select Wayland.
          "spotify --ozone-platform=wayland"
        ];
      };

      # Umbriel also publishes these to the systemd user manager, so the shell service sees them.
      environment = {
        QT_QPA_PLATFORM = "wayland;xcb";
        QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
        # Fall back to XWayland for SDL games that lack Wayland support.
        SDL_VIDEODRIVER = "wayland,x11";
        MOZ_DISABLE_RDD_SANDBOX = "1";
      };

      output."eDP-1".scale = 1.25;

      input = {
        keyboard = {
          layout = "us";
          options = "ctrl:nocaps,korean:ralt_hangul,korean:rctrl_hanja";
          repeat_delay = 250;
          repeat_rate = 25;
        };

        touchpad = {
          tap = true;
          tap_and_drag = true;
          drag_lock = "timeout";
          disable_while_typing = true;
          natural_scroll = true;
          tap_button_map = "left_right_middle";
        };

        focus = {
          follows_mouse = "sloppy";
          # Focus only fully visible windows, so pointer motion never scrolls the strip.
          follows_mouse_max_scroll = 0.0;
        };

        cursor = {
          theme = config.home.pointerCursor.name;
          inherit (config.home.pointerCursor) size;
        };
      };

      layout = {
        mode = "scrolling";
        gap = 10;
        struts = {
          left = 5;
          right = 5;
        };
        extent_presets = [
          0.33333
          0.5
          0.75
          1.0
        ];
        scrolling = {
          default_extent_fraction = 0.5;
          center_focused = "always";
          center_on_overview_select = true;
        };
        tabs.new_tab_position = "after_active";
      };

      appearance = {
        prefer_no_csd = true;
        # A fullscreen window with transparent content, such as Ghostty, shows the blurred
        # desktop behind it. A fullscreen window whose opaque region covers it still hides
        # the desktop, skips blur, and keeps direct scanout.
        opaque_fullscreen = false;
        border_width = 2;
        corner_radius = 4;

        shadow = {
          enabled = true;
          softness = 5;
          offset_x = 0;
          offset_y = 0;
        };

        blur = {
          passes = 4;
          radius = 3;
          noise = 0.02;
          saturation = 1.7;
          # niri's blur has no brightness or contrast stage, so keep both neutral.
          brightness = 1.0;
          contrast = 1.0;
        };
      };

      # These values match the niri animations, which use slowdown = 1.5. Umbriel has
      # no global slowdown, so durations are 1.5 times longer, and spring stiffness
      # is divided by 1.5², which stretches a spring's timing by 1.5.
      animation = {
        windows_in = {
          curve = "easeoutexpo";
          duration_ms = 225;
        };
        windows_out = {
          curve = "easeoutquad";
          duration_ms = 225;
        };
        # Umbriel moves windows to scroll the strip, so windows_move also covers niri's
        # horizontal-view-movement. Tiled geometry never overshoots: Umbriel turns an
        # overshooting curve into forward-only travel, so the spring's turnaround becomes
        # a stall mid-motion. A critically damped spring keeps niri's pacing without one.
        windows_move.curve = "spring:1,356";
        windows_resize.curve = "spring:1,356";
        workspaces.curve = "spring:0.8,356";
        overview = {
          curve = "spring:1,356";
          workspace_curve = "spring:0.8,356";
        };
      };

      # Rest the pointer in the top-left corner to open the overview.
      hot_corners.top_left = {
        enabled = true;
        delay_ms = 500;
        action = "overview-open";
      };

      # Rules apply in file order, and later values override earlier ones.
      window_rule = [
        # The optimized blur samples the cached wallpaper, so opaque windows cost nothing extra.
        { blur = true; }
        # Blur the windows behind Ghostty too, as niri does with xray = false.
        # Ghostty, a GTK 4 app, sends an empty background-effect region, which
        # turns blur off under a rule unless Umbriel ignores client requests.
        {
          match.app_id = "^com\\.mitchellh\\.ghostty$";
          blur_optimized = false;
          blur_client_requests = false;
        }
        {
          match.title = "^(Picture-in-Picture|Picture in picture)$";
          default_floating = true;
          default_maximize = false;
          default_position = {
            x = 20;
            y = 20;
            anchor = "bottom_right";
          };
        }
        {
          match.app_id = "^dev.noctalia.UmbrielSharePicker$";
          default_floating = true;
          default_floating_size_px = {
            width = 800;
            height = 600;
          };
        }
      ];
    };
  };
}
