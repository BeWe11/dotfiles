-- vim-surround: Django template tags, e.g. ysiwv for {{ word }}. \1 prompts
-- for the text, \r is the surrounded text.
local surround = {
  v = "{{ \r }}",
  ["{"] = "{{ \r }}",
  ["%"] = "{% \r %}",
  b = "{% block \1block name: \1 %}\r{% endblock \1\1 %}",
  i = "{% if \1condition: \1 %}\r{% endif %}",
  w = "{% with \1with: \1 %}\r{% endwith %}",
  f = "{% for \1for loop: \1 %}\r{% endfor %}",
  c = "{% comment %}\r{% endcomment %}",
}
for char, value in pairs(surround) do
  vim.b["surround_" .. string.byte(char)] = value
end

vim.b.AutoPairs = {
  ["("] = ")", ["["] = "]", ["{"] = "}", ["'"] = "'", ['"'] = '"', ["`"] = "`",
  ["```"] = "```", ['"""'] = '"""', ["'''"] = "'''", ["{%"] = "%}",
}
