# Zenwritten for Zed, ported from zenbones.nvim (MIT).
# The Zed extension registry has no Zenwritten theme.
# The colors come from the compiled colors/zenwritten.vim and the terminal palette in extras/.
# Each palette names a role after the Vim highlight group that defines its color.
let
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

  transparent = "#00000000";

  color = hex: { color = hex; };
  bold = hex: {
    color = hex;
    font_weight = 700;
  };
  italic = hex: {
    color = hex;
    font_style = "italic";
  };

  mkTheme =
    name: appearance: p:
    let
      # Zed applies the accent to focus borders, links, and highlighted text, as Zenwritten does.
      accent = p.magenta;

      # Status colors share one shape: a foreground, a tinted background, and a border.
      status = kind: foreground: background: {
        ${kind} = foreground;
        "${kind}.background" = background;
        "${kind}.border" = foreground;
      };
    in
    {
      inherit name appearance;

      style = {
        # -- Borders
        border = p.selected;
        "border.variant" = p.raised;
        "border.focused" = accent;
        "border.selected" = accent;
        "border.transparent" = transparent;
        "border.disabled" = p.surface;

        # -- Surfaces
        background = p.surface;
        "surface.background" = p.surface;
        "elevated_surface.background" = p.float;
        "panel.background" = p.surface;
        "panel.focused_border" = accent;
        "panel.indent_guide" = p.indent;
        "panel.indent_guide_active" = p.indentActive;
        "panel.indent_guide_hover" = p.indentActive;
        "pane_group.border" = p.raised;
        "status_bar.background" = p.surface;
        "title_bar.background" = p.surface;
        "title_bar.inactive_background" = p.surface;
        "toolbar.background" = p.background;
        "tab_bar.background" = p.surface;
        "tab.active_background" = p.background;
        "tab.inactive_background" = p.surface;
        "drop_target.background" = "${p.selection}80";

        # -- Elements
        "element.background" = p.raised;
        "element.hover" = p.selected;
        "element.active" = p.scrollbar;
        "element.selected" = p.selected;
        "element.disabled" = p.surface;
        "ghost_element.background" = transparent;
        "ghost_element.hover" = p.raised;
        "ghost_element.active" = p.selected;
        "ghost_element.selected" = p.selected;
        "ghost_element.disabled" = transparent;

        "scrollbar.thumb.background" = "${p.selected}80";
        "scrollbar.thumb.hover_background" = p.selected;
        "scrollbar.thumb.border" = transparent;
        "scrollbar.track.background" = transparent;
        "scrollbar.track.border" = transparent;

        # -- Text and icons
        text = p.foreground;
        "text.muted" = p.identifier;
        "text.placeholder" = p.comment;
        "text.disabled" = p.lineNumber;
        "text.accent" = accent;
        "link_text.hover" = accent;
        icon = p.foreground;
        "icon.muted" = p.identifier;
        "icon.placeholder" = p.comment;
        "icon.disabled" = p.lineNumber;
        "icon.accent" = accent;

        # -- Editor
        "editor.background" = p.background;
        "editor.foreground" = p.foreground;
        "editor.gutter.background" = p.background;
        "editor.subheader.background" = p.surface;
        "editor.active_line.background" = p.cursorLine;
        "editor.highlighted_line.background" = p.cursorLine;
        "editor.line_number" = p.lineNumber;
        "editor.active_line_number" = p.foreground;
        "editor.invisible" = p.nonText;
        "editor.wrap_guide" = p.indent;
        "editor.active_wrap_guide" = p.indentActive;
        "editor.indent_guide" = p.indent;
        "editor.indent_guide_active" = p.indentActive;
        "editor.document_highlight.read_background" = p.reference;
        "editor.document_highlight.write_background" = p.reference;
        # MatchParen links to Search.
        "editor.document_highlight.bracket_background" = p.search;
        "search.match_background" = p.search;

        # -- Terminal
        "terminal.background" = p.background;
        "terminal.foreground" = p.foreground;
        "terminal.bright_foreground" = p.foreground;
        "terminal.dim_foreground" = p.comment;
        "terminal.ansi.background" = p.background;
        "terminal.ansi.black" = p.terminal.black;
        "terminal.ansi.red" = p.terminal.red;
        "terminal.ansi.green" = p.terminal.green;
        "terminal.ansi.yellow" = p.terminal.yellow;
        "terminal.ansi.blue" = p.terminal.blue;
        "terminal.ansi.magenta" = p.terminal.magenta;
        "terminal.ansi.cyan" = p.terminal.cyan;
        "terminal.ansi.white" = p.terminal.white;
        "terminal.ansi.bright_black" = p.terminal.brightBlack;
        "terminal.ansi.bright_red" = p.terminal.brightRed;
        "terminal.ansi.bright_green" = p.terminal.brightGreen;
        "terminal.ansi.bright_yellow" = p.terminal.brightYellow;
        "terminal.ansi.bright_blue" = p.terminal.brightBlue;
        "terminal.ansi.bright_magenta" = p.terminal.brightMagenta;
        "terminal.ansi.bright_cyan" = p.terminal.brightCyan;
        "terminal.ansi.bright_white" = p.terminal.brightWhite;

        # Rainbow brackets and indent guides cycle through these.
        accents = [
          p.delimiter
          p.identifier
          p.special
        ];

        players = [
          {
            inherit (p) cursor selection;
            background = p.cursor;
          }
        ]
        ++
          map
            (hex: {
              cursor = hex;
              background = hex;
              selection = "${hex}40";
            })
            [
              p.magenta
              p.blue
              p.green
              p.yellow
              p.cyan
              p.red
            ];

        # Zed falls back to the parent capture, so "function.method" uses "function".
        syntax = {
          attribute = bold p.foreground; # PreProc
          boolean = italic p.foreground; # Boolean
          comment = italic p.comment;
          "comment.doc" = italic p.comment;
          constant = bold p.identifier; # @constant
          constructor = bold p.special; # Special
          embedded = color p.foreground;
          emphasis = italic p.foreground;
          "emphasis.strong" = bold p.foreground;
          enum = color p.type;
          function = color p.foreground;
          hint = color p.inlayHint; # LspInlayHint
          keyword = bold p.foreground; # Statement
          label = bold p.foreground;
          link_text = bold p.special; # @markup.link.label
          link_uri = italic p.constant; # @markup.link.url
          number = color p.constant;
          operator = bold p.foreground;
          predictive = italic p.comment;
          preproc = bold p.foreground;
          primary = color p.foreground;
          property = color p.identifier;
          punctuation = color p.delimiter;
          "punctuation.bracket" = color p.delimiter;
          "punctuation.delimiter" = color p.delimiter;
          "punctuation.list_marker" = bold p.special; # @markup.list
          "punctuation.special" = color p.delimiter;
          string = italic p.constant;
          "string.escape" = bold p.special;
          "string.regex" = italic p.constant;
          "string.special" = bold p.special;
          "string.special.symbol" = color p.identifier;
          tag = bold p.special;
          "text.literal" = italic p.constant; # @markup.raw
          title = bold p.foreground;
          type = color p.type;
          variable = color p.identifier;
          "variable.special" = italic p.constant; # @variable.builtin
          variant = bold p.identifier;
        };
      }
      // status "error" p.red p.redBackground
      // status "warning" p.yellow p.yellowBackground
      // status "info" p.blue p.blueBackground
      // status "hint" p.magenta p.magentaBackground
      // status "success" p.green p.greenBackground
      // status "created" p.green p.diffAdd
      // status "modified" p.blue p.diffChange
      // status "deleted" p.red p.diffDelete
      // status "renamed" p.blue p.diffChange
      // status "conflict" p.yellow p.yellowBackground
      // status "predictive" p.comment p.background
      // status "ignored" p.lineNumber p.background
      // status "hidden" p.comment p.background
      // status "unreachable" p.comment p.background;
    };
in
{
  "$schema" = "https://zed.dev/schema/themes/v0.2.0.json";
  name = "Zenwritten";
  author = "Michael Chris Lopez";
  themes = [
    (mkTheme "Zenwritten Dark" "dark" dark)
    (mkTheme "Zenwritten Light" "light" light)
  ];
}
