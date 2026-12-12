-- LSP with the built-in client: each server starts only if it is in PATH

vim.filetype.add({
	-- ROS files to be read as XML
	extension = { launch = 'xml', xacro = 'xml', urdf = 'xml', sdf = 'xml' },
	-- Compose files: Neovim reads them as plain yaml, so docker_language_server would never start
	filename = {
		['compose.yaml'] = 'yaml.docker-compose',
		['compose.yml'] = 'yaml.docker-compose',
		['docker-compose.yaml'] = 'yaml.docker-compose',
		['docker-compose.yml'] = 'yaml.docker-compose',
	},
})

-- Setting up all the servers
local servers = {
	-- C/C++. For ROS compile_commands.json is needed: see README
	clangd = {
		cmd = { 'clangd', '--background-index', '--clang-tidy', '--header-insertion=never' },
		filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' },
		root_markers = { '.clangd', 'compile_commands.json', 'compile_flags.txt', '.git' },
	},

	-- Python
	basedpyright = {
		cmd = { 'basedpyright-langserver', '--stdio' },
		filetypes = { 'python' },
		root_markers = { 'pyrightconfig.json', 'pyproject.toml', 'setup.py', 'setup.cfg', 'package.xml', '.git' },
		settings = {
			basedpyright = {
				analysis = {
					typeCheckingMode = 'standard',
					autoSearchPaths = true,
					diagnosticMode = 'openFilesOnly',
				},
			},
		},
	},

	-- Python
	ruff = {
		cmd = { 'ruff', 'server' },
		filetypes = { 'python' },
		root_markers = { 'pyproject.toml', 'ruff.toml', '.ruff.toml', 'package.xml', '.git' },
		-- Hover (K) is left to basedpyright, otherwise it shows two docs
		on_attach = function(client)
			client.server_capabilities.hoverProvider = false
		end,
	},

	-- Lua
	lua_ls = {
		cmd = { 'lua-language-server' },
		filetypes = { 'lua' },
		root_markers = { '.luarc.json', '.luarc.jsonc', '.git' },
		settings = {
			Lua = {
				runtime = { version = 'LuaJIT' },
				workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
			},
		},
	},

	-- Bash and sh. Not zsh: no LSP server understands it
	bashls = {
		cmd = { 'bash-language-server', 'start' },
		filetypes = { 'sh', 'bash' },	-- not zsh: shellcheck only knows sh/bash and flags valid zsh as errors
		root_markers = { '.git' },
	},

	-- Docker 
	docker_language_server = {
		cmd = { 'docker-language-server', 'start', '--stdio' },
		filetypes = { 'dockerfile', 'yaml.docker-compose' },
		root_markers = { 'Dockerfile', 'compose.yaml', 'compose.yml', 'docker-compose.yaml', 'docker-compose.yml', '.git' },
		get_language_id = function(_, ft)
			return ft == 'yaml.docker-compose' and 'dockercompose' or ft
		end,
	},

	-- CMakeLists.txt
	neocmake = {
		cmd = { 'neocmakelsp', 'stdio' },
		filetypes = { 'cmake' },
		root_markers = { '.neocmake.toml', '.git', 'build', 'cmake' },
	},

	-- XML: package.xml, launch .xml, URDF, xacro
	lemminx = {
		cmd = { 'lemminx' },
		filetypes = { 'xml', 'xsd', 'xslt', 'svg' },
		root_markers = { '.git' },
	},

	-- YAML for ROS parameters
	yamlls = {
		cmd = { 'yaml-language-server', '--stdio' },
		filetypes = { 'yaml', 'yaml.docker-compose' },
		root_markers = { '.git' },
		settings = { redhat = { telemetry = { enabled = false } } },
	},
}

-- Enable lsp for all servers if executable is found
for name, config in pairs(servers) do
	if vim.fn.executable(config.cmd[1]) == 1 then
		vim.lsp.config(name, config)
		vim.lsp.enable(name)
	end
end

-- Errors and warning at END LINE
vim.diagnostic.config({
	virtual_text = true,
	severity_sort = true,
	float = { border = 'rounded' },
})

-- Auto completion 
vim.o.completeopt = 'menuone,noselect,popup,preview'

vim.api.nvim_create_autocmd('LspAttach', {
	callback = function(args)
		-- Completion while typing (Tab/Shift-Tab move, Enter confirms), for every server
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client ~= nil and client:supports_method('textDocument/completion') then
			vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })

			-- autotrigger only fires on the server's trigger characters ('.', '::', ...): once the
			-- menu closes (typo, backspace) it never comes back. Reopen it on every change that
			-- leaves the cursor after a word character.
			local group = vim.api.nvim_create_augroup('lsp_completion_retrigger_' .. args.buf, { clear = true })
			local just_completed = false
			vim.api.nvim_create_autocmd('CompleteDone', {
				group = group,
				buffer = args.buf,
				callback = function()
					-- an entry was accepted: don't reopen the menu on the word just inserted
					just_completed = next(vim.v.completed_item) ~= nil
				end,
			})
			vim.api.nvim_create_autocmd('TextChangedI', {
				group = group,
				buffer = args.buf,
				callback = function()
					if just_completed then
						just_completed = false
						return
					end
					if vim.fn.pumvisible() == 1 then return end
					local col = vim.api.nvim_win_get_cursor(0)[2]
					local before = vim.api.nvim_get_current_line():sub(1, col)
					if vim.fn.match(before, [[\k$]]) ~= -1 then
						vim.lsp.completion.get()
					end
				end,
			})
		end
	end,
})

-- Completion menu keys: Tab / Shift-Tab move, Enter confirms the selected entry.
-- With the menu closed (or nothing selected) they keep their normal meaning.
vim.keymap.set('i', '<Tab>', function()
	return vim.fn.pumvisible() == 1 and '<C-n>' or '<Tab>'
end, { expr = true, desc = 'next completion entry' })
vim.keymap.set('i', '<S-Tab>', function()
	return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>'
end, { expr = true, desc = 'previous completion entry' })
vim.keymap.set('i', '<CR>', function()
	if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ 'selected' }).selected ~= -1 then
		return '<C-y>'
	end
	return '<CR>'
end, { expr = true, desc = 'confirm completion entry' })

-- Neovim shortcuts for lsp
-------------------------------------
--   K     	| documentation
--   grn  	| rename
--   gra  	| code action
--   grr   	| reference
--   gri  	| implementation
--   gO  	| file symbols 
--   <C-]> 	| definition
--   [d ]d  	| diagnostics (previous, next)
--   <C-w>d 	| error details (cursor)
--   gq    	| format selection with server
