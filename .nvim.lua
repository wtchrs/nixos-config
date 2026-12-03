-- Project-local Neovim configuration, loaded through 'exrc' after `:trust`.

-- Use an absolute path so nixd also finds the flake when Neovim starts in a subdirectory.
local root = vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))
local notebook_options = string.format("(builtins.getFlake %q).nixosConfigurations.notebook.options", root)

-- Complete this flake's NixOS and Home Manager options, including its own modules.
vim.lsp.config("nixd", {
  settings = {
    nixd = {
      options = {
        nixos = {
          expr = notebook_options,
        },
        ["home-manager"] = {
          expr = notebook_options .. ".home-manager.users.type.getSubOptions [ ]",
        },
      },
    },
  },
})
