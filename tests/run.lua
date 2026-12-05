-- Runner mínimo de testes em Lua 5.1 (a mesma versão do cliente do WoW).
-- Uso, na raiz do repositório: lua5.1 tests/run.lua
-- Cada arquivo tests/test_*.lua devolve uma tabela { ["nome do teste"] = function(t) ... end }.

package.path = "./tests/?.lua;" .. package.path

local TEST_FILES = {
    "tests/test_core.lua",
    "tests/test_data.lua",
    "tests/test_player.lua",
    "tests/test_ranking.lua",
    "tests/test_tooltip.lua",
    "tests/test_ui.lua",
    "tests/test_access.lua",
    "tests/test_options.lua",
    "tests/test_bagmarks.lua",
    "tests/test_character_panel.lua",
}

local passed, failed = 0, 0

for _, file in ipairs(TEST_FILES) do
    local suite = assert(loadfile(file))()
    local names = {}
    for name in pairs(suite) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        local ok, err = pcall(suite[name])
        if ok then
            passed = passed + 1
            print("  ok   " .. file .. " :: " .. name)
        else
            failed = failed + 1
            print("  FAIL " .. file .. " :: " .. name .. "\n       " .. tostring(err))
        end
    end
end

print(string.format("\n%d passou, %d falhou", passed, failed))
os.exit(failed == 0 and 0 or 1)
