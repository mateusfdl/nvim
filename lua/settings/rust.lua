local M = {}

vim.api.nvim_create_autocmd("FileType", {
	pattern = "rust",
	callback = function(args)
		vim.bo[args.buf].tabstop = 4
		vim.bo[args.buf].shiftwidth = 4
		vim.bo[args.buf].softtabstop = 4
		vim.bo[args.buf].expandtab = true
		vim.opt_local.colorcolumn = "90"
	end,
})

return M
