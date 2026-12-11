return {
  -- Disable LazyVim default colorscheme plugins
  { "folke/tokyonight.nvim", enabled = false },
  { "catppuccin/nvim", name = "catppuccin", enabled = false },

  {
    "gbprod/nord.nvim",
    event = { "VeryLazy" },
    opts = {
      transparent = true,
      styles = {
        comments = { italic = false },
        bufferline = {
          modified = { italic = false },
        },
      },

      ---@param highlights table<string, vim.api.keyset.highlight>
      ---@param colors Nord.Palette
      on_highlights = function(highlights, colors)
        highlights.NormalMode = { fg = highlights.CursorLineNr.fg }

        -- The tabline draws Bufferline groups over TabLineFill, so its background shows behind them.
        highlights.TabLineFill.bg = colors.none

        -- The colorscheme colors Neogit diff text green and red on a neutral background.
        -- Use green and red tints with light text instead.
        -- The tint gets stronger from a line to the cursor line to a changed word.
        local neogit_highlights = {
          NeogitDiffAdd = { fg = colors.snow_storm.origin, bg = "#34463a" },
          NeogitDiffAddHighlight = { fg = colors.snow_storm.origin, bg = "#34463a" },
          NeogitDiffAddCursor = { fg = colors.snow_storm.brightest, bg = "#3f5745" },
          NeogitDiffAddInline = { fg = colors.snow_storm.brightest, bg = "#4f7352", bold = true },
          NeogitDiffDelete = { fg = colors.snow_storm.origin, bg = "#4f3439" },
          NeogitDiffDeleteHighlight = { fg = colors.snow_storm.origin, bg = "#4f3439" },
          NeogitDiffDeleteCursor = { fg = colors.snow_storm.brightest, bg = "#5f3d44" },
          NeogitDiffDeleteInline = { fg = colors.snow_storm.brightest, bg = "#7d454f", bold = true },
        }

        for _, overrides in ipairs({ neogit_highlights }) do
          for group, highlight in pairs(overrides) do
            highlights[group] = highlight
          end
        end
      end,
    },
  },

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "nord",
    },
  },
}
