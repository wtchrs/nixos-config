{ flake, pkgs, ... }:

let
  colors = flake.self.lib.colors;

  # Switch to English so the IME does not intercept tmux shortcut keys.
  enterPrefix = ''
    run-shell ' \
      if command -v fcitx5-remote >/dev/null 2>&1; then \
        fcitx5-remote --check -c >/dev/null 2>&1; \
      fi; \
      exit 0 \
    ' \; \
    switch-client -T prefix \; \
    refresh-client -S
  '';
in
{
  imports = [
    ./shell-integration.nix
    ./session
  ];

  programs.tmux = {
    enable = true;
    mouse = true;
    keyMode = "vi";
    historyLimit = 100000;
    baseIndex = 1;
    escapeTime = 10;
    focusEvents = true;
    terminal = "tmux-256color";

    plugins = with pkgs.tmuxPlugins; [
      {
        plugin = dotbar;
        extraConfig = ''
          set -g @tmux-dotbar-bg "default"
          set -g @tmux-dotbar-fg "${colors.ui.muted}"
          set -g @tmux-dotbar-fg-current "${colors.ui.foreground}"
          set -g @tmux-dotbar-fg-session "${colors.ui.accentAlt}"
          set -g @tmux-dotbar-fg-prefix "${colors.ui.accent}"

          set -g @tmux-dotbar-right true
          set -g @tmux-dotbar-rounded false
          set -g @tmux-dotbar-ssh-icon-only true
          set -g @tmux-dotbar-show-maximized-icon-for-all-tabs true
          set -g @tmux-dotbar-session-text " #H:#S "
        '';
      }

      yank
    ];

    extraConfig = ''
      set-option -g renumber-windows on

      # Handle Ctrl+b explicitly so it can deactivate the local IME first.
      set -g prefix None
      bind -T root C-b ${enterPrefix}
      bind -T copy-mode C-b ${enterPrefix}
      bind -T copy-mode-vi C-b ${enterPrefix}
      bind -T prefix C-b send-keys C-b
      bind -T prefix Escape switch-client -T root \; refresh-client -S

      # Move between panes, then windows at the left and right edges.
      bind -n M-h if-shell -F '#{pane_at_left}' 'previous-window' 'select-pane -L'
      bind -n M-j select-pane -D
      bind -n M-k select-pane -U
      bind -n M-l if-shell -F '#{pane_at_right}' 'next-window' 'select-pane -R'

      bind -T copy-mode-vi M-h if-shell -F '#{pane_at_left}' 'previous-window' 'select-pane -L'
      bind -T copy-mode-vi M-j select-pane -D
      bind -T copy-mode-vi M-k select-pane -U
      bind -T copy-mode-vi M-l if-shell -F '#{pane_at_right}' 'next-window' 'select-pane -R'

      bind C-s new-session -c "#{pane_current_path}"
      bind C-c new-window -c "#{pane_current_path}"

      # vertical split shortcut
      bind v   split-window -h
      bind C-v split-window -h -c "#{pane_current_path}"

      # horizontal split shortcut
      bind g   split-window -v
      bind C-g split-window -v -c "#{pane_current_path}"

      # Use hjkl keys to switch panes
      bind h select-pane -L
      bind l select-pane -R
      bind k select-pane -U
      bind j select-pane -D

      # Use Meta/Alt + hjkl keys to resize panes
      bind -r M-h resize-pane -L 4
      bind -r M-l resize-pane -R 4
      bind -r M-k resize-pane -U 2
      bind -r M-j resize-pane -D 2

      # Shift hl to switch windows
      bind H previous-window
      bind L next-window

      # Popups
      # Preserve terminal transparency instead of the tmux theme background.
      set -gw popup-style "bg=default,fg=default"
      set -gw popup-border-style "bg=default,fg=default"

      bind -n M-t display-popup -d "#{pane_current_path}" -w90% -h80% -E "$SHELL"
      bind -n M-g display-popup -d "#{pane_current_path}" -w90% -h80% -E \
        'zsh -lc "export GPG_TTY=$(tty); gpg-connect-agent updatestartuptty /bye >/dev/null; exec lazygit"'
      bind -n M-e display-popup -w90% -h80% -E btop

      bind -T prefix q display-panes -d 0

      # move pane to window
      bind C-Space command-prompt -p "join pane to:" "join-pane -t '%%' -h"

      # change window order
      bind -n C-S-Left  swap-window -t -1 \; previous-window
      bind -n C-S-Right swap-window -t +1 \; next-window

      # Kitty Image Support
      set -gq allow-passthrough on
      set -g visual-activity off

      # terminal overrides
      set -sa terminal-overrides ",*-256color:Tc"

      set -g extended-keys on
      set -g extended-keys-format csi-u
      set -as terminal-features ',xterm*:extkeys'

      # status bar
      set -g status-interval 5
      set -g status-left-length 30

      # message style
      set -g message-style "bg=${colors.ui.surface},fg=${colors.ui.foregroundBright},fill=${colors.ui.surface}"

      # copy mode style
      # mode-style also colors the copy mode position indicator.
      set -g mode-style "bg=${colors.ui.accent},fg=${colors.ui.background}"
      set -g copy-mode-selection-style "bg=${colors.ui.surfaceAlt},fg=${colors.ui.foregroundBright}"
      set -g copy-mode-match-style "bg=${colors.ui.faint},fg=${colors.ui.foregroundBright}"
      set -g copy-mode-current-match-style "bg=${colors.ui.accentWarm},fg=${colors.ui.background}"

      # pane border setting
      set -g pane-border-status bottom
      set -g pane-border-format ""
      set -g pane-border-style "fg=${colors.ui.faint},bg=default"
      set -g pane-active-border-style "fg=${colors.ui.accent},bg=default"
    '';
  };
}
