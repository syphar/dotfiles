return {
	"rachartier/tiny-inline-diagnostic.nvim",
	event = "VeryLazy",
	priority = 1000,
	opts = {
		options = {
			-- also attach to buffers that only get nvim-lint diagnostics (default is LspAttach only)
			overwrite_events = { "LspAttach", "DiagnosticChanged" },
		},
	},
}
