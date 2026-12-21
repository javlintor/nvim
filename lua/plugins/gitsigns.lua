return { -- Adds git related signs to the gutter, as well as utilities for managing changes
  'lewis6991/gitsigns.nvim',
  opts = {
    signs = {
      add = { text = '+' },
      change = { text = '~' },
      delete = { text = '_' },
      topdelete = { text = '‾' },
      changedelete = { text = '~' },
    },
    on_attach = function(buf)
      local gs = require 'gitsigns'
      local map = function(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
      end
      -- move between hunks
      map('n', ']h', function() gs.nav_hunk 'next' end, 'Next hunk')
      map('n', '[h', function() gs.nav_hunk 'prev' end, 'Prev hunk')
      -- stage / reset
      map('n', '<leader>hs', gs.stage_hunk, '[H]unk [S]tage (toggles: unstages if staged)')
      map('v', '<leader>hs', function() gs.stage_hunk { vim.fn.line '.', vim.fn.line 'v' } end, '[H]unk [S]tage selected lines')
      map('n', '<leader>hS', gs.stage_buffer, '[H]unk: [S]tage whole file')
      map('n', '<leader>hr', gs.reset_hunk, '[H]unk [R]eset (discard)')
      map('n', '<leader>hR', gs.reset_buffer, '[H]unk: [R]eset whole file')
      -- inspect
      map('n', '<leader>hp', gs.preview_hunk_inline, '[H]unk [P]review')
      map('n', '<leader>hd', gs.diffthis, '[H]unk: [D]iff against index')
      map('n', '<leader>hq', gs.setqflist, '[H]unk: all hunks to [Q]uickfix')
    end,
  },
}
