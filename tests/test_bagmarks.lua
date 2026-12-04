local stubs = require("wow_stubs")

local MODULES = { "Player", "Equipped", "Ranking", "BagMarks" }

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
                slots = { head = { order = "delta", items = {
                    { id = 100, delta = 0 }, { id = 102, delta = -1.5 }, { id = 103, delta = -2 } } } },
                enchants = {},
            },
            realistic = { slots = { head = { order = "delta", items = { { id = 103, delta = 0 } } } }, enchants = {} },
        },
    },
}

local function Start(opts)
    opts = opts or {}
    local state = stubs.Install({ class = "WARRIOR", talents = { 0, 31, 0 }, inventory = opts.inventory or {},
        db = opts.db })
    -- Bolsa moderna com dois botões.
    state.bag = { [1] = "|Hitem:102::|h", [2] = "|Hitem:103::|h" }
    local buttons = {}
    local bagFrame = stubs.NewWidget(state, "Frame")
    for slot = 1, 2 do
        local button = stubs.NewWidget(state, "Button", bagFrame)
        button.GetBagID = function() return 0 end
        button.GetID = function() return slot end
        buttons[slot] = button
    end
    bagFrame.UpdateItems = function() end
    bagFrame.EnumerateValidItems = function()
        local i = 0
        return function()
            i = i + 1
            if buttons[i] then return i, buttons[i] end
        end
    end
    ContainerFrame1 = bagFrame
    ContainerFrame2 = nil
    ContainerFrameCombinedBags = nil
    hooksecurefunc = function(target, method, fn)
        if type(target) == "table" then
            local old = target[method]
            target[method] = function(...) local r = old(...) fn(...) return r end
        end
    end
    C_Container = { GetContainerItemLink = function(_, slot) return state.bag[slot] end }

    local ns = stubs.LoadAddon(MODULES)
    stubs.Login(state)
    ns.BisLists = FAKE
    ns.Ranking.Reset()
    ns.Player.Refresh()
    return ns, state, bagFrame, buttons
end

local T = {}

T["marca só os upgrades quando a bolsa atualiza"] = function()
    local ns, state, bag, buttons = Start({ inventory = { [1] = 103 } })
    bag:UpdateItems()
    Equal(ns.BagMarks.HasArrow(buttons[1]), true, "102 é upgrade sobre 103")
    Equal(ns.BagMarks.HasArrow(buttons[2]), false, "103 é o equipado")
end

T["equipar o item remove a seta"] = function()
    local ns, state, bag, buttons = Start({ inventory = { [1] = 103 } })
    bag:UpdateItems()
    state.inventory[1] = 102
    stubs.FireEvent(state, "PLAYER_EQUIPMENT_CHANGED", 1)
    Equal(ns.BagMarks.HasArrow(buttons[1]), false, "agora equipado")
end

T["desligar nas configurações remove todas"] = function()
    local ns, state, bag, buttons = Start({ inventory = { [1] = 103 } })
    bag:UpdateItems()
    ns.db.bagMarks = false
    ns.Fire("SETTINGS_CHANGED")
    Equal(ns.BagMarks.HasArrow(buttons[1]), false, "sem setas")
    ns.db.bagMarks = true
    ns.Fire("SETTINGS_CHANGED")
    Equal(ns.BagMarks.HasArrow(buttons[1]), true, "de volta")
end

T["segue a variante escolhida"] = function()
    local ns, state, bag, buttons = Start({ inventory = { [1] = 100 } })
    bag:UpdateItems()
    Equal(ns.BagMarks.HasArrow(buttons[2]), false, "full: 103 abaixo do BiS")
    ns.db.variant = "realistic"
    ns.Fire("SETTINGS_CHANGED")
    Equal(ns.BagMarks.HasArrow(buttons[2]), true, "realistic: 103 é BiS e 100 não está na lista")
end

T["slot vazio não marca"] = function()
    local ns, state, bag, buttons = Start()
    state.bag = {}
    bag:UpdateItems()
    Equal(ns.BagMarks.HasArrow(buttons[1]), false, "vazio")
end

return T
