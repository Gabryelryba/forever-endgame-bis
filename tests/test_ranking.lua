local stubs = require("wow_stubs")

local function Equal(actual, expected, label)
    if actual ~= expected then
        error(string.format("%s: esperado %s, veio %s", label or "valor",
            tostring(expected), tostring(actual)), 2)
    end
end

-- Listas falsas e estáveis (os dados reais mudam a cada extração).
local FAKE = {
    WARRIOR = {
        fury = {
            full = {
                slots = {
                    head = { order = "delta", items = {
                        { id = 100, delta = 0 }, { id = 101, delta = 1.5 },
                        { id = 102, delta = -1.5 }, { id = 103, delta = -2 } } },
                    finger1 = { order = "delta", items = {
                        { id = 200, delta = 0 }, { id = 202, delta = -0.5 }, { id = 203, delta = -1 } } },
                    finger2 = { order = "delta", items = {
                        { id = 201, delta = 0 }, { id = 202, delta = -0.5 }, { id = 204, delta = -2 } } },
                    weapon = { order = "delta", items = { { id = 300, delta = 0 }, { id = 301, delta = -1 } } },
                    offhand = { order = "delta", items = { { id = 310, delta = 0 }, { id = 301, delta = -0.5 } } },
                },
                enchants = {},
            },
            realistic = {
                slots = {
                    head = { order = "delta", items = { { id = 102, delta = 0 }, { id = 103, delta = -0.5 } } },
                },
                enchants = {},
            },
        },
    },
    PALADIN = {
        holy = {
            full = {
                slots = {
                    hands = { order = "position", items = { { id = 400 }, { id = 401 }, { id = 402 } } },
                },
                enchants = {},
            },
        },
    },
}

local function Start(equippedBySlot)
    stubs.Install({})
    local ns = stubs.LoadAddon({ "Player", "Equipped", "Ranking" })
    ns.BisLists = FAKE
    ns.Ranking.Reset()
    local worn = equippedBySlot or {}
    local ctx = {
        class = "WARRIOR", spec = "fury", variant = "full",
        equipped = function(slot) return worn[slot] end,
    }
    return ns, ctx, worn
end

local T = {}

