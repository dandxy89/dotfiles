local map = vim.keymap.set

map('n', '<Leader>w', function()
  local ok, err = pcall(vim.cmd.write)
  vim.notify(ok and 'File saved' or tostring(err), ok and vim.log.levels.INFO or vim.log.levels.ERROR)
end, { desc = 'Save file' })
-- <Tab> left alone: it is <C-i> (jump forward) in most terminals; use ]b / [b for buffers
map('n', '<Leader>sr', '<cmd>vs<CR>', { desc = 'Split right' })
map('n', '<Leader>=', '<cmd>vertical resize +10<CR>', { desc = 'Resize wider' })
map('n', '<Leader>-', '<cmd>vertical resize -10<CR>', { desc = 'Resize thinner' })
map('n', '<Leader>rh', '<cmd>nohl<CR>', { desc = 'Remove highlight' })
map('n', '<F9>', '<cmd>!uv run %:S<CR>', { desc = 'Run Python (uv)' })
map('n', '<Leader>va', 'ggVG', { desc = 'Select all' })
map('n', 'x', '"_x', { desc = 'Delete char (no register)' })
map('n', 'dd', function()
  return vim.api.nvim_get_current_line():match('^%s*$') and '"_dd' or 'dd'
end, { expr = true, desc = 'Smart delete line' })
map('n', '<Leader>fn', '<cmd>enew<CR>', { desc = 'New file' })
map('n', '<Leader>e', '<cmd>edit .<CR>', { desc = 'Browse cwd (native dir)' })
map('n', '<Leader>ec', function()
  vim.cmd.tabnew(vim.fn.stdpath('config') .. '/init.lua')
end, { desc = 'Edit Config (init.lua)' })
-- vim.lsp.* wrapped in functions so these do not load the modules at startup
map('n', '<Leader>cn', function()
  vim.lsp.buf.rename()
end, { desc = 'Rename symbol' })
map('n', '<Leader>cl', function()
  vim.lsp.codelens.run()
end, { desc = 'Run codelens' })
map('n', '<Leader>cL', function()
  vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled())
end, { desc = 'Toggle codelens' })
map('n', '<Leader>fl', function()
  if vim.bo.filetype == 'json' or vim.bo.filetype == 'jsonc' then
    if vim.fn.executable('jq') ~= 1 then
      return vim.notify('jq not found on PATH', vim.log.levels.ERROR)
    end
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    vim.cmd('%!jq .')
    if vim.v.shell_error ~= 0 then
      vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
      vim.notify('jq formatting failed', vim.log.levels.ERROR)
    end
  else
    vim.lsp.buf.format()
  end
end, { desc = 'Format code' })
map('n', '<Leader>cb', function()
  local dir = vim.fn.stdpath('data') .. '/site/pack/core/opt/blink-cmp'
  if vim.fn.executable('cargo') ~= 1 then
    return vim.notify('cargo not found on PATH', vim.log.levels.ERROR)
  end
  vim.notify('blink.cmp: cargo build --release ...')
  vim.system({ 'cargo', 'build', '--release' }, { cwd = dir, text = true }, function(res)
    vim.schedule(function()
      if res.code ~= 0 then
        return vim.notify('blink.cmp build failed:\n' .. (res.stderr or ''), vim.log.levels.ERROR)
      end
      vim.notify('blink.cmp build done; restarting')
      vim.cmd.restart()
    end)
  end)
end, { desc = 'Rebuild blink.cmp (release) and restart' })
map('n', '<Leader>de', function()
  vim.diagnostic.open_float()
end, { desc = 'Open diagnostics float' })
map('n', '<BS>', '<C-o>', { desc = 'Jump back' })
map('n', ']q', '<cmd>cnext<CR>', { desc = 'Quickfix next' })
map('n', '[q', '<cmd>cprevious<CR>', { desc = 'Quickfix previous' })
map('n', '<Leader>n', '<cmd>messages<CR>', { desc = 'Message history' })

for key, pane in pairs({ h = 'L', j = 'D', k = 'U', l = 'R' }) do
  map('n', '<C-' .. key .. '>', function()
    local from = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(key)
    if from == vim.api.nvim_get_current_win() and vim.env.TMUX then
      vim.system({ 'tmux', 'select-pane', '-' .. pane })
    end
  end, { silent = true, desc = 'Window/tmux ' .. pane })
