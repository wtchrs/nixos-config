{ flake, pkgs, ... }:

let
  colors = flake.self.lib.colors;

  colorsSection = ''
    [colors]
    completion-menu.completion.current = 'bg:${colors.ui.accentBright} ${colors.ui.background}'
    completion-menu.completion = 'bg:${colors.ui.surface} ${colors.ui.foreground}'
    completion-menu.meta.completion.current = 'bg:${colors.ui.accent} ${colors.ui.background}'
    completion-menu.meta.completion = 'bg:${colors.ui.surfaceAlt} ${colors.ui.foreground}'
    completion-menu.multi-column-meta = 'bg:${colors.ui.faint} ${colors.ui.foregroundBright}'
    scrollbar.arrow = 'bg:${colors.ui.surface}'
    scrollbar = 'bg:${colors.ui.faint}'
    selected = '${colors.ui.foregroundBright} bg:${colors.ui.accentStrong}'
    search = '${colors.ui.background} bg:${colors.terminal.yellow}'
    search.current = '${colors.ui.background} bg:${colors.terminal.green}'
    bottom-toolbar = 'bg:${colors.ui.surface} ${colors.ui.foreground}'
    bottom-toolbar.off = 'bg:${colors.ui.surface} ${colors.ui.faint}'
    bottom-toolbar.on = 'bg:${colors.ui.surface} ${colors.ui.foregroundBright}'
    search-toolbar = 'noinherit bold ${colors.terminal.yellow}'
    search-toolbar.text = 'nobold ${colors.ui.foreground}'
    system-toolbar = 'noinherit bold ${colors.ui.accentBright}'
    arg-toolbar = 'noinherit bold ${colors.terminal.magenta}'
    arg-toolbar.text = 'nobold ${colors.ui.foreground}'
    bottom-toolbar.transaction.valid = 'bg:${colors.ui.surface} ${colors.terminal.green} bold'
    bottom-toolbar.transaction.failed = 'bg:${colors.ui.surface} ${colors.terminal.red} bold'
    output.header = '${colors.ui.accentBright} bold'
    output.odd-row = '${colors.ui.foreground}'
    output.even-row = '${colors.ui.foreground}'
    output.null = '${colors.ui.faint}'
  '';
in
{
  home.packages = with pkgs; [
    mycli
    pgcli
  ];

  xdg.configFile."pgcli/config".text = ''
    [main]
    smart_completion = True
    multi_line = True
    destructive_warning = True
    keyword_casing = upper
    timing = True
    table_format = psql
    auto_expand = True
    less_chatty = False
    enable_pager = False
    syntax_style = nord

    ${colorsSection}
  '';

  home.file.".myclirc".text = ''
    [main]
    smart_completion = True
    multi_line = True
    destructive_warning = True
    keyword_casing = upper
    timing = True
    table_format = mysql_unicode
    auto_vertical_output = True
    less_chatty = False
    enable_pager = False
    syntax_style = nord

    ${colorsSection}

    [connection]
    default_character_set = utf8mb4
  '';
}
