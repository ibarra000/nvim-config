-- Night mode: the sage theme with every color turned into a warm red, to cut blue light.
-- Toggle with <leader>uR. It converts whatever is loaded, so plugins are covered too.
local BLUE = 0.06 -- how much blue to leave in, from 0 to 1

require("lazy").load({ plugins = { "sage.nvim" } })
vim.cmd.runtime("colors/sage.vim")
vim.g.colors_name = "night"

local function warm(color)
  if not color then
    return
  end
  local r, g, b = bit.rshift(color, 16) / 255, bit.band(bit.rshift(color, 8), 255) / 255, bit.band(color, 255) / 255
  if r >= g and g <= r * 0.5 + 0.01 and b <= r * 0.12 + 0.01 then
    return color -- already warm
  end
  local value = math.max(r, g, b)
  -- Keep some difference between colors: reds stay red, greens and yellows lean orange
  local green = value > 0 and (0.1 + 0.32 * (g / value)) or 0
  if value > 0.3 then
    value = value ^ 0.4 -- text: brighter, because red looks dimmer than white
  else
    green = green * 0.6 -- backgrounds: closer to pure red
  end
  local function byte(x)
    return math.floor(x * 255 + 0.5)
  end
  return byte(value) * 65536 + byte(value * green) * 256 + byte(value * BLUE)
end

local function convert()
  for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
    if not hl.link and (hl.fg or hl.bg or hl.sp) then
      hl.fg, hl.bg, hl.sp = warm(hl.fg), warm(hl.bg), warm(hl.sp)
      vim.api.nvim_set_hl(0, name, hl)
    end
  end
end

-- fzf-lua sets these to fixed colors when a picker opens, unless they already exist
for _, name in ipairs({ "HeaderBind", "PathLineNr", "TabMarker", "LiveSym" }) do
  vim.api.nvim_set_hl(0, "FzfLua" .. name, { fg = 0xffffff })
end
for _, name in ipairs({ "HeaderText", "BufFlagCur", "BufFlagAlt", "TabTitle", "LivePrompt", "PathColNr", "BufNr" }) do
  vim.api.nvim_set_hl(0, "FzfLua" .. name, { fg = 0xff4040 })
end
convert()

for i = 0, 15 do
  local color = vim.g["terminal_color_" .. i]
  if color then
    vim.g["terminal_color_" .. i] = ("#%06x"):format(warm(tonumber(color:sub(2), 16)))
  end
end

-- Plugins that load later, or react to the theme change, add their own colors
vim.api.nvim_create_autocmd({ "User", "ColorScheme" }, {
  group = vim.api.nvim_create_augroup("night_mode", { clear = true }),
  pattern = { "LazyLoad", "VeryLazy", "night" },
  callback = function()
    vim.schedule(function()
      if vim.g.colors_name == "night" then
        convert()
      end
    end)
  end,
})
