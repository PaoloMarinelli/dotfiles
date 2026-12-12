-- Outdoor (light) and indoor (dark) theme
local function set_theme(background)
	vim.o.background = background
	vim.cmd.colorscheme(background == "light" and "lunaperche" or "catppuccin")
end

local function outdoor()
	return vim.uv.fs_stat(vim.env.HOME .. "/.local/state/outdoor") ~= nil
end

-- Called by the shell commands `outdoor` and `indoor` in every open nvim
function Theme()
	set_theme(outdoor() and "light" or "dark")
end

local in_docker = vim.uv.fs_stat("/.dockerenv") ~= nil
if in_docker then
	-- Docker and ssh don't pass COLORTERM: without it nvim would use the nearest of 256 colours
	vim.o.termguicolors = true
end
if not in_docker or outdoor() then
	Theme()
	return
end

-- In a container the outdoor file of the PC is not there, but the terminal is the one of the PC:
-- before reading this config nvim has asked it the background colour and set 'background'
vim.cmd.colorscheme(vim.o.background == "light" and "lunaperche" or "catppuccin")

-- Ask again when coming back to this window: the PC may have changed theme meanwhile.
-- nvim itself reads the answer and sets 'background'
vim.api.nvim_create_autocmd("FocusGained", {
	callback = function()
		if not outdoor() then vim.api.nvim_ui_send("\027]11;?\007") end
	end,
})
vim.api.nvim_create_autocmd("OptionSet", {
	pattern = "background",
	nested = true,
	callback = function()
		if vim.v.option_new ~= vim.v.option_old then
			vim.cmd.colorscheme(vim.v.option_new == "light" and "lunaperche" or "catppuccin")
		end
	end,
})
