local M = {}

local function split_lower(input)
	local out = {}
	for _, v in ipairs(vim.split(input or "", ",", { trimempty = true })) do
		v = vim.trim(v):lower()
		if v ~= "" then
			table.insert(out, v)
		end
	end
	return out
end

local function contains_any(text, needles)
	for _, needle in ipairs(needles) do
		if text:find(needle, 1, true) then
			return true
		end
	end
	return false
end

local function references_ignoring_filename()
	vim.ui.input({ prompt = "Ignore file-name text (case-insensitive, comma-separated): " }, function(names_input)
		if names_input == nil then
			return
		end

		vim.ui.input({
			prompt = "Ignore file-path segments (case-insensitive, comma-separated; e.g. src/test/java): ",
		}, function(paths_input)
			if paths_input == nil then
				return
			end

			local ignored_names = split_lower(names_input)
			local ignored_paths = {}
			for _, p in ipairs(split_lower(paths_input)) do
				p = p:gsub("^/+", ""):gsub("/+$", "")
				if p ~= "" then
					table.insert(ignored_paths, p)
				end
			end

			vim.lsp.buf.references(nil, {
				on_list = function(list)
					local items = {}
					for _, item in ipairs(list.items) do
						local filename = (item.filename or ""):lower()
						local dir = vim.fs.dirname(filename) .. "/"
						if
							not contains_any(vim.fs.basename(filename), ignored_names)
							and not contains_any(dir, ignored_paths)
						then
							table.insert(items, item)
						end
					end

					if #items == 0 then
						vim.notify("No references remain after filtering")
						return
					end

					list.items = items
					vim.fn.setqflist({}, " ", list)
					vim.cmd("botright copen")
				end,
			})
		end)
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
