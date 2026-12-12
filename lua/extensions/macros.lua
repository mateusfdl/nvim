local M = {}

local date_format = "%d/%m/%Y - %H:%M"

function M.append_date()
	local line = vim.api.nvim_get_current_line()
	local separator = line:match("%S$") and " # " or "# "
	vim.api.nvim_set_current_line(line .. separator .. os.date(date_format))
end

return M
