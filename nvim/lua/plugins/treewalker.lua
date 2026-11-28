return {
  {
    "aaronik/treewalker.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      highlight = true,
      highlight_duration = 250,
      highlight_group = "Visual",
      scope_confined = false,
    },
    keys = {
      -- Walk AST: Up/Down between siblings/lines, Left to parent, Right into child (Normal & Visual)
      { "<M-k>", "<cmd>Treewalker Up<cr>", mode = { "n", "v" }, silent = true, desc = "AST: Walk up / prev sibling" },
      { "<M-j>", "<cmd>Treewalker Down<cr>", mode = { "n", "v" }, silent = true, desc = "AST: Walk down / next sibling" },
      { "<M-h>", "<cmd>Treewalker Left<cr>", mode = { "n", "v" }, silent = true, desc = "AST: Walk out to parent" },
      { "<M-l>", "<cmd>Treewalker Right<cr>", mode = { "n", "v" }, silent = true, desc = "AST: Walk into child" },
      { "<M-Up>", "<cmd>Treewalker Up<cr>", mode = { "n", "v" }, silent = true, desc = "AST: Walk up / prev sibling" },
      { "<M-Down>", "<cmd>Treewalker Down<cr>", mode = { "n", "v" }, silent = true, desc = "AST: Walk down / next sibling" },
      { "<M-Left>", "<cmd>Treewalker Left<cr>", mode = { "n", "v" }, silent = true, desc = "AST: Walk out to parent" },
      { "<M-Right>", "<cmd>Treewalker Right<cr>", mode = { "n", "v" }, silent = true, desc = "AST: Walk into child" },

      -- Swap/Reorder AST nodes (parameters, list items, properties, statements)
      { "<M-K>", "<cmd>Treewalker SwapUp<cr>", mode = "n", silent = true, desc = "AST: Swap node up / prev" },
      { "<M-J>", "<cmd>Treewalker SwapDown<cr>", mode = "n", silent = true, desc = "AST: Swap node down / next" },
      { "<M-H>", "<cmd>Treewalker SwapLeft<cr>", mode = "n", silent = true, desc = "AST: Swap node left" },
      { "<M-L>", "<cmd>Treewalker SwapRight<cr>", mode = "n", silent = true, desc = "AST: Swap node right" },
      { "<M-S-Up>", "<cmd>Treewalker SwapUp<cr>", mode = "n", silent = true, desc = "AST: Swap node up / prev" },
      { "<M-S-Down>", "<cmd>Treewalker SwapDown<cr>", mode = "n", silent = true, desc = "AST: Swap node down / next" },
      { "<M-S-Left>", "<cmd>Treewalker SwapLeft<cr>", mode = "n", silent = true, desc = "AST: Swap node left" },
      { "<M-S-Right>", "<cmd>Treewalker SwapRight<cr>", mode = "n", silent = true, desc = "AST: Swap node right" },
    },
  },
}
