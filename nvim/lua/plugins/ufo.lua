return {
  {
    "kevinhwang91/nvim-ufo",
    dependencies = {
      "kevinhwang91/promise-async",
    },
    event = { "BufReadPost", "BufNewFile" },
    opts = function()
      local function set_fold_hls()
        vim.api.nvim_set_hl(0, "UfoFoldEllipsis", { fg = "#727169" })
        vim.api.nvim_set_hl(0, "UfoFoldClosing", { fg = "#FFA066" })
        vim.api.nvim_set_hl(0, "UfoFoldBadge", { fg = "#938AA9", bg = "#2A2A37" })
      end
      set_fold_hls()
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("UserUfoFoldHl", { clear = true }),
        callback = set_fold_hls,
      })

      local function get_closing_tag(end_line)
        local trimmed = vim.trim(end_line or "")
        if trimmed == "" or #trimmed > 28 then
          return nil
        end
        if
          trimmed:match("^[}%)%]]")
          or trimmed:match("^</[%w%._:%-]+>$")
          or trimmed == "/>"
          or trimmed:match("^%*/")
          or trimmed:match("^%-%->")
          or trimmed:match("^%]%]")
          or trimmed == '"""'
          or trimmed == "'''"
        then
          return trimmed
        end
        return nil
      end

      local function handler(virtText, lnum, endLnum, width, truncate)
        local newVirtText = {}
        local suffix_chunks = {
          { " ⋯", "UfoFoldEllipsis" },
        }

        local end_line = vim.api.nvim_buf_get_lines(0, endLnum - 1, endLnum, false)[1] or ""
        local closing = get_closing_tag(end_line)
        if closing then
          table.insert(suffix_chunks, { " " .. closing, "UfoFoldClosing" })
        end

        local hidden = endLnum - lnum
        table.insert(suffix_chunks, { "  " })
        table.insert(suffix_chunks, { ("(%d)"):format(hidden), "UfoFoldBadge" })

        local sufWidth = 0
        for _, chunk in ipairs(suffix_chunks) do
          sufWidth = sufWidth + vim.fn.strdisplaywidth(chunk[1])
        end

        local targetWidth = width - sufWidth
        local curWidth = 0
        for _, chunk in ipairs(virtText) do
          local chunkText = chunk[1]
          local chunkWidth = vim.fn.strdisplaywidth(chunkText)
          if targetWidth > curWidth + chunkWidth then
            table.insert(newVirtText, chunk)
          else
            chunkText = truncate(chunkText, targetWidth - curWidth)
            local hlGroup = chunk[2]
            table.insert(newVirtText, { chunkText, hlGroup })
            chunkWidth = vim.fn.strdisplaywidth(chunkText)
            if curWidth + chunkWidth < targetWidth then
              table.insert(newVirtText, { (" "):rep(targetWidth - curWidth - chunkWidth), hlGroup })
            end
            break
          end
          curWidth = curWidth + chunkWidth
        end

        vim.list_extend(newVirtText, suffix_chunks)
        return newVirtText
      end

      return {
        open_fold_hl_timeout = 150,
        fold_virt_text_handler = handler,
        provider_selector = function(bufnr, filetype, buftype)
          if buftype ~= "" then
            return ""
          end
          return { "treesitter", "indent" }
        end,
        preview = {
          win_config = {
            border = "rounded",
            winhighlight = "Normal:Normal,FloatBorder:FloatBorder",
            winblend = 0,
          },
          mappings = {
            scrollU = "<C-u>",
            scrollD = "<C-d>",
            jumpTop = "[",
            jumpBot = "]",
          },
        },
      }
    end,
    keys = {
      {
        "zR",
        function()
          require("ufo").openAllFolds()
        end,
        desc = "UFO: Open all folds",
      },
      {
        "zM",
        function()
          require("ufo").closeAllFolds()
        end,
        desc = "UFO: Close all folds",
      },
      {
        "zr",
        function()
          require("ufo").openFoldsExceptKinds()
        end,
        desc = "UFO: Open folds except kinds",
      },
      {
        "zm",
        function()
          require("ufo").closeFoldsWith()
        end,
        desc = "UFO: Close folds with",
      },
      {
        "zK",
        function()
          local winid = require("ufo").peekFoldedLinesUnderCursor()
          if not winid then
            vim.lsp.buf.hover()
          end
        end,
        desc = "UFO: Peek folded lines (or hover)",
      },
      {
        "<C-h>",
        function()
          -- Close the innermost open fold at cursor; fall back to tmux/window navigation if none
          if vim.fn.foldclosed(".") == -1 and vim.fn.foldlevel(".") > 0 then
            pcall(vim.cmd.normal, { "zc", bang = true })
          else
            pcall(vim.cmd, "TmuxNavigateLeft")
          end
        end,
        mode = "n",
        desc = "UFO: Close fold (or navigate left)",
      },
      {
        "<C-l>",
        function()
          -- Open fold if cursor is on a closed fold; otherwise navigate right
          if vim.fn.foldclosed(".") > -1 then
            pcall(vim.cmd.normal, { "zo", bang = true })
          else
            pcall(vim.cmd, "TmuxNavigateRight")
          end
        end,
        mode = "n",
        desc = "UFO: Open fold (or navigate right)",
      },
    },
  },
}
