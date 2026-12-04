-- exit search
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
-- move around windows
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
-- center text after <C-d> or <C-u>
vim.keymap.set('n', '<C-d>', '<C-d>zz', { noremap = true, silent = true })
vim.keymap.set('n', '<C-u>', '<C-u>zz', { noremap = true, silent = true })
vim.keymap.set('n', 'G', 'Gzz', { noremap = true, silent = true })
-- source Session.vim
vim.keymap.set('n', '<leader>SS', '<cmd>source Session.vim<CR>',
  { noremap = true, silent = true, desc = '[S]ource [S]ession' })
-- smart delete buffer
vim.keymap.set('n', '<Space>bd', function()
  vim.api.nvim_command 'bp|sp|bn|bd'
end)

-- open diagnostics float
vim.keymap.set('n', '<leader>df', function()
  vim.diagnostic.open_float()
end, { noremap = true, silent = true })

-- copy absolute file path
vim.keymap.set('n', '<leader>cA', function()
  local filepath = vim.fn.expand '%:p' -- full file path
  vim.fn.setreg('+', filepath)         -- copy to system clipboard
  vim.notify('File path copied: ' .. filepath)
end, { desc = 'Yanked absolute file path' })

-- copy relative file path (from workspace root)
vim.keymap.set('n', '<leader>cP', function()
  local filepath = vim.fn.expand '%:.' -- %:. gets the path relative to cwd
  vim.fn.setreg('+', filepath)
  vim.notify('Relative path copied: ' .. filepath)
end, { desc = 'Yanked relative (to cwd) file path' })

vim.keymap.set('n', '<leader>cp', function()
  local filename = vim.fn.expand '%:t:r' -- %:t:r gets the filename without path and extension
  vim.fn.setreg('+', filename)
  vim.notify('File name copied: ' .. filename)
end, { desc = 'Yanked file name' })

-- '@path#L10-20' for the current visual selection
local function selection_reference()
  local start_line = vim.fn.line 'v'
  local end_line = vim.fn.line '.'
  if start_line > end_line then
    start_line, end_line = end_line, start_line
  end
  local range = start_line == end_line and ('#L' .. start_line) or ('#L' .. start_line .. '-' .. end_line)
  return '@' .. vim.fn.expand '%:.' .. range
end

-- copy file reference with selected line range (for AI agents)
vim.keymap.set('x', 'Y', function()
  local reference = selection_reference()
  vim.fn.setreg('+', reference)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<Esc>', true, false, true), 'n', false)
  vim.notify('Line reference copied: ' .. reference)
end, { desc = 'Yanked file reference with line range (for AI agents)' })

-- send selection reference + prompt to an AI agent running in another window of this tmux session
-- (window names come from dotfiles/tmux_ifco.sh and dotfiles/tmux_personal.sh)
local function send_to_agent(window, label)
  return function()
    local reference = selection_reference()
    -- 'x' runs the <Esc> now; queued, it would land in the popup and leave insert mode
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<Esc>', true, false, true), 'nx', false)
    vim.ui.input({ prompt = label .. ': ' .. reference .. ' ' }, function(prompt)
      if prompt == nil then
        return -- cancelled
      end
      local text = prompt == '' and (reference .. ' ') or (reference .. ' ' .. prompt)
      -- bracketed paste (-p) so the text lands as one input instead of being typed key by key
      local paste = vim.system({ 'tmux', 'load-buffer', '-b', 'nvim-agent', '-' }, { stdin = text }):wait()
      if paste.code == 0 then
        paste = vim.system({ 'tmux', 'paste-buffer', '-p', '-d', '-b', 'nvim-agent', '-t', ':' .. window }):wait()
      end
      if paste.code ~= 0 then
        vim.notify('Send to ' .. label .. ' failed: ' .. paste.stderr, vim.log.levels.ERROR)
        return
      end
      if prompt ~= '' then
        -- shortcut: fixed delay so the agent doesn't take Enter as part of the paste; raise it if prompts don't submit
        vim.defer_fn(function()
          vim.system { 'tmux', 'send-keys', '-t', ':' .. window, 'Enter' }
        end, 150)
      end
      vim.system { 'tmux', 'select-window', '-t', ':' .. window }
    end)
  end
end
vim.keymap.set('x', '<leader>cs', send_to_agent('claude', 'Claude'), { desc = '[C]ode: [S]end selection + prompt to Claude (tmux)' })
vim.keymap.set('x', '<leader>os', send_to_agent('opencode', 'opencode'), { desc = '[O]pencode: [S]end selection + prompt (tmux)' })
