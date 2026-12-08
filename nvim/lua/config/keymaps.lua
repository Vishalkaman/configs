-- ==============================================================================
-- Neovim Keymaps - Fast & Distraction-Free
-- ==============================================================================

local map = vim.keymap.set

-- 1. Insert mode navigation & escape
-- Move within a line in insert mode with Ctrl-h and Ctrl-l
map("i", "<C-h>", "<Left>", { desc = "Move left in insert mode" })
map("i", "<C-l>", "<Right>", { desc = "Move right in insert mode" })

-- Quick escape: 'jk' in insert mode
map("i", "jk", "<Esc>", { desc = "Exit insert mode" })
map("v", "jk", "<Esc>", { desc = "Exit insert mode" })

-- Toggle comment (Ctrl-/, Ctrl-_, and CSI-u Ctrl-/ across all terminal/tmux configs)
local function toggle_comment_insert()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()
  local indent = line:match("^(%s*)") or ""

  local ok_ts, ts_comments = pcall(require, "ts-comments.comments")
  local cs = (ok_ts and ts_comments.get(vim.bo.filetype)) or vim.bo.commentstring
  local left, right = (cs or ""):match("^%s*(.-)%s*%%s%s*(.-)%s*$")

  -- Empty/whitespace line OR empty comment line: insert/remove comment template and place cursor inside
  if line:match("^%s*$") then
    if not left or left == "" then
      return
    end
    local inner = right ~= "" and ("  " .. right) or " "
    local new_line = indent .. left .. inner
    vim.api.nvim_set_current_line(new_line)
    vim.api.nvim_win_set_cursor(0, { row, #(indent .. left .. " ") })
    return
  elseif left and left ~= "" and line:match("^%s*" .. vim.pesc(left) .. "%s*" .. vim.pesc(right) .. "%s*$") then
    vim.api.nvim_set_current_line(indent)
    vim.api.nvim_win_set_cursor(0, { row, #indent })
    return
  end

  -- Move temporarily to content so context-aware commentstring (e.g. JSX) detects the line accurately
  local old_lead = #indent
  if old_lead < #line then
    local target_col = line:match("^%s*{/%*") and math.min(#line - 1, old_lead + 2) or old_lead
    vim.api.nvim_win_set_cursor(0, { row, target_col })
  end
  vim.cmd("normal gcc")

  local new_line = vim.api.nvim_get_current_line()
  local new_lead = #(new_line:match("^(%s*)") or "")

  -- Shift cursor strictly by the prefix change so enclosing suffixes (e.g. ` */}`) remain after cursor
  local delta = #new_line - #line
  if #new_line > #line then
    local anchor = line:sub(old_lead + 1, math.min(#line, old_lead + 8))
    local pos = anchor ~= "" and new_line:find(anchor, new_lead + 1, true)
    if pos then
      delta = (pos - 1) - old_lead
    end
  elseif #new_line < #line then
    local anchor = new_line:sub(new_lead + 1, math.min(#new_line, new_lead + 8))
    local pos = anchor ~= "" and line:find(anchor, old_lead + 1, true)
    if pos then
      delta = new_lead - (pos - 1)
    end
  end

  local new_col = math.max(new_lead, math.min(#new_line, col + delta))
  vim.api.nvim_win_set_cursor(0, { row, new_col })
end

for _, key in ipairs({ "<C-/>", "<C-_>" }) do
  map("n", key, "gcc", { remap = true, desc = "Toggle line comment" })
  map("x", key, "gc", { remap = true, desc = "Toggle selection comment" })
  map("i", key, toggle_comment_insert, { desc = "Toggle line comment" })
end

-- Add line below (Ctrl-Enter) and line above (Ctrl-Shift-Enter) in both insert and normal mode
-- Equivalent to Esc + o (below) and Esc + O (above)
map("n", "<C-CR>", "o", { desc = "Add line below" })
map("n", "<C-Enter>", "o", { desc = "Add line below" })
map("n", "<Esc>[13;5u", "o", { desc = "Add line below" })

map("i", "<C-CR>", "<Esc>o", { desc = "Add line below" })
map("i", "<C-Enter>", "<Esc>o", { desc = "Add line below" })
map("i", "<Esc>[13;5u", "<Esc>o", { desc = "Add line below" })

map("n", "<C-S-CR>", "O", { desc = "Add line above" })
map("n", "<C-S-Enter>", "O", { desc = "Add line above" })
map("n", "<Esc>[13;6u", "O", { desc = "Add line above" })

map("i", "<C-S-CR>", "<Esc>O", { desc = "Add line above" })
map("i", "<C-S-Enter>", "<Esc>O", { desc = "Add line above" })
map("i", "<Esc>[13;6u", "<Esc>O", { desc = "Add line above" })

-- Incremental selection (init & expand: Ctrl-Space, shrink: Ctrl-Shift-Space or Backspace)

map(
  "n",
  "<C-space>",
  function()
    local node = vim.treesitter.get_node()
    if node then
      local t = node:type()
      if t == "string_fragment" or t == "attribute_value" or t == "string_content" then
        vim.cmd("normal! viW")
        return
      end
    end
    require("nvim-treesitter.incremental_selection").init_selection()
  end,
  { desc = "Init incremental selection" }
)

map("x", "<C-space>", function()
  require("nvim-treesitter.incremental_selection").node_incremental()
end, { desc = "Expand selection" })

map("x", "<C-S-Space>", function()
  require("nvim-treesitter.incremental_selection").node_decremental()
end, { desc = "Shrink selection" })

map("x", "<C-S-space>", function()
  require("nvim-treesitter.incremental_selection").node_decremental()
end, { desc = "Shrink selection" })

map("x", "<bs>", function()
  require("nvim-treesitter.incremental_selection").node_decremental()
end, { desc = "Shrink selection (fallback)" })

-- 2. Pane Navigation (Ctrl-h, Ctrl-j, Ctrl-k, Ctrl-l)
-- Seamless integration with tmux provided by vim-tmux-navigator plugin

-- 3. Distraction-Free General Keymaps
-- Clear search highlights with <leader>h
map("n", "<leader>h", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- File Explorer (Oil)
map("n", "<leader>e", "<cmd>Oil<CR>", { desc = "Explorer (Oil)" })

-- Fast save and quit
map("n", "<leader>w", "<cmd>w<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit window" })

-- Window splits
map("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Split window vertically" })
map("n", "<leader>sh", "<cmd>split<CR>", { desc = "Split window horizontally" })
map("n", "<leader>se", "<C-w>=", { desc = "Equalize split sizes" })
map("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close current split" })

-- Better visual mode indentation (stays in visual mode after indenting)
map("v", "<", "<gv", { desc = "Indent left and keep selection" })
map("v", ">", ">gv", { desc = "Indent right and keep selection" })

-- Move selected lines up/down in visual mode
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Keep cursor centered when scrolling half-page
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down and center" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up and center" })

-- Jump between matching pairs with M
map({ "n", "x", "o" }, "M", "%", { remap = true, desc = "Jump to matching pair" })

-- Paste over visual selection without overwriting the yanked register
map("x", "p", "P", { desc = "Paste without overwriting register" })
