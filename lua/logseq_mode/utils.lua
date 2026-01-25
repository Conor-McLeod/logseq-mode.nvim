local Config = require("logseq_mode.config")

local M = {}

---Returns the root directory of the Logseq graph for the given buffer path, or nil.
---@param bufpath string
---@return string|nil
function M.get_logseq_root(bufpath)
	if not bufpath or bufpath == "" then
		return nil
	end

	-- 1. Check configured logseq_dir
	if Config.options.logseq_dir and Config.options.logseq_dir ~= "" then
		-- Use plain string search to avoid pattern issues with paths
		if bufpath:find(Config.options.logseq_dir, 1, true) then
			return Config.options.logseq_dir
		end
	end

	-- 2. Check for .logseqfolder marker
	-- vim.fs.root returns the path to the directory containing the marker
	if vim.fs and vim.fs.root then
		local root = vim.fs.root(bufpath, ".logseqfolder")
		if root then
			return root
		end
	end

	return nil
end

return M
