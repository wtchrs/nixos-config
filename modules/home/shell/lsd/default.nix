{ flake, ... }:

let
  colors = flake.self.lib.colors;
in
{
  imports = [ ./shell-integration.nix ];

  programs.lsd = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;

    settings = {
      classic = false;
      color.when = "auto";
    };

    # Based on `lsd-nord-theme` by mstill3
    # Source: https://github.com/mstill3/lsd-nord-theme
    # lsd accepts hex colors and prints them as truecolor.
    colors = {
      user = colors.terminal.magenta;
      group = colors.ui.accentBright;
      permission = {
        read = colors.terminal.yellow;
        write = colors.ui.accentWarm;
        exec = colors.terminal.red;
        exec-sticky = colors.terminal.green;
        no-access = colors.ui.muted;
        octal = colors.ui.accentBright;
        acl = colors.ui.accent;
        context = colors.ui.foreground;
      };
      # Newer files get brighter dates.
      date = {
        hour-old = colors.ui.foreground;
        day-old = colors.ui.muted;
        older = colors.ui.faint;
      };
      size = {
        none = colors.ui.faint;
        small = colors.terminal.green;
        medium = colors.ui.accent;
        large = colors.terminal.red;
      };
      inode = {
        valid = colors.ui.foreground;
        invalid = colors.terminal.red;
      };
      links = {
        valid = colors.ui.accentBright;
        invalid = colors.terminal.red;
      };
      tree-edge = colors.ui.accentAlt;
      git-status = {
        default = colors.ui.faint;
        unmodified = colors.ui.faint;
        ignored = colors.ui.faint;
        new-in-index = colors.ui.accentAlt;
        new-in-workdir = colors.ui.accent;
        typechange = colors.terminal.green;
        deleted = colors.terminal.red;
        renamed = colors.ui.accent;
        modified = colors.ui.accentBright;
        conflicted = colors.terminal.red;
      };
    };

    icons = {
      filetype = {
        dir = "";
        file = "";
      };
      extension = {
        md = "";
        markdown = "";
      };
      name = {
        ".envrc" = "";
        # git
        ".gitattributes" = "󰊢";
        ".gitconfig" = "󰊢";
        gitignore_global = "󰊢";
        ".gitignore" = "󰊢";
        ".gitmodules" = "󰊢";
        # doc
        readme = "󰂺";
        "readme.md" = "󰂺";
        todo = "";
        "todo.md" = "";
        # node
        ".node_repl_history" = "";
        "package.json" = "";
      };
    };
  };
}
