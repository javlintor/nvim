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

-- send file (normal) or selection (visual) reference + prompt to an AI agent running in another window of this tmux session
-- (window names come from dotfiles/tmux_ifco.sh and dotfiles/tmux_personal.sh)
local function send_to_agent(window, label)
  return function()
    local visual = vim.fn.mode():match '^[vV\22]' ~= nil
    local reference = visual and selection_reference() or ('@' .. vim.fn.expand '%:.')
    if visual then
      -- 'x' runs the <Esc> now; queued, it would land in the popup and leave insert mode
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<Esc>', true, false, true), 'nx', false)
    end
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
      vim.system { 'tmux', 'select-window', '-t', ':' .. window }
    end)
  end
end
vim.keymap.set({ 'n', 'x' }, '<leader>cs', send_to_agent('claude', 'Claude'), { desc = '[C]ode: [S]end file/selection + prompt to Claude (tmux)' })
vim.keymap.set('x', '<leader>os', send_to_agent('opencode', 'opencode'), { desc = '[O]pencode: [S]end selection + prompt (tmux)' })
