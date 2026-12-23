vim.g.mapleader = " "
vim.g.maplocalleader = ";"

-- Editing
vim.keymap.set("n", "J", "mzJ`z") -- Join but keep cursor position
-- Add empty lines before and after cursor line
vim.keymap.set('n', ']O', "<Cmd>call append(line('.') - 1, repeat([''], v:count1))<CR>")
vim.keymap.set('n', ']o', "<Cmd>call append(line('.'),     repeat([''], v:count1))<CR>")

-- Scrolling
vim.keymap.set("n", "<C-D>", "<C-d>zz") -- scroll and centre cursor
vim.keymap.set("n", "<C-U>", "<C-u>zz")
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")
vim.keymap.set("n", "<leader>tsb", ":set scrollbind!<CR>", { desc = "[T]oggle [S]croll[b]ind" })

-- yank to system copy/paste
vim.keymap.set("v", "<T-C>", [["+y]])
vim.keymap.set("v", "<leader>y", [["+y]], { desc = '[Y]ank to Pasteboard' })
-- vim.keymap.set("n", "<leader>y", [[mzV"+yzz]])
-- vim.keymap.set("n", "<leader>y%", [[<cmd>let @+=@%<CR>]])

-- buffers/windows/tabs
vim.keymap.set("n", "<C-q>", vim.cmd.quit, { desc = "Quit window" })
vim.keymap.set("n", "<leader>bo", ":%bd|e#<CR>", { desc = "Keep This [B]uffer [O]nly" })
vim.keymap.set("n", "<Tab>", "gt", { desc = "Next Tab" })
vim.keymap.set("n", "<S-Tab>", "gT", { desc = "Alternate Tab" })
-- In a terminal Ctrl-I and <Tab> are the same byte, and Nvim only tells them apart when
-- <C-i> has a mapping of its own -- without this one the <Tab> map above swallows Ctrl-I
-- and runs `gt` instead of jumping forward in the jumplist. Needs a terminal that speaks
-- the kitty keyboard protocol (Rex, Kitty, Ghostty, WezTerm do; Terminal.app does not).
vim.keymap.set("n", "<C-i>", "<C-i>", { desc = "Jump forward (jumplist)" })
vim.keymap.set("n", "<C-W>\\", "<C-W>^", { desc = "Split [Alternate]" })
vim.keymap.set("n", "<C-W>gt", "<C-W>T", { desc = "Split -> [T]ab" })
pcall(vim.keymap.del, "n", "<C-W><C-D>") -- pcall: already gone when config is reloaded

-- Terminal
vim.keymap.set("t", "<C-\\><C-\\>", "<C-\\><C-N>", { desc = "Terminal Escape" })

-- Folds
vim.keymap.set("n", "zo", "zO", { desc = "Fold [O]pen (recursive)" })
vim.keymap.set("n", "zc", "zC", { desc = "Fold [C]lose (recursive)" })

-- misc
vim.keymap.set("n", "Q", "<nop>") -- use @@
vim.keymap.set("n", "<leader>;", "q:", { desc = "Cmdline window" })
vim.keymap.set("n", "q:", "<nop>")
vim.keymap.set("n", "\\", "<C-^>", { desc = "Alternate file" })
vim.keymap.set('n', 'g%', "<nop>")
vim.keymap.set('n', '<C-F>', "<nop>")

vim.keymap.set("n", "<leader>tw", "<cmd>set wrap!<CR>", { desc = "[T]oggle [W]rap" })

-- Reload lua/config/* (lazy.nvim can't re-run setup; use `:Lazy reload <plugin>` for plugin specs)
vim.keymap.set("n", "<leader>R", function()
  for _, mod in ipairs({ "config.set", "config.keys", "config.filetype" }) do
    package.loaded[mod] = nil
    require(mod)
  end
  vim.notify("Reloaded config.{set,keys,filetype}")
end, { desc = "[R]eload config" })

-- LSP: `gr` prefix (built-in grn rename, gra action; pickers for the rest in snacks/init.lua),
-- `gq` format (conform formatexpr, coding.lua), ]d [d <C-W>d diagnostics (built-in)
vim.keymap.set("n", "grf", function() require("conform").format() end, { desc = "[F]ormat file" })
vim.keymap.set("n", "<space>ll", vim.diagnostic.setloclist, { desc = "LSP diagnostic [L]oclist" })

-- term/multiplexer integration
local nav = {
  h = "Left",
  j = "Down",
  k = "Up",
  l = "Right",
}

local function navigate(dir)
  return function()
    -- First change nvim window
    local win = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(dir)

    if win ~= vim.api.nvim_get_current_win() then return end

    -- At nvim's edge, try to change Rex block
    -- Rex sets REX_BLOCK/REX_SERVER (not REX_SESSION); `rex do` finds the session itself.
    if vim.env.REX_BLOCK then
      local rex_dir = ({ h = "left", j = "down", k = "up", l = "right" })[dir]
      -- `navigate` is defined in rex/init.lua
      vim.system({ "rex", "do", "navigate", "direction=" .. rex_dir }, { text = true }, function(p)
        if p.code ~= 0 then
          vim.notify("Failed to move to block " .. rex_dir .. "\n" .. p.stderr, vim.log.levels.ERROR, { title = "Rex" })
        end
      end)
      return
    end
  end
end

-- Move to window using the movement keys
for key, dir in pairs(nav) do
  vim.keymap.set({"n", "x", "t"}, "<C-" .. key .. ">", navigate(key), { desc = "smart-split: " .. dir })
end
