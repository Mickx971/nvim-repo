_G.P = function(...)
  local out = {}
  for i = 1, select("#", ...) do
    out[#out + 1] = vim.inspect(select(i, ...))
  end
  print(table.concat(out, "\n"))
  return ...
end

RELOAD = function(...)
  return require("plenary.reload").reload_module(...)
end

R = function(name)
  RELOAD(name)
  return require(name)
end

vim.cmd([[
  cnoreabbrev <expr> git getcmdtype() == ':' && getcmdline() =~# '^\s*git\>' ? 'Git' : 'git'
]])

vim.cmd([[
  cnoreabbrev <expr> g getcmdtype() == ':' && getcmdline() =~# '^\s*g\>' ? 'Git' : 'g'
]])
