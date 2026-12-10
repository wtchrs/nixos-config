{ lib, pkgs, ... }:

# Compositor binds follow the niri modifier scheme:
#   Mod                 focus within the workspace
#   Mod+Ctrl            move the focused window or column
#   Mod+Shift           act on the monitor or workspace level, or the variant of a Mod bind
#   Mod+Shift+Ctrl      move the focused column to another monitor
# Shell binds use Mod+Alt and are defined with the shell module.
let
  # Toggle a runtime override. The override drops when the session ends.
  toggleTouchpad = pkgs.writeShellScript "umbriel-toggle-touchpad" ''
    if [ "$(umbriel config get input.touchpad.enabled)" = false ]; then
      umbriel config unset input.touchpad.enabled
    else
      umbriel config set input.touchpad.enabled false
    fi
  '';

  workspaceBinds = lib.listToAttrs (
    lib.concatMap (
      index:
      let
        key = toString index;
      in
      [
        (lib.nameValuePair "Mod+${key}" "workspace-switch ${key}")
        (lib.nameValuePair "Mod+Ctrl+${key}" "column-move-to-workspace ${key}")
      ]
    ) (lib.range 1 9)
  );
in
{
  programs.umbriel.settings.keybinds = workspaceBinds // {
    "Mod+Shift+Slash" = "cheatsheet-toggle";

    # Wine/XWayland apps may consume the Hangul keysym before Fcitx sees it.
    "Hangul" = {
      action = "spawn ${pkgs.fcitx5}/bin/fcitx5-remote -t";
      repeat = false;
    };

    "Mod+Return" = {
      action = "spawn ghostty";
      repeat = false;
    };
    "Mod+Shift+Return" = {
      action = "spawn umbriel-open-ghostty-cwd";
      repeat = false;
    };
    "Mod+E" = {
      action = "spawn nautilus";
      repeat = false;
    };

    "XF86TouchpadToggle" = {
      action = "spawn ${toggleTouchpad}";
      allow_when_locked = true;
      repeat = false;
    };

    "Mod+O" = {
      action = "overview-toggle";
      repeat = false;
    };
    "Mod+Q" = {
      action = "window-close";
      repeat = false;
    };

    # A pinned window stays above the others on its output across workspace switches.
    "Mod+P" = {
      action = "window-toggle-pinned";
      repeat = false;
    };

    # Move focus
    "Mod+Left" = "window-focus-left";
    "Mod+Down" = "window-focus-or-workspace-down";
    "Mod+Up" = "window-focus-or-workspace-up";
    "Mod+Right" = "window-focus-right";

    "Mod+H" = "window-focus-left";
    "Mod+J" = "window-focus-or-workspace-down";
    "Mod+K" = "window-focus-or-workspace-up";
    "Mod+L" = "window-focus-right";

    # Move window
    "Mod+Ctrl+Left" = "column-move-left";
    "Mod+Ctrl+Down" = "window-move-down";
    "Mod+Ctrl+Up" = "window-move-up";
    "Mod+Ctrl+Right" = "column-move-right";

    "Mod+Ctrl+H" = "column-move-left";
    "Mod+Ctrl+J" = "window-move-or-workspace-down";
    "Mod+Ctrl+K" = "window-move-or-workspace-up";
    "Mod+Ctrl+L" = "column-move-right";

    # Move to first and last
    "Mod+Home" = "column-focus-first";
    "Mod+End" = "column-focus-last";
    "Mod+Ctrl+Home" = "column-move-to-first";
    "Mod+Ctrl+End" = "column-move-to-last";

    # Move focus between monitors
    "Mod+Shift+Left" = "output-focus-left";
    "Mod+Shift+Down" = "output-focus-down";
    "Mod+Shift+Up" = "output-focus-up";
    "Mod+Shift+Right" = "output-focus-right";

    "Mod+Shift+H" = "output-focus-left";
    "Mod+Shift+J" = "output-focus-down";
    "Mod+Shift+K" = "output-focus-up";
    "Mod+Shift+L" = "output-focus-right";

    # Move window between monitors
    "Mod+Shift+Ctrl+Left" = "column-move-to-output-left";
    "Mod+Shift+Ctrl+Down" = "column-move-to-output-down";
    "Mod+Shift+Ctrl+Up" = "column-move-to-output-up";
    "Mod+Shift+Ctrl+Right" = "column-move-to-output-right";

    "Mod+Shift+Ctrl+H" = "column-move-to-output-left";
    "Mod+Shift+Ctrl+J" = "column-move-to-output-down";
    "Mod+Shift+Ctrl+K" = "column-move-to-output-up";
    "Mod+Shift+Ctrl+L" = "column-move-to-output-right";

    # Workspaces stack vertically, so "next" is the workspace below.
    "Mod+Page_Down" = "workspace-next";
    "Mod+Page_Up" = "workspace-previous";
    "Mod+U" = "workspace-next";
    "Mod+I" = "workspace-previous";

    "Mod+Ctrl+Page_Down" = "column-move-to-workspace-next";
    "Mod+Ctrl+Page_Up" = "column-move-to-workspace-previous";
    "Mod+Ctrl+U" = "column-move-to-workspace-next";
    "Mod+Ctrl+I" = "column-move-to-workspace-previous";

    "Mod+Shift+Page_Down" = "workspace-move-down";
    "Mod+Shift+Page_Up" = "workspace-move-up";
    "Mod+Shift+U" = "workspace-move-down";
    "Mod+Shift+I" = "workspace-move-up";

    # Move workspace up/down with mouse wheel scrolling
    "Mod+WheelDown" = {
      action = "workspace-next";
      cooldown_ms = 150;
    };
    "Mod+WheelUp" = {
      action = "workspace-previous";
      cooldown_ms = 150;
    };
    "Mod+Ctrl+WheelDown" = {
      action = "column-move-to-workspace-next";
      cooldown_ms = 150;
    };
    "Mod+Ctrl+WheelUp" = {
      action = "column-move-to-workspace-previous";
      cooldown_ms = 150;
    };

    # Move column left/right with mouse wheel scrolling
    "Mod+WheelRight" = "window-focus-right";
    "Mod+WheelLeft" = "window-focus-left";
    "Mod+Ctrl+WheelRight" = "column-move-right";
    "Mod+Ctrl+WheelLeft" = "column-move-left";

    # with horizontal scrolling
    "Mod+Shift+WheelDown" = "window-focus-right";
    "Mod+Shift+WheelUp" = "window-focus-left";
    "Mod+Ctrl+Shift+WheelDown" = "column-move-right";
    "Mod+Ctrl+Shift+WheelUp" = "column-move-left";

    # Pan the strip while the middle button is held.
    "Mod+MouseMiddle" = "layout-scroll-drag";

    # Consume or expel focused window
    "Mod+BracketLeft" = "window-consume-or-expel-left";
    "Mod+BracketRight" = "window-consume-or-expel-right";

    # Pull the window on the right into the focused column.
    "Mod+Comma" = "window-consume-from-right";

    # Umbriel has no action that expels the bottom window, so this expels the focused window.
    "Mod+Period" = "window-consume-or-expel-right";

    # Adjust width/height of the focused column/window
    "Mod+R" = "window-cycle-primary-extent";
    "Mod+Shift+R" = "window-cycle-secondary-extent";
    "Mod+F" = {
      action = "window-toggle-maximize";
      repeat = false;
    };
    "Mod+Shift+F" = {
      action = "window-toggle-fullscreen";
      repeat = false;
    };
    # Fill the output without gaps, struts, or borders.
    "Mod+Ctrl+F" = {
      action = "window-toggle-maximize-to-edges";
      repeat = false;
    };
    "Mod+C" = "column-center";
    "Mod+Ctrl+C" = "window-center";

    # Finer width adjustments
    "Mod+Minus" = "window-modify-primary-extent -0.1";
    "Mod+Equal" = "window-modify-primary-extent +0.1";

    # Finer height adjustments when in column with other windows.
    "Mod+Shift+Minus" = "window-modify-secondary-extent -0.1";
    "Mod+Shift+Equal" = "window-modify-secondary-extent +0.1";

    # Move the focused window between the floating and the tiling layout.
    "Mod+V" = {
      action = "window-toggle-floating";
      repeat = false;
    };
    "Mod+Shift+V" = {
      action = "window-focus-switch-floating";
      repeat = false;
    };

    # Toggle tabbed column display mode, and step through the tabs.
    "Mod+W" = {
      action = "column-toggle-tabbed";
      repeat = false;
    };
    "Mod+Tab" = "column-focus-tab-next";
    "Mod+Shift+Tab" = "column-focus-tab-previous";

    # Each workspace has its own layout: scrolling, dwindle, master, or stacking.
    "Mod+T" = {
      action = "workspace-set-layout toggle";
      repeat = false;
    };
    "Mod+Shift+T" = {
      action = "workspace-set-layout scrolling";
      repeat = false;
    };
    # Flip the dwindle split of the focused tile.
    "Mod+Ctrl+T" = {
      action = "layout-toggle-split";
      repeat = false;
    };

    # Scratchpad: a hidden holding area that follows the focused output.
    "Mod+Grave" = "scratchpad-toggle";
    "Mod+Ctrl+Grave" = {
      action = "window-toggle-scratchpad";
      repeat = false;
    };
    "Mod+Shift+Grave" = "scratchpad-focus-next";

    # Escape hatch for inhibitor
    "Mod+Escape" = {
      action = "shortcuts-inhibit-toggle";
      allow_when_inhibited = true;
      repeat = false;
    };
  };
}
