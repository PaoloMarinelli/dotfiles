-- .md files shown formatted. Both plugins are copied in pack/plugins/start.

-- mini.icons: language logo on top of code blocks. Shells get a terminal instead of the default $
local terminal = { glyph = "\u{f489}" }	-- nf-oct-terminal
require("mini.icons").setup({
	filetype = { sh = terminal, bash = terminal, zsh = terminal },
})
-- Language icons are wider than the one column they get, and cover the space render-markdown
-- puts after them: add one more. render-markdown is the only user of mini.icons here
local get_icon = MiniIcons.get
MiniIcons.get = function(category, name)
	local glyph, hl, is_default = get_icon(category, name)
	if category == "filetype" then glyph = glyph .. " " end
	return glyph, hl, is_default
end

-- render-markdown.nvim. HTML and LaTeX support off: they need extra parsers
-- (html, latex) and, for LaTeX, an external converter (utftex or latex2text)
require("render-markdown").setup({
	html = { enabled = false },
	latex = { enabled = false },
	-- Headings, in place of the #s: a bookmark for level 1, then one dot per level (●●, ●●●...)
	heading = {
		icons = (function()
			local icons = { "\u{f00c0} " }	-- nf-md-bookmark
			for level = 2, 6 do icons[level] = ("\u{25cf}"):rep(level) .. " " end
			return icons
		end)(),
	},
})
