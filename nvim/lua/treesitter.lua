-- Treesitter highlighting and folds, for every filetype that has a parser installed.
-- Extra parsers are built by parsers.sh. If a parser is missing (e.g. in a container),
-- nothing happens: Neovim keeps the classic regex highlighting

local MAX_SIZE = 1024 * 1024		-- bigger files (logs, generated files) keep regex highlighting

-- Filetypes whose parser has another name
vim.treesitter.language.register('bash', { 'sh', 'zsh' })	-- zsh: bash parser, close enough for most scripts
vim.treesitter.language.register('xml', { 'xsd', 'xslt', 'svg' })

vim.api.nvim_create_autocmd('FileType', {
	callback = function(args)
		local lang = vim.treesitter.language.get_lang(args.match)
		if not lang or not vim.treesitter.language.add(lang) then return end	-- no parser
		if vim.fn.getfsize(vim.api.nvim_buf_get_name(args.buf)) > MAX_SIZE then return end
		if not pcall(vim.treesitter.start, args.buf, lang) then return end

		-- Folds follow the code structure (zc closes a function, zo opens it, zR opens all).
		-- foldlevel 99: files open with nothing folded
		vim.wo.foldmethod = 'expr'
		vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
		vim.wo.foldlevel = 99
	end,
})
