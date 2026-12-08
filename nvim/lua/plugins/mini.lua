return {
  {
    "echasnovski/mini.nvim",
    version = false,
    lazy = false, -- Needed immediately by oil.nvim for file icons on `nvim .`
    config = function()
      -- 1. Icons (replaces standalone mini.icons)
      require("mini.icons").setup({})

      -- 2. Surround (replaces nvim-surround with classic 2-stroke `ys`/`ds`/`cs` + Visual `gs`)
      require("mini.surround").setup({
        mappings = {
          add = "ys",
          delete = "ds",
          replace = "cs",
          find = "",
          find_left = "",
          highlight = "",
          update_n_lines = "",
          suffix_last = "",
          suffix_next = "",
        },
        search_method = "cover_or_next",
      })
      -- Keep `y` instant in Visual mode; use `gs` to surround selection (keeps Flash `S` intact)
      pcall(vim.keymap.del, "x", "ys")
      vim.keymap.set("x", "gs", [[:<C-u>lua MiniSurround.add('visual')<CR>]], {
        silent = true,
        desc = "Surround visual selection",
      })
      vim.keymap.set("n", "yss", "ys_", { remap = true, desc = "Surround current line" })

      -- 3. Align (`ga` / `gA` in Normal and Visual modes)
      require("mini.align").setup({})

      -- 4. Diff (inline git hunks in signcolumn + `[h`/`]h` navigation + `gh`/`gH` apply/reset)
      require("mini.diff").setup({
        view = {
          style = "sign",
          signs = {
            add = "▎",
            change = "▎",
            delete = "",
          },
        },
      })

      -- 5. Git (`:Git` command, branch tracking, and cursor git inspection)
      require("mini.git").setup({})

      require("mini.ai").setup({})
    end,
    keys = {
      {
        "<leader>go",
        function()
          require("mini.diff").toggle_overlay(0)
        end,
        desc = "Git: Toggle diff overlay",
      },
      {
        "<leader>gk",
        function()
          require("mini.git").show_at_cursor()
        end,
        mode = { "n", "x" },
        desc = "Git: Show commit/diff at cursor",
      },
    },
  },
}
