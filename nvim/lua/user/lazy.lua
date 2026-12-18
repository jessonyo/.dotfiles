-- lazy.nvim plugin spec

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    {
        "nvim-telescope/telescope.nvim",
        version = "^0.2.0",
        dependencies = { "nvim-lua/plenary.nvim" },
    },

    {
        "rose-pine/neovim",
        name = "rose-pine",
        config = function()
            vim.cmd("colorscheme rose-pine")
            vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
            vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
        end,
    },

    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
    },
    { "nvim-treesitter/playground", lazy = true },
    {
        "theprimeagen/harpoon",
        branch = "harpoon2",
        dependencies = { "nvim-lua/plenary.nvim" },
    },
    { "mbbill/undotree" },
    { "tpope/vim-fugitive" },

    { "neovim/nvim-lspconfig" },
    {
        "mrjones2014/codesettings.nvim",
        -- Only its settings loader is used; these hooks would also reconfigure jsonls and lua_ls.
        opts = { jsonls_integration = false, lua_ls_integration = false },
    },
    {
        "hrsh7th/nvim-cmp",
        version = "*",
        dependencies = {
            "hrsh7th/cmp-cmdline",
            "hrsh7th/cmp-nvim-lsp",
        },
    },
    {
        "williamboman/mason.nvim",
        version = ">=2.0.0",
    },
    {
        "williamboman/mason-lspconfig.nvim",
        dependencies = {
            "williamboman/mason.nvim",
            "neovim/nvim-lspconfig",
        },
    },

    { "nvim-lualine/lualine.nvim" },
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = { current_line_blame = true },
        keys = {
            { "<leader>gb", "<cmd>Gitsigns blame_line<cr>", desc = "Blame line" },
            { "<leader>gB", "<cmd>Gitsigns blame<cr>", desc = "Blame file" },
        },
    },
    { "pmizio/typescript-tools.nvim" },
})
