" 88 is black format default
setlocal textwidth=88
setlocal colorcolumn=89

" setlocal foldlevelstart=0
" setlocal foldlevel=0

setlocal suffixesadd+=.py,__init__.py

lua << EOF
vim.keymap.set("n", "<leader>w", function()
	-- choose from files inside current virtualenv
	require("fzf-lua").files({
		cwd = vim.env.VIRTUAL_ENV,
		fd_opts = [[--color=never --type f --hidden --no-ignore '.*\.pyi?$']],
	})
end, { buffer = true, silent = true })
EOF
