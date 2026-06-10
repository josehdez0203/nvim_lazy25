local function safe_require(module, description)
	local ok, err = pcall(require, module)
	if not ok then
		vim.notify("Failed to load " .. description .. ": " .. err, vim.log.levels.ERROR)
	end
end

safe_require("core.options", "general options")
safe_require("core.keymaps", "general keymaps")
safe_require("core.snippets", "custom code snippets")

-- Set up the Lazy plugin manager
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		error("Error cloning lazy.nvim:\n" .. out)
	end
end
vim.opt.rtp:prepend(lazypath)

-- Set up plugins
require("lazy").setup({
	spec = { import = "plugins" },
})
-- require("lazy").setup("plugins")
vim.keymap.set("n", "<leader>l", "<cmd>Lazy<CR>", { desc = "Lazy" })
-- require("autoload")
-- vim.cmd([[set clipboard+=unnamedplus ]])
vim.cmd([[colorscheme catppuccin-macchiato]])
-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
