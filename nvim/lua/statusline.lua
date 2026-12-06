-- Colored statusline, no plugins:
--   MODE  branch  path [+]                 diagnostics  filetype  line:col
-- Colors are taken from the active colorscheme

-- Git branch and path relative to the repo root
vim.api.nvim_create_autocmd("BufEnter", {
	callback = function()
		local path = vim.fn.resolve(vim.fn.expand("%:p"))
		local root = path ~= "" and vim.fs.root(path, ".git") or nil
		if root then
			-- -C: ask the file's repo, not the one nvim was started in
			local branch =  vim.fn.system("git -C " .. vim.fn.shellescape(root) .. " branch --show-current 2>/dev/null"):gsub("%s+$", "")
			vim.b.git_branch = branch ~= "" and branch or nil
			vim.b.rel_path = path:sub(#root + 2)
		else
			vim.b.git_branch = nil
			vim.b.rel_path = vim.fn.expand("%:p:~")
		end
	end,
})

-- First letter of nvim_get_mode() -> label and the highlight group whose color it takes
local modes = {
	n      = { "NORMAL",   "Function" },	-- blue
	i      = { "INSERT",   "String" },	-- green
	v      = { "VISUAL",   "Keyword" },	-- mauve
	V      = { "V-LINE",   "Keyword" },
	["\22"] = { "V-BLOCK", "Keyword" },	-- CTRL-V
	s      = { "SELECT",   "Keyword" },
	S      = { "S-LINE",   "Keyword" },
	["\19"] = { "S-BLOCK", "Keyword" },	-- CTRL-S
	R      = { "REPLACE",  "Error" },	-- red
	c      = { "COMMAND",  "Constant" },	-- peach
	t      = { "TERMINAL", "Type" },	-- yellow
}

local function color(group, attr)
	return vim.api.nvim_get_hl(0, { name = group, link = false })[attr or "fg"]
end

-- highlight groups, rebuilt on every colorscheme change
local function set_highlights()
	local bar  = color("StatusLine", "bg")
	local dark = color("Normal", "bg")
	local hl = function(name, opts) vim.api.nvim_set_hl(0, name, opts) end
	for _, m in pairs(modes) do
		local c = color(m[2])
		hl("SlMode" .. m[2], { fg = dark, bg = c, bold = true })
		hl("SlEdge" .. m[2], { fg = c, bg = bar })
	end
	hl("SlBranch",   { fg = color("Keyword"), bg = bar, bold = true })
	hl("SlPath",     { fg = color("Normal"), bg = bar })
	hl("SlModified", { fg = color("Constant"), bg = bar, bold = true })
	hl("SlFiletype", { fg = color("Comment"), bg = bar })
	hl("SlError",    { fg = color("Error"), bg = bar })
	hl("SlWarn",     { fg = color("Type"), bg = bar })
	hl("SlInfo",     { fg = color("Operator"), bg = bar })
	hl("SlHint",     { fg = color("Comment"), bg = bar })
end
set_highlights()
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })

-- '%' is special in 'statusline': escape it in text that comes from outside
-- Nerd Font glyphs as \u{} escapes: private-use characters get lost easily when the file is edited
local icon = {
	left   = "\u{e0b6}",	-- rounded edge, left
	right  = "\u{e0b4}",	-- rounded edge, right
	branch = "\u{f062c}",	-- 󰘬 git branch
	error  = "\u{f057}",
	warn   = "\u{f071}",
	info   = "\u{f05a}",
	hint   = "\u{f0335}",
}

local function esc(s) return (s:gsub("%%", "%%%%")) end

local diag_icons = { { "Error", icon.error }, { "Warn", icon.warn }, { "Info", icon.info }, { "Hint", icon.hint } }

function _G.Statusline()
	local win = vim.g.statusline_winid
	local buf = vim.api.nvim_win_get_buf(win)
	local path = esc(vim.b[buf].rel_path or "")

	-- Tree panel (<Space>e): every window has a status line with laststatus=2, so leave it
	-- empty and in the background color, to blend with the tree
	if vim.bo[buf].filetype == "netrw" then
		return "%#Normal#"
	end

	if win ~= vim.api.nvim_get_current_win() then
		return " " .. path .. " %m"
	end

	local m = modes[vim.api.nvim_get_mode().mode:sub(1, 1)] or modes.n
	local mode = "%#SlEdge" .. m[2] .. "#" .. icon.left .. "%#SlMode" .. m[2] .. "# " .. m[1] .. " %#SlEdge" .. m[2] .. "#" .. icon.right

	local branch = vim.b[buf].git_branch
	branch = branch and ("%#SlBranch#  " .. esc(branch) .. " " .. icon.branch) or ""

	local diags = ""
	local count = vim.diagnostic.count(buf)
	for sev, d in ipairs(diag_icons) do
		if (count[sev] or 0) > 0 then
			diags = diags .. "%#Sl" .. d[1] .. "#" .. d[2] .. " " .. count[sev] .. " "
		end
	end

	local ft = vim.bo[buf].filetype
	ft = ft ~= "" and ("%#SlFiletype#" .. ft .. " ") or ""

	local pos = "%#SlEdge" .. m[2] .. "#" .. icon.left .. "%#SlMode" .. m[2] .. "# %l:%c %#SlEdge" .. m[2] .. "#" .. icon.right

	return mode .. branch .. "%#SlPath#  " .. path .. "%#SlModified# %m"
		.. "%=" .. diags .. ft .. pos
end

vim.o.statusline = "%!v:lua.Statusline()"

-- Redraw when the mode or the diagnostics change
vim.api.nvim_create_autocmd({ "ModeChanged", "DiagnosticChanged" }, {
	callback = function() vim.cmd.redrawstatus() end,
})
