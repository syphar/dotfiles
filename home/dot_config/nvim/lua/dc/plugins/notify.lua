-- load mini.notify on the first notification, then hand vim.notify over to it
vim.notify = function(...)
	require("mini.notify")
	local level = { duration = 1000 }
	vim.notify = MiniNotify.make_notify({ ERROR = level, WARN = level, INFO = level })
	return vim.notify(...)
end

-- same name as nvim-notify's history command
vim.api.nvim_create_user_command("Notifications", function()
	require("mini.notify").show_history()
end, { desc = "Show notification history" })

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
