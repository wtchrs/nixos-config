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
rex.bind("ctrl+b>z", "pane.zoom")
rex.bind("ctrl+b>x", "pane.close")
rex.bind("ctrl+b>[", "pane.copy_mode")
rex.bind("alt+t", "pane.new_floating")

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
