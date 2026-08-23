local mason_nvim_dap = require("mason-nvim-dap")

mason_nvim_dap.setup({
	ensure_installed = {
		"delve",
		"js",
		"codelldb",
		"cppdbg",
	},
	automatic_installation = true,
})
