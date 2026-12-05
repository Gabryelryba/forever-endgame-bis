local stubs = require("wow_stubs")

local MODULES = { "Player", "Equipped", "Ranking", "Tooltip", "Commands", "Theme", "Sources", "Widgets", "UI", "UIControls" }

local function Equal(actual, expected, label)
    if actual ~= expected then
        error(string.format("%s: esperado %s, veio %s", label or "valor",
            tostring(expected), tostring(actual)), 2)
    end
end

local function Start(opts)
    opts = opts or {}
    local state = stubs.Install({ class = opts.class or "WARRIOR", talents = opts.talents or { 0, 31, 0 },
        inventory = opts.inventory or {}, db = opts.db, char = opts.char })
    local ns = stubs.LoadAddon(MODULES)
    stubs.Login(state)
    return ns, state
end

local T = {}

T["/febis abre e fecha a janela"] = function()
    local ns = Start()
    Equal(ns.UI.IsShown(), false, "fechada")
    SlashCmdList.FOREVERENDGAMEBIS("")
    Equal(ns.UI.IsShown(), true, "aberta")
    SlashCmdList.FOREVERENDGAMEBIS("toggle")
    Equal(ns.UI.IsShown(), false, "fechada de novo")
end

T["janela registrada para fechar com ESC e com crédito no rodapé"] = function()
    local ns = Start()
    ns.UI.Show()
    Equal(UISpecialFrames[1], "ForeverEndgameBiSFrame", "ESC")
    local footer = ns.UI.Frame().footer:GetText()
    assert(footer:find("wowtbc.gg", 1, true) and footer:find(ns.Meta.scrapedAt, 1, true), footer)
end

T["posição salva é restaurada"] = function()
    local ns = Start({ db = { window = { point = "TOPLEFT", relPoint = "TOPLEFT", x = 100, y = -50 } } })
    ns.UI.Show()
    local point, _, relPoint, x, y = ns.UI.Frame():GetPoint(1)
    Equal(point, "TOPLEFT", "point")
    Equal(x, 100, "x")
    Equal(y, -50, "y")
end

T["arrastar a barra salva a posição"] = function()
    local ns = Start()
    ns.UI.Show()
    local frame = ns.UI.Frame()
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 12, 34)
    frame.titleBar.scripts.OnDragStop()
    Equal(ns.db.window.x, 12, "x salvo")
    Equal(ns.db.window.y, 34, "y salvo")
end

-- Lista de slots ---------------------------------------------------------

local FAKE = {
    WARRIOR = {
        fury = {
            full = {
                slots = {
                    head = { order = "delta", items = {
                        { id = 100, delta = 0 }, { id = 101, delta = 1.5 }, { id = 102, delta = -1.5 } } },
                    neck = { order = "delta", items = { { id = 110, delta = 0 } } },
                    finger1 = { order = "delta", items = { { id = 200, delta = 0 }, { id = 202, delta = -1 } } },
                },
                enchants = { head = 900 },
            },
            realistic = { slots = { head = { order = "delta", items = { { id = 102, delta = 0 } } } }, enchants = {} },
        },
        arms = { full = { slots = {}, enchants = {} }, realistic = { slots = {}, enchants = {} } },
    },
    MAGE = {
        frost = {
            full = { slots = { head = { order = "position", items = { { id = 500 }, { id = 501 } } } }, enchants = {} },
            realistic = { slots = {}, enchants = {} },
        },
    },
}

local function StartList(opts)
    local ns, state = Start(opts)
    ns.BisLists = FAKE
    ns.SpecList = {
        { class = "WARRIOR", specs = { { key = "arms", name = "Arms" }, { key = "fury", name = "Fury" } } },
        { class = "MAGE", specs = { { key = "frost", name = "Frost" } } },
    }
    ns.Items = {
        [100] = { name = "Lionheart Helm", source = "Blacksmithing", sourceType = "Crafted", kind = "crafted" },
        [101] = { name = "Premier Helm", source = "Honor Vendor", kind = "pvp" },
        [102] = { name = "Fury Visor" }, [110] = { name = "Mark of Fordring" },
        [200] = { name = "Don Julio's Band" }, [202] = { name = "Ring B" },
        [500] = { name = "Frost Hat" }, [501] = { name = "Frost Hat 2" },
    }
    ns.Enchants = { [900] = { name = "Arcanum of Rapidity" } }
    ns.Ranking.Reset()
    ns.Player.Refresh()
    ns.UI.expanded = {}
    ns.UI.view = nil
    return ns, state
