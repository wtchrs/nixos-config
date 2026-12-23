{ flake, ... }:

let
  inherit (flake) self;
  username = "ubuntu";
in
{
  imports = [
    self.homeModules.standalone
    self.homeModules.core
    self.homeModules.editors
    self.homeModules.development
    self.homeModules.documents
    self.homeModules.programs-rex
    self.homeModules.identity-git-gpg
  ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.05";
  };
}
