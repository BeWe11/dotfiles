-- nvim-surround: Django template tags, e.g. ysiwv for {{ word }}, ysiwi asks
-- for the condition and gives {% if condition %}word{% endif %}
local get_input = require("nvim-surround.config").get_input

local function fixed(left, right)
  return { add = { left, right } }
end

-- A tag pair whose opening tag asks for its argument, e.g. {% if ... %}
local function tag(name, prompt, repeat_in_end)
  return {
    add = function()
      local arg = get_input(prompt .. ": ")
      if arg then
        local close = repeat_in_end and ("{% end" .. name .. " " .. arg .. " %}") or ("{% end" .. name .. " %}")
        return { { "{% " .. name .. " " .. arg .. " %}" }, { close } }
      end
    end,
  }
end

require("nvim-surround").buffer_setup({
  surrounds = {
    v = fixed("{{ ", " }}"),
    ["{"] = fixed("{{ ", " }}"),
    ["%"] = fixed("{% ", " %}"),
    b = tag("block", "block name", true),
    i = tag("if", "condition"),
    w = tag("with", "with"),
    f = tag("for", "for loop"),
    c = fixed("{% comment %}", "{% endcomment %}"),
  },
  -- b is an alias for ) by default, which would win over the block tag
  aliases = { b = false },
})

vim.bo.shiftwidth = 2
vim.bo.tabstop = 2
