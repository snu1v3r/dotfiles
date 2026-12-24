--- LSP configurations originate from: https://github.com/neovim/nvim-lspconfig/tree/master/lsp
return {
    cmd = { 'bash-language-server', 'start' },
    filetypes = { "bash", "sh", "zsh" },
    ---@type lspconfig.settings.bashls
    settings = {
        bashIde = {
            -- Glob pattern for finding and parsing shell script files in the workspace.
            -- Used by the background analysis features across files.

            -- Prevent recursive scanning which will cause issues when opening a file
            -- directly in the home directory (e.g. ~/foo.sh).
            --
            -- Default upstream pattern is "**/*@(.sh|.inc|.bash|.command)".
            globPattern = vim.env.GLOB_PATTERN or '*@(.sh|.inc|.bash|.command)',
        },
    },
    root_markers = { '.git' },
}
