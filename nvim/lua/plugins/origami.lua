return {
  {
    "chrisgrieser/nvim-origami",
    event = "BufReadPost",
    opts = {
      useLspFoldsWithTreesitterFallback = {
        enabled = false, -- Use instant, synchronous Treesitter foldexpr so views match exactly
      },
      autoFold = {
        enabled = false, -- Preserve user folds; do not force-autofold on open
      },
      foldtext = {
        enabled = false, -- Replaced below with closing-tag + badge fold renderer
      },
      pauseFoldsOnSearch = false, -- Only open the fold containing the search match (keep other folds closed)
      foldKeymaps = {
        setup = false, -- Custom <C-h>/<C-l> mappings defined below instead of h/l
      },
    },
    config = function(_, opts)
      require("origami").setup(opts)

      local ns = vim.api.nvim_create_namespace("user.origamiFoldText")
      vim.opt.fillchars:append({ fold = " " })

      local function set_fold_hls()
        vim.api.nvim_set_hl(0, "OrigamiFoldEllipsis", { fg = "#727169" })
        vim.api.nvim_set_hl(0, "OrigamiFoldClosing", { fg = "#FFA066" })
        vim.api.nvim_set_hl(0, "OrigamiFoldBadge", { fg = "#938AA9", bg = "#2A2A37" })
      end
      set_fold_hls()
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("UserOrigamiFoldHl", { clear = true }),
        callback = set_fold_hls,
      })

      for _, winid in ipairs(vim.api.nvim_list_wins()) do
        vim.wo[winid].foldtext = ""
      end
      vim.api.nvim_create_autocmd("WinNew", {
        group = vim.api.nvim_create_augroup("UserOrigamiFoldTextWin", { clear = true }),
        callback = function(ctx)
          local winid = vim.fn.bufwinid(ctx.buf)
          if winid ~= -1 then
            vim.wo[winid].foldtext = ""
          end
        end,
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

      local function get_diag_chunks(buf, foldstart, foldend)
        if vim.diagnostic.is_enabled({ bufnr = buf }) == false then
          return {}
        end
        local counts = { 0, 0 } -- errors, warnings
        for _, d in ipairs(vim.diagnostic.get(buf)) do
          local lnum = d.lnum + 1
          if lnum > foldstart and lnum <= foldend then
            if d.severity == vim.diagnostic.severity.ERROR then
              counts[1] = counts[1] + 1
            elseif d.severity == vim.diagnostic.severity.WARN then
              counts[2] = counts[2] + 1
            end
          end
        end
        local chunks = {}
        if counts[1] > 0 then
          table.insert(chunks, { " " })
          table.insert(chunks, { "  " .. counts[1], "DiagnosticError" })
        end
        if counts[2] > 0 then
          table.insert(chunks, { " " })
          table.insert(chunks, { "  " .. counts[2], "DiagnosticWarn" })
        end
        return chunks
      end

      vim.api.nvim_set_decoration_provider(ns, {
        on_win = function(_, win, buf, topline, botline)
          if vim.bo[buf].filetype == "snacks_picker_input" then
            return
          end
          vim.api.nvim_win_call(win, function()
            local line = topline
            while line <= botline do
              local foldstart = vim.fn.foldclosed(line)
              if foldstart > -1 then
                local foldend = vim.fn.foldclosedend(foldstart)
                local end_line = vim.api.nvim_buf_get_lines(buf, foldend - 1, foldend, false)[1] or ""
                local closing = get_closing_tag(end_line)

                local virt_text = {
                  { " ⋯", "OrigamiFoldEllipsis" },
                }
                if closing then
                  table.insert(virt_text, { " " .. closing, "OrigamiFoldClosing" })
                end
                local hidden = foldend - foldstart
                table.insert(virt_text, { "  " })
                table.insert(virt_text, { ("(%d)"):format(hidden), "OrigamiFoldBadge" })
                vim.list_extend(virt_text, get_diag_chunks(buf, foldstart, foldend))

                local wininfo = vim.fn.getwininfo(win)[1]
                local leftcol = wininfo and wininfo.leftcol or 0
                local wincol = math.max(0, vim.fn.virtcol({ foldstart, "$" }) - 1 - leftcol)

                vim.api.nvim_buf_set_extmark(buf, ns, foldstart - 1, 0, {
                  virt_text = virt_text,
                  virt_text_win_col = wincol,
                  hl_mode = "combine",
                  ephemeral = true,
                })
                line = foldend
              end
              line = line + 1
            end
          end)
        end,
      })
    end,
    keys = {
      {
        "<C-h>",
        function()
          -- Close the innermost open fold at cursor; fall back to tmux/window navigation if none
          local ok = pcall(vim.cmd.normal, { "zc", bang = true })
          if not ok then
            pcall(vim.cmd, "TmuxNavigateLeft")
          end
        end,
        mode = "n",
        desc = "Origami: Close fold (or navigate left)",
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
        desc = "Origami: Open fold (or navigate right)",
      },
    },
  },
}
