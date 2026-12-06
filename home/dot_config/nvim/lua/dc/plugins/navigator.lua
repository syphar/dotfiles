return {
	-- move/resize between vim and tmux splits with C-hjkl / M-hjkl
	"smart-splits-nvim/smart-splits.nvim",
	version = "^3",
	lazy = false, -- must load at startup so tmux sees @pane-is-vim
	dependencies = {
		{ "smart-splits-nvim/backend-tmux", main = "smart-splits-backend-tmux" },
	},
	opts = {
		mux = { backend = "smart-splits-backend-tmux" },
	},
	keys = {
		{ "<C-h>", function() require("smart-splits").move_cursor_left() end },
		{ "<C-j>", function() require("smart-splits").move_cursor_down() end },
		{ "<C-k>", function() require("smart-splits").move_cursor_up() end },
		{ "<C-l>", function() require("smart-splits").move_cursor_right() end },
		{ "<M-h>", function() require("smart-splits").resize_left() end },
		{ "<M-j>", function() require("smart-splits").resize_down() end },
		{ "<M-k>", function() require("smart-splits").resize_up() end },
		{ "<M-l>", function() require("smart-splits").resize_right() end },
	},
}
