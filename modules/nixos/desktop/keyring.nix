{ pkgs, ... }: {
  services.gnome.gnome-keyring.enable = true;
  services.gnome.gcr-ssh-agent.enable = false;

  environment.systemPackages = with pkgs; [
    seahorse # keyring management GUI
    libsecret
  ];
}
