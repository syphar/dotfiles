-- don't count {} as jumps for the jumplist
-- see https://superuser.com/a/836924/1124707
local opts = { silent = true }
vim.keymap.set("n", "}", [[:<C-u>execute "keepjumps norm! " . v:count1 . "}"<CR>]], opts)
vim.keymap.set("n", "{", [[:<C-u>execute "keepjumps norm! " . v:count1 . "{"<CR>]], opts)

-- turn off search highlight
vim.keymap.set("n", "<leader><space>", ":nohlsearch<CR>")

-- open/close folds with spacebar
vim.keymap.set("n", "<space>", "za")

-- show current file on master
vim.keymap.set("n", "<leader>em", function()
	-- Check if 'master' exists
	local branches = vim.fn.systemlist("git branch -a")
	if vim.tbl_contains(branches, "  remotes/origin/master") then
		vim.cmd(":Gedit master:%")
	elseif vim.tbl_contains(branches, "  remotes/origin/main") then
		vim.cmd(":Gedit main:%")
	else
		vim.notify("Neither 'master' nor 'main' branch found", vim.log.levels.ERROR)
	end
end, { desc = "Edit current file on main branch" })

-- Keep the workspace diagnostics quickfix list live without replacing other
-- quickfix uses (for example grep or compiler output).
local diagnostics_qf_title = "Workspace diagnostics"

local function severity_sorted_diagnostics()
	local diagnostics = vim.diagnostic.get()
	local sorted = {}

	-- Keep rust-analyzer's original order within a severity for now. Locality
	-- ordering can be added independently later.
	for severity = vim.diagnostic.severity.ERROR, vim.diagnostic.severity.HINT do
		for _, diagnostic in ipairs(diagnostics) do
			if diagnostic.severity == severity then
				table.insert(sorted, diagnostic)
			end
		end
	end

	return sorted
end

local function diagnostics_to_qf_items(diagnostics)
	local items = {}
	for _, diagnostic in ipairs(diagnostics) do
		-- toqflist sorts a whole list by buffer and position. Converting one
		-- diagnostic at a time preserves the severity-first order above.
		table.insert(items, vim.diagnostic.toqflist({ diagnostic })[1])
	end
	return items
end

local function update_diagnostics_qflist(open)
	vim.diagnostic.setqflist({
		open = open,
		title = diagnostics_qf_title,
	})

	-- vim.diagnostic.setqflist does not sort its input. Replace the just-set
	-- list with the same items grouped by severity.
	vim.fn.setqflist({}, "r", {
		title = diagnostics_qf_title,
		items = diagnostics_to_qf_items(severity_sorted_diagnostics()),
	})
end

-- Set workspace diagnostics into quickfix and keep this list updated as LSP
-- diagnostics are published (for example after a save or a rust-analyzer run).
vim.keymap.set("n", "<leader>qf", function()
	update_diagnostics_qflist(true)
end, { desc = "Workspace diagnostics in quickfix" })

vim.api.nvim_create_autocmd("DiagnosticChanged", {
	group = vim.api.nvim_create_augroup("update_diagnostic_qflist", {}),
	callback = function()
		-- DiagnosticChanged fires before Neovim has finished updating its
		-- diagnostic cache, so refresh on the next event-loop tick.
		vim.schedule(function()
			if vim.fn.getqflist({ title = 1 }).title == diagnostics_qf_title then
				update_diagnostics_qflist(false)
			end
		end)
	end,
})

-- git blame for the current file
vim.keymap.set("n", "<leader>gb", ":Git blame <CR>")

-- terminal mode
-- back to normal mode for scrolling via <Esc>
vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]])

-- https://vim.fandom.com/wiki/Search_for_current_word_in_multiple_files
vim.keymap.set("n", "gw", ":silent grep <cword> <CR>")
vim.keymap.set("n", "gW", ":silent grep '\\b<cword>\\b' <CR>")
-- grep selection
vim.keymap.set(
	"v",
	"gw",
	[[y:execute 'silent grep "' . escape('<C-r>"', '\^$.|?*+"()[]{}-') . '"' <CR>]],
	{ replace_keycodes = true, expr = true }
)

vim.keymap.set("n", "<F3>", "<cmd>lwindow<cr>") -- only open with content, close when empty
vim.keymap.set("n", "<F4>", "<cmd>cwindow<cr>") --  same
vim.keymap.set("n", "<F9>", "<cmd>lprevious<cr>")
vim.keymap.set("n", "<F10>", "<cmd>lnext<cr>")
vim.keymap.set("n", "<F11>", "<cmd>cprevious<cr>")
vim.keymap.set("n", "<S-F11>", "<cmd>cpfile<cr>")
vim.keymap.set("n", "<F12>", "<cmd>cnext<cr>")
vim.keymap.set("n", "<S-F12>", "<cmd>cnfile<cr>")

-- Visual shifting (does not exit Visual mode)
vim.keymap.set("v", "<", "<gv")
vim.keymap.set("v", ">", ">gv")

-- Substitute in line
-- from https://www.reddit.com/r/vim/comments/umo2kt/tiny_keymap_that_can_replace_a_lot/
vim.cmd([[vnoremap sw "zy:%s/<C-r>z//g<Left><Left>]])
vim.cmd([[nnoremap sw "zyiw:%s/<C-r>z//g<Left><Left>]])

-- common command typos .. (W, Wq WQ)
local command_abbrev = {
	E = "e",
	W = "w",
	WQ = "wq",
	Wq = "wq",
	Wa = "wa",
	WA = "wa",
	Q = "q",
	QA = "qa",
	Qa = "qa",
	Vsp = "vsp",
	On = "on",
	-- grep should always be silent
	grep = "silent grep",
}
for old, new in pairs(command_abbrev) do
	vim.cmd("cnoreabbrev " .. old .. " " .. new)
end

-- open quickfix after grep
vim.api.nvim_create_autocmd("QuickFixCmdPost", {
	pattern = "grep",
	group = vim.api.nvim_create_augroup("quickfix", {}),
	command = "copen",
})

-- disable the command-line window mapping, I always end up
-- there by accident and never need it.
-- https://vi.stackexchange.com/q/457/27498
vim.cmd("map q: <Nop>")

-- clear multicursors (see :h multicursor), the default <C-l> is used by smart-splits
vim.keymap.set("n", "<leader>Q", function()
	vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
end, { desc = "Clear multicursors" })

-- ; as <C-w> to quickly reach window/split control
vim.keymap.set("n", ";", "<C-w>")

-- new mapping, new file next to the currently open one
vim.keymap.set("n", "<leader>n", function()
	vim.ui.input({ prompt = "filename" }, function(input)
		if not input then
			return
		end
		vim.cmd("e %:h/" .. input)
	end)
end)
