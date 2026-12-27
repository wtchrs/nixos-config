{
  # These keys can authorize any store path. Keep this trust local to the notebook.
  nix.settings = {
    substituters = [
      "https://nix-community.cachix.org"
      "https://rex-rune.cachix.org"
    ];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "rex-rune.cachix.org-1:a4YAUumUdnqntmKL5x1x7tg5v6JQ7Th2S8oBIZlO71E="
    ];
  };
}
