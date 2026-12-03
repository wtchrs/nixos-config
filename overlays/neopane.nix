final: prev: {
  neopane = prev.rustPlatform.buildRustPackage (finalAttrs: {
    pname = "neopane";
    version = "0.2.4";

    src = prev.fetchFromGitHub {
      owner = "spiritledsoftware";
      repo = "neopane";
      rev = "v${finalAttrs.version}";
      hash = "sha256-W5dsK9qFKCzusy1jBSq5RcsRyRX4Wgwhv7hvNEtVxlE=";
    };

    cargoHash = "sha256-rrFy0WTWThec8eHLZ89qwG6s4lNokW5rO6L5z9bQ2ak=";

    # The tests start Neovim and terminal multiplexers, which the build sandbox lacks.
    doCheck = false;

    meta = {
      description = "One Neovim in the background, shown in every terminal attached to it";
      homepage = "https://github.com/spiritledsoftware/neopane";
      license = prev.lib.licenses.mit;
      mainProgram = "neopane";
      platforms = prev.lib.platforms.unix;
    };
  });
}
