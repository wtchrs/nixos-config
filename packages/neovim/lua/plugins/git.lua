return {
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    keys = {
      {
        "<leader>gD",
        "<cmd>CodeDiff<cr>",
        desc = "Review Git changes",
      },
    },
    opts = {
      highlights = {
        -- The colorscheme config defines these Neogit groups.
        line_insert = "NeogitDiffAdd",
        line_delete = "NeogitDiffDelete",
        char_insert = "NeogitDiffAddInline",
        char_delete = "NeogitDiffDeleteInline",
      },
      diff = {
        layout = "side-by-side",
      },
      explorer = {
        auto_refresh = true,
      },
    },
  },

  {
    "NeogitOrg/neogit",
    cmd = "Neogit",
    keys = {
      -- A lazy.nvim key handler makes LazyVim skip its default Lazygit mapping for this key.
      {
        "<leader>gg",
        function()
          require("neogit").open({ cwd = LazyVim.root.git() })
        end,
        desc = "Neogit (Root Dir)",
      },
    },
    opts = {
      diff_viewer = "codediff",
      graph_style = "kitty",
    },
  },
}
