-- tinymist's built-in live preview, opens in the browser
vim.api.nvim_buf_create_user_command(0, "TypstPreview", function()
	local client = vim.lsp.get_clients({ bufnr = 0, name = "tinymist" })[1]
	if not client then
		vim.notify("tinymist is not attached", vim.log.levels.WARN)
		return
	end
	client:exec_cmd({ title = "Typst preview", command = "tinymist.startDefaultPreview" }, { bufnr = 0 })
end, { desc = "Open live preview in browser" })
