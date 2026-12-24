--- LSP configurations originate from: https://github.com/neovim/nvim-lspconfig/tree/master/lsp

return {
    cmd = { 'ruff', 'server' },
    filetypes = { 'python' },
    root_markers = { 'pyproject.toml', 'ruff.toml', '.ruff.toml', '.git' },

    -- init_options = {
    settings = {
        lint = {
            select = { "E" },
            ignore = { "E501" },
        },
    },
}
