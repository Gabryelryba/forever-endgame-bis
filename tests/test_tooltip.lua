local stubs = require("wow_stubs")

local function Equal(actual, expected, label)
    if actual ~= expected then
        error(string.format("%s: esperado %s, veio %s", label or "valor",
            tostring(expected), tostring(actual)), 2)
    end
end

local FAKE = {
    WARRIOR = {
        fury = {
            full = {
                slots = {
                    head = { order = "delta", items = {
                        { id = 100, delta = 0 }, { id = 102, delta = -1.5 }, { id = 103, delta = -2 } } },
                },
                enchants = { head = 900 },
            },
            realistic = {
                slots = { head = { order = "delta", items = { { id = 102, delta = 0 }, { id = 104, delta = 1 } } } },
                enchants = {},
            },
        },
        arms = {
            full = { slots = { head = { order = "delta", items = { { id = 102, delta = 0 } } } }, enchants = {} },
            realistic = { slots = {}, enchants = {} },
        },
    },
    PALADIN = {
        holy = {
            full = { slots = { hands = { order = "position", items = { { id = 400 }, { id = 401 }, { id = 402 } } } },
                enchants = {} },
            realistic = { slots = {}, enchants = {} },
        },
    },
}

local ITEMS = {
    [100] = { name = "Lionheart Helm", kind = "crafted" }, [102] = { name = "Fury Visor", kind = "quest" }, [103] = { name = "Eye of Rend" },
    [400] = { name = "Gloves A" }, [401] = { name = "Gloves B" }, [402] = { name = "Gloves C" },
    [104] = { name = "Realistic Helm" }, [999] = { name = "Some Endgame Item" },
}

local function Start(opts)
    opts = opts or {}
    local state = stubs.Install({ class = opts.class or "WARRIOR", talents = opts.talents or { 0, 31, 0 },
        inventory = opts.inventory or {} })
    local ns = stubs.LoadAddon({ "Player", "Equipped", "Ranking", "Tooltip", "Theme", "Sources" })
    ns.BisLists = FAKE
    ns.SpecList = {
        { class = "WARRIOR", specs = { { key = "arms", name = "Arms" }, { key = "fury", name = "Fury" } } },
        { class = "PALADIN", specs = { { key = "holy", name = "Holy" } } },
    }
    ns.Items = ITEMS
    ns.Enchants = { [900] = { name = "Arcanum of Rapidity" } }
    stubs.Login(state)
    ns.Ranking.Reset()
    ns.Player.Refresh()
    return ns, state
end

local function Texts(lines)
    local out = {}
    for i, line in ipairs(lines) do out[i] = line.left .. (line.right and (" | " .. line.right) or "") end
    return out
end

local T = {}

T["BiS sem nada equipado"] = function()
    local ns = Start()
    local t = Texts(ns.Tooltip.Lines(100))
    Equal(t[1], "Endgame BiS | Fury", "cabeçalho")
    Equal(t[2]:gsub(" · |c%x+%a+|r", ""), "Best in slot", "rank")
    Equal(t[3], "Upgrade: slot is empty", "veredito")
    Equal(t[4], "Enchant: Arcanum of Rapidity", "encantamento")
end

T["upgrade sobre o equipado com %"] = function()
    local ns = Start({ inventory = { [1] = 103 } })
    local t = Texts(ns.Tooltip.Lines(102))
    Equal(t[2]:gsub(" · |c%x+%a+|r", ""), "#2 of 4 · -1.5%", "rank (lista única com o item da Realistic)")
    Equal(t[3], "Upgrade over Eye of Rend (+0.5%)", "veredito")
end

T["abaixo do equipado"] = function()
    local ns = Start({ inventory = { [1] = 100 } })
    Equal(Texts(ns.Tooltip.Lines(103))[3], "Below Lionheart Helm (-2.0%)", "veredito")
end

T["equipado e equipado fora da lista"] = function()
    local ns, state = Start({ inventory = { [1] = 102 } })
    Equal(Texts(ns.Tooltip.Lines(102))[3], "Equipped", "equipado")
    state.inventory[1] = 999
    stubs.FireEvent(state, "PLAYER_EQUIPMENT_CHANGED", 1)
    Equal(Texts(ns.Tooltip.Lines(103))[3], "Upgrade: Some Endgame Item is not on the list", "fora da lista")
end

