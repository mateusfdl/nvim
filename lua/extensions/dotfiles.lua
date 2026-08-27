local M = {}

function M.setup()
	vim.api.nvim_create_user_command("DotfilesList", function()
		require("chezmoi.pick").snacks()
	end, {})

	vim.api.nvim_create_user_command("DotfilesEdit", function(opts)
		vim.api.nvim_cmd({ cmd = "ChezmoiEdit", args = opts.fargs }, {})
	end, {
		nargs = "*",
		complete = "file",
	})
end

return M
