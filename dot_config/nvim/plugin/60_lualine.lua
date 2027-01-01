local function location()
	local line = vim.fn.line(".")
	local total_lines = vim.fn.line("$")
	local col = vim.fn.charcol(".")
	return string.format("%3d/%d:%-2d", line, total_lines, col)
end

local function minidiff_hunk_count()
	local data = require("mini.diff").get_buf_data()
	if data == nil or #data.hunks == 0 or vim.b.minidiff_summary == nil or vim.b.minidiff_summary.n_ranges == 0 then
		return ""
	end

	local last_range_to = -math.huge
	local cursor = vim.api.nvim_win_get_cursor(0)[1]
	local cur_range = 0

	for _, hunk in ipairs(data.hunks) do
		local range_from = math.max(hunk.buf_start, 1)
		local range_to = range_from + math.max(hunk.buf_count, 1) - 1

		if range_from > last_range_to + 1 then
			if cursor >= range_from then
				cur_range = cur_range + 1
			else
				break
			end
		end

		last_range_to = math.max(last_range_to, range_to)
	end

	return string.format("H:[%d/%d]", cur_range, vim.b.minidiff_summary.n_ranges)
end

local aerial = require("aerial")
local aerial_get_location = aerial.get_location
local function get_location_with_fugitive(exact)
	local ret = aerial_get_location(exact)
	if vim.bo.filetype ~= "fugitive" or #vim.inspect_pos().syntax == 0 then
		return ret
	end

	local config = require("aerial.config")
	local kind = "Interface"
	local icon = config.get_icon(0, "Interface")

	ret = {}

	local heading_line = vim.fn.search([[^[A-Z][a-z][^:]*\ze (\d\++\=)$]], "bnWc")
	if heading_line > 0 then
		local heading = vim.api.nvim_buf_get_lines(0, heading_line - 1, heading_line, false)[1]
		if heading then
			table.insert(ret, {
				kind = kind,
				icon = icon,
				name = heading,
				lnum = heading_line - 1,
				col = 0,
			})
		end

		local file_line = vim.fn.search("^[A-Z?] .", "bnWc", heading_line)
		if file_line > 0 then
			local filename = vim.api.nvim_buf_get_lines(0, file_line - 1, file_line, false)[1]

			if filename then
				table.insert(ret, {
					kind = kind,
					icon = icon,
					name = filename,
					lnum = file_line - 1,
					col = 0,
				})
			end
		end
	end

	return ret
end

aerial.get_location = get_location_with_fugitive

local lualine_b_inactive = {
	{
		"FugitiveHead",
		fmt = function(s)
			if s:len() <= 17 then
				return s
			end

			return s:sub(1, 16) .. "…"
		end,
		icon = "",
	},
}

local lualine_b = {
	vim.tbl_deep_extend("force", {}, lualine_b_inactive[1], {
		color = function()
			if vim.fn.mode(1) ~= "n" then
				return
			end

			local branch = vim.fn.FugitiveHead()
			if branch ~= "main" and branch ~= "master" then
				return
			end

			local bg = vim.api.nvim_get_hl(0, { name = "lualine_b_normal", link = false }).bg
			local fg = vim.api.nvim_get_hl(0, { name = "DiagnosticWarn", link = false }).fg
			return {
				fg = string.format("#%06x", fg),
				bg = string.format("#%06x", bg),
			}
		end,
	}),
}

local lualine_c_inactive = {
	{
		"filename",
		file_status = true,
		newfile_status = true,
		path = 1,
	},
}

local lualine_c = {
	vim.tbl_deep_extend("force", {}, lualine_c_inactive[1], {
		color = function()
			if vim.fn.mode(1) ~= "n" or vim.bo.filetype == "fugitive" then
				return
			end

			local buf_name = vim.api.nvim_buf_get_name(0)
			if not vim.startswith(buf_name, "fugitive:///") then
				return
			end

			local bg = vim.api.nvim_get_hl(0, { name = "lualine_c_normal", link = false }).bg
			local fg = vim.api.nvim_get_hl(0, { name = "DiagnosticFloatingWarn", link = false }).fg
			return {
				fg = string.format("#%06x", fg),
				bg = string.format("#%06x", bg),
			}
		end,
	}),
}

local encoding = {
	"encoding",
	show_bomb = true,
	fmt = function(s)
		if s ~= "utf-8" then
			return s
		end
	end,
}

local fileformat = {
	"fileformat",
	symbols = {
		unix = "",
		dos = "dos",
		mac = "mac",
	},
}

local lualine_x_inactive = {
	encoding,
	fileformat,
}

local lualine_x = vim.list_extend(vim.list_slice(lualine_x_inactive), {
	{ minidiff_hunk_count },
})

local lualine_y = {
	{
		"searchcount",
		maxcount = 9999,
		fmt = function(s)
			if s == nil or s == "" then
				return s
			end
			return "S:" .. s
		end,
	},
}

local lualine_z = {
	location,
}

local winbar = {
	lualine_c = { { "aerial", draw_empty = true } },
	lualine_y = {
		"lsp_status",
	},
}

-- remove default search count as it is already displayed in lualine
vim.opt.shortmess:append("S")

require("lualine").setup({
	options = {
		theme = "gruvbox",
		disabled_filetypes = {
			statusline = {},
			winbar = { "dap-view", "dap-view-term", "dap-repl", "rest_nvim_result" },
		},
	},
	sections = {
		lualine_b = lualine_b,
		lualine_c = lualine_c,
		lualine_x = lualine_x,
		lualine_y = lualine_y,
		lualine_z = lualine_z,
	},
	inactive_sections = {
		lualine_b = lualine_b_inactive,
		lualine_c = lualine_c_inactive,
		lualine_x = lualine_x_inactive,
		lualine_y = lualine_y,
		lualine_z = lualine_z,
	},
	winbar = winbar,
	inactive_winbar = winbar,
})
