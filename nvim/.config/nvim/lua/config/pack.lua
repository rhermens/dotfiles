vim.pack.add({
    -- colorscheme
    'https://github.com/folke/tokyonight.nvim',

    -- lib - dev
    'https://github.com/nvim-lua/plenary.nvim',
    'https://github.com/folke/lazydev.nvim',
    'https://github.com/nvim-neotest/nvim-nio',

    -- tmux
    'https://github.com/vimpostor/vim-tpipeline',

    -- text-objects
    'https://github.com/chrisgrieser/nvim-spider',

    -- packs
    'https://github.com/folke/snacks.nvim',
    'https://github.com/nvim-mini/mini.nvim',

    -- dap
    'https://github.com/mfussenegger/nvim-dap',
    'https://github.com/leoluz/nvim-dap-go',
    'https://github.com/igorlfs/nvim-dap-view',

    -- git
    'https://github.com/lewis6991/gitsigns.nvim',
    'https://github.com/sindrets/diffview.nvim',

    -- http
    'https://github.com/mistweaverco/kulala.nvim',

    -- lint
    'https://github.com/mfussenegger/nvim-lint',

    -- lsp
    'https://github.com/neovim/nvim-lspconfig',
    'https://github.com/saghen/blink.lib',
    'https://github.com/stevearc/aerial.nvim',
    -- Track release tags so Blink can select the matching Rust binary.
    { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('1.*') },

    -- embedded
    'https://github.com/Aietes/esp32.nvim',

    -- markdown / notes
    'https://github.com/MeanderingProgrammer/render-markdown.nvim',
    'https://github.com/obsidian-nvim/obsidian.nvim',

    -- file explorer
    'https://github.com/stevearc/oil.nvim',

    -- test
    'https://github.com/nvim-neotest/neotest',
    'https://github.com/nvim-neotest/neotest-plenary',
    'https://github.com/nvim-neotest/neotest-jest',
    'https://github.com/fredrikaverpil/neotest-golang',

    -- treesitter
    'https://github.com/nvim-treesitter/nvim-treesitter',
    'https://github.com/nvim-treesitter/nvim-treesitter-textobjects',
})

vim.api.nvim_create_user_command('PackUpdate', function()
    vim.pack.update();
end, {})

vim.api.nvim_create_user_command('PackClean', function()
    local inactive = vim.iter(vim.pack.get())
        :filter(function(x) return not x.active end)
        :map(function(x) return x.spec.name end)
        :totable()
    vim.pack.del(inactive)
end, {})
