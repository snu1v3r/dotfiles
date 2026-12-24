--- LSP configurations originate from: https://github.com/neovim/nvim-lspconfig/tree/master/lsp

return {
    filetypes = { "lua" },
    cmd = { 'lua-language-server' },
    -- 	-- capabilities = {},
    settings = {
        Lua = {
            -- 			-- completion = {
            -- 			--   callSnippet = 'Replace',
            -- 			-- },
            -- 			-- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
            -- 			-- diagnostics = { disable = { 'missing-fields' } },
            diagnostics = { disable = { "missing-fields" }, globals = { "vim" } },
        },
    },
}
