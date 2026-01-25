-- Minimal mock framework for testing logic without full Neovim
_G.vim = {
    fn = {
        expand = function(path) return path:gsub("~", "/home/user") end
    },
    fs = {
        root = function(path, marker)
            -- Simple mock: check if path starts with a known mock root containing the marker
            if marker == ".logseqfolder" then
                if path:find("/home/user/graph_with_marker") then
                    return "/home/user/graph_with_marker"
                end
            end
            return nil
        end
    }
}

-- Adjust package path to find the lua module from repo root
package.path = "lua/?.lua;" .. package.path

local Utils = require("logseq_mode.utils")
local Config = require("logseq_mode.config")

-- Helper to run test
local function assert_eq(a, b, msg)
    if a ~= b then
        error("FAIL: " .. msg .. " | Expected: " .. tostring(b) .. ", Got: " .. tostring(a))
    end
end

print("Running detection tests...")

-- Test 1: Configured logseq_dir
print("Test 1: Configured logseq_dir")
Config.options.logseq_dir = "/home/user/my_graph"
local res1 = Utils.get_logseq_root("/home/user/my_graph/pages/Page.md")
assert_eq(res1, "/home/user/my_graph", "Should match configured dir")

-- Test 2: Configured logseq_dir (mismatch)
print("Test 2: Configured logseq_dir mismatch")
local res2 = Utils.get_logseq_root("/home/user/other/file.md")
assert_eq(res2, nil, "Should return nil for outside file")

-- Test 3: Marker file (logseq_dir nil)
print("Test 3: Marker file detection")
Config.options.logseq_dir = nil
local res3 = Utils.get_logseq_root("/home/user/graph_with_marker/pages/A.md")
assert_eq(res3, "/home/user/graph_with_marker", "Should detect marker")

-- Test 4: No config, no marker
print("Test 4: No config, no marker")
local res4 = Utils.get_logseq_root("/home/user/random/file.md")
assert_eq(res4, nil, "Should return nil")

print("All tests passed!")
