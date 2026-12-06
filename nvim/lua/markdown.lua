-- .md files shown formatted (plugins in pack/plugins/start)

-- mini.icons: language logos on code blocks, a terminal for shells
local terminal = { glyph = "\u{f489}" }	-- nf-oct-terminal
require("mini.icons").setup({
	filetype = { sh = terminal, bash = terminal, zsh = terminal },
})
-- Icons are wider than one column and cover the following space: add one more
local get_icon = MiniIcons.get
MiniIcons.get = function(category, name)
	local glyph, hl, is_default = get_icon(category, name)
	if category == "filetype" then glyph = glyph .. " " end
	return glyph, hl, is_default
end

-- render-markdown: HTML and LaTeX off (they need extra parsers and tools)
require("render-markdown").setup({
	html = { enabled = false },
	latex = { enabled = false },
	-- Headings: a bookmark for level 1, then one dot per level
	heading = {
		icons = (function()
			local icons = { "\u{f00c0} " }	-- nf-md-bookmark
			for level = 2, 6 do icons[level] = ("\u{25cf}"):rep(level) .. " " end
			return icons
		end)(),
	},
})
