-- ANSI Shadow art; █ gets a left-to-right catppuccin gradient, box-drawing shadows stay dim
local art = {
  "     ██╗ █████╗ ██╗   ██╗██╗     ██╗███╗   ██╗████████╗ ██████╗ ██████╗",
  "     ██║██╔══██╗██║   ██║██║     ██║████╗  ██║╚══██╔══╝██╔═══██╗██╔══██╗",
  "     ██║███████║██║   ██║██║     ██║██╔██╗ ██║   ██║   ██║   ██║██████╔╝",
  "██   ██║██╔══██║╚██╗ ██╔╝██║     ██║██║╚██╗██║   ██║   ██║   ██║██╔══██╗",
  "╚█████╔╝██║  ██║ ╚████╔╝ ███████╗██║██║ ╚████║   ██║   ╚██████╔╝██║  ██║",
  " ╚════╝ ╚═╝  ╚═╝  ╚═══╝  ╚══════╝╚═╝╚═╝  ╚═══╝   ╚═╝    ╚═════╝ ╚═╝  ╚═╝",
}

local function header()
  local stops = { { 0xcb, 0xa6, 0xf7 }, { 0x89, 0xb4, 0xfa }, { 0x94, 0xe2, 0xd5 } } -- mauve, blue, teal
  local out = {}
  for _, line in ipairs(art) do
    local chars = vim.fn.split(line, "\\zs")
    for i, ch in ipairs(chars) do
      if ch == "█" then
        local t = (i - 1) / 71 * (#stops - 1)
        local a, b = stops[math.floor(t) + 1], stops[math.min(math.floor(t) + 2, #stops)]
        local f = t - math.floor(t)
        local rgb = {}
        for k = 1, 3 do rgb[k] = math.floor(a[k] + (b[k] - a[k]) * f) end
        ch = string.format("\27[38;2;%d;%d;%dm%s", rgb[1], rgb[2], rgb[3], ch)
      elseif ch ~= " " then
        ch = "\27[38;2;88;91;112m" .. ch -- surface2
      end
      out[#out + 1] = ch
    end
    out[#out + 1] = "\27[0m\n"
  end
  return table.concat(out)
end

return {
  "folke/snacks.nvim",
  opts = {
    -- bigfile = { enabled = true },
    dashboard = {
      enabled = true,
      width = 72, -- match the header art width so everything centres together

      preset = {
        keys = {
          { icon = " ", key = "f", desc = "Find File", action = ":Telescope find_files" },
          -- function so git status is read each time the dashboard opens
          function()
            local lines = vim.fn.systemlist({ "git", "status", "--porcelain" })
            if vim.v.shell_error ~= 0 then return nil end -- not a git repo: hide the entry
            local new, mod, del = 0, 0, 0
            for _, l in ipairs(lines) do
              local xy = l:sub(1, 2)
              if xy == "??" or xy:find("A") then
                new = new + 1
              elseif xy:find("D") then
                del = del + 1
              elseif xy:find("[MR]") then
                mod = mod + 1
              end
            end
            return {
              icon = "󰊢 ",
              key = "g",
              desc = string.format("Gitsigns  +%d ~%d -%d", new, mod, del),
              action = ":Gitsigns diff",
            }
          end,
          { icon = "\u{f489} ", key = "t", desc = "Terminal", action = ":term" },
          { icon = " ", key = "q", desc = "Quit", action = ":qa" },
        },
      },
      sections = {
        { section = "terminal", cmd = { "printf", "%s", header() }, height = 6, width = 72, padding = 1 },
        -- function so the folder is read each time the dashboard opens, not once at startup
        function()
          return { text = { vim.fn.fnamemodify(vim.fn.getcwd(), ":t"), hl = "Comment" }, align = "center" }
        end,
        -- git branch; hidden outside a repo or on a detached HEAD
        function()
          local branch = vim.trim(vim.fn.system { "git", "branch", "--show-current" })
          if vim.v.shell_error ~= 0 or branch == "" then return nil end
          return { text = { "\u{e0a0} " .. branch, hl = "Special" }, align = "center" }
        end,
        { text = "", padding = 1 }, -- one blank line before the keys, with or without a branch
        { section = "keys",     gap = 1,                            padding = 1 },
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
