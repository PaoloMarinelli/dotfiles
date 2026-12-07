vim.g.netrw_liststyle = 3		-- tree view
vim.g.netrw_banner = 0			-- hide top banner
vim.g.netrw_winsize = 25		-- left split width
vim.g.netrw_browse_split = 0	-- open file in previous window
vim.g.netrw_altfile = 1			-- alternate between files

-- Handles tree behaviour when :restart is called inside neovim.
vim.api.nvim_create_autocmd("SessionLoadPost", {
	callback = function()
		local reopen = false
		for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
			local name = vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win))
			if name:match("NetrwTreeListing") and #vim.api.nvim_tabpage_list_wins(0) > 1 then
				vim.api.nvim_win_close(win, true)
				reopen = true
			end
		end
		if reopen then
			vim.cmd("Lexplore | wincmd p")
		end
	end,
})

-- :q on the last file of a tab also closes the Lexplore panel
vim.api.nvim_create_autocmd("WinClosed", {
	callback = function()
		vim.schedule(function()
			local lex = vim.t.netrw_lexbufnr
			if not lex then return end
			for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
				local floating = vim.api.nvim_win_get_config(win).relative ~= ""
				if not floating and vim.api.nvim_win_get_buf(win) ~= lex then return end
			end
			local ok, err = pcall(vim.cmd.quit)
			if not ok then vim.notify(err, vim.log.levels.ERROR) end
		end)
	end,
})

-- lf-style keys (l/h). Tree depth = number of "| " at line start, root is 0
local function depth(lnum)
	local prefix = vim.fn.getline(lnum):match("^[| ]*")
	return select(2, prefix:gsub("|", ""))
end

local function is_dir(lnum)
	return vim.fn.getline(lnum):match("/$") ~= nil
end

local function is_open(lnum)
	return is_dir(lnum) and lnum < vim.fn.line("$") and depth(lnum + 1) > depth(lnum)
end

local function press_enter()
	vim.cmd.normal(vim.keycode("<CR>")) -- netrw's own <CR> mapping
end

-- L: open the folder and all its subfolders (skips .git/, stops after MAX_OPEN: netrw is slow)
local MAX_OPEN = 200

local function expand_all()
	local top = vim.fn.line(".")
	if not is_dir(top) then
		for up = top - 1, 1, -1 do
			if depth(up) < depth(top) then top = up break end
		end
	end
	local d0, opened, lnum = depth(top), 0, top
	while lnum <= vim.fn.line("$") do
		if lnum > top and depth(lnum) <= d0 then break end -- left the folder
		local name = vim.fn.getline(lnum):gsub("^[| ]*", "")
		if is_dir(lnum) and not is_open(lnum) and name ~= ".git/" and lnum ~= 1 then
			if opened == MAX_OPEN then
				vim.notify("netrw: stopped after " .. MAX_OPEN .. " folders", vim.log.levels.WARN)
				break
			end
			vim.api.nvim_win_set_cursor(0, { lnum, 0 })
			press_enter()
			opened = opened + 1
		end
		lnum = lnum + 1
	end
	vim.api.nvim_win_set_cursor(0, { top, 0 })
end

-- H: close every folder, deepest first, cursor back on its first-level folder
local function collapse_all()
	local lnum = vim.fn.line(".")
	while depth(lnum) > 1 do
		for up = lnum - 1, 1, -1 do
			if depth(up) < depth(lnum) then lnum = up break end
		end
	end
	local back = depth(lnum) == 1 and vim.fn.getline(lnum) or nil
	for l = vim.fn.line("$"), 1, -1 do
		if is_open(l) and depth(l) > 0 then
			vim.api.nvim_win_set_cursor(0, { l, 0 })
			press_enter()
		end
	end
	local found = back and vim.fn.search("^\\V" .. back .. "\\$", "nw") or 0
	vim.api.nvim_win_set_cursor(0, { found > 0 and found or 2, 0 }) -- else the root line
end

-- Folder of a tree line (the line itself, or the folder of the file), as a full path
local function dir_at(lnum)
	local root = vim.w.netrw_treetop or vim.b.netrw_curdir
	local name = function(l) return (vim.fn.getline(l):gsub("^[| ]*", "")) end
	local parts, d = {}, depth(lnum)
	if d > 0 and is_dir(lnum) then parts[1] = name(lnum) end
	for up = lnum - 1, 1, -1 do
		if d == 0 then break end
		if depth(up) < d then
			d = depth(up)
			if d > 0 then table.insert(parts, 1, name(up)) end
		end
	end
	return vim.fs.normalize(root .. "/" .. table.concat(parts))
end

