require("lualine").setup({
    sections = {
        lualine_x = {
            { "lsp_status", icons_enabled = false },
            "encoding",
            "fileformat",
            "filetype",
        },
    },
})
