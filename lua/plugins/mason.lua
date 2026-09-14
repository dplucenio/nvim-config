return {
  {
    "mason-org/mason-lspconfig.nvim",
    version = "*",
    dependencies = {
      { "mason-org/mason.nvim", version = "*", opts = {} },
      "neovim/nvim-lspconfig",
    },
    opts = {
      -- Install the existing servers; SimKit is installed separately.
      ensure_installed = {
        "clangd",
        "neocmake",
        "gopls",
        "lua_ls",
        "jsonls",
        "yamlls",
        "pylsp",
        "marksman",
        "terraformls",
        "rust_analyzer",
        "vtsls",
        "kotlin_lsp",
        "jdtls",
      },
      -- Keep startup in lsp.lua and Java's nvim-jdtls filetype configuration.
      automatic_enable = false,
    },
  },
}