-- %: new file in the folder under the cursor, opened in the file window, not in the tree
local function new_file()
	local dir = dir_at(vim.fn.line("."))
	vim.ui.input({ prompt = "New file in " .. vim.fn.fnamemodify(dir, ":~") .. "/: " }, function(input)
		if not input or input == "" then return end
		local tree = vim.api.nvim_get_current_win()
		local target = vim.fn.win_getid(vim.g.netrw_chgwin or -1)
		if target ~= 0 and target ~= tree then
			vim.api.nvim_set_current_win(target)
		end	-- netrw alone ("nvim ."): open it here
		vim.cmd.edit(vim.fn.fnameescape(dir .. "/" .. input))
	end)
end

-- Nothing opens in the tree: a file landing there moves right and the tree is reopened
local function file_window(tree)
	local target = vim.fn.win_getid(vim.g.netrw_chgwin or -1)	-- where <CR> opens files
	if target ~= 0 and target ~= tree then return target end
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if win ~= tree and vim.api.nvim_win_get_config(win).relative == "" then return win end
	end
	vim.cmd("rightbelow vsplit")	-- only the tree is left
	return vim.api.nvim_get_current_win()
end

-- Mark the tree window before it is replaced (t:netrw_lexbufnr is set too late for FileType)
vim.api.nvim_create_autocmd("BufLeave", {
	callback = function(args)
		if args.buf ~= vim.t.netrw_lexbufnr then return end
		-- :vnew/:new in the tree: this is a fresh split, the real tree is still there
		local shown = vim.tbl_filter(function(win)
			return vim.api.nvim_win_get_buf(win) == args.buf
		end, vim.api.nvim_tabpage_list_wins(0))
		if #shown == 1 then vim.w.netrw_tree = true end
	end,
})

vim.api.nvim_create_autocmd("BufWinEnter", {
	callback = function(args)
		local tree = vim.api.nvim_get_current_win()
		if not vim.w.netrw_tree or args.buf == vim.t.netrw_lexbufnr then return end
		if vim.bo[args.buf].buftype ~= "" or vim.bo[args.buf].filetype == "netrw" then return end
		local top = vim.w.netrw_treetop or vim.fn.getcwd()	-- folder the tree was showing
		vim.schedule(function()
			if not vim.api.nvim_win_is_valid(tree) or vim.api.nvim_win_get_buf(tree) ~= args.buf then return end
			local cursor = vim.api.nvim_win_get_cursor(tree)
			local win = file_window(tree)
			vim.api.nvim_win_set_buf(win, args.buf)
			vim.api.nvim_win_set_cursor(win, cursor)
			vim.api.nvim_win_close(tree, true)
			vim.api.nvim_set_current_win(win)
			vim.cmd.Lexplore(vim.fn.fnameescape(top))	-- netrw emptied the old tree: open a new one
			vim.api.nvim_set_current_win(win)
		end)
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "netrw",
	callback = function(args)
		-- Compact panel: no sign column, each tree level "| " shown as a single "│"
		vim.opt_local.signcolumn = "no"
		vim.opt_local.conceallevel = 2
		vim.opt_local.concealcursor = "nvc"
		if not vim.w.netrw_compact_tree then
			vim.fn.matchadd("Conceal", [[\%(^\%(| \)*\)\@<=| ]], 10, -1, { conceal = "│" })
			vim.w.netrw_compact_tree = true
		end

		vim.keymap.set("n", "l", function()
			local lnum = vim.fn.line(".")
			if not is_dir(lnum) then return end	-- files open with <CR> only
			if not is_open(lnum) then
				press_enter()
			end
			-- go to the folder's first entry (an empty folder has none: stay)
			local first = vim.fn.getline(lnum + 1):gsub("^[| ]*", "")
			if is_open(lnum) and vim.fn.line(".") == lnum and first ~= "" then
				vim.cmd.normal({ "j", bang = true })
			end
		end, { buffer = args.buf, desc = "netrw: open folder" })

		vim.keymap.set("n", "h", function()
			local lnum = vim.fn.line(".")
			if is_open(lnum) and depth(lnum) > 0 then
				return press_enter()
			end
			local d = depth(lnum)
			for up = lnum - 1, 1, -1 do
				if depth(up) < d then
					vim.api.nvim_win_set_cursor(0, { up, 0 })
					if depth(up) > 0 then press_enter() end -- never collapse the root
					return
				end
			end
		end, { buffer = args.buf, desc = "netrw: close folder" })

		vim.keymap.set("n", "L", expand_all, { buffer = args.buf, desc = "netrw: open folder recursively" })
		vim.keymap.set("n", "H", collapse_all, { buffer = args.buf, desc = "netrw: close all folders" })
		vim.keymap.set("n", "%", new_file, { buffer = args.buf, desc = "netrw: new file, opened in the file window" })
	end,
})
