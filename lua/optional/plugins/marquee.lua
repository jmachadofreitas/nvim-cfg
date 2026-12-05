-- Better UX around native marks.
-- https://github.com/jmachadofreitas/marquee.nvim
local M = {}

function M.setup()
  vim.pack.add { gh 'jmachadofreitas/marquee.nvim' }

  -- Plugin development: comment out the `vim.pack.add` above and uncomment
  -- the block below to load the local checkout instead.
  -- local path = vim.fn.expand '~/Code/Portfolio/marquee.nvim'
  -- if vim.fn.isdirectory(path) == 0 then
  --   vim.notify(('marquee plugin path not found: %s'):format(path), vim.log.levels.WARN)
  --   return
  -- end
  -- vim.opt.rtp:prepend(path)
  -- vim.cmd 'runtime plugin/marquee.lua'

  require('marquee').setup {
    telescope = true,
    which_key = true,
  }
end

return M
