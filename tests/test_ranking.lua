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
                enchants = { head = 900 },
            },
            realistic = {
                slots = {
                    -- 102 também está na Full (fica na camada 1); 105 e 106 só aqui (camada 2).
                    head = { order = "delta", items = {
                        { id = 102, delta = 0 }, { id = 105, delta = 2 }, { id = 106, delta = -0.5 } } },
                    finger1 = { order = "delta", items = { { id = 205, delta = 0 } } },
                    neck = { order = "delta", items = { { id = 150, delta = 0 }, { id = 151, delta = -1 } } },
                },
                enchants = { head = 901, neck = 950 },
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
            realistic = {
                slots = {
                    hands = { order = "position", items = { { id = 401 }, { id = 403 }, { id = 404 } } },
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
        class = "WARRIOR", spec = "fury",
        equipped = function(slot) return worn[slot] end,
    }
    return ns, ctx, worn
end

local function Ids(group)
    local out = {}
    for i, item in ipairs(group.items) do out[i] = item.id end
    return table.concat(out, ",")
end

local T = {}

T["camada Full por delta, depois só-Realistic por delta"] = function()
    local ns = Start()
    local head = ns.Ranking.Group("WARRIOR", "fury", "head")
    Equal(Ids(head), "101,100,102,103,105,106", "ordem combinada")
    Equal(head.byId[102].tier, 1, "102 nas duas listas fica na camada 1")
    Equal(head.byId[102].delta, -1.5, "com o delta da Full")
    Equal(head.byId[105].tier, 2, "105 só na Realistic")
    Equal(head.byId[105].list, "realistic", "list")
end

T["item da Full fica acima de um só da Realistic mesmo com delta menor"] = function()
    local ns, ctx = Start({ head = 105 })
    local r = ns.Ranking.Compare(103, ctx) -- Full -2% contra Realistic +2%
    Equal(r.verdict, "upgrade", "Full vence")
    Equal(r.gain, nil, "sem número entre camadas")
    Equal(r.equippedList, "realistic", "equipado da Realistic")
    ctx.equipped = function(slot) return slot == "head" and 103 or nil end
    Equal(ns.Ranking.Compare(105, ctx).verdict, "downgrade", "Realistic perde")
end

T["dentro da camada 2 compara pelo delta"] = function()
    local ns, ctx = Start({ head = 106 })
    local r = ns.Ranking.Compare(105, ctx)
    Equal(r.verdict, "upgrade", "verdict")
    Equal(r.gain, 2.5, "gain na mesma camada")
    Equal(r.rank, 5, "rank combinado")
    Equal(r.total, 6, "total combinado")
    Equal(r.list, "realistic", "list")
end

T["slot só na Realistic vira lista só de camada 2"] = function()
    local ns, ctx = Start({ neck = 151 })
    local r = ns.Ranking.Compare(150, ctx)
    Equal(r.isBis, true, "1º da lista do slot")
    Equal(r.tier, 2, "camada 2")
    Equal(r.gain, 1, "gain")
end

T["BiS sem nada equipado é upgrade"] = function()
    local ns, ctx = Start()
    local r = ns.Ranking.Compare(101, ctx)
    Equal(r.isBis, true, "isBis")
    Equal(r.verdict, "upgrade", "verdict")
    Equal(r.gain, nil, "gain desconhecido")
end

T["alternativa melhor que o equipado na Full"] = function()
    local ns, ctx = Start({ head = 103 })
    local r = ns.Ranking.Compare(102, ctx)
    Equal(r.rank, 3, "rank")
    Equal(r.delta, -1.5, "delta")
    Equal(r.verdict, "upgrade", "verdict")
    Equal(r.gain, 0.5, "gain")
    Equal(r.equippedRank, 4, "rank do equipado")
end

T["alternativa pior, equipado e fora da lista"] = function()
    local ns, ctx, worn = Start({ head = 100 })
    Equal(ns.Ranking.Compare(103, ctx).verdict, "downgrade", "pior")
    Equal(ns.Ranking.Compare(100, ctx).verdict, "equipped", "equipado")
    worn.head = 99999
    local r = ns.Ranking.Compare(106, ctx)
    Equal(r.verdict, "upgrade", "fora da lista conta como pior")
    Equal(r.equippedRank, nil, "sem rank")
    Equal(ns.Ranking.Compare(55555, ctx), nil, "item fora da lista")
end

T["anéis: grupo único com camadas, contra o pior equipado"] = function()
    local ns, ctx = Start({ finger1 = 200, finger2 = 205 })
    local finger = ns.Ranking.Group("WARRIOR", "fury", "finger")
    Equal(Ids(finger), "200,201,202,203,204,205", "união com a camada 2 no fim")
    local r = ns.Ranking.Compare(204, ctx)
    Equal(r.verdict, "upgrade", "Full -2% acima do anel só da Realistic")
    Equal(r.equippedId, 205, "compara com o pior")
    Equal(ns.Ranking.Compare(202, { class = "WARRIOR", spec = "fury",
        equipped = function(slot) return ({ finger1 = 200, finger2 = 202 })[slot] end }).verdict,
        "equipped", "anel igual a um dos equipados")
end

T["arma nas duas mãos fica com o melhor resultado"] = function()
    local ns, ctx = Start({ weapon = 300, offhand = 310 })
    local r = ns.Ranking.Compare(301, ctx)
    Equal(r.group, "offhand", "grupo")
    Equal(r.verdict, "downgrade", "verdict")
    Equal(r.gain, -0.5, "gain")
end

T["listas por posição nas duas camadas"] = function()
    local ns, ctx = Start({ hands = 404 })
    ctx.class, ctx.spec = "PALADIN", "holy"
    local hands = ns.Ranking.Group("PALADIN", "holy", "hands")
    Equal(Ids(hands), "400,401,402,403,404", "Full por posição, depois só-Realistic por posição")
    local r = ns.Ranking.Compare(403, ctx)
    Equal(r.mode, "position", "mode")
    Equal(r.verdict, "upgrade", "verdict")
    Equal(r.gain, 1, "403 é a 2ª e 404 a 3ª da Realistic")
    Equal(ns.Ranking.Compare(402, ctx).gain, nil, "camadas diferentes")
end

T["Slot e Enchant usam a lista combinada"] = function()
    local ns = Start()
    Equal(Ids(ns.Ranking.Slot("WARRIOR", "fury", "neck")), "150,151", "slot só da Realistic")
    Equal(ns.Ranking.Enchant("WARRIOR", "fury", "head"), 900, "encantamento da Full")
    Equal(ns.Ranking.Enchant("WARRIOR", "fury", "neck"), 950, "reserva da Realistic")
    Equal(ns.Ranking.Enchant("WARRIOR", "fury", "legs"), nil, "sem encantamento")
end

T["spec sem lista retorna nil"] = function()
    local ns, ctx = Start()
    ctx.spec = "arms"
    Equal(ns.Ranking.Compare(100, ctx), nil, "nil")
end

T["IsUpgrade usa o personagem"] = function()
    local state = stubs.Install({ class = "WARRIOR", talents = { 0, 31, 0 }, inventory = { [1] = 105 } })
    local ns = stubs.LoadAddon({ "Player", "Equipped", "Ranking" })
    stubs.Login(state)
    ns.BisLists = FAKE
    ns.Ranking.Reset()
    ns.Player.Refresh()
    Equal(ns.Ranking.IsUpgrade(103), true, "Full acima do equipado da Realistic")
    Equal(ns.Ranking.IsUpgrade(106), false, "abaixo na mesma camada")
    Equal(ns.Ranking.IsUpgrade(105), false, "equipado")
end

return T