T["ordena por delta com Premier acima do BiS"] = function()
    local ns = Start()
    local head = ns.Ranking.Group("WARRIOR", "fury", "full", "head")
    Equal(head.items[1].id, 101, "1º (delta +1.5)")
    Equal(head.items[2].id, 100, "2º (BiS do site)")
    Equal(#head.items, 4, "total")
end

T["BiS sem nada equipado é upgrade"] = function()
    local ns, ctx = Start()
    local r = ns.Ranking.Compare(101, ctx)
    Equal(r.isBis, true, "isBis")
    Equal(r.verdict, "upgrade", "verdict")
    Equal(r.gain, nil, "gain desconhecido")
end

T["alternativa melhor que o equipado"] = function()
    local ns, ctx = Start({ head = 103 })
    local r = ns.Ranking.Compare(102, ctx)
    Equal(r.rank, 3, "rank")
    Equal(r.total, 4, "total")
    Equal(r.delta, -1.5, "delta")
    Equal(r.verdict, "upgrade", "verdict")
    Equal(r.gain, 0.5, "gain")
    Equal(r.equippedId, 103, "equipado")
    Equal(r.equippedRank, 4, "rank do equipado")
end

T["alternativa pior que o equipado"] = function()
    local ns, ctx = Start({ head = 100 })
    local r = ns.Ranking.Compare(103, ctx)
    Equal(r.verdict, "downgrade", "verdict")
    Equal(r.gain, -2, "gain")
end

T["item equipado"] = function()
    local ns, ctx = Start({ head = 102 })
    Equal(ns.Ranking.Compare(102, ctx).verdict, "equipped", "verdict")
end

T["equipado fora da lista conta como pior"] = function()
    local ns, ctx = Start({ head = 99999 })
    local r = ns.Ranking.Compare(103, ctx)
    Equal(r.verdict, "upgrade", "verdict")
    Equal(r.equippedId, 99999, "equipado")
    Equal(r.equippedRank, nil, "sem rank")
end

T["item fora da lista retorna nil"] = function()
    local ns, ctx = Start()
    Equal(ns.Ranking.Compare(55555, ctx), nil, "nil")
end

T["anéis: grupo único contra o pior equipado"] = function()
    local ns, ctx = Start({ finger1 = 200, finger2 = 204 })
    local finger = ns.Ranking.Group("WARRIOR", "fury", "full", "finger")
    Equal(#finger.items, 5, "união sem duplicatas")
    local r = ns.Ranking.Compare(203, ctx)
    Equal(r.verdict, "upgrade", "melhor que o pior anel")
    Equal(r.equippedId, 204, "compara com o pior")
    Equal(r.gain, 1, "gain")
end

T["anéis: um vazio é o pior"] = function()
    local ns, ctx = Start({ finger1 = 200 })
    local r = ns.Ranking.Compare(204, ctx)
    Equal(r.verdict, "upgrade", "slot vazio")
    Equal(r.equippedId, nil, "sem equipado")
end

T["anel igual a um dos equipados"] = function()
    local ns, ctx = Start({ finger1 = 200, finger2 = 202 })
    Equal(ns.Ranking.Compare(202, ctx).verdict, "equipped", "verdict")
end

T["arma nas duas mãos fica com o melhor resultado"] = function()
    local ns, ctx = Start({ weapon = 300, offhand = 310 })
    -- 301: pior que a main hand (-1) e que a off hand (-0.5): fica a off hand (perde menos).
    local r = ns.Ranking.Compare(301, ctx)
    Equal(r.group, "offhand", "grupo")
    Equal(r.verdict, "downgrade", "verdict")
    Equal(r.gain, -0.5, "gain")
    ctx.equipped = function(slot) return slot == "weapon" and 300 or nil end
    r = ns.Ranking.Compare(301, ctx)
    Equal(r.group, "offhand", "off hand vazia")
    Equal(r.verdict, "upgrade", "upgrade na off hand")
end

T["variante realistic usa a própria lista"] = function()
    local ns, ctx = Start({ head = 103 })
    ctx.variant = "realistic"
    local r = ns.Ranking.Compare(102, ctx)
    Equal(r.isBis, true, "BiS na realistic")
    Equal(r.gain, 0.5, "gain")
    Equal(ns.Ranking.Compare(101, ctx), nil, "fora da realistic")
end

T["lista sem delta compara pela posição"] = function()
    local ns, ctx = Start({ hands = 402 })
    ctx.class, ctx.spec = "PALADIN", "holy"
    local r = ns.Ranking.Compare(401, ctx)
    Equal(r.mode, "position", "mode")
    Equal(r.rank, 2, "rank")
    Equal(r.delta, nil, "sem delta")
    Equal(r.verdict, "upgrade", "verdict")
    Equal(r.gain, 1, "uma posição")
end

T["spec sem lista retorna nil"] = function()
    local ns, ctx = Start()
    ctx.spec = "arms"
    Equal(ns.Ranking.Compare(100, ctx), nil, "nil")
end

T["IsUpgrade usa o personagem e a variante salva"] = function()
    local state = stubs.Install({ class = "WARRIOR", talents = { 0, 31, 0 }, inventory = { [1] = 103 } })
    local ns = stubs.LoadAddon({ "Player", "Equipped", "Ranking" })
    stubs.Login(state)
    ns.BisLists = FAKE
    ns.Ranking.Reset()
    ns.Player.Refresh()
    Equal(ns.Ranking.IsUpgrade(102), true, "upgrade")
    Equal(ns.Ranking.IsUpgrade(103), false, "equipado")
    ns.db.variant = "realistic"
    Equal(ns.Ranking.IsUpgrade(102), true, "realistic")
end

return T
