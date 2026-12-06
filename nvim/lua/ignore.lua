-- What find and grep leave out

local M = {}

-- Folders skipped by exact name, at any depth
M.dirs = {
	".git", "build", "devel", "install", "logs",
	".cache", "node_modules", "__pycache__", ".venv", "venv",
	".pytest_cache", ".mypy_cache", ".ruff_cache",
	".local", "snap", ".npm", ".vscode", ".MathWorks", ".matlab",
	".mozilla", ".kodi", ".zotero", "Zotero", ".dotnet",
	"robot-backup",
}

-- Folders skipped by exact path
M.paths = {
	"~/.config/Claude", "~/.config/google-chrome",
	"~/docker/opencv410/data", "~/docker/opencv413/data",
}

-- File extensions left out
M.ext = { "tmp", "log", "bag" }

local dir_set, path_set, ext_set = {}, {}, {}
for _, d in ipairs(M.dirs) do dir_set[d] = true end
for _, p in ipairs(M.paths) do path_set[vim.fs.normalize(p)] = true end
for _, e in ipairs(M.ext) do ext_set[e] = true end

-- find: is this folder (relative to cwd) left out?
function M.skip_dir(cwd, rel)
	return dir_set[vim.fs.basename(rel)] or path_set[cwd .. "/" .. rel] or false
end

-- find: is this file left out?
function M.skip_file(path)
	return ext_set[path:match("%.([^./]+)$") or ""] or false
end

-- grep: the same rules as rg --glob options (exact paths made relative to cwd)
function M.rg_globs(cwd)
	local globs = {}
	for _, d in ipairs(M.dirs) do globs[#globs + 1] = "!" .. d .. "/" end	-- any depth
	for p in pairs(path_set) do
		if vim.startswith(p, cwd .. "/") then
			globs[#globs + 1] = "!/" .. p:sub(#cwd + 2) .. "/"	-- leading /: this path only
		end
	end
	for _, e in ipairs(M.ext) do globs[#globs + 1] = "!*." .. e end
	return vim.tbl_map(function(g) return "--glob=" .. vim.fn.shellescape(g) end, globs)
end

return M
