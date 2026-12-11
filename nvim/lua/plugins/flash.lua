return {
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      labels = "asdfghjklqwertyuiopzxcvbnm",
      search = {
        multi_window = true,
        forward = true,
        wrap = true,
        mode = "exact",
      },
      jump = {
        jumplist = true,
        pos = "start",
        history = false,
        register = false,
        nohlsearch = true,
        autojump = false,
      },
      modes = {
        search = {
          enabled = false, -- keep regular / search native unless toggled with <C-s>
        },
        char = {
          enabled = true,
          jump_labels = true,
        },
        treesitter = {
          labels = "abcdefghijklmnopqrstuvwxyz",
          jump = { pos = "range" },
          search = { incremental = true },
          highlight = {
            matches = false,
            priority = 5000,
            groups = {
              match = "FlashMatch",
              current = "FlashCurrent",
              backdrop = "FlashBackdrop",
              label = "FlashLabel",
            },
          },
        },
      },
    },
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash Jump",
      },
      {
        "S",
        mode = { "n", "x", "o" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash Treesitter (Select via letters)",
      },
      {
        "r",
        mode = "o",
        function()
          require("flash").remote()
        end,
        desc = "Remote Flash",
      },
      {
        "R",
        mode = { "o", "x" },
        function()
          require("flash").treesitter_search()
        end,
        desc = "Treesitter Search",
      },
      {
        "<c-s>",
        mode = { "c" },
        function()
          require("flash").toggle()
        end,
        desc = "Toggle Flash Search",
      },
      {
        "<C-g>",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump({
            search = {
              mode = "search",
              max_length = 0,
            },
            label = {
              before = false,
              after = true,
              style = "inline",
            },
            highlight = {
              backdrop = true,
              matches = true,
            },
            pattern = "[][(){}]",
          })
        end,
        desc = "Flash: Jump to bracket ( { [ ) } ]",
      },
      {
        "]b",
        mode = { "n", "x", "o" },
        function()
          vim.fn.search("[({\\[]", "W")
        end,
        desc = "Next opening bracket ( { [",
      },
      {
        "[b",
        mode = { "n", "x", "o" },
        function()
          vim.fn.search("[({\\[]", "bW")
        end,
        desc = "Previous opening bracket ( { [",
      },
      {
        "]B",
        mode = { "n", "x", "o" },
        function()
          vim.fn.search("[)}\\]]", "W")
        end,
        desc = "Next closing bracket ) } ]",
      },
      {
        "[B",
        mode = { "n", "x", "o" },
        function()
          vim.fn.search("[)}\\]]", "bW")
        end,
        desc = "Previous closing bracket ) } ]",
      },
    },
  },
}
