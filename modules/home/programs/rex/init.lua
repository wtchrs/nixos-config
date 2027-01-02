-- Prefix: Ctrl+B, matching modules/home/shell/tmux.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Tabs (tmux windows)
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
rex.bind("ctrl+b>shift+l", "client.tab.next")
rex.bind("ctrl+b>shift+h", "client.tab.previous")
rex.bind("ctrl+b>,", "client.tab.rename")
rex.bind("ctrl+b>shift+7", "client.tab.close")
rex.bind("ctrl+shift+left", "client.tab.move", { direction = "left" })
rex.bind("ctrl+shift+right", "client.tab.move", { direction = "right" })
for index = 1, 9 do
  rex.bind("ctrl+b>" .. index, "client.tab.goto", { index = index })
end

-- Sessions
rex.bind("ctrl+b>s", "session.switch")
rex.bind("ctrl+b>ctrl+s", "session.new")
rex.bind("ctrl+b>shift+4", "session.rename")

-- Panes
rex.bind("ctrl+b>v", "pane.split", { direction = "right" })
rex.bind("ctrl+b>g", "pane.split", { direction = "down" })
rex.bind("ctrl+b>ctrl+v", "pane.split", { direction = "right" })
rex.bind("ctrl+b>ctrl+g", "pane.split", { direction = "down" })
rex.bind("ctrl+b>z", "pane.zoom")
rex.bind("ctrl+b>x", "pane.close")
rex.bind("ctrl+b>ctrl+space", "move_pane")
rex.bind("ctrl+b>[", "pane.copy_mode")
rex.bind("alt+t", "pane.new_floating")

-- Describe a tab by the program in its focused pane. Tab labels do not follow
-- the running program, so they serve only as a fallback.
local function tab_item(index, window)
  local terminal = "com.superlogical.terminal"
  local target = { block_id = window.focused_block_id }
  local process = rex.block.call(terminal, "process", target)
  local terminal_title = rex.block.call(terminal, "title", target)

  local name = window.label
  if process and process.foreground then
    name = process.foreground.name
    -- The Claude Code executable is named after its version, such as 2.1.358.
    if name:match("^%d+%.%d+%.%d+$") then
      name = "claude"
    end
  end

  local subtitle = nil
  if terminal_title then
    subtitle = terminal_title.title
  end

  return {
    id = window.focused_block_id,
    title = index .. ": " .. name,
    subtitle = subtitle,
    icon = "terminal",
  }
end

rex.action({
  name = "move_pane",
  title = "Move Pane to Tab…",
  description = "Move the focused pane to a new tab or another tab.",
  run = function(ctx)
    local view, view_error = rex.session.view({})
    if view_error then
      error(view_error, 0)
    end

    local new_tab = "new"
    local items = { { id = new_tab, title = "New tab", icon = "plus" } }
    for index, window in ipairs(view.windows) do
      if window.window_id ~= view.active_window_id then
        table.insert(items, tab_item(index, window))
      end
    end

    local anchor_id, reason = rex.ui.pick({ title = "Move pane to", items = items })
    if reason == "cancelled" then
      return
    elseif not anchor_id then
      error("could not ask for a tab: " .. reason, 0)
    end

    -- Rex cannot create a window from an existing pane. Create one with a
    -- placeholder, move the pane beside it, then close the placeholder.
    local placeholder_id = nil
    if anchor_id == new_tab then
      local window, window_error = rex.session.new_window({
        focus = false,
        layout = rex.layout.block({
          flavor = "com.superlogical.terminal.shell",
          options = { shell = "none", command = { "sleep", "60" } },
        }),
      })
      if window_error then
        error(window_error, 0)
      end
      placeholder_id = window.block_ids[1]
      anchor_id = placeholder_id
    end

    local _, move_error = rex.session.move_block({
      block_id = ctx.block_id,
      anchor_block_id = anchor_id,
    })

    local close_error = nil
    if placeholder_id then
      _, close_error = rex.call("block.close", {
        session_id = ctx.session_id,
        block_id = placeholder_id,
      })
    end

    if move_error or close_error then
      error(move_error or close_error, 0)
    end
  end,
})

-- Return the rectangle of a block in a tiled layout, or nil if it is absent.
local function find_rect(node, block_id)
  if node.block_id == block_id then
    return node.rect
  end

  if not node.split then
    return nil
  end

  return find_rect(node.split.before, block_id) or find_rect(node.split.after, block_id)
end

-- Floating panes are not part of the tiled layout, so they never count as
-- being at an edge.
local function is_at_edge(view, block_id, direction)
  -- Rectangles are fractions of the window, so allow for rounding.
  local tolerance = 0.001

  for _, window in ipairs(view.windows) do
    for _, layer in ipairs(window.layers) do
      local rect = nil
      if layer.kind == "tiled" and layer.layout then
        rect = find_rect(layer.layout, block_id)
      end

      if rect then
        local left, width = rect[1], rect[3]
        if direction == "left" then
          return left <= tolerance
        end
        return left + width >= 1 - tolerance
      end
    end
  end

  return false
end

rex.action({
  name = "focus_pane_or_tab",
  title = "Focus Pane or Tab",
  description = "Move left or right between panes, then tabs at the edges.",
  args = { direction = "string" },
  repeats = true,
  run = function(ctx, args)
    local direction = args.direction
    if direction ~= "left" and direction ~= "right" then
      error("direction must be left or right", 0)
    end

    local view, view_error = rex.session.view({})
    if view_error then
      error(view_error, 0)
    end

    local _, focus_error
    if not is_at_edge(view, ctx.block_id, direction) then
      _, focus_error = rex.session.focus_direction({ direction = direction, wrap = false })
    elseif direction == "left" then
      _, focus_error = rex.session.focus_previous_window({ wrap = false })
    else
      _, focus_error = rex.session.focus_next_window({ wrap = false })
    end

    if focus_error then
      error(focus_error, 0)
    end
  end,
})

local directions = { h = "left", j = "down", k = "up", l = "right" }
for key, direction in pairs(directions) do
  local focus_action = "pane.focus"
  if direction == "left" or direction == "right" then
    focus_action = "focus_pane_or_tab"
  end

  rex.bind("ctrl+b>" .. key, focus_action, { direction = direction })
  rex.bind("alt+" .. key, focus_action, { direction = direction })
  rex.bind("resize/" .. key, "pane.resize", { direction = direction })
end

-- Resize mode replaces tmux's repeatable resize keys. Escape leaves it.
rex.mode("resize", { exclusive = true })
rex.bind("ctrl+b>r", "client.mode.enter", { name = "resize" })

-- Workaround: Codex reports the absolute path of its executable when it asks to
-- be resumed. That path contains the version, and resume rules accept only exact
-- paths. Rex resumes a program only if it was already trusted when the server
-- stopped, so reload this file after a Codex update. Remove this when the
-- built-in rule trusts the path that Codex reports.
local function codex_programs()
  local programs = { "codex" }

  local pattern = '"$HOME"/.codex/packages/standalone/releases/*/bin/codex'
  local result = rex.exec({ "sh", "-c", "ls -d " .. pattern }, { timeout = 5 })
  if result and result.ok then
    for path in result.stdout:gmatch("[^\n]+") do
      table.insert(programs, path)
    end
  end

  return programs
end

rex.set("resume.trust.codex.command", { codex_programs(), "resume", rex.match.uuid })
