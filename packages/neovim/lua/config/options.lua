-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Set markdown rendering disable (To enable, use `<leader>uc`)
vim.opt.conceallevel = 0

-- Set indent size
vim.opt.shiftwidth = 4

-- Set rounded border for default
vim.o.winborder = "rounded"

-- Run project-local .nvim.lua files that were approved with :trust.
vim.o.exrc = true

-- Dropbar provides the statusline breadcrumbs.
vim.g.trouble_lualine = false

local has_wayland_clipboard = vim.env.WAYLAND_DISPLAY and vim.fn.executable("wl-copy") == 1
local has_x11_clipboard = vim.env.DISPLAY and (vim.fn.executable("xclip") == 1 or vim.fn.executable("xsel") == 1)
local has_desktop_clipboard = vim.fn.has("mac") == 1 or has_wayland_clipboard or has_x11_clipboard

-- Without a desktop clipboard, such as in Rex panes and SSH sessions, copy with OSC 52, which
-- reaches the clipboard of the attached terminal. tmux ignores OSC 52 from programs by default,
-- so leave it to Neovim's tmux provider.
-- Terminals often ignore OSC 52 reads or prompt for them, so paste returns the last text copied
-- in this Neovim.
if not has_desktop_clipboard and not vim.env.TMUX then
  local osc52 = require("vim.ui.clipboard.osc52")
  local last_copy = {}

  local function copy(register)
    local send = osc52.copy(register)
    return function(lines, regtype)
      last_copy[register] = { lines, regtype }
      send(lines)
    end
  end

  local function paste(register)
    return function()
      return last_copy[register] or { {}, "" }
    end
  end

  vim.g.clipboard = {
    name = "OSC 52 (copy only)",
    copy = { ["+"] = copy("+"), ["*"] = copy("*") },
    paste = { ["+"] = paste("+"), ["*"] = paste("*") },
  }

  -- LazyVim clears this option in SSH sessions.
  vim.opt.clipboard = "unnamedplus"
end

-- Align the cursor line number to the left and all other numbers to the right.
function _G.NeovimCustomStatuscolumn()
  local column = LazyVim.statuscolumn()
  if vim.v.virtnum == 0 then
    if vim.v.relnum == 0 and vim.wo.number then
      column = column:gsub("%%=(%d+) ", "%1%%=  ", 1)
    else
      column = column:gsub("%%=(%d+) ", " %%=%1 ", 1)
    end
  end
  return column
end

vim.opt.statuscolumn = "%!v:lua.NeovimCustomStatuscolumn()"
