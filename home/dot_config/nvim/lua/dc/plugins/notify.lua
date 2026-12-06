-- load mini.notify on the first notification, then hand vim.notify over to it
vim.notify = function(...)
	require("mini.notify")
	local level = { duration = 1000 }
	vim.notify = MiniNotify.make_notify({ ERROR = level, WARN = level, INFO = level })
	return vim.notify(...)
end

return {
	"nvim-mini/mini.notify",
	version = false,
	lazy = true,
	opts = {
		content = {
			format = function(notif)
				return notif.msg
			end,
		},
		-- LSP progress is shown in lualine via lsp-progress.nvim
		lsp_progress = { enable = false },
	},
}
