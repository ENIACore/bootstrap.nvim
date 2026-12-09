-- telescope installation via lazy
return {
	"nvim-telescope/telescope.nvim",
	branch = "master",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-telescope/telescope-ui-select.nvim",
	},
	config = function()
		require("telescope").setup({
			extensions = {
				["ui-select"] = {
					require("telescope.themes").get_dropdown({
						initial_mode = "normal",
					}),
				},
			},
		})
		require("telescope").load_extension("ui-select")
	end,
}
