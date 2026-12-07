local fzf = function(picker, opts)
	return function()
		require("fzf-lua")[picker](opts)
	end
end

-- pickers that get a preview (above the results, like the old telescope "center" layout)
local with_preview = {
	winopts = { height = 0.8, preview = { hidden = false } },
}

return {
	{
		"ibhagwan/fzf-lua",
		cmd = { "FzfLua" },
		init = function()
			-- lazy-load fzf-lua on first vim.ui.select; register_ui_select replaces this function
			vim.ui.select = function(...)
				require("fzf-lua").register_ui_select()
				return vim.ui.select(...)
			end
		end,
		opts = {
			-- centered dropdown, 60% wide (min 80 cols, 5 cols padding), prompt at the bottom
			winopts = function()
				local cols = vim.o.columns
				local width = math.min(math.max(math.floor(cols * 0.6), 80), cols - 10)
				return {
					width = width / cols,
					height = 0.5,
					row = 0.5,
					preview = { hidden = true, layout = "vertical", vertical = "up:50%" },
				}
			end,
			fzf_opts = { ["--layout"] = "default" },
			-- like telescope's <C-q>: send all results to quickfix (enter on multiple = qf)
			keymap = { fzf = { true, ["ctrl-q"] = "select-all+accept" } },
			files = { hidden = false },
			git = {
				files = { cmd = "git ls-files --exclude-standard --cached --others" },
			},
			grep = vim.tbl_deep_extend("force", with_preview, {
				rg_opts = "--column --line-number --no-heading --color=always --smart-case "
					.. "--max-columns=4096 --hidden -g '!.git' -e",
			}),
			tags = with_preview,
			lsp = {
				symbols = vim.tbl_deep_extend("force", with_preview, {
					headers = false, -- hide the "Regex filter: <function>" header
					-- locals and module-level variables are noise in a symbol list
					regex_filter = function(item)
						return item.kind ~= "Variable"
					end,
				}),
			},
		},
		keys = {
			{
				"<C-P>",
				function()
					-- pick from git-files if inside git repository,
					-- otherwise use find_files from the current project root
					local path = vim.api.nvim_buf_get_name(0)
					if path == "" then
						path = vim.uv.cwd()
					end
					local is_inside_working_tree = vim.fs.find({ ".git" }, { path = path, upward = true })[1]

					if is_inside_working_tree then
						require("fzf-lua").git_files()
					else
						require("fzf-lua").files({ follow = true })
					end
				end,
			},
			{ "<leader>f", fzf("lsp_document_symbols") },
			{ "<leader>F", fzf("tags") },
			{ "<leader>w", fzf("lsp_live_workspace_symbols") },
			{ "<leader>m", fzf("buffers") },
			{ "<leader>ht", fzf("helptags") },
			-- globs after ` -- `, e.g. `foo -- *.lua !*spec*`
			{ "<leader>rg", fzf("live_grep") },
		},
	},
	{
		"folke/todo-comments.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		lazy = false, -- highlighting doesn't work without loading this plugin
		config = true,
		keys = {
			{ "<leader>td", "<cmd>TodoFzfLua<cr>", "n" },
		},
	},
}
