function Theme()
	local outdoor = vim.uv.fs_stat(vim.env.HOME .. "/.local/state/outdoor") ~= nil
	vim.o.background = outdoor and "light" or "dark"
	vim.cmd.colorscheme(outdoor and "lunaperche" or "catppuccin")
end
Theme()
