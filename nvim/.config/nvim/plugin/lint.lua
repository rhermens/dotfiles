local lint = require('lint')

lint.linters_by_ft = {
    nix = { 'statix', 'deadnix' },
}

local lint_group = vim.api.nvim_create_augroup('NvimLint', { clear = true })

vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
    group = lint_group,
    callback = function()
        lint.try_lint()
    end,
})
