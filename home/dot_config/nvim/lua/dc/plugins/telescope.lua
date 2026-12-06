return {
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			{ "nvim-lua/plenary.nvim" },
		},
		config = function()
			local config_with_preview = {
				layout_config = {
					preview_cutoff = 40,
					prompt_position = "bottom",
				},
			}
			require("telescope").setup({
				defaults = {
					scroll_strategy = "cycle",
					layout_strategy = "center",
					layout_config = {
						width = function(_, max_columns, _)
							return math.min(
								math.max(
									math.floor(max_columns * 0.6), -- 60% width
									80  -- minimum 80 chars
								),
								max_columns - 10 -- padding of 5
							)
						end,
						height = 0.5,
						preview_cutoff = 120,
						prompt_position = "bottom",
					},
					theme = "dropdown",
					dynamic_preview_title = true,
				},
				pickers = {
					tags = config_with_preview,
					treesitter = config_with_preview,
					live_grep = config_with_preview,
					grep_string = config_with_preview,
					git_bcommits = config_with_preview,
					git_branches = config_with_preview,
					lsp_code_actions = config_with_preview,
				},
			})
		end,
		cmd = { "Telescope" },
	},
	{
		"folke/todo-comments.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		lazy = false, -- highlighting doesn't work without loading this plugin
		config = true,
		cmd = { "TodoTelescope" },
		keys = {
			{ "<leader>td", "<cmd>TodoTelescope<cr>", "n" },
		},
	},
}
