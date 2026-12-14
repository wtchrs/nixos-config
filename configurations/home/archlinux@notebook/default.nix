{ flake, ... }:

let
  inherit (flake) self;
  username = "archlinux";
in
{
  imports = [
    self.homeModules.standalone
    self.homeModules.standalone-graphics
    self.homeModules.core
    self.homeModules.editors
    self.homeModules.development
    self.homeModules.documents
    self.homeModules.graphics-desktop
    self.homeModules.programs-neru
    self.homeModules.programs-win-run
    self.homeModules.graphics-desktop-nvidia
    self.homeModules.graphics-develop-vscode
    self.homeModules.graphics-develop-zed
    self.homeModules.development-database-tools
    self.homeModules.identity-git-gpg
  ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.05";
  };
}
