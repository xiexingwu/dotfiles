-- Key bindings. The other files define the actions bound here.
local util = require("util")
require("navigate")
require("float")
require("resize")

-- Layers: run ~/.config/{personal,work}/rex/init.lua, whichever exist.
do
  local here = debug.getinfo(1, "S").source:gsub("^@", "")
  local root = here:match("^(.*)/rex/init%.lua$") or (os.getenv("HOME") .. "/.config")
  for _, layer in ipairs({ "personal", "work" }) do
    local init = root .. "/" .. layer .. "/rex/init.lua"
    local f = io.open(init, "r")
    if f then f:close(); dofile(init) end
  end
end

local directions = { h = "left", j = "down", k = "up", l = "right" }

-- Ctrl+hjkl moves between blocks. In nvim the keys pass through, so nvim moves
-- between its windows and calls `navigate` at its edge (nvim/lua/config/keys.lua).
for key, dir in pairs(directions) do
  rex.bind("ctrl+" .. key, function(ctx, ev)
    if util.in_nvim(ctx.block_id) then return false end
    rex.invoke("navigate", { direction = dir })
    return true
  end)
end

rex.bind("ctrl+`", "toggle_float")
rex.bind("alt+enter", "pane.zoom")

-- Block mode (Cmd+;) stays on for repeated resizing until Escape or Enter.
-- One-off actions leave the mode first, so their dialogs get the keyboard.
rex.action{
  name  = "block_mode_once",
  title = "Run Action and Leave Block Mode",
  args  = { action = "string" },
  run   = function(ctx, args)
    rex.client.queue("client.mode.exit")
    rex.client.queue(args.action)
  end,
}

-- Rex's window picker only appears when the session has another window, so fall back to a new window.
rex.action{
  name  = "move_block_to_window",
  title = "Move Block to Window or New Window",
  run   = function(ctx, args)
    local view = rex.session.view{}
    local others = view and #view.windows > 1
    rex.client.queue("client.mode.exit")
    rex.client.queue(others and "pane.move_to_tab" or "pane.move_to_new_tab")
  end,
}

rex.mode("block", { exclusive = true })
rex.bind("cmd+;", "client.mode.enter", { name = "block" })
rex.bind("block/enter", "client.mode.exit")
rex.bind("block/r", "block_mode_once", { action = "pane.rename" })
rex.bind("block/m", "move_block_to_window")
rex.bind("block/t", "block_mode_once", { action = "pane.move_to_new_tab" })
rex.bind("block/f", "block_mode_once", { action = "pane.float" })
rex.bind("block/o", "block_mode_once", { action = "pane.close_others" })
rex.bind("block/=", "pane.balance")
for key, dir in pairs(directions) do
  rex.bind("block/ctrl+" .. key, "resize_block", { direction = dir })
  rex.bind("block/ctrl+shift+" .. key, "resize_block", { direction = dir, shrink = true })
end
