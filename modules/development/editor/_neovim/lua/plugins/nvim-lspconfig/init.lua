---@type LazySpec
return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = { "saghen/blink.cmp" },
  config = function()
    vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

    -- Let vp resolve the local toolchain from each LSP root, even when Neovim starts elsewhere.
    local function vp_cmd(tool)
      return function(dispatchers, config)
        return vim.lsp.rpc.start({ "vp", tool, "--lsp" }, dispatchers, { cwd = config.root_dir })
      end
    end
    vim.lsp.config("oxlint", { cmd = vp_cmd("lint") })
    vim.lsp.config("oxfmt", { cmd = vp_cmd("fmt") })

    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("lsp_on_attach", { clear = true }),
      callback = function(event)
        local client = assert(vim.lsp.get_client_by_id(event.data.client_id))
        require("plugins.nvim-lspconfig.on_attach")(client, event.buf)
      end,
    })
    vim.lsp.enable({
      "bashls",
      "clangd",
      "lua_ls",
      "luau_lsp",
      "nixd",
      "oxlint",
      "oxfmt",
      "package_version_server",
      "ruff",
      "stylua",
      "tsrs",
      "ty",
    })
  end,
}
