return {
  "folke/snacks.nvim",
  opts = {
    -- bigfile = { enabled = true },
    dashboard = {
      enabled = true,

      preset = {
        header = [[
     ██╗ █████╗ ██╗   ██╗██╗     ██╗███╗   ██╗████████╗ ██████╗ ██████╗
       ██║██╔══██╗██║   ██║██║     ██║████╗  ██║╚══██╔══╝██╔═══██╗██╔══██╗
       ██║███████║██║   ██║██║     ██║██╔██╗ ██║   ██║   ██║   ██║██████╔╝
  ██   ██║██╔══██║╚██╗ ██╔╝██║     ██║██║╚██╗██║   ██║   ██║   ██║██╔══██╗
  ╚█████╔╝██║  ██║ ╚████╔╝ ███████╗██║██║ ╚████║   ██║   ╚██████╔╝██║  ██║
   ╚════╝ ╚═╝  ╚═╝  ╚═══╝  ╚══════╝╚═╝╚═╝  ╚═══╝   ╚═╝    ╚═════╝ ╚═╝  ╚═╝
  ]],

        keys = {
          { icon = " ", key = "f", desc = "Find File", action = ":Telescope find_files" },
          { icon = " ", key = "g", desc = "Grep", action = ":Telescope live_grep" },
          { icon = " ", key = "r", desc = "Recent Files", action = ":Telescope oldfiles" },
          -- function so git status is read each time the dashboard opens
          function()
            local lines = vim.fn.systemlist({ "git", "status", "--porcelain" })
            if vim.v.shell_error ~= 0 then return nil end -- not a git repo: hide the entry
            local new, mod, del = 0, 0, 0
            for _, l in ipairs(lines) do
              local xy = l:sub(1, 2)
              if xy == "??" or xy:find("A") then new = new + 1
              elseif xy:find("D") then del = del + 1
              elseif xy:find("[MR]") then mod = mod + 1 end
            end
            return {
              icon = "󰊢 ", key = "l",
              desc = string.format("LazyGit  +%d ~%d -%d", new, mod, del),
              action = function()
                vim.env.SKIP = 'install-dbt-deps'
                vim.cmd('LazyGit')
              end,
            }
          end,
          { icon = " ", key = "q", desc = "Quit", action = ":qa" },
        },
      },
      sections = {
        { section = "header" },
        -- function so the folder is read each time the dashboard opens, not once at startup
        function()
          return { text = { vim.fn.fnamemodify(vim.fn.getcwd(), ":t"), hl = "Comment" }, align = "center", padding = 1 }
        end,
        { section = "keys",   gap = 1, padding = 1 },
        { section = "startup" },
      },
    },
    -- explorer = { enabled = true },
    indent = { enabled = true },
    input = { enabled = true },
    picker = { enabled = true },
    notifier = { enabled = true },
    quickfile = { enabled = true },
    scope = { enabled = true },
    scroll = { enabled = true },
    statuscolumn = { enabled = true },
    words = { enabled = true },
  },
}
