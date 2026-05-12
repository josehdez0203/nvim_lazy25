local util = require("lspconfig/util")
return {
	-- capabilities = capabilities,
	cmd = { "typescript-language-server", "--stdio" },
	filetypes = {
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
		-- "javascript.jsx",
		-- "typescript.tsx",
	},
	root_dir = util.root_pattern("tsconfig.json", "jsconfig.json", "package.json", ".git"),
	single_file_support = true,
}
