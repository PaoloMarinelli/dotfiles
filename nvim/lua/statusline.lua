-- Function to get the branch name
vim.api.nvim_create_autocmd("BufEnter", {
	callback = function()
		local path = vim.fn.resolve(vim.fn.expand("%:p"))
		-- Repo root found by looking for .git in the parent folders: no git process needed
		local root = path ~= "" and vim.fs.root(path, ".git") or nil
		if root then
			-- -C: ask the file's repo, not the one nvim was started in
			local branch =  vim.fn.system("git -C " .. vim.fn.shellescape(root) .. " branch --show-current 2>/dev/null"):gsub("%s+$", "")
			vim.b.git_branch = branch ~= "" and (branch .. " 󰘬") or nil
			vim.b.rel_path = path:sub(#root + 2)
		else
			vim.b.git_branch = nil
			vim.b.rel_path = vim.fn.expand("%:p:~")
		end
	end,
})

vim.o.statusline = "%{get(b:,'git_branch','')} "
	.. "%{get(b:,'rel_path','')}"
	.. " %m"
