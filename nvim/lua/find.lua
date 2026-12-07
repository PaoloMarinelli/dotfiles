-- :find with fuzzy matching on file names (<leader>f)
local ignore = require("ignore")	-- folders and files left out (shared with grep)

-- Every file and folder under the current folder, hidden ones included (folders end with "/").
local function list_entries()
	local items = {}
	local cwd = vim.fn.getcwd()
	local skip = function(dir) return not ignore.skip_dir(cwd, dir) end
	for path, type in vim.fs.dir(".", { depth = math.huge, skip = skip }) do
		local name = vim.fs.basename(path)
		if type == "directory" then
			if not ignore.skip_dir(cwd, path) then
				items[#items + 1] = { path = path .. "/", name = name, dir = true }
			end
		elseif not ignore.skip_file(path) then
			items[#items + 1] = { path = path, name = name }
		end
	end
	return items
end

-- 'findfunc': gets what was typed after :find, returns the matching files.
-- With Tab (complete = true) folders are offered too: pick one, keep typing, Tab again.
-- With Enter only files are opened, unless a folder was written in full.
function _G.native_find(text, complete)
	local items = list_entries()
	if not complete and vim.fn.isdirectory(text) == 0 then
		items = vim.tbl_filter(function(i) return not i.dir end, items)
	end
	if text ~= "" then
		local key = text:find("/", 1, true) and "path" or "name"
		items = vim.fn.matchfuzzy(items, text, { key = key })
	end
	return vim.tbl_map(function(i) return i.path end, items)
end

vim.opt.findfunc = "v:lua.native_find"

vim.keymap.set("n", "<leader>f", ":find ", { silent = false })
