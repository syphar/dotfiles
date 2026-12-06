local M = {}
vim.lsp.log.set_level("error")

-- server-specific settings live in after/lsp/<name>.lua and are merged on top of
-- nvim-lspconfig's defaults; servers without extra settings only need to be listed here.
local servers = {
	"ansiblels",
	"bashls",
	"clangd",
	"docker_language_server",
	"elixirls",
	"emmylua_ls",
	"gopls",
	"harper_ls",
	"jdtls",
	"just",
	"kotlin_language_server",
	"marksman",
	"ruff",
	"tailwindcss",
	"terraformls",
	"tflint",
	"tombi",
	"tsc",
	"ty",
	"vimls",
	"yamlls",
}

-- I prefer treesitter highlighting over LSP semantic tokens for these
local no_semantic_tokens = {
	["docker_language_server"] = true,
	["rust-analyzer"] = true,
	["terraformls"] = true,
	["ty"] = true,
}

local function on_attach(client, bufnr)
	local opts = { buffer = bufnr, silent = true }

	vim.keymap.set("n", "<F2>", vim.lsp.buf.rename, opts)
	vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
	vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
	vim.keymap.set("n", "gT", vim.lsp.buf.type_definition, opts)
	vim.keymap.set("n", "gI", vim.lsp.buf.implementation, opts)

	local ft = vim.bo[bufnr].filetype

	if client:supports_method("textDocument/codeAction") then
		vim.keymap.set({ "n", "v" }, "<leader>a", function()
			if ft == "rust" then
				vim.cmd.RustLsp("codeAction")
			else
				vim.lsp.buf.code_action()
			end
		end, opts)
	end

	vim.keymap.set("n", "<leader>d", function()
		-- Keep diagnostics floats out of the way when completion is visible.
		if vim.fn.pumvisible() ~= 1 then
			if ft == "rust" then
				vim.cmd.RustLsp({ "renderDiagnostic", "current" })
			else
				vim.diagnostic.open_float(0, { focusable = false, scope = "line" })
			end
		end
	end, opts)

	if client:supports_method("textDocument/documentHighlight") and ft ~= "lua" then
		local augroup = vim.api.nvim_create_augroup("lsp_document_highlight" .. client.name .. "_" .. bufnr, {})
		vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
			group = augroup,
			buffer = bufnr,
			callback = vim.lsp.buf.document_highlight,
		})
		vim.api.nvim_create_autocmd("CursorMoved", {
			group = augroup,
			buffer = bufnr,
			callback = vim.lsp.buf.clear_references,
		})
	end

	if client:supports_method("textDocument/inlayHint") then
		vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
	end

	if no_semantic_tokens[client.name] then
		client.server_capabilities.semanticTokensProvider = nil
	end
end

function M.lsp_setup()
	require("lspconfig") -- puts nvim-lspconfig's lsp/*.lua defaults on the runtimepath

	-- defaults for every server, including rust-analyzer started by rustaceanvim
	vim.lsp.config("*", {
		capabilities = require("blink.cmp").get_lsp_capabilities(),
		flags = { debounce_text_changes = vim.o.updatetime },
	})

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("dc_lsp_attach", { clear = true }),
		callback = function(args)
			on_attach(assert(vim.lsp.get_client_by_id(args.data.client_id)), args.buf)
		end,
	})

	vim.lsp.enable(servers)

	vim.api.nvim_create_autocmd({ "DiagnosticChanged" }, {
		group = vim.api.nvim_create_augroup("update_diagnostic_loclist", {}),
		callback = function(ev)
			if ev.buf ~= vim.api.nvim_get_current_buf() then
				return
			end
			vim.diagnostic.setloclist({ open = false })
		end,
	})

	vim.diagnostic.config({
		-- signs = true,
		signs = {
			text = {
				[vim.diagnostic.severity.ERROR] = "",
				[vim.diagnostic.severity.WARN] = "",
				[vim.diagnostic.severity.HINT] = "",
				[vim.diagnostic.severity.INFO] = "",
			},
		},
		underline = true,
		update_in_insert = false,
		severity_sort = true,
		virtual_text = false, -- tiny-inline-diagnostic.nvim renders inline diagnostics
		float = {
			source = true,
		},
	})
end

return M
