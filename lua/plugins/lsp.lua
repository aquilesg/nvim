local is_mac = require("config.platform").is_mac

local ensure_installed_local = {
  "bash-language-server",
  "buf",
  "clangd",
  "docker-compose-language-service",
  "dockerfile-language-server",
  "doctoc",
  "gopls",
  "gofumpt",
  "google-java-format",
  "graphql-language-service-cli",
  "harper-ls",
  "html-lsp",
  "jedi-language-server",
  "jdtls",
  "kotlin-language-server",
  "ktlint",
  "jq",
  "js-debug-adapter",
  "json-lsp",
  "lua-language-server",
  "markdownlint",
  "marksman",
  "prettier",
  "proselint",
  "ruff",
  "shellcheck",
  "shfmt",
  "sqlfluff",
  "taplo",
  "xmlformatter",
  "terraform-ls",
  "tflint",
  "stylua",
  "swiftformat",
  "sqlls",
  "typescript-language-server",
  "yaml-language-server",
  "yamlfmt",
}

local function on_attach(_, _)
  local map = vim.keymap.set
  map("n", "K", "<cmd> Lspsaga hover_doc <CR>", { desc = "Show hover doc" })
  map("n", "gr", "<cmd> Lspsaga finder <CR>", { desc = "Find references" })
  map("n", "gR", "<cmd> Lspsaga rename <CR>", { desc = "Lsp outline" })
  map(
    "n",
    "gd",
    "<cmd> Lspsaga goto_definition <CR>",
    { desc = "Go to definition" }
  )
  map(
    "n",
    "<leader>pd",
    "<cmd> Lspsaga peek_definition <CR>",
    { desc = "Peek definition" }
  )
  map(
    "n",
    "<leader>pD",
    "<cmd> Lspsaga peek_type_definition <CR>",
    { desc = "Peek type definition" }
  )
  map(
    "n",
    "<leader>ca",
    "<cmd> Lspsaga code_action <CR>",
    { desc = "Show code actions" }
  )
end

vim.api.nvim_create_user_command("MasonInstallAll", function()
  local registry = require "mason-registry"
  for _, pkg in ipairs(ensure_installed_local) do
    if not registry.is_installed(pkg) then
      vim.cmd("MasonInstall " .. pkg)
    end
  end
end, {})

-- Infrastructure as Code file detection
local autocmd = vim.api.nvim_create_autocmd

local terraform_group =
  vim.api.nvim_create_augroup("TerraformDetect", { clear = true })
local ansible_group =
  vim.api.nvim_create_augroup("AnsibleDetect", { clear = true })

-- Octo review buffers are named like `octo://.../file/path/main.tf`, which
-- matches the `*.tf` patterns below. Skip them so terraform-ls doesn't attach.
local function is_octo_buffer()
  return vim.startswith(vim.api.nvim_buf_get_name(0), "octo://")
end

-- Diffview's index buffers are writable, so they have an empty `buftype` and
-- slip past Neovim's own guard against attaching LSP to non-file buffers.
-- Nothing under `diffview://` is a real file on disk.
local function is_diffview_buffer(bufnr)
  return vim.startswith(vim.api.nvim_buf_get_name(bufnr), "diffview://")
end

autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("DiffviewNoLsp", { clear = true }),
  callback = function(args)
    if not is_diffview_buffer(args.buf) then
      return
    end
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(args.buf) then
        vim.lsp.buf_detach_client(args.buf, args.data.client_id)
      end
    end)
  end,
})

-- Terraform related files
autocmd({ "BufRead", "BufNewFile" }, {
  pattern = {
    "*.tf",
    "*.tfvars",
    "*.tfvars.json",
  },
  group = terraform_group,
  callback = function()
    if is_octo_buffer() then
      return
    end
    vim.bo.filetype = "terraform"
  end,
})

autocmd({ "BufRead", "BufNewFile" }, {
  pattern = {
    "*.hcl",
    ".terraformrc",
    "terraform.rc",
  },
  group = terraform_group,
  callback = function()
    if is_octo_buffer() then
      return
    end
    vim.bo.filetype = "hcl"
  end,
})

autocmd({ "BufRead", "BufNewFile" }, {
  pattern = {
    "*.tfstate",
    "*.tfstate.backup",
    "*.tfplan",
  },
  group = terraform_group,
  callback = function()
    if is_octo_buffer() then
      return
    end
    vim.bo.filetype = "json"
  end,
})

-- Ansible related files
autocmd({ "BufRead", "BufNewFile" }, {
  pattern = {
    "*.yaml.ansible",
    "**/playbooks/**/*.yaml",
    "*/roles/*.yaml",
    "*/inventory/*.yaml",
  },
  group = ansible_group,
  callback = function()
    vim.bo.filetype = "yaml.ansible"
  end,
})

return {
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      { "neovim/nvim-lspconfig" },
    },
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
    config = function()
      local opts = {
        on_attach = on_attach,
      }

      require("mason-lspconfig").setup()
      vim.lsp.config("*", opts)
      vim.lsp.config("yamlls", {
        settings = {
          yaml = {
            schemaStore = {
              url = "https://platform-api.us-east-1.uat.grnds.com/api/json/catalog.json",
              enable = os.getenv "AWS_USERNAME" ~= nil,
            },
          },
        },
      })
      vim.lsp.config("dockerls", {
        on_attach = function(client, bufnr)
          client.server_capabilities.documentFormattingProvider = false
          on_attach(client, bufnr)
        end,
      })
      vim.lsp.config("marksman", {
        on_attach = function(client, bufnr)
          on_attach(client, bufnr)
        end,
      })
      -- `xcrun` is macOS-only and runs synchronously here, so keep it off the
      -- startup path elsewhere.
      if is_mac then
        vim.lsp.config("sourcekit", {
          cmd = { vim.trim(vim.fn.system { "xcrun", "-f", "sourcekit-lsp" }) },
        })
        vim.lsp.enable "sourcekit"
      end
    end,
  },
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      { path = "snacks.nvim", words = { "Snacks" } },
      { path = "lazy.nvim", words = { "LazyVim" } },
    },
  },
  {
    "nvimdev/lspsaga.nvim",
    event = "LspAttach",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    opts = {
      lightbulb = {
        sign = false,
      },
    },
  },
  {
    "scalameta/nvim-metals",
    ft = { "scala", "sbt" },
    opts = function()
      local metals_config = require("metals").bare_config()
      metals_config.init_options.statusBarProvider = "off"

      metals_config.on_attach = function()
        require("metals").setup_dap()
        require("dap").configurations.scala = {
          {
            type = "scala",
            request = "launch",
            name = "Run or Test Target",
            metals = {
              runType = "runOrTestFile",
            },
          },
          {
            type = "scala",
            request = "launch",
            name = "Test Target",
            metals = {
              runType = "testTarget",
            },
          },
          {
            type = "scala",
            request = "attach",
            name = "Attach to Localhost",
            hostName = "localhost",
            port = 5005,
            buildTarget = "root",
          },
        }
        on_attach()
      end
      return metals_config
    end,
    config = function(self, metals_config)
      local nvim_metals_group =
        vim.api.nvim_create_augroup("nvim-metals", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        pattern = self.ft,
        callback = function()
          require("metals").initialize_or_attach(metals_config)
        end,
        group = nvim_metals_group,
      })
    end,
  },
  {
    "rachartier/tiny-inline-diagnostic.nvim",
    event = "VeryLazy",
    priority = 1000,
    opts = {},
  },
}
