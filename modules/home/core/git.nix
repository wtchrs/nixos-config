{
  config,
  flake,
  pkgs,
  ...
}:
let
  colors = flake.self.lib.colors;

  # Take the themes from the delta source so they match the installed version.
  deltaThemes = config.programs.delta.package.src;
in
{
  home.packages = with pkgs; [ lazygit ];

  programs = {
    git = {
      enable = true;
      settings = {
        include.path = "${deltaThemes}/themes.gitconfig";

        user = {
          name = "wtchrs";
          email = "wtchr_@outlook.com";
        };

        alias = {
          lg = "log --abbrev-commit --graph --pretty=tformat:'%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ci) %Cblue%an <%ae>%Creset'";
        };
      };
    };

    gh.enable = true;

    delta = {
      enable = true;
      enableGitIntegration = true;

      options = {
        features = "arctic-fox";
        width = 10;
        hunk-header-decoration-style = "${colors.ui.accentStrong} ul ol";
      };
    };
  };
}
