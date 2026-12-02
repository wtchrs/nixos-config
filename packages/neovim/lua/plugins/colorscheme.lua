return {
  -- Disable LazyVim default colorscheme plugins
  { "folke/tokyonight.nvim", enabled = false },
  { "catppuccin/nvim", name = "catppuccin", enabled = false },

  {
    "shaunsingh/nord.nvim",
    event = { "VeryLazy" },
    config = function()
      vim.g.nord_disable_background = true
      vim.g.nord_italic = false

      local function set_nord_highlights()
        local cursor_line_nr = vim.api.nvim_get_hl(0, { name = "CursorLineNr", link = false })
        vim.api.nvim_set_hl(0, "NormalMode", { fg = cursor_line_nr.fg })

        local colors = require("nord.colors")
        local dropbar_highlights = {
          -- Dropbar's highlight resets inherit StatusLine inside lualine_c.
          StatusLine = { fg = colors.nord4_gui, bg = colors.nord1_gui },
          StatusLineNC = { fg = colors.nord4_gui, bg = colors.nord1_gui },
          WinBar = { fg = colors.nord4_gui, bg = colors.none },
          WinBarNC = { fg = colors.nord3_gui_bright, bg = colors.none },
          DropBarIconUIPickPivot = { fg = colors.nord0_gui, bg = colors.nord13_gui, bold = true },
          DropBarCurrentContext = { bg = colors.nord2_gui, bold = true },
          DropBarHover = { bg = colors.nord1_gui },
          DropBarMenuCurrentContext = { bg = colors.nord2_gui, bold = true },
          DropBarMenuHoverEntry = { bg = colors.nord1_gui },
        }
        -- Nord draws DiffAdd and DiffDelete in reverse video, so Neogit derives diff line
        -- backgrounds that match the text colors. Use green and red tints with light text instead.
        -- The tint gets stronger from a line to the cursor line to a changed word.
        -- Neogit keeps highlight groups that the colorscheme already defines.
        local neogit_highlights = {
          NeogitDiffAdd = { fg = colors.nord4_gui, bg = "#34463a" },
          NeogitDiffAddHighlight = { fg = colors.nord4_gui, bg = "#34463a" },
          NeogitDiffAddCursor = { fg = colors.nord6_gui, bg = "#3f5745" },
          NeogitDiffAddInline = { fg = colors.nord6_gui, bg = "#4f7352", bold = true },
          NeogitDiffDelete = { fg = colors.nord4_gui, bg = "#4f3439" },
          NeogitDiffDeleteHighlight = { fg = colors.nord4_gui, bg = "#4f3439" },
          NeogitDiffDeleteCursor = { fg = colors.nord6_gui, bg = "#5f3d44" },
          NeogitDiffDeleteInline = { fg = colors.nord6_gui, bg = "#7d454f", bold = true },
        }

        for _, highlights in ipairs({ dropbar_highlights, neogit_highlights }) do
          for group, highlight in pairs(highlights) do
            vim.api.nvim_set_hl(0, group, highlight)
          end
        end
      end

      vim.api.nvim_create_autocmd("ColorScheme", {
        pattern = "nord",
        callback = set_nord_highlights,
      })

      if vim.g.colors_name == "nord" then
        set_nord_highlights()
      end
    end,
  },

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "nord",
    },
  },
}
