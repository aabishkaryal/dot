local nvim_lint_status_ok, lint = pcall(require, "lint")
if not nvim_lint_status_ok then
	print("lint not found")
	return
end

lint.linters_by_ft = {
	go = { "golangcilint" },
	python = {},
}

-- golangci-lint v2 refuses v1 configs (no `version: "2"`), which makes
-- nvim-lint warn "exited with code: 3" on every save. Fall back to
-- --no-config so editor lint still runs.
local builtin = lint.linters.golangcilint
if builtin then
	local is_v2
	local function golangci_is_v2()
		if is_v2 ~= nil then
			return is_v2
		end
		local ok, info = pcall(vim.fn.system, { "golangci-lint", "version" })
		is_v2 = ok and type(info) == "string" and info:find("version v?2") ~= nil
		return is_v2
	end

	local function nearest_golangci_config()
		local buf = vim.api.nvim_buf_get_name(0)
		local start = (buf ~= "" and vim.fs.dirname(buf)) or vim.fn.getcwd()
		return vim.fs.find({
			".golangci.yml",
			".golangci.yaml",
			".golangci.toml",
			".golangci.json",
		}, { path = start, upward = true, type = "file", limit = 1 })[1]
	end

	local function config_declares_v2(path)
		local ok, lines = pcall(vim.fn.readfile, path)
		if not ok then
			return false
		end
		for _, line in ipairs(lines) do
			if line:match("^%s*[\"']?version[\"']?%s*[:=]%s*[\"']?2") then
				return true
			end
		end
		return false
	end

	local compat = {}
	local function needs_no_config()
		if not golangci_is_v2() then
			return false
		end
		local cfg = nearest_golangci_config()
		if not cfg then
			return false
		end
		local mtime = vim.fn.getftime(cfg)
		local hit = compat[cfg]
		if hit and hit.mtime == mtime then
			return hit.skip
		end
		local skip = not config_declares_v2(cfg)
		compat[cfg] = { mtime = mtime, skip = skip }
		return skip
	end

	lint.linters.golangcilint = function()
		local linter = vim.deepcopy(builtin)
		if needs_no_config() then
			local args = {}
			for _, arg in ipairs(linter.args or {}) do
				args[#args + 1] = arg
				if arg == "run" then
					args[#args + 1] = "--no-config"
				end
			end
			linter.args = args
		end
		return linter
	end
end

vim.api.nvim_create_autocmd({ "BufWritePost" }, {
	callback = function()
		-- try_lint without arguments runs the linters defined in `linters_by_ft`
		-- for the current filetype
		require("lint").try_lint()
	end,
})
