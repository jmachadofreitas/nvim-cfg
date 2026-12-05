local M = {}

local defaults = {
  patterns = { '*.c', '*.h', '*.cc', '*.hh', '*.cpp', '*.hpp', '*.cxx', '*.hxx' },
  pair_exts = {
    c = 'h',
    h = 'c',
    cc = 'hh',
    hh = 'cc',
    cpp = 'hpp',
    hpp = 'cpp',
    cxx = 'hxx',
    hxx = 'cxx',
  },
  auto_open = true,
  max_windows = 2,
  augroup = 'cfg-c-pair',
}

M.config = vim.deepcopy(defaults)

---@param path string
---@return string?
function M.paired_file(path)
  local ext = vim.fn.fnamemodify(path, ':e')
  local pair_ext = M.config.pair_exts[ext]
  if not pair_ext then return nil end

  local root = vim.fn.fnamemodify(path, ':r')
  local candidate = root .. '.' .. pair_ext
  return vim.uv.fs_stat(candidate) and candidate or nil
end

---@param path string
---@return integer?
function M.find_window_with_buffer(path)
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.api.nvim_buf_get_name(buf) == path then return win end
  end
end

---@return string?, string?
function M.current_target()
  local current = vim.api.nvim_buf_get_name(0)
  if current == '' then
    vim.notify('Current buffer has no file path.', vim.log.levels.WARN)
    return nil, nil
  end

  local pair = M.paired_file(current)
  if not pair then
    vim.notify('No matching C/C++ header or source file found.', vim.log.levels.INFO)
    return nil, nil
  end

  return current, pair
end

function M.split_pair()
  local _, pair = M.current_target()
  if not pair then return end

  local pair_win = M.find_window_with_buffer(pair)
  if pair_win then
    vim.api.nvim_set_current_win(pair_win)
    return
  end

  local wins = vim.api.nvim_tabpage_list_wins(0)
  if #wins == 1 then
    vim.cmd.vsplit(vim.fn.fnameescape(pair))
    return
  end

  if #wins == M.config.max_windows then
    local current_win = vim.api.nvim_get_current_win()
    local other_win = wins[1] == current_win and wins[2] or wins[1]
    vim.api.nvim_set_current_win(other_win)
    vim.cmd.edit(vim.fn.fnameescape(pair))
    return
  end

  vim.notify('C pair split only manages up to two windows in the current tab.', vim.log.levels.WARN)
end

function M.toggle_pair()
  local _, pair = M.current_target()
  if not pair then return end

  local pair_win = M.find_window_with_buffer(pair)
  if pair_win then
    vim.api.nvim_set_current_win(pair_win)
    return
  end

  vim.cmd.edit(vim.fn.fnameescape(pair))
end

function M.setup_commands()
  vim.api.nvim_create_user_command('CSplitPair', M.split_pair, {
    desc = 'Open the matching C/C++ header or source file in a side window',
  })

  vim.api.nvim_create_user_command('CTogglePair', M.toggle_pair, {
    desc = 'Jump to or replace the current buffer with the matching C/C++ pair',
  })
end

function M.setup_autocmds()
  if not M.config.auto_open then return end

  vim.api.nvim_create_autocmd('BufEnter', {
    group = vim.api.nvim_create_augroup(M.config.augroup, { clear = true }),
    pattern = M.config.patterns,
    callback = function(args)
      if vim.b[args.buf].c_pair_opened then return end
      if #vim.api.nvim_tabpage_list_wins(0) ~= 1 then return end

      local pair = M.paired_file(vim.api.nvim_buf_get_name(args.buf))
      if not pair then return end

      vim.b[args.buf].c_pair_opened = true
      vim.schedule(function()
        if vim.api.nvim_get_current_buf() ~= args.buf or #vim.api.nvim_tabpage_list_wins(0) ~= 1 then return end
        M.split_pair()
      end)
    end,
  })
end

---@param opts? table
function M.setup(opts)
  M.config = vim.tbl_deep_extend('force', vim.deepcopy(defaults), opts or {})
  M.setup_commands()
  M.setup_autocmds()
end

return M