end

map('n', '<Leader>bd', function()
  if
    not pcall(vim.cmd --[[@as fun(cmd: string)]], 'bprevious | bdelete #')
  then
    vim.cmd.bdelete()
  end
end, { desc = 'Delete buffer' })
map('n', '<Leader><Tab>', '<C-^>', { desc = 'Toggle last buffer' })
map('n', '<Leader>ll', function()
  vim.cmd.match(string.format('Visual /%s/', vim.fn.escape(vim.fn.expand('<cword>'), '/\\.*[]~')))
end, { desc = 'Highlight word under cursor' })

local term = require('util.term')
map('n', '<Leader>.', function()
  term.toggle(vim.o.shell, 'bottom')
end, { desc = 'Terminal' })
map('n', '<Leader>k', function()
  term.toggle('kiro-cli chat --v3', 'right')
end, { desc = 'Kiro CLI' })
map('n', '<Leader>lg', function()
  term.toggle('lazygit', 'tab')
end, { desc = 'Lazygit' })
map('n', '<Leader>gf', function()
  term.toggle('lazygit -f ' .. vim.fn.shellescape(vim.fn.expand('%')), 'tab')
end, { desc = 'Git log file' })

-- :LpDiff            -> explore current file
-- :LpDiff other.lp   -> diff current file against other.lp
-- :LpDiff a.lp b.lp  -> diff a.lp against b.lp
vim.api.nvim_create_user_command('LpDiff', function(o)
  local files = o.fargs
  if #files < 2 then
    local cur = vim.fn.expand('%:p')
    if cur == '' then
      return vim.notify('LpDiff: no file in current buffer', vim.log.levels.ERROR)
    end
    table.insert(files, 1, cur)
  end
  term.toggle('lp_diff ' .. table.concat(vim.tbl_map(vim.fn.shellescape, files), ' '), 'tab')
end, { nargs = '*', complete = 'file', desc = 'lp_diff [FILE2] | FILE1 FILE2' })
map('n', '<Leader>me', vim.cmd.LpDiff, { desc = 'LP explore current file' })
map('n', '<Leader>md', function()
  vim.ui.input({ prompt = 'lp_diff against (blank = explore): ', completion = 'file' }, function(f)
    if f then
      vim.cmd.LpDiff({ args = f ~= '' and { f } or {} })
    end
  end)
end, { desc = 'LP diff/explore' })

map('x', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move line up' })
map('x', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move line down' })
map('n', '<M-k>', ':m .-2<CR>==', { desc = 'Move line up' })
map('n', '<M-j>', ':m .+1<CR>==', { desc = 'Move line down' })
map('x', '<Leader>r', '"hy:%s/<C-r>h//g<left><left>', { desc = 'Replace selection' })
map('x', '<Leader>R', function()
  vim.cmd('normal! "vy')
  local cmd = vim.fn.getreg('v')
  if vim.fn.confirm('Run: ' .. cmd, '&Yes\n&No', 2) == 1 then
    vim.cmd('new')
    vim.cmd('read !' .. cmd)
  end
end, { desc = 'Run selection as shell command' })
map('x', '<', '<gv', { desc = 'Indent left' })
map('x', '>', '>gv', { desc = 'Indent right' })

map('i', '<C-s>', '<Esc><cmd>w<CR>', { desc = 'Save file' })
map('i', '<Tab>', function()
  local col = vim.fn.col('.')
  return vim.api.nvim_get_current_line():sub(col, col):match('[%)%]}>"\'`]') and '<Right>' or '<Tab>'
end, { expr = true, desc = 'Tab, or step over closing bracket/quote' })

map('t', '<Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

for lhs, kind in pairs({ ['<Leader>tn'] = 'nearest', ['<Leader>T'] = 'file', ['<Leader>a'] = 'suite', ['<Leader>tl'] = 'last' }) do
  map('n', lhs, function()
    require('util.test').run(kind)
  end, { desc = 'Test ' .. kind })
end

map('n', '<Leader>qq', '<cmd>qa<CR>', { desc = 'Quit all' })
map('n', '<Leader>pu', '<cmd>packupdate<CR>', { desc = 'Update plugins' })