T["lista por posição mostra posições"] = function()
    local ns = Start({ class = "PALADIN", talents = { 31, 0, 0 }, inventory = { [10] = 402 } })
    local t = Texts(ns.Tooltip.Lines(400))
    Equal(t[2]:gsub(" · |c%x+%a+|r", ""), "Best in slot", "rank")
    Equal(t[3], "Upgrade over Gloves C (+2 positions)", "veredito")
end

T["item só da Realistic é marcado e fica abaixo da Full"] = function()
    local ns = Start({ inventory = { [1] = 104 } })
    local t = Texts(ns.Tooltip.Lines(104))
    Equal(t[2], "#4 of 4 · +1.0% · Realistic", "posição combinada com marca")
    Equal(Texts(ns.Tooltip.Lines(103))[3], "Upgrade over Realistic Helm", "Full acima, sem número entre camadas")
end

T["etiqueta de fonte na linha de posição"] = function()
    local ns = Start()
    local t = Texts(ns.Tooltip.Lines(100))
    assert(t[2]:find("Best in slot · ", 1, true) and t[2]:find("Crafted|r", 1, true), t[2])
    local q = Texts(ns.Tooltip.Lines(102))[2]
    assert(q:find("#2 of 4 · -1.5% · ", 1, true) and q:find("Quest|r", 1, true), q)
    Equal(Texts(ns.Tooltip.Lines(103))[2], "#3 of 4 · -2.0%", "sem fonte, sem etiqueta")
end

T["item fora da lista: linha cinza por padrão, nada se desligado"] = function()
    local ns = Start()
    local t = Texts(ns.Tooltip.Lines(999))
    Equal(t[1], "Endgame BiS | Fury", "cabeçalho")
    Equal(t[2], "Not on the Fury list", "linha cinza")
    Equal(#ns.Tooltip.Lines(12345), 0, "item desconhecido continua sem linhas")
    ns.db.tooltip.showUnlisted = false
    Equal(#ns.Tooltip.Lines(999), 0, "desligado: sem linhas")
end

T["tooltips de comparação também recebem o bloco"] = function()
    local ns = Start({ inventory = { [1] = 100 } })
    local function Tip(name)
        local added = {}
        local tip = {
            NumLines = function() return #added end,
            AddLine = function(_, text) added[#added + 1] = text end,
            AddDoubleLine = function(_, l, r) added[#added + 1] = l .. " | " .. r end,
            Show = function() end,
            GetName = function() return name end,
        }
        return tip, added
    end
    local shopping, added = Tip("ShoppingTooltip1")
    ShoppingTooltip1 = shopping
    ns.Tooltip.OnItem(shopping, { id = 100 })
    Equal(added[2], "Endgame BiS | Fury", "ShoppingTooltip1")
    Equal(added[4], "Equipped", "veredito do equipado")
    local other, otherAdded = Tip("SomeAddonTooltip")
    ns.Tooltip.OnItem(other, { id = 100 })
    Equal(#otherAdded, 0, "nome que não é de comparação é ignorado")
    local renamed, renamedAdded = Tip("SomeSkinShoppingTooltip2")
    ns.Tooltip.OnItem(renamed, { id = 100 })
    assert(#renamedAdded > 0, "comparação reconhecida pelo nome")
end

T["outras specs da classe quando ligado"] = function()
    local ns = Start()
    ns.db.tooltip.showOtherSpecs = true
    local t = Texts(ns.Tooltip.Lines(102))
    Equal(t[#t], "Arms: Best in slot", "outra spec")
end

T["OnItem adiciona linhas só no GameTooltip e uma vez por preenchimento"] = function()
    local ns = Start()
    local added = {}
    local tip = {
        NumLines = function() return #added end,
        AddLine = function(_, text) added[#added + 1] = text end,
        AddDoubleLine = function(_, l, r) added[#added + 1] = l .. " | " .. r end,
        Show = function() end,
        GetItem = function() return "Lionheart Helm", "|Hitem:100::|h" end,
    }
    GameTooltip, ItemRefTooltip = tip, {}
    ns.Tooltip.OnItem(tip, nil)
    local count = #added
    assert(count >= 4, "linhas adicionadas: " .. count)
    Equal(added[2], "Endgame BiS | Fury", "cabeçalho")
    ns.Tooltip.OnItem(tip, nil)
    Equal(#added, count, "não duplica")
    local other = { NumLines = function() return 0 end }
    ns.Tooltip.OnItem(other, { id = 100 }) -- ShoppingTooltip: ignorado (sem métodos, não pode quebrar)
end

return T
