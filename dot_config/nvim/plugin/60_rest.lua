local function install_dependency(url, files)
	local name = vim.fs.basename(url):gsub("%.git$", "")
	local config_lua = vim.fs.joinpath(vim.fn.stdpath("config"), "lua")

	local all_exist = true
	for _, rel_path in ipairs(files) do
		local dst = vim.fs.joinpath(config_lua, rel_path)
		if vim.fn.filereadable(dst) ~= 1 then
			all_exist = false
			break
		end
	end

	if all_exist then
		return
	end

	local choice = vim.fn.confirm("Install " .. name .. " for rest.nvim?", "&Yes\n&No", 1)
	if choice ~= 1 then
		return
	end

	local tmp_dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "vendor-lua-" .. name)
	vim.fn.delete(tmp_dir, "rf")

	local clone = vim.system({
		"git",
		"clone",
		"--depth",
		"1",
		url,
		tmp_dir,
	}):wait()

	if clone.code ~= 0 then
		vim.fn.delete(tmp_dir, "rf")
		error("[rest] git clone " .. name .. " failed: " .. (clone.stderr or ""))
	end

	for _, rel_path in ipairs(files) do
		local src = vim.fs.joinpath(tmp_dir, rel_path)
		local dst = vim.fs.joinpath(config_lua, rel_path)

		if vim.fn.filereadable(src) ~= 1 then
			error("[rest] missing file in " .. name .. ": " .. rel_path)
		end

		vim.fn.mkdir(vim.fs.dirname(dst), "p")
		vim.fn.writefile(vim.fn.readfile(src, "b"), dst, "b")
	end

	vim.fn.delete(tmp_dir, "rf")
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("LazyLoadRest", { clear = true }),
	pattern = "http",
	once = true,
	callback = function()
		install_dependency("https://github.com/lunarmodules/lua-mimetypes", {
			"mimetypes.lua",
			"mimetypes/extensions.lua",
			"mimetypes/filenames.lua",
			"mimetypes/generated.lua",
		})
		install_dependency("https://github.com/manoelcampos/xml2lua", {
			"xml2lua.lua",
			"XmlParser.lua",
			"xmlhandler/dom.lua",
			"xmlhandler/print.lua",
			"xmlhandler/tree.lua",
		})

		vim.pack.add({
			"https://github.com/j-hui/fidget.nvim",
			"https://github.com/rest-nvim/rest.nvim",
		})

		require("fidget").setup()

		vim.g.rest_nvim = {
			ui = {
				keybinds = {
					prev = "<s-tab>",
					next = "<tab>",
				},
			},
			highlight = {
				timeout = 500,
			},
		}
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("HttpFiletypeKeymaps", { clear = true }),
	pattern = "http",
	callback = function(ev)
		vim.keymap.set("n", "<cr>", "<cmd>Rest run<cr>", { buf = ev.buf, desc = "Send request under cursor" })
	end,
})
