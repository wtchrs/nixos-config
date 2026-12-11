# The hand-written colors of this repository, as Nord values.
# Configurations reference the role names in `ui` and `terminal`, not hex values.
# This file covers only colors that the configurations write themselves.
# Built-in app themes and theme plugins, such as bat, btop, the zellij theme,
# the pgcli and mycli syntax style, the delta feature, and the editor colorschemes,
# are selected by name in their own modules.
{
  # Colors for interface elements, such as prompts, status bars, and menus.
  ui = {
    # The darkest background. Text on accent fills also uses it.
    background = "#2e3440"; # nord0
    # Raised backgrounds, such as messages, menus, and toolbars.
    surface = "#3b4252"; # nord1
    surfaceAlt = "#434c5e"; # nord2
    # Borders, scrollbars, and faint text.
    faint = "#4c566a"; # nord3
    # Dimmed text, such as inactive tabs and prompt continuations.
    # Nord's editor themes use this lighter nord3 for comments.
    muted = "#616e88";
    foreground = "#d8dee9"; # nord4
    foregroundBright = "#eceff4"; # nord6

    accent = "#81a1c1"; # nord9
    accentStrong = "#5e81ac"; # nord10
    accentBright = "#88c0d0"; # nord8
    accentAlt = "#8fbcbb"; # nord7
    # A warm accent that stands apart from the frost accents.
    accentWarm = "#d08770"; # nord12
  };

  # The terminal default colors and the 16 ANSI colors.
  terminal = {
    # Pure black instead of nord0. The terminal window is translucent.
    background = "#000000";
    foreground = "#eceff4"; # nord6
    cursor = "#d8dee9"; # nord4

    black = "#3b4252"; # nord1
    red = "#bf616a"; # nord11
    green = "#a3be8c"; # nord14
    yellow = "#ebcb8b"; # nord13
    blue = "#81a1c1"; # nord9
    magenta = "#b48ead"; # nord15
    cyan = "#88c0d0"; # nord8
    white = "#e5e9f0"; # nord5

    brightBlack = "#4c566a"; # nord3
    brightRed = "#bf616a"; # nord11
    brightGreen = "#a3be8c"; # nord14
    brightYellow = "#ebcb8b"; # nord13
    brightBlue = "#81a1c1"; # nord9
    brightMagenta = "#b48ead"; # nord15
    brightCyan = "#8fbcbb"; # nord7
    brightWhite = "#eceff4"; # nord6
  };
}
