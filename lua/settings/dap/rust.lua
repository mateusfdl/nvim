local dap = require("dap")
local dap_utils = require("dap.utils")
require("settings.dap.codelldb")

local function prompt_executable(default_path)
	local executable = vim.fn.input("Path to executable: ", default_path, "file")
	if executable == "" then error("Executable path is required") end
	return executable
end

local function run_cargo(args)
	local output = vim.fn.systemlist(vim.list_extend({ "cargo" }, args))
	if vim.v.shell_error ~= 0 then
		error("cargo " .. table.concat(args, " ") .. " failed:\n" .. table.concat(output, "\n"))
	end
	return output
end

local function collect_executables(output, accepts)
	local executables = {}
	for _, line in ipairs(output) do
		local decoded, message = pcall(vim.json.decode, line)
		if decoded and message.reason == "compiler-artifact" and message.executable ~= vim.NIL and accepts(message) then
			table.insert(executables, message.executable)
		end
	end
	return executables
end

local function select_executable(executables, kind)
	if #executables == 0 then error("cargo produced no " .. kind) end
	if #executables == 1 then return executables[1] end

	local choices = { "Select " .. kind .. ":" }
	for index, executable in ipairs(executables) do
		table.insert(choices, index .. ". " .. vim.fn.fnamemodify(executable, ":."))
	end

	local choice = vim.fn.inputlist(choices)
	if choice < 1 or choice > #executables then error("No " .. kind .. " selected") end
	return executables[choice]
end

local function current_package()
	local manifests = vim.fs.find("Cargo.toml", {
		upward = true,
		path = vim.fn.expand("%:p:h"),
		limit = math.huge,
	})

	for _, manifest in ipairs(manifests) do
		for line in io.lines(manifest) do
			local name = line:match('^name%s*=%s*"([^"]+)"')
			if name then return name end
		end
	end

	error("No cargo package owns " .. vim.fn.expand("%:p"))
end

local function build_and_select_binary()
	local output = run_cargo({ "build", "--message-format=json" })
	return select_executable(
		collect_executables(output, function(message)
			return vim.tbl_contains(message.target.kind, "bin")
		end),
		"binary"
	)
end

local function build_and_select_test_binary()
	local output = run_cargo({ "test", "--no-run", "--message-format=json", "-p", current_package() })
	return select_executable(
		collect_executables(output, function(message)
			return message.profile.test
		end),
		"test binary"
	)
end

dap.configurations.rust = {
	{
		name = "Launch executable",
		type = "codelldb",
		request = "launch",
		program = function()
			return prompt_executable(vim.fn.getcwd() .. "/target/debug/")
		end,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		sourceLanguages = { "rust" },
		args = {},
		runInTerminal = false,
	},
	{
		name = "Build and launch executable",
		type = "codelldb",
		request = "launch",
		program = build_and_select_binary,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		sourceLanguages = { "rust" },
		args = {},
		runInTerminal = false,
	},
	{
		name = "Launch executable with arguments",
		type = "codelldb",
		request = "launch",
		program = function()
			return prompt_executable(vim.fn.getcwd() .. "/target/debug/")
		end,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		sourceLanguages = { "rust" },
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
		sourceLanguages = { "rust" },
		pid = dap_utils.pick_process,
		args = {},
	},
	{
		name = "Build and debug package tests",
		type = "codelldb",
		request = "launch",
		program = build_and_select_test_binary,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		sourceLanguages = { "rust" },
		args = {},
		runInTerminal = false,
	},
}
