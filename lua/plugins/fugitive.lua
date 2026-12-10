return {
	"tpope/vim-fugitive",
	config = function()
		local group = vim.api.nvim_create_augroup("FugitiveCommitPrefix", { clear = true })
		vim.api.nvim_create_autocmd("BufReadPost", {
			group = group,
			pattern = "COMMIT_EDITMSG",
			callback = function(args)
				local bufnr = args.buf
				local winid = vim.api.nvim_get_current_win()
				if vim.b[bufnr].commit_prefix_prompted then
					return
				end
				vim.b[bufnr].commit_prefix_prompted = true

				local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
				local branch
				for _, line in ipairs(lines) do
					branch = line:match("^# On branch (.+)$")
					if branch then
						break
					end
				end
				if not branch then
					return
				end

				local ticket = branch:match("^([A-Z][A-Z][A-Z]?[A-Z]?%-[0-9][0-9][0-9]?[0-9]?[0-9]?[0-9]?)")
				if not ticket or branch:sub(#ticket + 1, #ticket + 1):match("%d") then
					return
				end

				local first_line = lines[1] or ""
				for _, level in ipairs({ "MAJOR", "MINOR", "PATCH" }) do
					if first_line:find("[" .. level .. "][" .. ticket .. "]", 1, true) == 1 then
						return
					end
				end

				vim.schedule(function()
					if not vim.api.nvim_buf_is_loaded(bufnr) then
						return
					end

					vim.ui.select({ "Yes", "No" }, { prompt = "Is this a feature?" }, function(feature)
						if feature ~= "Yes" then
							return
						end

						vim.ui.select({ "MAJOR", "MINOR", "PATCH" }, { prompt = "Change type:" }, function(level)
							if not level or not vim.api.nvim_buf_is_loaded(bufnr) then
								return
							end

							local prefix = "[" .. level .. "][" .. ticket .. "] "
							vim.api.nvim_buf_set_lines(bufnr, 0, 0, false, { prefix })
							if vim.api.nvim_win_is_valid(winid) and vim.api.nvim_win_get_buf(winid) == bufnr then
								vim.api.nvim_set_current_win(winid)
								vim.api.nvim_win_set_cursor(winid, { 1, #prefix - 1 })
								vim.cmd("startinsert!")
							end
						end)
					end)
				end)
			end,
		})

		vim.keymap.set("n", "<leader>go", function()
			pcall(vim.cmd, "diffget //2")
		end, { silent = true, desc = "Diffget ours (stage 2)" })
		vim.keymap.set("n", "<leader>gt", function()
			pcall(vim.cmd, "diffget //3")
		end, { silent = true, desc = "Diffget theirs (stage 3)" })
	end,
}
