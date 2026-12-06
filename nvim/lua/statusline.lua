-- Colored statusline, no plugins:
--   MODE  branch  path [+]                 diagnostics  filetype  line:col

-- Git branch and path
vim.api.nvim_create_autocmd("BufEnter", {
	callback = function()
		local path = vim.fn.resolve(vim.fn.expand("%:p"))
		local root = path ~= "" and vim.fs.root(path, ".git") or nil
		if root then
			local branch =  vim.fn.system("git -C " .. vim.fn.shellescape(root) .. " branch --show-current 2>/dev/null"):gsub("%s+$", "")
			vim.b.git_branch = branch ~= "" and branch or nil
			vim.b.rel_path = path:sub(#root + 2)
		elseif vim.fs.basename(path):match("^claude%-prompt%-.*%.md$") then
			-- Temp file of Claude Code's CTRL-G
			vim.b.git_branch = nil
			vim.b.rel_path = vim.fs.basename(path)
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

-- Pending command (%S) shown only after keys that wait for more: instant ones (j, w...) don't flash
local waits = {}
for c in ([[123456789fFtTqm"'`@rgzZ[]dcy<>=!]]):gmatch(".") do waits[c] = true end
waits["\23"] = true	-- CTRL-W
local show_pending, after_digit = false, false
vim.on_key(function(key)
	show_pending = waits[key] or (key == "0" and after_digit) or false	-- 0 alone is a motion
	after_digit = show_pending and key:match("^%d$") ~= nil
end)

function _G.Statusline()
	local win = vim.g.statusline_winid
	local buf = vim.api.nvim_win_get_buf(win)
	local path = esc(vim.b[buf].rel_path or "")

	-- Remove statusline from tree window
	if vim.bo[buf].filetype == "netrw" then
		return "%#Normal#"
	end

	if win ~= vim.api.nvim_get_current_win() then
		return " " .. path .. " %m"
	end

	local m = modes[vim.api.nvim_get_mode().mode:sub(1, 1)] or modes.n
	-- Recording a macro: mode block in red, with the register (NORMAL @q)
	local rec = vim.fn.reg_recording()
	local mc = rec ~= "" and "Error" or m[2]
	local label = rec ~= "" and (m[1] .. " @" .. rec) or m[1]
	if show_pending then label = label .. "%( %S%)" end	-- command being typed (f, 2d, "a...)
	local mode = "%#SlEdge" .. mc .. "#" .. icon.left .. "%#SlMode" .. mc .. "# " .. label .. " %#SlEdge" .. mc .. "#" .. icon.right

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

	return mode .. branch .. "%#SlPath#  %<" .. path .. "%#SlModified# %m"
		.. "%=" .. diags .. ft .. pos
end

vim.o.statusline = "%!v:lua.Statusline()"
vim.o.showcmdloc = "statusline"	-- pending command in the statusline (%S): the command line is hidden

-- Redraw when the mode or the diagnostics change
-- On RecordingLeave the register is still set: redraw just after
vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
	callback = function() vim.schedule(vim.cmd.redrawstatus) end,
})

vim.api.nvim_create_autocmd({ "ModeChanged", "DiagnosticChanged" }, {
	callback = function() vim.cmd.redrawstatus() end,
})
