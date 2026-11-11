local M = {}

local function references_ignoring_filename()
	vim.ui.input({ prompt = "Ignore file-name text (case-insensitive, comma-separated): " }, function(input)
		if input == nil then
			return
		end

		local ignored_names = {}
		for _, name in ipairs(vim.split(input, ",", { trimempty = true })) do
			name = vim.trim(name):lower()
			if name ~= "" then
				table.insert(ignored_names, name)
			end
		end

		vim.lsp.buf.references(nil, {
			on_list = function(list)
				local items = {}
				for _, item in ipairs(list.items) do
					local filename = vim.fs.basename(item.filename or ""):lower()
					local ignored = false
					for _, name in ipairs(ignored_names) do
						if filename:find(name, 1, true) then
							ignored = true
							break
						end
					end

					if not ignored then
						table.insert(items, item)
					end
				end

				if #items == 0 then
					vim.notify("No references remain after filename filtering")
					return
				end

				list.items = items
				vim.fn.setqflist({}, " ", list)
				vim.cmd("botright copen")
			end,
		})
	end)
end

M.on_attach_remap = function(_, bufnr)
	local opts = { buffer = bufnr, remap = false }

	vim.keymap.set("n", "grR", references_ignoring_filename, opts)

	vim.keymap.set("n", "<leader>cl", function()
		local is_enabled = vim.lsp.codelens.is_enabled(opts)
		vim.lsp.codelens.enable(not is_enabled, opts)
	end, opts)

	-- Jump to definition
	vim.keymap.set("n", "gd", function()
		vim.lsp.buf.definition({ border = "rounded" })
	end, opts)
	-- Display information
	vim.keymap.set("n", "K", function()
		vim.lsp.buf.hover({ border = "rounded" })
	end, opts)
	-- grr shows all references
	-- gri shows implementation
	-- grt shows type definition
	-- grn renames the symbol under the cursor
	-- gra opens code actions
	-- grx run code lense action under cursor
	-- Search symbols across project
	vim.keymap.set("n", "<leader>gws", function()
		vim.lsp.buf.workspace_symbol()
	end, opts)

	--???
	vim.keymap.set("n", "<C-h>", function()
		vim.lsp.buf.signature_help({ border = "rounded" })
	end, opts)
end

return M
