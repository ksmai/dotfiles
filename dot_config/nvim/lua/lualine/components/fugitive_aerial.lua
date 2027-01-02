local M = require("lualine.components.aerial"):extend()

local function get_fugitive_symbols()
	local ret = {}
	local config = require("aerial.config")

	local heading_line = vim.fn.search([[^[A-Z][a-z][^:]*\ze (\d\++\=)$]], "bnWc")
	if heading_line > 0 then
		local heading = vim.api.nvim_buf_get_lines(0, heading_line - 1, heading_line, false)[1]:gsub(" %(%d+%+?%)$", "")
		if heading then
			table.insert(ret, {
				kind = "Interface",
				icon = config.get_icon(0, "Interface"),
				name = heading,
				lnum = heading_line - 1,
				col = 0,
			})
		end

		local file_line = vim.fn.search("^[A-Z?] .", "bnWc", heading_line)
		if file_line > 0 then
			local filename = vim.api.nvim_buf_get_lines(0, file_line - 1, file_line, false)[1]:gsub("^[A-Z?] ", "")

			if filename then
				table.insert(ret, {
					kind = "Function",
					icon = config.get_icon(0, "Function"),
					name = filename,
					lnum = file_line - 1,
					col = 0,
				})
			end
		end
	end

	return ret
end

function M:init(options)
	M.super.init(self, options)
	self.super_get_status = self.get_status
	self.get_status = self.fugitive_get_status
end

function M:fugitive_get_status()
	if vim.bo.filetype ~= "fugitive" then
		return self:super_get_status()
	end

	local symbols = get_fugitive_symbols()
	local status = self:format_status(
		symbols,
		self.options.depth,
		self.options.sep,
		self.options.icons_enabled,
		self.options.colored
	)
	return status
end

return M
