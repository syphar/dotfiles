vim.filetype.add({
	extension = {
		crs = "rust",
		goml = "goml",
		soql = "soql",
	},
	filename = {
		[".sqlfluff"] = "cfg",
		["Caddyfile"] = "caddyfile",
		["docker-bake.hcl"] = "hcl.docker-bake",
		["docker-bake.json"] = "json.docker-bake",
		["docker-bake.override.hcl"] = "hcl.docker-bake",
		["docker-bake.override.json"] = "json.docker-bake",
		["poetry.lock"] = "toml",
		["nginx.conf.erb"] = "nginx",
		[".envrc"] = "direnv",
	},
	pattern = {
		["%.env%.%w+"] = "sh",
		["Dockerfile%-.+"] = "dockerfile",
		["Dockerfile%..+"] = "dockerfile",
		["justfile%.%w+"] = "just",
		["Justfile%.%w+"] = "just",
	},
})
