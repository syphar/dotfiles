vim.opt.completeopt = { "menu", "menuone", "noselect" }

local has_words_before = function()
	local line, col = unpack(vim.api.nvim_win_get_cursor(0))
	return col ~= 0 and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match("%s") == nil
end

return {
	{
		"saghen/blink.cmp",
		version = "1.*",
		event = { "InsertEnter", "CmdlineEnter" },
		dependencies = {
			{
				"L3MON4D3/LuaSnip",
				config = function()
					require("dc.snippets")
					vim.keymap.set({ "i", "s" }, "<C-E>", "<Plug>luasnip-next-choice")
				end,
			},
		},
		opts = {
			-- snippets beat equally good matches (blink default: -3 for snippets), better LSP matches still win
			snippets = { preset = "luasnip", score_offset = 0 },
			keymap = {
				preset = "none",
				["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
				["<C-e>"] = { "hide", "fallback" },
				["<C-y>"] = { "select_and_accept", "fallback" },
				["<CR>"] = { "accept", "fallback" },
				["<C-b>"] = { "scroll_documentation_up", "fallback" },
				["<C-f>"] = { "scroll_documentation_down", "fallback" },
				["<Tab>"] = {
					"select_next",
					"snippet_forward",
					function(cmp)
						if has_words_before() then
							return cmp.show()
						end
					end,
					"fallback",
				},
				["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
			},
			completion = {
				list = { selection = { preselect = false, auto_insert = true } },
				ghost_text = { enabled = true },
				documentation = { auto_show = true },
			},
			signature = {
				enabled = true,
				window = { border = "rounded", show_documentation = false },
			},
			sources = {
				default = { "lsp", "snippets", "path", "buffer" },
				providers = {
					snippets = { score_offset = 5 },
				},
			},
			fuzzy = {
				-- blink's default (score, sort_text) with exact matches first
				sorts = { "exact", "score", "sort_text" },
			},
		},
	},
}
