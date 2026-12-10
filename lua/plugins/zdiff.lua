return {
  "martindur/zdiff.nvim",
  cmd = "Zdiff",
  init = function()
    -- shortcut: zdiff hashes a string containing "\0", which nvim 0.11 passes as a Blob (E976); remove once upstream fixes session.lua
    local sha256 = vim.fn.sha256
    vim.fn.sha256 = function(s)
      return sha256(type(s) == "string" and (s:gsub("%z", "\1")) or s)
    end

    -- keep it out of Telescope buffers (<leader>ss), like terminals; BufWinEnter because showing the buffer re-lists it
    vim.api.nvim_create_autocmd("BufWinEnter", {
      pattern = "zdiff://*",
      callback = function(event) vim.bo[event.buf].buflisted = false end,
    })

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "zdiff",
      callback = function(event)
        local opts = { buffer = event.buf, silent = true }
        vim.keymap.set("n", "<Tab>", "<cmd>ZdiffToggle<cr>", opts)
        vim.keymap.set("n", "<CR>", "<cmd>ZdiffOpen<cr>", opts)
        vim.keymap.set("n", "R", "<cmd>ZdiffRefresh<cr>", opts)
        vim.keymap.set("n", "q", "<cmd>bdelete<cr>", opts)
      end,
    })
  end,
  keys = {
    { "<leader>zd", "<cmd>Zdiff<cr>",      desc = "Zdiff (uncommitted)" },
    { "<leader>zD", "<cmd>Zdiff main<cr>", desc = "Zdiff (vs main)" },
  },
}
