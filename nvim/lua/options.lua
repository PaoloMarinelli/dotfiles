vim.env.NVIM_SHELL_ALIASES = '1'			-- Get zsh aliases
vim.o.number = true					-- Show line number
vim.o.relativenumber = true				-- Show relative line number
vim.o.signcolumn = "yes"				-- Add an empty column to the left
vim.o.cmdheight = 0					-- Remove the cmd line if no cmd is in here
vim.o.spell = true					-- Set spell check to true
vim.o.spelllang = "en_us,it"				-- Language recognized
vim.o.spellcapcheck = ""				-- Don't mark capital letters as an error

-- Turn OFF all remote providers. Locals one are already set
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
