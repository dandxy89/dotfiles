local python_paths = {} ---@type table<string, string|false> cached `uv python find` per root directory
local root_markers = { 'pyrightconfig.json', 'pyproject.toml', 'setup.py', 'setup.cfg', 'requirements.txt', 'Pipfile', '.git' }

---@type vim.lsp.Config
return {
  cmd = { 'basedpyright-langserver', '--stdio' },
  filetypes = { 'python' },
  -- Look the interpreter up before starting, without blocking the first Python buffer
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, root_markers)
    local cwd = root or vim.fn.getcwd()
    if python_paths[cwd] ~= nil or vim.fn.executable('uv') == 0 then
      return on_dir(root)
    end
    vim.system({ 'uv', 'python', 'find' }, { cwd = cwd, text = true }, function(res)
      python_paths[cwd] = res.code == 0 and vim.trim(res.stdout or '') or false
      on_dir(root)
    end)
  end,
  before_init = function(_, config)
    local python = python_paths[config.root_dir or vim.fn.getcwd()]
    if python then
      -- mutate in place: the client captured this table already, so replacing it has no effect
      config.settings.python = { pythonPath = python }
    end
  end,
  settings = {
    basedpyright = {
      analysis = {
        autoSearchPaths = true,
        autoImportCompletions = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = 'openFilesOnly',
        -- ponytail: ty owns type diagnostics; basedpyright is hover/completion/rename/inlay only
        typeCheckingMode = 'off',
        inlayHints = {
          variableTypes = true,
          callArgumentNames = true,
          functionReturnTypes = true,
          genericTypes = false,
        },
      },
    },
  },
}
