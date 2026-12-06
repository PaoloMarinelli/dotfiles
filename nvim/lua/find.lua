-- :find with fuzzy matching on file names (<leader>f)
local ignore = require("ignore")	-- folders and files left out (shared with grep)

-- Every file under the current folder, hidden ones included.
local function list_files()
	local files = {}
	local cwd = vim.fn.getcwd()
	local skip = function(dir) return not ignore.skip_dir(cwd, dir) end
	for path, type in vim.fs.dir(".", { depth = math.huge, skip = skip }) do
		if type ~= "directory" and not ignore.skip_file(path) then
			files[#files + 1] = path
		end
	end
	return files
end

-- 'findfunc': gets what was typed after :find, returns the matching files.
function _G.native_find(text, _)
	local items = {}
	for _, f in ipairs(list_files()) do
		items[#items + 1] = { path = f, name = vim.fs.basename(f) }
	end
	if text == "" then
		return vim.tbl_map(function(i) return i.path end, items)
	end
	local key = text:find("/", 1, true) and "path" or "name"
	return vim.tbl_map(function(i) return i.path end, vim.fn.matchfuzzy(items, text, { key = key }))
end

vim.opt.findfunc = "v:lua.native_find"

vim.keymap.set("n", "<leader>f", ":find ", { silent = false })
