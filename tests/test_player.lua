local stubs = require("wow_stubs")

local MODULES = { "Player", "Equipped", "Commands" }

local function Start(opts)
    local state = stubs.Install(opts)
    local ns = stubs.LoadAddon(MODULES)
    stubs.Login(state)
    return ns, state
end

local function Equal(actual, expected, label)
    if actual ~= expected then
        error(string.format("%s: esperado %s, veio %s", label or "valor",
            tostring(expected), tostring(actual)), 2)
    end
end

local T = {}

T["spec pela aba com mais pontos"] = function()
    local ns = Start({ class = "WARRIOR", talents = { 17, 31, 3 } })
    local p = ns.Player.Get()
    Equal(p.spec, "fury", "spec")
    Equal(p.source, "talents", "source")
    Equal(p.method, "talents", "method")
end

T["druida feral por talentos vira feral-dps"] = function()
    local ns = Start({ class = "DRUID", talents = { 0, 41, 10 } })
    Equal(ns.Player.Get().spec, "feral-dps", "spec")
end

T["API de especialização tem prioridade"] = function()
    local ns = Start({ class = "MAGE", talents = { 31, 0, 20 }, specialization = 3 })
    Equal(ns.Player.Get().spec, "frost", "spec")
    Equal(ns.Player.Get().method, "specialization", "method")
end

T["druida com quatro especializações separa feral-tank"] = function()
    local ns = Start({ class = "DRUID", specialization = 3, numSpecializations = 4 })
    Equal(ns.Player.Get().spec, "feral-tank", "spec")
end

T["sem talentos usa a primeira spec do site"] = function()
    local ns = Start({ class = "HUNTER", talents = { 0, 0, 0 } })
    local p = ns.Player.Get()
    Equal(p.spec, "beast-mastery", "spec")
    Equal(p.source, "default", "source")
end

T["override salvo vence a detecção"] = function()
    local ns = Start({ class = "PALADIN", talents = { 0, 0, 31 }, char = { specOverride = "shockadin" } })
    Equal(ns.Player.Get().spec, "shockadin", "spec")
    Equal(ns.Player.Get().source, "override", "source")
end

T["override inválido é ignorado"] = function()
    local ns = Start({ class = "PALADIN", talents = { 0, 0, 31 }, char = { specOverride = "fury" } })
    Equal(ns.Player.Get().spec, "retribution", "spec")
end

T["SetOverride salva e dispara SPEC_CHANGED"] = function()
    local ns = Start({ class = "HUNTER", talents = { 0, 0, 31 } })
    local fired
    ns.On("SPEC_CHANGED", function(p) fired = p.spec end)
    Equal(ns.Player.SetOverride("survival-melee"), true, "aceito")
    Equal(ForeverEndgameBiSChar.specOverride, "survival-melee", "salvo")
    Equal(fired, "survival-melee", "evento")
    Equal(ns.Player.SetOverride("fury"), false, "inválido recusado")
    ns.Player.SetOverride(false)
    Equal(ns.Player.Get().spec, "survival", "volta à detecção")
end

T["troca de talentos atualiza sem reload"] = function()
    local ns, state = Start({ class = "WARRIOR", talents = { 31, 0, 0 } })
    Equal(ns.Player.Get().spec, "arms", "antes")
    state.talents = { 0, 0, 31 }
    stubs.FireEvent(state, "PLAYER_TALENT_UPDATE")
    Equal(ns.Player.Get().spec, "protection", "depois")
end

T["Equipped lê os slots e reage à troca"] = function()
    local ns, state = Start({ inventory = { [1] = 12640, [11] = 1001, [16] = 2002 } })
    Equal(ns.Equipped.Get("head"), 12640, "head")
    Equal(ns.Equipped.Get("finger1"), 1001, "finger1")
    Equal(ns.Equipped.Get("chest"), nil, "vazio")
    Equal(ns.Equipped.IsWorn(2002), true, "IsWorn")
    local changed = false
    ns.On("GEAR_CHANGED", function() changed = true end)
    state.inventory[1] = 20521
    stubs.FireEvent(state, "PLAYER_EQUIPMENT_CHANGED", 1)
    Equal(changed, true, "GEAR_CHANGED")
    Equal(ns.Equipped.Get("head"), 20521, "head atualizado")
end

T["/febis debug imprime spec e slots"] = function()
    local ns, state = Start({ class = "WARRIOR", talents = { 0, 31, 0 }, inventory = { [1] = 12640 } })
    state.chat = {}
    SlashCmdList.FOREVERENDGAMEBIS("debug")
    assert(state.chat[1]:find("spec fury", 1, true), state.chat[1])
    Equal(#state.chat, 1 + #ns.SLOTS, "linhas")
    assert(state.chat[2]:find("Lionheart Helm", 1, true), state.chat[2])
end

return T
