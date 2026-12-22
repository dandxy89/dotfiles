if vim.fn.has('nvim-0.13') == 0 then
  vim.notify('Neovim 0.13+ (nightly) required', vim.log.levels.ERROR)
  return
end

vim.loader.enable()

vim.keymap.set('', '<Space>', '<Nop>', { silent = true })
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Grammar lives in dandxy89/treesitter-lp; bump `revision` then run :TSUpdate lp
vim.api.nvim_create_autocmd('User', {
  group = vim.api.nvim_create_augroup('custom_ts_parsers', { clear = true }),
  pattern = 'TSUpdate',
  callback = function()
    require('nvim-treesitter.parsers').lp = {
      tier = 3,
      install_info = {
        url = 'https://github.com/dandxy89/treesitter-lp',
        revision = '7b212e7c585fc4208d0371d4338afd1f8fb61ef1',
        queries = 'queries',
      },
    }
  end,
})

require('core.opts')
require('plugins')
require('core.autocmds')
require('core.keys')
require('statusline')

-- LSP setup waits for the first paint; vim.lsp.enable() then attaches to buffers that are already open
vim.api.nvim_create_autocmd('VimEnter', {
  group = vim.api.nvim_create_augroup('custom_lsp_setup', { clear = true }),
  once = true,
  callback = vim.schedule_wrap(function()
    require('core.lsp')
  end),
})
