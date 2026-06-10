return {
	{
		"nvim-telescope/telescope-project.nvim",
		dependencies = {
			"nvim-telescope/telescope.nvim",
		},
		config = function()
			vim.keymap.set("n", "<C-p>", function()
				local ok, telescope = pcall(require, "telescope")
				if ok then
					local ext_ok, ext_err = pcall(telescope.extensions.project.project)
					if not ext_ok then
						vim.notify("telescope-project failed: " .. tostring(ext_err), vim.log.levels.WARN)
					end
				else
					vim.notify("Telescope not available: " .. tostring(telescope), vim.log.levels.WARN)
				end
			end, { noremap = true, silent = true })
		end,
	},
}
