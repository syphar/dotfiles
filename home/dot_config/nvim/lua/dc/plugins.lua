return {
	{ "tpope/vim-projectionist", event = "VeryLazy" },

	-- general plugins
	{ --jump to last edited line in files
		"farmergreg/vim-lastplace",
		event = { "BufRead", "BufWinEnter" },
	},

	{
		"Saecki/crates.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		event = { "BufRead Cargo.toml" },
		config = true,
	},

	-- specific file types
	{ "isobit/vim-caddyfile",             ft = "caddyfile" },
	{ "pest-parser/pest.vim",             ft = "pest" },
	{ "varnishcache-friends/vim-varnish", ft = "vcl" },

	-- generic software dev stuff
	{ "rhysd/committia.vim",              ft = "gitcommit" },
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		opts = {
			map_cr = false,
			map_bs = true,
			map_c_w = false,
			check_ts = true, -- treesitter support
		},
	},
	{
		"nvim-tree/nvim-web-devicons",
		lazy = true,
	},
	{ -- read direnv for vim env
		"direnv/direnv.vim",
		event = "VeryLazy",
	},

	{ "neovim/nvim-lspconfig",         lazy = true },
	{ "ray-x/lsp_signature.nvim",      lazy = true },
	{ "yioneko/nvim-type-fmt",         lazy = true },
}
