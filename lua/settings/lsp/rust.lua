local M = {}

M.cmd = { vim.fn.stdpath("data") .. "/mason/bin/rust-analyzer" }

M.settings = {
	["rust-analyzer"] = {
		cargo = {
			targetDir = true,
		},
		check = {
			command = "clippy",
		},
		imports = {
			granularity = {
				enforce = true,
			},
		},
	},
}

M.on_attach = function(_, bufnr)
	local opts = { noremap = true, silent = true, buffer = bufnr }
	vim.keymap.set("n", "<leader>rr", function()
		vim.cmd("!cargo run")
	end, opts)
	vim.keymap.set("n", "<leader>rt", function()
		vim.cmd("!cargo test")
	end, opts)
	vim.keymap.set("n", "<leader>rc", function()
		vim.cmd("!cargo check")
	end, opts)
	vim.keymap.set("n", "<leader>rl", function()
		vim.cmd("!cargo clippy --all-targets")
	end, opts)
end

return M
