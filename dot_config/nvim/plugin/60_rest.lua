vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("LazyLoadRest", { clear = true }),
	pattern = "http",
	once = true,
	callback = function()
		vim.pack.add({
			"https://github.com/j-hui/fidget.nvim",
			"https://github.com/lunarmodules/lua-mimetypes",
			"https://github.com/manoelcampos/xml2lua",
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
