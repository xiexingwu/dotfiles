local util = require("util")

-- Resizing moves the focused block's edge on one side: the border with its neighbour,
-- or the float's own edge. At the window's edge nothing moves. Only the blocks touching
-- the moved edge change size. Sizes are fractions of the window, as in session.view.
local STEP, MIN = 0.05, 0.05
local axes = {
  left  = { dir = "horizontal", pos = 1, size = 3, sign = -1 },
  right = { dir = "horizontal", pos = 1, size = 3, sign = 1 },
  up    = { dir = "vertical",   pos = 2, size = 4, sign = -1 },
  down  = { dir = "vertical",   pos = 2, size = 4, sign = 1 },
}

local function any_block(node)
  if node.block_id then return node.block_id end
  return any_block(node.split.before)
end

local function path_to(node, block_id, path)
  if node.block_id then return node.block_id == block_id end
  for _, side in ipairs{ "before", "after" } do
    table.insert(path, { node = node, side = side })
    if path_to(node.split[side], block_id, path) then return true end
    table.remove(path)
  end
  return false
end

-- The smallest size of the blocks in node that touch its start or end edge along the axis.
local function edge_min(node, a, at_end)
  if node.block_id then return node.rect[a.size] end
  local s = node.split
  if s.direction ~= a.dir then
    return math.min(edge_min(s.before, a, at_end), edge_min(s.after, a, at_end))
  end
  return edge_min(at_end and s.after or s.before, a, at_end)
end

-- node is getting a new size because its start or end edge moved. Collect the split
-- ratios that keep every block away from that edge at its current size.
local function refit(node, a, at_end, size, ratios)
  if node.block_id then return end
  local s = node.split
  if s.direction ~= a.dir then
    refit(s.before, a, at_end, size, ratios)
    refit(s.after, a, at_end, size, ratios)
    return
  end
  local before, after = s.before.rect[a.size], s.after.rect[a.size]
  if at_end then
    table.insert(ratios, { s, before / size })
    refit(s.after, a, at_end, size - before, ratios)
  else
    table.insert(ratios, { s, (size - after) / size })
    refit(s.before, a, at_end, size - after, ratios)
  end
end

rex.action{
  name    = "resize_block",
  title   = "Resize Block",
  args    = { direction = "string", shrink = "boolean?" },
  repeats = true,
  run     = function(ctx, args)
    local a = axes[args.direction]
    if not a then error("direction must be left, right, up or down", 0) end
    local win = util.active_window()
    if not win then return end
    local layer, path = util.focused_layer(win), {}
    if not layer or not path_to(layer.layout, win.focused_block_id, path) then return end

    -- Positive moves the edge toward the bottom or right of the window.
    local move = (args.shrink and -1 or 1) * a.sign * STEP
    local ratios = {}

    -- The innermost split whose border is on the pressed side of the focused block.
    local border
    for i = #path, 1, -1 do
      if path[i].node.split.direction == a.dir and path[i].side == (a.sign > 0 and "before" or "after") then
        border = path[i].node.split
        break
      end
    end

    if border then
      if move > 0 then
        move = math.min(move, edge_min(border.after, a, false) - MIN)
        if move <= 0 then return end
      else
        move = math.max(move, MIN - edge_min(border.before, a, true))
        if move >= 0 then return end
      end
      local before = border.before.rect[a.size] + move
      local after = border.after.rect[a.size] - move
      table.insert(ratios, { border, before / (before + after) })
      refit(border.before, a, true, before, ratios)
      refit(border.after, a, false, after, ratios)
    elseif layer.kind == "floating" then
      local b = { layer.bounds[1], layer.bounds[2], layer.bounds[3], layer.bounds[4] }
      local at_end = a.sign > 0
      local room = at_end and 1 - b[a.pos] - b[a.size] or b[a.pos]
      local change = math.min(STEP, room)            -- growing stops at the window's edge
      if args.shrink then change = -math.min(STEP, edge_min(layer.layout, a, at_end) - MIN) end
      if args.shrink and change >= 0 or not args.shrink and change <= 0 then return end
      if not at_end then b[a.pos] = b[a.pos] - change end
      b[a.size] = b[a.size] + change
      local _, err = rex.session.resize_layer{ layer_id = layer.layer_id, bounds = b }
      if err ~= nil then error(err, 0) end
      refit(layer.layout, a, at_end, b[a.size], ratios)
    end

    for _, r in ipairs(ratios) do
      local _, err = rex.session.resize_pane{
        direction       = r[1].direction,
        before_block_id = any_block(r[1].before),
        after_block_id  = any_block(r[1].after),
        ratio           = r[2],
      }
      if err ~= nil then error(err, 0) end
    end
  end,
}
