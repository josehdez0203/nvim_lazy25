return {
	"nvim-flutter/flutter-tools.nvim",
	lazy = false,
	dependencies = {
		"nvim-lua/plenary.nvim",
		"stevearc/dressing.nvim", -- optional for vim.ui.select
	},
	config = function()
		local ok, flutter_tools = pcall(require, "flutter-tools")
		if not ok then
			vim.notify("flutter-tools failed to load: " .. tostring(flutter_tools), vim.log.levels.ERROR)
			return
		end
		flutter_tools.setup({
			default_run_args = nil,
			widget_guides = {
				enabled = true,
			},
			decorations = {
				statusline = {
					app_version = true,
					device = true,
				},
			},
			closing_tags = {
				highlight = "Comment", -- highlight for the closing tag
				prefix = "//", -- character to use for close tag e.g. > Widget
				enabled = true, -- set to false to disable
			},
			dev_log = {
				enabled = true,
				notify_errors = false, -- if there is an error whilst running then notify the user
				open_cmd = "54vs", -- command to use to open the log buffer
				focus_on_open = false,
				filter = function(linea)
					-- "EGL_emulation|InputMethodManager|TextInput|I/flutter"
					local ignore_patterns = {
						"EGL_emulation",
						"InputMethodManager",
						"TextInput",
						"D/InsetsController",
					}
					for _, pattern in ipairs(ignore_patterns) do
						if linea:find(pattern) then
							return false
						end
					end
					return true
				end,
			},
			lsp = {
				color = {
					enabled = true,
					background = true,
					virtual_text = false,
				},
			},
		}) -- use defaults
		local tel_ok, tel_err = pcall(function()
			require("telescope").load_extension("flutter")
		end)
		if not tel_ok then
			vim.notify("Failed to load telescope flutter extension: " .. tostring(tel_err), vim.log.levels.WARN)
		end
		vim.keymap.set("n", "<C-t>", "<CMD>Telescope flutter commands<CR>", {})
		-- vim.keymap.set("n", "<space>f", "<C-W>K", {})
		vim.keymap.set("n", "<space>s", ":54vsplit<CR>", {})
	end,
}
