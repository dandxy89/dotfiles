vim.bo.commentstring = '\\ %s'
vim.keymap.set('n', '<Leader>mr', function()
  local cmd = 'highs --solution_file /dev/stdout ' .. vim.fn.shellescape(vim.fn.expand('%:p'))
  vim.cmd('botright 15split')
  vim.api.nvim_cmd({ cmd = 'terminal', args = { cmd }, magic = { file = false, bar = false } }, {})
end, { buffer = 0, desc = 'Solve with HiGHS' })
