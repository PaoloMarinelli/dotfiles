-- :grep with ripgrep, and <leader>g to search text in the files of the current folder.
local ignore = require("ignore")

local function set_grepprg()
	local args = { "rg", "--vimgrep", "--smart-case", "--hidden" }
	vim.list_extend(args, ignore.rg_globs(vim.fn.getcwd()))
	vim.o.grepprg = table.concat(args, " ")
end
set_grepprg()
vim.api.nvim_create_autocmd("DirChanged", { callback = set_grepprg })
vim.opt.grepformat = "%f:%l:%c:%m"

-- <leader>g again, with the results window open, closes it
vim.keymap.set("n", "<leader>g", function()
	if vim.fn.getqflist({ winid = 0 }).winid ~= 0 then
		vim.cmd("cclose")
		return
	end
	vim.ui.input({ prompt = "Grep: " }, function(pattern)
		if not pattern or pattern == "" then return end
		vim.cmd("silent grep! " .. vim.fn.shellescape(pattern, true))
		vim.cmd("cwindow")
	end)
end, { silent = true, desc = "grep: search text in files" })
