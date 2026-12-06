-- Live preview for Visual Block insert
local ns = vim.api.nvim_create_namespace("blockinsert_preview")
local state

-- I / A in Visual Block
local function arm(key)
	if vim.fn.mode() == "\22" then
		local first, last = vim.fn.line("v"), vim.fn.line(".")
		state = {
			buf = vim.api.nvim_get_current_buf(),
			first = math.min(first, last),
			last = math.max(first, last),
			eol = vim.fn.getcurpos()[5] == vim.v.maxcol,
			append = key == "A",
		}
	end
	return key
end
vim.keymap.set("x", "I", function() return arm("I") end, { expr = true, desc = "block insert with preview" })
vim.keymap.set("x", "A", function() return arm("A") end, { expr = true, desc = "block append with preview" })

local function clear()
	if state then vim.api.nvim_buf_clear_namespace(state.buf, ns, 0, -1) end
	state = nil
end

local group = vim.api.nvim_create_augroup("blockinsert", {})

-- Insert mode starts on the first line of the block
vim.api.nvim_create_autocmd("InsertEnter", {
	group = group,
	callback = function()
		local st = state
		if not st then return end
		local row, col = unpack(vim.api.nvim_win_get_cursor(0))
		st.start_col = col
		st.vcol = vim.fn.virtcol({ row, col + 1 }) --[[@as integer]]
	end,
})

vim.api.nvim_create_autocmd({ "TextChangedI", "CursorMovedI" }, {
	group = group,
	callback = function()
		local st = state
		if not st or not st.vcol then return end
		vim.api.nvim_buf_clear_namespace(st.buf, ns, 0, -1)
		local row, col = unpack(vim.api.nvim_win_get_cursor(0))
		if row ~= st.first or col < st.start_col then return end
		local text = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1]:sub(st.start_col + 1, col)
		if text == "" then return end
		for lnum = st.first + 1, st.last do
			local line = vim.api.nvim_buf_get_lines(0, lnum - 1, lnum, false)[1]
			local width = vim.fn.strdisplaywidth(line)
			local at, pad
			if st.eol then
				at, pad = #line, ""
			elseif width >= st.vcol then
				at, pad = vim.fn.virtcol2col(0, lnum, st.vcol) - 1, ""
			elseif st.append then
				at, pad = #line, string.rep(" ", st.vcol - 1 - width)
			end
			if at then
				vim.api.nvim_buf_set_extmark(0, ns, lnum - 1, at, {
					virt_text = { { pad .. text, "Comment" } },
					virt_text_pos = "inline",
				})
			end
		end
	end,
})

vim.api.nvim_create_autocmd("InsertLeave", { group = group, callback = clear })
