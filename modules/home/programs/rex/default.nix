{
  config,
  flake,
  lib,
  pkgs,
  ...
}:

{
  imports = [ flake.inputs.rex.homeManagerModules.default ];

  programs.rex.config = ./init.lua;
  services.rex.enable = true;

  # Let Rex add its Include to an existing SSH config without taking ownership of it.
  # Use the upstream module's guard when Home Manager manages SSH.
  programs.rex.sshGuard = config.programs.ssh.enable;
  home.activation.rexSshGuard = lib.mkIf (!config.programs.ssh.enable) (
    lib.hm.dag.entryBetween [ "reloadSystemd" ] [ "linkGeneration" ] ''
      run env PATH="${pkgs.openssh}/bin:$PATH" ${config.programs.rex.package}/bin/rex terminfo setup
    ''
  );
}
