return {
  {
    "windwp/nvim-autopairs",
    event = { "BufReadPost", "BufNewFile", "InsertEnter" },
    dependencies = { "hrsh7th/nvim-cmp" },
    config = function()
      local npairs = require("nvim-autopairs")
      local Rule = require("nvim-autopairs.rule")
      local cond = require("nvim-autopairs.conds")

      npairs.setup({
        check_ts = true,
        ts_config = {
          lua = { "string" },
          javascript = { "template_string" },
          java = false,
        },
        fast_wrap = {
          map = "<M-e>",
          chars = { "{", "[", "(", '"', "'" },
          pattern = [=[[%'%"%>%]%)%}%,]]=],
          end_key = "$",
          keys = "qwertyuiopzxcvbnmasdfghjkl",
          check_comma = true,
          highlight = "Search",
          highlight_grey = "Comment",
        },
      })

      -- HTML/JSX attribute rule: typing '=' on an attribute expands to `=""`
      -- with cursor positioned inside quotes
      local function is_html_attribute(line, col)
        local prefix = line:sub(1, col - 1)
        local tag_pattern = "<[%a_][%w%._%-]*%s+[^>]*$"
        if not prefix:match(tag_pattern) then
          return false
        end
        local last_char = prefix:sub(-1)
        return last_char:match("[%a%d%-_]") ~= nil
      end

      npairs.add_rules({
        Rule("=", '""', {
          "html",
          "javascript",
          "typescript",
          "javascriptreact",
          "typescriptreact",
          "tsx",
          "jsx",
          "xml",
          "vue",
          "svelte",
        })
          :with_pair(cond.not_inside_quote())
          :with_pair(function(opts)
            return is_html_attribute(opts.line, opts.col)
          end)
          :set_end_pair_length(1)
          :with_move(cond.none()),
      })

      -- nvim-cmp integration: auto-insert `()` after selecting functions/methods
      local cmp_autopairs = require("nvim-autopairs.completion.cmp")
      local cmp = require("cmp")
      cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())

      -- ------------------------------------------------------------------------
      -- Multiline & Doc Comments (auto-enclose + continue ONLY block comments)
      -- ------------------------------------------------------------------------
      local c_comment_fts = {
        "c", "cpp", "cs", "css", "scss", "less", "dart", "go", "java",
        "javascript", "javascriptreact", "jsonc", "kotlin", "php", "rust",
        "scala", "svelte", "swift", "typescript", "typescriptreact", "vue",
        "astro", "zig",
      }
      local html_comment_fts = { "html", "xml", "markdown", "vue", "svelte", "astro" }

      -- Check if cursor (1-based row, 0-based col) is inside an unclosed C-style /* ... */ block comment
      local function is_in_c_block_comment(buf, row, col)
        local line = vim.api.nvim_buf_get_lines(buf, row - 1, row, false)[1] or ""
        local before = line:sub(1, col)
        if before:match("^%s*//") then
          return false
        end
        if before:match("/%*") and not before:match("/%*.*%*/") then
          return true
        end
        local start_row = math.max(1, row - 200)
        local lines = vim.api.nvim_buf_get_lines(buf, start_row - 1, row, false)
        for i = #lines, 1, -1 do
          local l = (i == #lines) and before or lines[i]
          local close_pos = l:match(".*()%*/")
          local open_pos = l:match(".*()/%*")
          if open_pos and (not close_pos or open_pos > close_pos) then
            return true
          elseif close_pos then
            return false
          end
        end
        return false
      end

      -- Auto-close multiline comment openers in appropriate languages
      -- (Note: Lua '--[[' already auto-pairs to '--[[|]]' via default '[' -> ']' rule)
      npairs.add_rules({
        Rule("/*", "*/", c_comment_fts)
          :with_pair(cond.not_inside_quote())
          :with_pair(function(opts)
            -- opts.line already includes the newly typed "/*"; check text before "/*"
            local before_opener = opts.line:sub(1, math.max(0, opts.col - 2))
            if before_opener:match("^%s*//") then
              return false
            end
            local row = vim.api.nvim_win_get_cursor(0)[1]
            return not is_in_c_block_comment(0, row, #before_opener)
          end),
        Rule("<!--", "-->", html_comment_fts)
          :with_pair(cond.not_inside_quote()),
      })
      -- Ensure custom rule trigger keys (like `*`, `=`, `-`) are bound on the already-open buffer
      npairs.force_attach()

      local function replace_lines_and_cursor(buf, row, middle_lines, cursor_row, cursor_col)
        vim.api.nvim_buf_set_lines(buf, row - 1, row, false, middle_lines)
        vim.api.nvim_win_set_cursor(0, { cursor_row, cursor_col })
      end

      local function supports_c_block_comments(buf)
        return vim.bo[buf].comments:find("/*", 1, true) ~= nil
      end

      -- Handle <CR> inside newly enclosed multiline/doc comments or ongoing block comments.
      -- Single-line comments (//, #, --) are intentionally untouched.
      local function handle_multiline_comment_cr()
        local buf = 0
        local ft = vim.bo[buf].filetype
        local row, col = unpack(vim.api.nvim_win_get_cursor(0))
        local line = vim.api.nvim_get_current_line()
        local before = line:sub(1, col)
        local after = line:sub(col + 1)
        local indent = line:match("^(%s*)") or ""

        -- 1. Expanding newly opened C-style block / doc comment: /*|*/, /**|*/, /*!|*/, {/*|*/},
        --    or unclosed /*| / /**| on an empty tail
        if supports_c_block_comments(buf) then
          local opener = before:match("^%s*({?/%*%*?[!*]?)%s*$")
          local close_rest = after:match("^%s*%*/(.*)$")
          local is_open_only = opener and after:match("^%s*$") and not is_in_c_block_comment(buf, row, 0)
          if opener and (close_rest or is_open_only) then
            local mid = indent .. " * "
            local close_suffix = opener:sub(1, 1) == "{" and "}" or ""
            local close = indent .. " */" .. (close_rest or close_suffix)
            replace_lines_and_cursor(buf, row, { indent .. opener, mid, close }, row + 1, #mid)
            return true
          end
        end

        -- 2. Expanding <!--|-->
        if vim.tbl_contains(html_comment_fts, ft) or vim.bo[buf].comments:find("<!--", 1, true) then
          local close_rest = after:match("^%s*%-%->(.*)$")
          if before:match("^%s*<!%-%-%s*$") and close_rest then
            local shift = string.rep(" ", vim.bo[buf].shiftwidth > 0 and vim.bo[buf].shiftwidth or 2)
            local mid = indent .. shift
            replace_lines_and_cursor(buf, row, { indent .. "<!--", mid, indent .. "-->" .. close_rest }, row + 1, #mid)
            return true
          end
        end

        -- 3. Expanding Lua --[[|]]
        if ft == "lua" then
          local close_rest = after:match("^%s*%]%](.*)$")
          if before:match("^%s*%-%-%[%[%s*$") and close_rest then
            local shift = string.rep(" ", vim.bo[buf].shiftwidth > 0 and vim.bo[buf].shiftwidth or 2)
            local mid = indent .. shift
            replace_lines_and_cursor(buf, row, { indent .. "--[[", mid, indent .. "]]" .. close_rest }, row + 1, #mid)
            return true
          end
        end

        -- 4. Expanding Python docstring """|""" or '''|'''
        if ft == "python" then
          for _, q3 in ipairs({ '"""', "'''" }) do
            if before == (indent .. q3) and after:sub(1, 3) == q3 then
              local close_rest = after:sub(4)
              replace_lines_and_cursor(buf, row, { indent .. q3, indent, indent .. q3 .. close_rest }, row + 1, #indent)
              return true
            end
          end
        end

        -- 5. Continuing an active C-style /* ... */ block comment on subsequent <CR>s
        if supports_c_block_comments(buf) and is_in_c_block_comment(buf, row, col) then
          local star_prefix
          if before:match("^%s*%*") then
            star_prefix = (before:match("^(%s*%*)") or (indent .. " *")) .. " "
          elseif before:match("^%s*{?/%*") then
            star_prefix = indent .. " * "
          end
          if star_prefix then
            local trimmed_after = after:gsub("^%s+", "")
            local next_line = star_prefix .. trimmed_after
            replace_lines_and_cursor(buf, row, { before, next_line }, row + 1, #star_prefix)
            return true
          end
        end

        return false
      end

      vim.keymap.set("i", "<CR>", function()
        if handle_multiline_comment_cr() then
          return
        end
        vim.api.nvim_feedkeys(npairs.completion_confirm(), "in", false)
      end, { silent = true, desc = "Autopairs / multiline comment CR" })

      -- Normal-mode 'o' / 'O' continues `* ` ONLY when inside a C-style block comment
      local function open_line_in_block_comment(below)
        local key = below and "o" or "O"
        local buf = 0
        if not supports_c_block_comments(buf) then
          return key
        end
        local row = vim.api.nvim_win_get_cursor(0)[1]
        local line = vim.api.nvim_get_current_line()
        local is_open_line = line:match("^%s*{?/%*") ~= nil and line:match("%*/") == nil
        local is_star_line = line:match("^%s*%*") ~= nil and not line:match("^%s*%*/")
        local is_close_line = line:match("^%s*%*/") ~= nil

        if below and (is_open_line or is_star_line) and is_in_c_block_comment(buf, row, #line) then
          local star_prefix = is_star_line
            and ((line:match("^(%s*%*)") or "") .. " ")
            or ((line:match("^(%s*)") or "") .. " * ")
          return key .. '<Esc>0"_Di' .. star_prefix
        elseif not below and (is_star_line or is_close_line) and is_in_c_block_comment(buf, row, #line) then
          local star_prefix = is_star_line
            and ((line:match("^(%s*%*)") or "") .. " ")
            or ((line:match("^(%s*)") or "") .. "* ")
          return key .. '<Esc>0"_Di' .. star_prefix
        end
        return key
      end

      vim.keymap.set("n", "o", function() return open_line_in_block_comment(true) end, { expr = true, noremap = true })
      vim.keymap.set("n", "O", function() return open_line_in_block_comment(false) end, { expr = true, noremap = true })
    end,
  },
}
