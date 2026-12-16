-- Reserve a space in the gutter
vim.opt.signcolumn = 'yes'

-- Show each diagnostic's message at the end of its line. Since Neovim 0.11 the
-- default only marks the line with a sign and an underline.
vim.diagnostic.config({ virtual_text = true })

local cmp_lsp = require("cmp_nvim_lsp")

local capabilities = vim.tbl_deep_extend("force", {}, vim.lsp.protocol.make_client_capabilities(), cmp_lsp.default_capabilities())

require('mason').setup({
    -- Prefer tools already on PATH (e.g. a project/env specific version pinned ruff) over
    -- mason's own copies.
    PATH = "append",
    ui = {
        border = "rounded",
    },
})

require('mason-lspconfig').setup({
    ensure_installed = { 'lua_ls', 'rust_analyzer', 'ts_ls', 'pyright', 'ruff' },
})

-- This is where you enable features that only work
-- if there is a language server active in the file
vim.api.nvim_create_autocmd('LspAttach', {
    desc = 'LSP actions',
    callback = function(event)
        local opts = {buffer = event.buf}

        vim.keymap.set('n', 'K', '<cmd>lua vim.lsp.buf.hover()<cr>', opts)
        vim.keymap.set('n', '<leader>ge', '<cmd>lua vim.diagnostic.open_float()<cr>', opts)
        vim.keymap.set('n', 'gd', '<cmd>lua vim.lsp.buf.definition()<cr>', opts)
        vim.keymap.set('n', 'gD', '<cmd>lua vim.lsp.buf.declaration()<cr>', opts)
        vim.keymap.set('n', 'gi', '<cmd>lua vim.lsp.buf.implementation()<cr>', opts)
        vim.keymap.set('n', 'go', '<cmd>lua vim.lsp.buf.type_definition()<cr>', opts)
        vim.keymap.set('n', 'gr', '<cmd>lua vim.lsp.buf.references()<cr>', opts)
        vim.keymap.set('n', 'gs', '<cmd>lua vim.lsp.buf.signature_help()<cr>', opts)
        vim.keymap.set('n', '<F2>', '<cmd>lua vim.lsp.buf.rename()<cr>', opts)
        vim.keymap.set({'n', 'x'}, '<F3>', '<cmd>lua vim.lsp.buf.format({async = true})<cr>', opts)
        vim.keymap.set('n', '<F4>', '<cmd>lua vim.lsp.buf.code_action()<cr>', opts)

        -- Inlay hints: show inferred types (e.g. `x: i32`) inline, like VS Code.
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client:supports_method('textDocument/inlayHint') then
            vim.lsp.inlay_hint.enable(true, {bufnr = event.buf})
            vim.keymap.set('n', '<leader>ih', function()
                vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({bufnr = event.buf}), {bufnr = event.buf})
            end, {buffer = event.buf, desc = 'Toggle inlay hints'})
        end
    end,
})

-- rust-analyzer answers the first inlay-hint request with nothing while it is still
-- indexing the project, and Neovim doesn't ask again. When a server finishes a progress
-- task (e.g. "Indexing"), re-request hints for its buffers that still have none.
vim.api.nvim_create_autocmd('LspProgress', {
    pattern = 'end',
    desc = 'Refresh empty inlay hints after LSP finishes loading',
    callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if not client then return end
        for bufnr in pairs(client.attached_buffers) do
            if vim.api.nvim_buf_is_loaded(bufnr)
                and vim.lsp.inlay_hint.is_enabled({bufnr = bufnr})
                and #vim.lsp.inlay_hint.get({bufnr = bufnr}) == 0 then
                vim.lsp.inlay_hint.enable(false, {bufnr = bufnr})
                vim.lsp.inlay_hint.enable(true, {bufnr = bufnr})
            end
        end
    end,
})

vim.lsp.config('lua_ls', {
    capabilities = capabilities,
    settings = {
        Lua = {
            diagnostics = { globals = { "vim" } },
        }
    }
})

local rust_default_root_dir = vim.lsp.config.rust_analyzer.root_dir

vim.lsp.config('rust_analyzer', {
    capabilities = capabilities,
    root_dir = function(bufnr, on_dir)
        if vim.fn.executable('cargo') == 1 then
            return rust_default_root_dir(bufnr, on_dir)
        end
        -- lspconfig starts nothing without cargo, even for a project that another tool builds.
        local root = vim.fs.root(vim.api.nvim_buf_get_name(bufnr), { 'rust-project.json', '.git' })
        if root then
            on_dir(root)
        end
    end,
    cmd = function(dispatchers, config)
        local root = config.root_dir
        require('codesettings')
            .loader()
            :root_dir(root)
            :loader_extensions({ require('codesettings.extensions.vscode')({ root = root }) })
            -- `config` is reused when the client restarts. Appending, the default, would
            -- then duplicate every list an earlier start loaded, such as a command's arguments.
            :merge_lists('replace')
            :with_local_settings(config.name, config)
        local overrides = vim.fn.stdpath('data') .. '/rust-analyzer.local.lua'
        if vim.fn.filereadable(overrides) == 1 then
            dofile(overrides)(config)
        end
        local server = vim.tbl_get(config.settings, 'rust-analyzer', 'server', 'path') or 'rust-analyzer'
        return vim.lsp.rpc.start({ server }, dispatchers, { cwd = root })
    end,
})

vim.lsp.config('ts_ls', {
    capabilities = capabilities,
    on_attach = function(client, bufnr)
        if client.server_capabilities.documentFormattingProvider then
            vim.api.nvim_create_autocmd("BufWritePre", {
                group = vim.api.nvim_create_augroup("Format", { clear = true }),
                buffer = bufnr,
                callback = function() vim.lsp.buf.format({ async = true }) end
            })
        end
    end,
})

vim.lsp.config('pyright', {
    capabilities = capabilities,
})

vim.lsp.config('ruff', {
    capabilities = capabilities,
})

vim.lsp.enable('lua_ls', true)
vim.lsp.enable('rust_analyzer', true)
vim.lsp.enable('ts_ls', true)
vim.lsp.enable('pyright', true)
vim.lsp.enable('ruff', true)

local cmp = require('cmp')

cmp.setup({
    sources = {
        { name = 'nvim_lsp' },
    },
    mapping = cmp.mapping.preset.insert({
        ['<C-p>'] = cmp.mapping.select_prev_item({behavior = 'select'}),
        ['<C-n>'] = cmp.mapping.select_next_item({behavior = 'select'}),
        ['<CR>'] = cmp.mapping.confirm({select = false}),
        ['<C-Space>'] = cmp.mapping.complete(),
        ['<C-u>'] = cmp.mapping.scroll_docs(-4),
        ['<C-d>'] = cmp.mapping.scroll_docs(4),
    }),
})
