# The Zenwritten palettes from zenbones.nvim (MIT).
# The colors come from the compiled colors/zenwritten.vim and the terminal palette in extras/.
# Each palette names a role after the Vim highlight group that defines its color.
# `darkLifted` is the dark palette after `lift`. The editors use it.
{ lib }:

let
  # Zenwritten Dark gets its contrast at a low luminance level. At a screen brightness that
  # suits light-themed apps, its text is too dim. This factor puts the dark background #191919
  # near the luminance of Nord's #2e3440, which is comfortable at that brightness.
  liftFactor = 1.4;

  # Nix has no floating-point power function. These work on numbers in [0, 1].
  intPow = x: n: builtins.foldl' (acc: _: acc * x) 1.0 (lib.range 1 n);

  # Newton's method decreases monotonically from 1.0 to the root.
  # 60 steps converge for the smallest inputs that the sRGB curves give.
  nthRoot =
    n: x: builtins.foldl' (r: _: ((n - 1) * r + x / intPow r (n - 1)) / n) 1.0 (lib.range 1 60);

  # The sRGB transfer functions. The exponent 2.4 is 12/5.
  toLinear = c: if c <= 0.04045 then c / 12.92 else nthRoot 5 (intPow ((c + 0.055) / 1.055) 12);
  fromLinear = l: if l <= 0.0031308 then l * 12.92 else 1.055 * nthRoot 12 (intPow l 5) - 0.055;

  byteHex = byte: lib.fixedWidthString 2 "0" (lib.toHexString byte);

  # Raises the luminance of one sRGB channel, given and returned as two hex digits.
  # WCAG contrast ratios compare (luminance + 0.05). The same affine map on each linear channel
  # scales that sum by liftFactor, so the ratio between any two lifted colors stays the same.
  # Channels above 1 are clipped, which shifts the brightest accents slightly.
  liftChannel =
    channelHex:
    let
      srgb = lib.fromHexString channelHex / 255.0;
      linear = lib.min 1.0 (liftFactor * (toLinear srgb + 0.05) - 0.05);
      byte = builtins.floor (fromLinear linear * 255 + 0.5);
    in
    byteHex byte;

  # Raises the luminance of "#RRGGBB" or "#RRGGBBAA" and keeps the alpha suffix.
  lift =
    hex:
    let
      channelHex = index: builtins.substring (1 + 2 * index) 2 hex;
      alpha = builtins.substring 7 2 hex;
    in
    "#"
    + lib.concatMapStrings (index: liftChannel (channelHex index)) [
      0
      1
      2
    ]
    + alpha;

  dark = {
    background = "#191919"; # Normal
    foreground = "#BBBBBB"; # Normal
    cursor = "#C9C9C9"; # Cursor

    # Interface surfaces, from the darkest to the lightest.
    cursorLine = "#222222"; # CursorLine
    surface = "#242424"; # StatusLineNC
    float = "#2C2C2C"; # NormalFloat
    raised = "#303030"; # StatusLine
    selection = "#404040"; # Visual
    selected = "#444444"; # PmenuSel
    scrollbar = "#595959"; # PmenuSbar

    indent = "#282828"; # IblIndent
    indentActive = "#444444"; # IblScope
    nonText = "#555555"; # NonText
    lineNumber = "#616161"; # LineNr
    comment = "#686868"; # Comment
    delimiter = "#7C7C7C"; # Delimiter
    constant = "#8B8B8B"; # Constant, String, Number
    special = "#939393"; # Special
    type = "#969696"; # Type
    identifier = "#9E9E9E"; # Identifier

    red = "#DE6E7C"; # Error
    green = "#819B69"; # DiagnosticOk
    yellow = "#B77E64"; # WarningMsg
    blue = "#6099C0"; # DiagnosticInfo
    magenta = "#B279A7"; # DiagnosticHint
    cyan = "#66A5AD";

    # DiagnosticVirtualText* backgrounds
    redBackground = "#272020";
    greenBackground = "#212220";
    yellowBackground = "#242120";
    blueBackground = "#202223";
    magentaBackground = "#252024";

    diffAdd = "#232D1A"; # DiffAdd
    diffChange = "#1D2C36"; # DiffChange
    diffDelete = "#3E2225"; # DiffDelete
    search = "#65435E"; # Search
    reference = "#55392C"; # ColorColumn, LspReference*
    inlayHint = "#7A6569"; # LspInlayHint

    terminal = {
      black = "#191919";
      red = "#DE6E7C";
      green = "#819B69";
      yellow = "#B77E64";
      blue = "#6099C0";
      magenta = "#B279A7";
      cyan = "#66A5AD";
      white = "#BBBBBB";
      brightBlack = "#3D3839";
      brightRed = "#E8838F";
      brightGreen = "#8BAE68";
      brightYellow = "#D68C67";
      brightBlue = "#61ABDA";
      brightMagenta = "#CF86C1";
      brightCyan = "#65B8C1";
      brightWhite = "#8E8E8E";
    };
  };

  light = {
    background = "#EEEEEE";
    foreground = "#353535";
    cursor = "#353535";

    # Interface surfaces, from the lightest to the darkest.
    cursorLine = "#E5E5E5";
    surface = "#DDDDDD";
    float = "#D7D7D7";
    raised = "#CFCFCF";
    selection = "#D7D7D7";
    selected = "#B9B9B9";
    scrollbar = "#A6A6A6";

    indent = "#DDDDDD";
    indentActive = "#B3B3B3";
    nonText = "#AEAEAE";
    lineNumber = "#989898";
    comment = "#8B8B8B";
    delimiter = "#848484";
    constant = "#636363";
    special = "#5C5C5C";
    type = "#735057";
    identifier = "#505050";

    red = "#A8334C";
    green = "#4F6C31";
    yellow = "#944927";
    blue = "#286486";
    magenta = "#88507D";
    cyan = "#3B8992";

    redBackground = "#EFDFE0";
    greenBackground = "#C9EEAB";
    yellowBackground = "#EFDFDC";
    blueBackground = "#D9E4EF";
    magentaBackground = "#EFDEEB";

    diffAdd = "#CBE5B8";
    diffChange = "#D4DEE7";
    diffDelete = "#EBD8DA";
    search = "#DEB9D6";
    reference = "#E6C5BD";
    inlayHint = "#A08C8F";

    terminal = {
      black = "#EEEEEE";
      red = "#A8334C";
      green = "#4F6C31";
      yellow = "#944927";
      blue = "#286486";
      magenta = "#88507D";
      cyan = "#3B8992";
      white = "#353535";
      brightBlack = "#C6C3C3";
      brightRed = "#94253E";
      brightGreen = "#3F5A22";
      brightYellow = "#803D1C";
      brightBlue = "#1D5573";
      brightMagenta = "#7B3B70";
      brightCyan = "#2B747C";
      brightWhite = "#5C5C5C";
    };
  };
in
{
  inherit dark light;

  darkLifted = lib.mapAttrsRecursive (_: lift) dark;

  # Maps each uppercase two-digit hex channel value to its lifted value.
  # Themes that ship their own Zenwritten Dark colors apply this table in a build step to match
  # `darkLifted`. The table lets them do so without reading the theme at evaluation time.
  liftedChannels = lib.genAttrs (map byteHex (lib.range 0 255)) liftChannel;
}
