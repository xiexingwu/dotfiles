local util = require("util")

local function overlaps(a, b)
  return a[1] < b[1] + b[3] and b[1] < a[1] + a[3] and a[2] < b[2] + b[4] and b[2] < a[2] + a[4]
end

-- Floats open on top of each other, so often none lies in the direction pressed.
-- Then cycle through the visible floats overlapping the focused one, in the order
-- they were created: left/up go back, right/down go forward.
local function cycle_floats(win, forward)
  local mine = util.focused_layer(win)
  if not mine or mine.kind ~= "floating" then return end

  local floats, current = {}, nil
  for _, layer in ipairs(win.layers) do
    if layer.kind == "floating" and layer.state ~= "minimized"
        and (layer == mine or overlaps(layer.bounds, mine.bounds)) then
      table.insert(floats, layer)
    end
  end
  -- Layer IDs are time-ordered, so this is creation order and doesn't change when one is raised.
  table.sort(floats, function(a, b) return a.layer_id < b.layer_id end)
  for i, layer in ipairs(floats) do
    if layer == mine then current = i end
  end
  if #floats < 2 then return end
  local next = (current - 1 + (forward and 1 or -1)) % #floats + 1
  rex.session.set_layer_state{ layer_id = floats[next].layer_id, state = "normal", focus = true }
end

-- nvim calls this with `rex do` when it can't move further (nvim/lua/config/keys.lua).
rex.action{
  name  = "navigate",
  title = "Focus Block in Direction",
  args  = { direction = "string" },
  run   = function(ctx, args)
    local before = util.active_window()
    rex.session.focus_direction{ direction = args.direction }
    local after = util.active_window()
    if before and after and before.focused_block_id == after.focused_block_id then
      cycle_floats(after, args.direction == "right" or args.direction == "down")
    end
  end,
}
