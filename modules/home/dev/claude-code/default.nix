{
  programs.claude-code = {
    enable = true;

    # Install Claude Code with its official installer instead of Nix to follow
    # the latest releases.
    package = null;

    # Allows Claude Code to write its own settings.
    # The settings will be merged into ~/.claude/settings.json
    # on each NixOS or Home Manager activation.
    mutableSettings = true;

    settings = {
      env = {
        DISABLE_AUTOUPDATER = "1";
        CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = "1";
      };
      statusLine = {
        type = "command";
        command = "bash ~/.claude/statusline-command.sh";
      };
      language = "Korean";
    };
  };

  home.file.".claude/statusline-command.sh".source = ./statusline-command.sh;
}
