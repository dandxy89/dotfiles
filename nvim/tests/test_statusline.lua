-- A literal % in a file name or LSP progress must survive the statusline's second parse; inactive windows show only the name.
local statusline = require('statusline')
vim.o.columns = 120
vim.api.nvim_buf_set_name(0, '100%full.lua')
statusline.progress = '50%: Indexing'

vim.g.actual_curwin = tostring(vim.api.nvim_get_current_win())
local active = statusline.render()
assert(active:find('100%%full.lua', 1, true), active)
assert(active:find('50%%: Indexing', 1, true), active)

vim.g.actual_curwin = '-1'
local inactive = statusline.render()
assert(inactive:find('^%%#StatusLineNC#') and not inactive:find('Indexing', 1, true), inactive)

print('ok')
