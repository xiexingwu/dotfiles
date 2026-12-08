local M = {}

M.terminal = "com.superlogical.terminal"

-- The foreground process of a terminal block: { name, argv0, cwd }.
function M.foreground(block_id)
  local proc = rex.block.call(M.terminal, "process", { block_id = block_id })
  return proc and proc.foreground
end

function M.in_nvim(block_id)
  local fg = M.foreground(block_id)
  return fg ~= nil and (fg.name == "nvim" or fg.argv0 == "nvim")
end

function M.active_window()
  local view = rex.session.view{}
  for _, w in ipairs(view and view.windows or {}) do
    if w.window_id == view.active_window_id then return w end
  end
end

-- The layer holding the window's focused block: the tiled layer or a float.
function M.focused_layer(win)
  for _, layer in ipairs(win.layers) do
    for _, b in ipairs(layer.blocks) do
      if b.block_id == win.focused_block_id then return layer end
    end
  end
end

return M
