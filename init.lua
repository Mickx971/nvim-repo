--[[

                                    .-----.
         .----------------------.   | === |
         |.-""""""""""""""""""-.|   |-----|
         ||                    ||   | === |
         ||   KICKSTART.NVIM   ||   |-----|
         ||                    ||   | === |
         ||                    ||   |-----|
         ||:Tutor              ||   |:::::|
         |'-..................-'|   |____o|
         `"")----------------(""`   ___________
        /::::::::::|  |::::::::::\  \ no mouse \
       /:::========|  |==hjkl==:::\  \ required \
      '""""""""""""'  '""""""""""""'  '""""""""""'

--]]

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = true
vim.g.VimuxUseNearest = 1

-- [[ Load configuration modules ]]
--
-- Configuration files are located in ~/.config/nvim/lua/

require("autocommands")
require("options")
require("lazy-bootstrap")
require("keymaps")
require("lazy-plugins")
require("helpers")
require("lspservers")
require("ui")
