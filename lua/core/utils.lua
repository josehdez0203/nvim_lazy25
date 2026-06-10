local M = {}

M.keymap_opts = { noremap = true, silent = true }

function M.map(mode, lhs, rhs, opts)
	opts = vim.tbl_extend("force", M.keymap_opts, opts or {})
	vim.keymap.set(mode, lhs, rhs, opts)
end

return M
