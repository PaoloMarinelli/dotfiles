-- Open the explorer tree 
vim.keymap.set("n", "<leader>e", ":Lexplore<cr>", {silent = true})
-- Press ESC after a search to remove highlights
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
-- Splits like Terminator (Ctrl+Shift+E / Ctrl+Shift+O), with Alt.
-- From the tree, split the file window instead (the tree is only 25 columns wide).
local function split(cmd)
	return function()
		if vim.api.nvim_get_current_buf() == vim.t.netrw_lexbufnr then vim.cmd.wincmd("p") end
		vim.cmd(cmd)
	end
end
vim.keymap.set('n', '<M-e>', split('vnew'), 			{ desc = 'new empty file right' })
vim.keymap.set('n', '<M-o>', split('new'), 			{ desc = 'new empty file below' })
vim.keymap.set('n', '<M-w>', '<cmd>q<CR>', 			{ desc = 'close window' })
vim.keymap.set('n', '<M-h>', '<cmd>wincmd h<CR>', 	{ desc = 'Move to left window' })
vim.keymap.set('n', '<M-l>', '<cmd>wincmd l<CR>', 	{ desc = 'Move to right window' })
vim.keymap.set('n', '<M-k>', '<cmd>wincmd k<CR>', 	{ desc = 'Move to upper window' })
vim.keymap.set('n', '<M-j>', '<cmd>wincmd j<CR>', 	{ desc = 'Move to lower window' })
vim.keymap.set('n', '<leader>d', '<cmd>lua vim.diagnostic.setloclist()<CR>', 	{ desc = 'Open diagnostic panel' })
