--[[
-- Configures telescope (i.e fuzzy finder, previewer etc)
--]]
require("telescope").setup({
	defaults = {
		preview = {
			treesitter = false,
		},
		path_display = { "filename_first" },
	},
})
local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>pf", builtin.find_files, {})
vim.keymap.set("n", "<C-p>", builtin.git_files, {})
vim.keymap.set("n", "<leader>ps", function()
	builtin.live_grep()
end, {})
vim.keymap.set("n", "<leader>pS", function()
	local names = vim.fn.input("Ignore file-name text (case-insensitive, comma-separated): ")
	local paths = vim.fn.input("Ignore file-path segments (case-insensitive, comma-separated; e.g. src/test/java): ")
	local additional_args = {}
	for _, name in ipairs(vim.split(names, ",", { trimempty = true })) do
		name = vim.trim(name)
		if name ~= "" then
			vim.list_extend(additional_args, { "--iglob", "!**/*" .. name .. "*" })
		end
	end
	for _, path in ipairs(vim.split(paths, ",", { trimempty = true })) do
		path = vim.trim(path):gsub("^/+", ""):gsub("/+$", "")
		if path ~= "" then
			vim.list_extend(additional_args, { "--iglob", "!**/*" .. path .. "/**" })
		end
	end

	builtin.live_grep({
		additional_args = function()
			return additional_args
		end,
	})
end, { desc = "Telescope: live grep ignoring file-name and path text" })