end

local function Rows(state, height)
    local out = {}
    for _, f in ipairs(state.frames) do
        if f.kind == "Button" and f.height == height and f.shown and f.itemId then out[#out + 1] = f end
    end
    table.sort(out, function(a, b) return select(5, a:GetPoint(1)) > select(5, b:GetPoint(1)) end)
    return out
end

T["uma linha por slot com o 1º da lista ordenada"] = function()
    local ns, state = StartList()
    ns.UI.Show()
    local rows = Rows(state, 38)
    Equal(#rows, 3, "slots com lista")
    Equal(rows[1].itemId, 101, "head: Premier (+1.5%) em 1º")
    assert(rows[1].label:GetText():find("Head", 1, true), rows[1].label:GetText())
    local sub = rows[1].sub:GetText()
    assert(sub:find("PvP|r · Honor Vendor", 1, true), "etiqueta e fonte: " .. sub)
    Equal(rows[2].sub:GetText(), "", "sem fonte nem etiqueta")
    Equal(rows[1].enchant:GetText(), "Arcanum of Rapidity", "encantamento")
    Equal(rows[3].label:GetText(), "+ Finger 1", "finger1 expansível")
end

T["situação do personagem em cada slot"] = function()
    local ns, state = StartList({ inventory = { [1] = 102, [2] = 110 } })
    ns.UI.Show()
    local rows = Rows(state, 38)
    Equal(rows[1].right:GetText(), "You: #3", "head")
    Equal(rows[2].right:GetText(), "Equipped", "neck")
    Equal(rows[2].worn.shown, true, "fundo de equipado")
    Equal(rows[3].right:GetText(), "Empty", "finger vazio")
end

T["clique expande as alternativas com posição e delta"] = function()
    local ns, state = StartList({ inventory = { [1] = 102 } })
    ns.UI.Show()
    stubs.Click(Rows(state, 38)[1])
    local alts = Rows(state, 22)
    Equal(#alts, 2, "alternativas")
    Equal(alts[1].right:GetText(), "#2", "BiS do site, delta 0")
    assert(alts[1].name:GetText():find("Crafted|r", 1, true), "etiqueta na alternativa: " .. alts[1].name:GetText())
    Equal(alts[2].right:GetText(), "#3 · -1.5%", "delta")
    Equal(alts[2].worn.shown, true, "equipado destacado")
    stubs.Click(Rows(state, 38)[1])
    Equal(#Rows(state, 22), 0, "recolhido")
end

T["shift linka no chat e ctrl abre o provador"] = function()
    local ns, state = StartList()
    ns.UI.Show()
    local row = Rows(state, 38)[2]
    state.shift = true
    stubs.Click(row)
    assert(state.insertedLink and state.insertedLink:find("Mark of Fordring", 1, true), tostring(state.insertedLink))
    state.shift, state.ctrl = false, true
    stubs.Click(row)
    assert(state.dressedLink, "provador")
    Equal(ns.UI.expanded.neck, nil, "modificadores não expandem")
end

T["hover mostra o tooltip do item"] = function()
    local ns, state = StartList()
    ns.UI.Show()
    local row = Rows(state, 38)[2]
    row.scripts.OnEnter(row)
    Equal(GameTooltip.hyperlink, "item:110", "hyperlink")
end

T["lista única: itens só da Realistic no fim, marcados"] = function()
    local ns, state = StartList()
    ns.BisLists.WARRIOR.fury.realistic.slots.head.items = { { id = 102, delta = 0 }, { id = 103, delta = 1 } }
    ns.Items[103] = { name = "Realistic Helm" }
    ns.Ranking.Reset()
    ns.UI.expanded.head = true
    ns.UI.Show()
    local alts = Rows(state, 22)
    Equal(alts[#alts].itemId, 103, "camada 2 no fim")
    Equal(alts[#alts].right:GetText(), "#4 · +1.0% · Realistic", "marca Realistic")
end

T["outra classe e lista por posição"] = function()
    local ns, state = StartList()
    ns.UI.Show()
    ns.UI.view = { class = "MAGE", spec = "frost" }
    ns.UI.expanded.head = true
    ns.UI.Refresh()
    local rows = Rows(state, 38)
    Equal(rows[1].itemId, 500, "outra classe")
    Equal(rows[1].right:GetText(), "", "sem situação para outra classe")
    Equal(Rows(state, 22)[1].right:GetText(), "#2", "posição sem delta")
end

T["troca de equipamento redesenha a janela aberta"] = function()
    local ns, state = StartList()
    ns.UI.Show()
    Equal(Rows(state, 38)[2].right:GetText(), "Empty", "antes")
    state.inventory[2] = 110
    stubs.FireEvent(state, "PLAYER_EQUIPMENT_CHANGED", 2)
    Equal(Rows(state, 38)[2].right:GetText(), "Equipped", "depois")
end

-- Seletores ---------------------------------------------------------------

local function Controls(ns)
    return ns.UI.Frame().controls
end

local function Pick(dropdown, value)
    for i, item in ipairs(dropdown.items) do
        if item.value == value then
            stubs.Click(dropdown) -- abre
            stubs.Click(dropdown.menu.rows[i])
            return
        end
    end
    error("valor ausente no dropdown: " .. tostring(value))
end

T["abre na spec do personagem"] = function()
    local ns = StartList()
    ns.UI.Show()
    local c = Controls(ns)
    Equal(c.classDropdown.value, "WARRIOR", "classe")
    Equal(c.specDropdown.value, "fury", "spec")
    assert(c.info:GetText():find("Fury", 1, true) and c.info:GetText():find("from talents", 1, true), c.info:GetText())
    Equal(c.mine.shown, false, "sem botão Minha spec")
    Equal(#c.classDropdown.items, #ns.SpecList, "classes")
end

T["outra classe mostra a lista dela e o botão Minha spec volta"] = function()
    local ns, state = StartList()
    ns.UI.Show()
    local c = Controls(ns)
    Pick(c.classDropdown, "MAGE")
    Equal(ns.UI.view.class, "MAGE", "view")
    Equal(c.specDropdown.value, "frost", "1ª spec do mago na lista falsa")
    Equal(c.mine.shown, true, "botão visível")
    Equal(Rows(state, 38)[1].itemId, 500, "lista do mago")
    stubs.Click(c.mine)
    Equal(ns.UI.view, nil, "voltou")
    Equal(c.classDropdown.value, "WARRIOR", "classe do personagem")
end

T["spec da própria classe pergunta se salva como override"] = function()
    local ns, state = StartList()
    ns.UI.Show()
    Pick(Controls(ns).specDropdown, "arms")
    Equal(state.popup.which, "FOREVERENDGAMEBIS_SET_SPEC", "popup")
    Equal(state.popup.data, "arms", "dados")
    StaticPopupDialogs.FOREVERENDGAMEBIS_SET_SPEC.OnAccept(nil, "arms")
    Equal(ns.char.specOverride, "arms", "override salvo")
    Equal(ns.Player.Get().spec, "arms", "spec do personagem")
    local c = Controls(ns)
    Equal(c.auto.shown, true, "botão Use talents")
    stubs.Click(c.auto)
    Equal(ns.char.specOverride, false, "override removido")
    Equal(ns.Player.Get().spec, "fury", "volta aos talentos")
end

T["sem alternador de lista na janela"] = function()
    local ns = StartList()
    ns.UI.Show()
    Equal(Controls(ns).variant, nil, "alternador removido")
end

return T
