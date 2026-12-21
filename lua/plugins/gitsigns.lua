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
    -- keymaps from the gitsigns README; move across files with <leader>hQ then ]q / [q
    on_attach = function(bufnr)
      local gitsigns = require 'gitsigns'
      local function map(mode, l, r, desc)
        vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
      end

      -- Navigation (in diff mode keep vim's own ]c / [c)
      map('n', ']c', function()
        if vim.wo.diff then
          vim.cmd.normal { vim.v.count1 .. ']c', bang = true }
        else
          gitsigns.nav_hunk 'next'
        end
      end, 'Next hunk')
      map('n', '[c', function()
        if vim.wo.diff then
          vim.cmd.normal { vim.v.count1 .. '[c', bang = true }
        else
          gitsigns.nav_hunk 'prev'
        end
      end, 'Prev hunk')

      -- Actions
      map('n', '<leader>hs', gitsigns.stage_hunk, '[H]unk [S]tage (toggles: unstages if staged)')
      map('n', '<leader>hr', gitsigns.reset_hunk, '[H]unk [R]eset (discard)')
      map('v', '<leader>hs', function() gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' } end,
        '[H]unk [S]tage selected lines')
      map('v', '<leader>hr', function() gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' } end,
        '[H]unk [R]eset selected lines')
      map('n', '<leader>hS', gitsigns.stage_buffer, '[H]unk: [S]tage whole file')
      map('n', '<leader>hR', gitsigns.reset_buffer, '[H]unk: [R]eset whole file')
      map('n', '<leader>hp', gitsigns.preview_hunk, '[H]unk [P]review (popup)')
      map('n', '<leader>hi', gitsigns.preview_hunk_inline, '[H]unk preview [I]nline')
      map('n', '<leader>hb', function() gitsigns.blame_line { full = true } end, '[H]unk: [B]lame line')
      map('n', '<leader>hd', gitsigns.diffthis, '[H]unk: [D]iff against index')
      map('n', '<leader>hD', function() gitsigns.diffthis '~' end, '[H]unk: [D]iff against last commit')
      map('n', '<leader>hQ', function() gitsigns.setqflist 'all' end, '[H]unk: all repo hunks to [Q]uickfix')
      map('n', '<leader>hq', gitsigns.setqflist, '[H]unk: file hunks to [Q]uickfix')

      -- Toggles
      map('n', '<leader>tb', gitsigns.toggle_current_line_blame, '[T]oggle line [B]lame')
      map('n', '<leader>tw', gitsigns.toggle_word_diff, '[T]oggle [W]ord diff')

      -- Text object
      map({ 'o', 'x' }, 'ih', gitsigns.select_hunk, '[I]nner [H]unk')
    end,
  },
}
