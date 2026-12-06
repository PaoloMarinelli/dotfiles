vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')	-- Press ESC after a search to remove highlights

-- Splits like Terminator (Ctrl+Shift+E / Ctrl+Shift+O), with Alt.
vim.keymap.set('n', '<M-e>', '<cmd>vnew<CR>', 		{ desc = 'split: new empty file on the right' })
vim.keymap.set('n', '<M-o>', '<cmd>new<CR>', 		{ desc = 'split: new empty file below' })
vim.keymap.set('n', '<M-w>', '<cmd>q<CR>', 			{ desc = 'close window' })
vim.keymap.set('n', '<M-h>', '<cmd>wincmd h<CR>', 	{ desc = 'Move to left window' })
vim.keymap.set('n', '<M-l>', '<cmd>wincmd l<CR>', 	{ desc = 'Move to right window' })
vim.keymap.set('n', '<M-k>', '<cmd>wincmd k<CR>', 	{ desc = 'Move to upper window' })
vim.keymap.set('n', '<M-j>', '<cmd>wincmd j<CR>', 	{ desc = 'Move to lower window' })
