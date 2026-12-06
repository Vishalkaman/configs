return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile", "VeryLazy" },
    dependencies = {
      { "williamboman/mason.nvim", cmd = "Mason" },
      { "williamboman/mason-lspconfig.nvim", lazy = true },
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      -- Ensure Mason binaries are immediately on PATH without blocking on mason-registry
      local path_sep = vim.fn.has("win32") == 1 and ";" or ":"
      local mason_bin = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin")
      if not vim.env.PATH:find(mason_bin, 1, true) then
        vim.env.PATH = mason_bin .. path_sep .. vim.env.PATH
      end

      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- Track active LSP indexing/progress for a quiet statusline indicator
      local lsp_progress = {}
      vim.api.nvim_create_autocmd("LspProgress", {
        group = vim.api.nvim_create_augroup("UserLspProgress", { clear = true }),
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if not client then
            return
          end
          local value = ev.data.params and ev.data.params.value
          if not value then
            return
          end
          if value.kind == "end" then
            lsp_progress[ev.data.client_id] = nil
          else
            local msg = value.title or ""
            if value.message and value.message ~= "" then
              msg = msg ~= "" and (msg .. ": " .. value.message) or value.message
            end
            lsp_progress[ev.data.client_id] = client.name .. (msg ~= "" and (" (" .. msg .. ")") or "")
          end
          vim.cmd("redrawstatus")
        end,
      })

      -- Global statusline helper showing attached LSPs and indexing state
      _G.UserLspStatus = function()
        local bufnr = vim.api.nvim_get_current_buf()
        local clients = vim.lsp.get_clients({ bufnr = bufnr })
        local names = {}
        local prog = {}
        for _, c in ipairs(clients) do
          table.insert(names, c.name)
          if lsp_progress[c.id] then
            table.insert(prog, lsp_progress[c.id])
          end
        end
        if #prog > 0 then
          return " [LSP ⟳ " .. table.concat(prog, ", ") .. "]"
        elseif #names > 0 then
          return " [LSP: " .. table.concat(names, ", ") .. "]"
        end
        return ""
      end
      vim.opt.statusline = "%<%f %h%m%r%=%{v:lua.UserLspStatus()} %-14.(%l,%c%V%) %P"

      -- Global LSP keymaps & status refresh using LspAttach / LspDetach
      local lsp_group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true })
      vim.api.nvim_create_autocmd("LspDetach", {
        group = lsp_group,
        callback = function(ev)
          lsp_progress[ev.data.client_id] = nil
          vim.schedule(function()
            vim.cmd("redrawstatus")
          end)
        end,
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = lsp_group,
        callback = function(ev)
          vim.cmd("redrawstatus")
          local map = function(mode, keys, func, desc)
            vim.keymap.set(mode, keys, func, { buffer = ev.buf, desc = desc })
          end

          local telescope = function(builtin_func, opts)
            return function()
              require("telescope.builtin")[builtin_func](opts or {})
            end
          end

          -- Navigation via Telescope pickers
          map("n", "gd", telescope("lsp_definitions"), "LSP: Definitions (Telescope)")
          map("n", "gD", vim.lsp.buf.declaration, "LSP: Go to Declaration")
          map("n", "gr", telescope("lsp_references"), "LSP: References (Telescope)")
          map("n", "gi", telescope("lsp_implementations"), "LSP: Implementations (Telescope)")
          map("n", "<leader>lt", telescope("lsp_type_definitions"), "LSP: Type Definitions")

          -- Symbol Pickers (Functions, Variables, Types, Classes)
          map("n", "<leader>ls", telescope("lsp_document_symbols"), "LSP: Buffer Symbols (vars/functions)")
          map("n", "<leader>lS", telescope("lsp_dynamic_workspace_symbols"), "LSP: Workspace Symbols")

          -- Diagnostics
          map("n", "<leader>ld", telescope("diagnostics", { bufnr = 0 }), "LSP: Document Diagnostics")
          map("n", "<leader>lD", telescope("diagnostics"), "LSP: Project Diagnostics")
          map("n", "<leader>cd", vim.diagnostic.open_float, "Line Diagnostics (Float)")
          map("n", "[d", vim.diagnostic.goto_prev, "Previous Diagnostic")
          map("n", "]d", vim.diagnostic.goto_next, "Next Diagnostic")

          -- Hover, Rename, Code Actions & Formatting
          map("n", "K", vim.lsp.buf.hover, "LSP: Hover Documentation")
          map("n", "<leader>lr", vim.lsp.buf.rename, "LSP: Rename Symbol")
          map("n", "<leader>ca", vim.lsp.buf.code_action, "Code Action (Telescope)")
          map("n", "<leader>lf", function()
            vim.lsp.buf.format({ async = true })
          end, "Format Document")
          map("n", "<leader>lh", function()
            local current = vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf })
            vim.lsp.inlay_hint.enable(not current, { bufnr = ev.buf })
          end, "Toggle Inlay Hints")

          -- JS / TS Specific Code Actions
          map("n", "<leader>co", function()
            vim.lsp.buf.code_action({
              context = { only = { "source.organizeImports.ts", "source.organizeImports" }, diagnostics = {} },
              apply = true,
            })
          end, "Organize Imports")
          map("n", "<leader>ci", function()
            vim.lsp.buf.code_action({
              context = { only = { "source.addMissingImports.ts" }, diagnostics = {} },
              apply = true,
            })
          end, "Add Missing Imports")
          map("n", "<leader>cu", function()
            vim.lsp.buf.code_action({
              context = { only = { "source.removeUnusedImports.ts", "source.removeUnused.ts" }, diagnostics = {} },
              apply = true,
            })
          end, "Remove Unused Imports")
          map("n", "<leader>cf", function()
            vim.lsp.buf.code_action({
              context = { only = { "source.fixAll.ts" }, diagnostics = {} },
              apply = true,
            })
          end, "Fix All TypeScript Issues")
        end,
      })

      -- List of language servers to install
      local servers = {
        "tailwindcss",           -- Tailwind CSS IntelliSense
        "emmet_language_server", -- Emmet IntelliSense & abbreviation expansion
        "html",                  -- HTML
        "cssls",                 -- CSS
        "biome",                 -- Fast Rust-based linter & formatter (JS, TS, JSX, TSX, JSON, CSS)
        "lua_ls",                -- Lua & Neovim Lua API
      }

      -- Emmet Language Server setup (works in projects and standalone HTML/CSS/JSX/TSX files)
      vim.lsp.config("emmet_language_server", {
        capabilities = capabilities,
        filetypes = {
          "astro",
          "css",
          "eruby",
          "html",
          "htmlangular",
          "htmldjango",
          "javascriptreact",
          "less",
          "php",
          "sass",
          "scss",
          "svelte",
          "typescriptreact",
          "vue",
          "xml",
        },
        root_dir = function(bufnr, on_dir)
          local fname = vim.api.nvim_buf_get_name(bufnr)
          on_dir(vim.fs.root(bufnr, { "package.json", ".git" }) or vim.fs.dirname(fname))
        end,
        init_options = {
          showAbbreviationSuggestions = true,
          showExpandedAbbreviation = "always",
          showSuggestionsAsSnippets = true,
        },
      })

      -- Lua LSP setup (Neovim runtime aware unless a project provides its own .luarc.json)
      vim.lsp.config("lua_ls", {
        capabilities = capabilities,
        on_init = function(client)
          if client.workspace_folders then
            local path = client.workspace_folders[1].name
            if
              path ~= vim.fn.stdpath("config")
              and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
            then
              return
            end
          end

          client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
            runtime = {
              version = "LuaJIT",
              path = {
                "lua/?.lua",
                "lua/?/init.lua",
              },
            },
            workspace = {
              checkThirdParty = false,
              library = {
                vim.env.VIMRUNTIME,
              },
            },
          })
        end,
        settings = {
          Lua = {
            diagnostics = {
              globals = { "vim" },
            },
            telemetry = {
              enable = false,
            },
          },
        },
      })

      -- Tailwind CSS setup (enables IntelliSense inside cva, cn, clsx, etc.)
      vim.lsp.config("tailwindcss", {
        capabilities = capabilities,
        settings = {
          tailwindCSS = {
            classFunctions = { "cva", "cx", "cn", "clsx" },
            experimental = {
              classRegex = {
                { "cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
                { "cx\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
                { "cn\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
              },
            },
          },
        },
      })

      -- Biome setup (detects biome.json, package.json, or git root)
      vim.lsp.config("biome", {
        root_markers = { "biome.json", "biome.jsonc", "package.json", ".git" },
        capabilities = capabilities,
      })

      -- High-performance native TypeScript/JavaScript LSP: tsc (TypeScript 7+ Go-based native compiler via Mason)
      table.insert(servers, "tsc")

      -- High-performance Python LSP: ty (Astral's Rust-based type checker & LSP via Mason)
      vim.lsp.config("ty", {
        cmd = { "ty", "server" },
        filetypes = { "python" },
        root_markers = {
          "ty.toml",
          "pyproject.toml",
          "setup.py",
          "setup.cfg",
          "requirements.txt",
          "Pipfile",
          ".git",
        },
        capabilities = capabilities,
      })
      table.insert(servers, "ty")

      -- Only include gopls if go is installed on system to avoid errors
      if vim.fn.executable("go") == 1 then
        vim.lsp.config("gopls", {
          capabilities = capabilities,
          settings = {
            gopls = {
              completeUnimported = true,
              usePlaceholders = false,
              staticcheck = false,
              analyses = {
                unusedparams = true,
              },
            },
          },
        })
        table.insert(servers, "gopls")
      end

      -- Configure global capabilities
      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      -- Enable configured high-performance language servers immediately
      vim.lsp.enable(servers)

      -- Disable slower default servers to prevent duplicate attachments
      vim.lsp.enable({ "ts_ls", "pyright", "basedpyright" }, false)

      -- Handle workspace/diagnostic/refresh so cross-file pull diagnostics (e.g. tsc) update immediately
      vim.lsp.handlers["workspace/diagnostic/refresh"] = function(_, _, ctx)
        local client = vim.lsp.get_client_by_id(ctx.client_id)
        if not client then
          return vim.NIL
        end
        for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_loaded(bufnr) and vim.lsp.buf_is_attached(bufnr, ctx.client_id) then
            pcall(vim.lsp.util._refresh, "textDocument/diagnostic", {
              bufnr = bufnr,
              client_id = ctx.client_id,
            })
          end
        end
        return vim.NIL
      end

      -- Ensure pull diagnostics re-sync on buffer switch, save, or leaving insert mode
      vim.api.nvim_create_autocmd({ "BufEnter", "InsertLeave", "BufWritePost" }, {
        group = vim.api.nvim_create_augroup("UserPullDiagnosticRefresh", { clear = true }),
        callback = function(ev)
          if vim.api.nvim_buf_is_valid(ev.buf) and vim.bo[ev.buf].buftype == "" then
            pcall(vim.lsp.util._refresh, "textDocument/diagnostic", { bufnr = ev.buf })
          end
        end,
      })

      -- Defer Mason setup so it never slows down initial file opening or LSP attachment
      vim.defer_fn(function()
        require("mason").setup({
          ui = {
            border = "rounded",
            icons = {
              package_installed = "✓",
              package_pending = "➜",
              package_uninstalled = "✗",
            },
          },
        })
        local has_npm = vim.fn.executable("npm") == 1
        local has_python = vim.fn.executable("python3") == 1 or vim.fn.executable("python") == 1
        local npm_servers = {
          tailwindcss = true,
          emmet_language_server = true,
          html = true,
          cssls = true,
          biome = true,
          tsc = true,
        }
        require("mason-lspconfig").setup({
          ensure_installed = vim.tbl_filter(function(server)
            if npm_servers[server] then
              return has_npm
            elseif server == "ty" then
              return has_python
            end
            return true
          end, servers),
          automatic_installation = false,
          automatic_enable = false,
        })
      end, 1500)

      -- Distraction-free diagnostics: no noisy inline virtual text
      vim.diagnostic.config({
        virtual_text = false,
        signs = true,
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        float = {
          border = "rounded",
          source = "always",
        },
      })
    end,
  },
}
