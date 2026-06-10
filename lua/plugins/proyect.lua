return {
	{
		"nvim-telescope/telescope-project.nvim",
		dependencies = {
			"nvim-telescope/telescope.nvim",
		},
		config = function()
			require("core.utils").map("n", "<C-p>", ":lua require'telescope'.extensions.project.project{}<CR>")
		end,
	},
}
