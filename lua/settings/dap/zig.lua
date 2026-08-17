local dap = require("dap")
local dap_session = require("dap.session")
local dap_utils = require("dap.utils")
require("settings.dap.codelldb")

local function run_command(command)
	local result = vim.fn.system(command)
	if vim.v.shell_error ~= 0 then
		error(table.concat(command, " ") .. " failed:\n" .. result)
	end
	return result
end

local function prompt_executable(default_path)
	local executable = vim.fn.input("Path to executable: ", default_path, "file")
	if executable == "" then error("Executable path is required") end
	return executable
end

local function build_and_prompt_binary()
	run_command({ "zig", "build" })
	local default_path = vim.fn.getcwd() .. "/zig-out/bin/"
	return prompt_executable(default_path)
end

local function build_current_test_binary()
	local file = vim.fn.expand("%:p")
	local outfile = vim.fn.tempname()
	run_command({ "zig", "test", file, "-fllvm", "-femit-bin=" .. outfile })
	return outfile
end

local function build_and_prompt_test_binary()
	local step = vim.fn.input("Build step: ", "test-bin")
	if step == "" then error("Build step is required") end
	run_command({ "zig", "build", step })
	return prompt_executable(vim.fn.getcwd() .. "/zig-out/bin/")
end

if not dap_session.zig_repl_evaluation_patched then
	local evaluate = dap_session.evaluate
	dap_session.zig_repl_evaluation_patched = true
	dap_session.evaluate = function(session, args, callback)
		local config = session.config or {}
		local is_zig_repl_evaluation = type(args) == "table"
			and config.language == "zig"
			and args.context == "repl"
			and type(args.expression) == "string"
			and vim.startswith(args.expression, "?")

		if not is_zig_repl_evaluation then return evaluate(session, args, callback) end

		local expression = vim.deepcopy(args)
		expression.context = "watch"
		expression.expression = expression.expression:sub(2)

		return evaluate(session, expression, callback)
	end
end

dap.configurations.zig = {
	{
		name = "Launch executable",
		type = "codelldb",
		request = "launch",
		language = "zig",
		program = function()
			return prompt_executable(vim.fn.getcwd() .. "/")
		end,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		expressions = "simple",
		args = {},
		runInTerminal = false,
	},
	{
		name = "Build and launch executable",
		type = "codelldb",
		request = "launch",
		language = "zig",
		program = build_and_prompt_binary,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		expressions = "simple",
		args = {},
		runInTerminal = false,
	},
	{
		name = "Launch executable with arguments",
		type = "codelldb",
		request = "launch",
		language = "zig",
		program = function()
			return prompt_executable(vim.fn.getcwd() .. "/")
		end,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		expressions = "simple",
		args = function()
			local args_string = vim.fn.input("Program arguments: ")
			if args_string == "" then return {} end
			return vim.split(args_string, " ", { trimempty = true })
		end,
		runInTerminal = false,
	},
	{
		name = "Attach to process",
		type = "codelldb",
		request = "attach",
		language = "zig",
		expressions = "simple",
		pid = dap_utils.pick_process,
		args = {},
	},
	{
		name = "Debug current file test",
		type = "codelldb",
		request = "launch",
		language = "zig",
		program = build_current_test_binary,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		expressions = "simple",
		args = {},
		runInTerminal = false,
	},
	{
		name = "Build and debug test binary",
		type = "codelldb",
		request = "launch",
		language = "zig",
		program = build_and_prompt_test_binary,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		expressions = "simple",
		args = {},
		runInTerminal = false,
	},
}
