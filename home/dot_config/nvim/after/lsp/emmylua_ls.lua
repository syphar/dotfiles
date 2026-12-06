-- project settings (LuaJIT) live in .emmyrc.json; the library list depends on the
-- installed plugins, so it's computed here: every runtime path's lua/ dir
-- (neovim runtime + each plugin), so `require("blink.cmp")` etc. resolve.
-- My own config is left out: library files don't get diagnostics.
local config_lua = vim.fs.joinpath(vim.fn.stdpath("config"), "lua")
local library = vim.tbl_filter(function(dir)
	return vim.fs.normalize(dir) ~= config_lua
end, vim.api.nvim_get_runtime_file("lua", true))

return {
	workspace_required = true, -- no server for lua files outside a project
	settings = {
		emmylua = {
			workspace = {
				library = library,
			},
		},
	},
}
