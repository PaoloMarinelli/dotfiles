vim.env.NVIM_SHELL_ALIASES = '1'		-- Get zsh aliases
vim.o.number = true						-- Show line number
vim.o.relativenumber = true				-- Show relative line number
vim.o.signcolumn = "no"					-- No extra column to the left
vim.o.cursorline = true					-- Highlight the line the cursor is on
vim.o.splitright = true					-- New vertical splits on the right (like Terminator)
vim.o.splitbelow = true					-- New horizontal splits below
vim.o.tabstop = 4						-- A tab is 4 columns wide (default 8)
vim.o.shiftwidth = 0					-- >>, << and auto-indent use the tab width
vim.o.cmdheight = 0						-- Hide command line
vim.o.spell = true						-- Set spell check to true
vim.o.spelllang = "en_gb,it"			-- Language recognized
vim.o.spellcapcheck = ""				-- Don't mark capital letters as an error

-- y/d/p use the system clipboard (CTRL-C / CTRL-V)
vim.schedule(function()
	if vim.fn.has("clipboard") == 1 then
		vim.o.clipboard = "unnamedplus"
	end
end)

-- Turn OFF all remote providers. Locals one are already set
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- Auto reload files also if vim is not in the active terminal
local reload_timer = assert(vim.uv.new_timer())
reload_timer:start(1000, 1000, vim.schedule_wrap(function()
	-- not while typing a command, nor in the command-line window
	if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then
		vim.cmd("silent! checktime")
	end
end))
