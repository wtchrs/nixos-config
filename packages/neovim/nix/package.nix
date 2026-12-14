{ pkgs, lib }:

let
  appName = "nvim-store";

  # LazyVim uses Mason's executable name for the JavaScript debug adapter.
  jsDebugAdapter = pkgs.runCommand "js-debug-adapter" { } ''
    mkdir -p "$out/bin"
    ln -s ${lib.getExe pkgs.vscode-js-debug} "$out/bin/js-debug-adapter"
  '';

  plugins = import ./plugins.nix { inherit pkgs lib; };

  mkLazyEntry =
    drv:
    if lib.isDerivation drv then
      {
        name = lib.getName drv;
        path = drv;
      }
    else
      drv;

  lazyPath = pkgs.linkFarm "lazy-plugins" (map mkLazyEntry plugins);

  # lazy.nvim loads the plugin itself, but not its Nix parser/query dependencies.
  # Expose them as one installation directory for Treesitter and LazyVim.
  treesitterRuntime = pkgs.symlinkJoin {
    name = "nvim-treesitter-runtime";
    paths = pkgs.vimPlugins.nvim-treesitter.withAllGrammars.dependencies;
    # Query-only languages such as ecma, jsx, and html_tags have no grammar package,
    # but other languages inherit their queries.
    postBuild = ''
      for dir in ${pkgs.vimPlugins.nvim-treesitter}/runtime/queries/*; do
        lang=$(basename "$dir")
        if [ ! -e "$out/queries/$lang" ]; then
          ln -s "$dir" "$out/queries/$lang"
        fi
      done
    '';
  };

  configRoot = pkgs.runCommand "${appName}-config" { } ''
    mkdir -p "$out/${appName}"

    cp -r ${../after} "$out/${appName}/after"
    cp -r ${../lua}   "$out/${appName}/lua"
    cp -r ${../local} "$out/${appName}/local"

    cat >"$out/${appName}/init.lua" <<EOF
    -- nvim -l normally skips user config, but the wrapper's -u flag would load it.
    if vim.tbl_contains(vim.v.argv, "-l") then
      return
    end

    local configDir = "$out/${appName}"
    vim.g.nvim_store_config_dir = configDir

    -- The -u flag skips the default config lookup, so add the config directory explicitly.
    vim.opt.rtp:prepend(configDir)
    vim.opt.rtp:prepend("${pkgs.vimPlugins.lazy-nvim}")
    vim.g.astro_ts_plugin = "${pkgs.astro-language-server}/lib/node_modules/astro-language-server/packages/language-tools/ts-plugin"
    vim.g.astro_tsdk = "${pkgs.astro-language-server}/lib/node_modules/astro-language-server/packages/language-tools/language-server/node_modules/typescript/lib"
    vim.g.jdtls_lombok_jar = "${pkgs.lombok}/share/java/lombok.jar"
    vim.g.java_debug_dir = "${pkgs.vscode-extensions.vscjava.vscode-java-debug}/share/vscode/extensions/vscjava.vscode-java-debug/server"
    vim.g.java_test_dir = "${pkgs.vscode-extensions.vscjava.vscode-java-test}/share/vscode/extensions/vscjava.vscode-java-test/server"
    local initLazy = require("config.lazy")
    initLazy("${lazyPath}", "${treesitterRuntime}", configDir)
    require("config.exrc")
    EOF
  '';

  internalTools = with pkgs; [
    ripgrep
    fd
    tree-sitter
    xxd
  ];

  # Project tools keep precedence; these also support editing outside a dev shell.
  developmentTools = with pkgs; [
    git
    gcc
    gnumake
    cmake
    ninja
    go
    rustc
    cargo
    clippy
    rustfmt
    python3
    nodejs
    jdk
    tsx

    # Language servers for the enabled LazyVim extras and local configuration.
    astro-language-server
    awk-language-server
    clang-tools
    neocmakelsp
    dockerfile-language-server
    docker-compose-language-service
    gopls
    nixd
    lua-language-server
    pyright
    ruff
    rust-analyzer
    tailwindcss-language-server
    vtsls
    vscode-langservers-extracted
    tinymist
    yaml-language-server
    jdt-language-server

    # Formatters and linters, including LazyVim's default shell support.
    stylua
    nixfmt
    shfmt
    fish
    gotools
    gofumpt
    typstyle
    statix
    golangci-lint
    hadolint
    cmake-lint

    # Debug adapters already configured by the enabled extras.
    delve
    python3Packages.debugpy
    vscode-extensions.vadimcn.vscode-lldb.adapter
    jsDebugAdapter
  ];
in
pkgs.symlinkJoin {
  name = "nvim-store";
  paths = [ pkgs.neovim-unwrapped ];
  nativeBuildInputs = [ pkgs.makeWrapper ];

  postBuild = ''
    rm -f "$out/bin/nvim"

    makeWrapper ${pkgs.neovim-unwrapped}/bin/nvim "$out/bin/nvim" \
      --set NVIM_APPNAME ${appName} \
      --add-flags "-u ${configRoot}/${appName}/init.lua" \
      --set CODEDIFF_WATCHER_NO_AUTO_INSTALL 1 \
      --prefix PATH : ${lib.makeBinPath internalTools} \
      --suffix PATH : ${lib.makeBinPath developmentTools}
  '';

  # Other editors (for example, Zed) reuse the same language servers and tools.
  passthru = { inherit developmentTools; };

  meta.mainProgram = "nvim";
}
