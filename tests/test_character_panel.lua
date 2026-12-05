local stubs = require("wow_stubs")

local MODULES = { "Player", "Equipped", "Ranking", "Tooltip", "Commands", "Theme", "Sources", "Widgets", "UI",
    "UIControls", "CharacterPanel" }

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
                    head = { order = "delta", items = { { id = 100, delta = 0 }, { id = 102, delta = -1.5 } } },
                    neck = { order = "delta", items = { { id = 110, delta = 0 } } },
                },
                enchants = {},
            },
            realistic = { slots = {}, enchants = {} },
        },
    },
}

local function Start(opts)
    opts = opts or {}
    local state = stubs.Install({ class = "WARRIOR", talents = { 0, 31, 0 }, inventory = opts.inventory or {},
        db = opts.db })
    CharacterFrame = stubs.NewWidget(state, "Frame")
    CharacterFrame.shown = false
    CharacterFrame.height = 512
    local ns = stubs.LoadAddon(MODULES)
    stubs.Login(state)
    ns.BisLists = FAKE
    ns.Items = { [100] = { name = "Lionheart Helm" }, [102] = { name = "Fury Visor" },
        [110] = { name = "Mark of Fordring" }, [999] = { name = "Old Belt" } }
    ns.Ranking.Reset()
    ns.Player.Refresh()
    return ns, state
end

local function RowOf(ns, slot)
    for _, row in ipairs(ns.CharacterPanel.Frame().rows) do
        if row.slot == slot then return row end
    end
end

local T = {}

T["abre e fecha junto com a janela de personagem"] = function()
    local ns = Start()
    Equal(ns.CharacterPanel.Frame(), nil, "não criado antes de abrir")
    CharacterFrame:Show()
    local panel = ns.CharacterPanel.Frame()
    Equal(panel.shown, true, "aberto")
    Equal(#panel.rows, #ns.SLOTS, "uma linha por slot")
    CharacterFrame:Hide()
    Equal(panel.shown, false, "fechado")
end

T["linhas mostram o equipado, a posição e o melhor item"] = function()
    local ns = Start({ inventory = { [1] = 102, [2] = 110, [6] = 999 } })
    CharacterFrame:Show()
    local head = RowOf(ns, "head")
    assert(head.name:GetText():find("Fury Visor", 1, true), head.name:GetText())
    Equal(head.right:GetText(), "#2", "posição")
    assert(head.sub:GetText():find("Best: ", 1, true) and head.sub:GetText():find("Lionheart Helm", 1, true),
        head.sub:GetText())
    local neck = RowOf(ns, "neck")
    Equal(neck.right:GetText(), "BiS", "BiS")
    Equal(neck.sub:GetText(), "", "sem melhor")
    Equal(neck.worn.shown, true, "destaque de BiS")
    Equal(RowOf(ns, "waist").right:GetText(), "Not listed", "fora da lista")
    Equal(RowOf(ns, "chest").right:GetText(), "Empty", "vazio")
    assert(ns.CharacterPanel.Frame().title:GetText():find("Fury", 1, true), "spec no título")
end

T["clique abre a janela no slot"] = function()
    local ns = Start({ inventory = { [1] = 102 } })
    CharacterFrame:Show()
    stubs.Click(RowOf(ns, "head"))
    Equal(ns.UI.IsShown(), true, "janela aberta")
    Equal(ns.UI.expanded.head, true, "slot expandido")
    Equal(ns.UI.view, nil, "spec do personagem")
end

T["troca de equipamento atualiza o painel"] = function()
    local ns, state = Start({ inventory = { [1] = 102 } })
    CharacterFrame:Show()
    state.inventory[1] = 100
    stubs.FireEvent(state, "PLAYER_EQUIPMENT_CHANGED", 1)
    Equal(RowOf(ns, "head").right:GetText(), "BiS", "atualizado")
end

T["botão fechar esconde até a próxima abertura"] = function()
    local ns = Start()
    CharacterFrame:Show()
    local panel = ns.CharacterPanel.Frame()
    stubs.Click(panel.closeButton)
    Equal(panel.shown, false, "fechado")
    ns.Fire("GEAR_CHANGED")
    Equal(panel.shown, false, "continua fechado")
    CharacterFrame:Hide()
    CharacterFrame:Show()
    Equal(panel.shown, true, "volta ao reabrir")
end

-- Janela de personagem de 0 a 640 na horizontal, 100 a 612 na vertical.
local function PlaceCharacterFrame()
    CharacterFrame.left, CharacterFrame.right, CharacterFrame.top, CharacterFrame.bottom = 0, 640, 612, 100
end

local function SideFrame(state, parent, left, right)
    local f = stubs.NewWidget(state, "Frame", parent)
    f.left, f.right, f.top, f.bottom = left, right, 600, 120
    return f
end

T["encaixa depois de um frame visível encostado à direita"] = function()
    local ns, state = Start()
    PlaceCharacterFrame()
    SideFrame(state, CharacterFrame, 642, 692) -- coluna de 50 px de outro addon/da janela
    CharacterFrame:Show()
    local _, _, _, x = ns.CharacterPanel.Frame():GetPoint(1)
    Equal(x, 52 + 2, "depois do vizinho")
end

T["encaixa depois de uma sequência de vizinhos, inclusive filhos de UIParent"] = function()
    local ns, state = Start()
    PlaceCharacterFrame()
    SideFrame(state, CharacterFrame, 642, 692)
    SideFrame(state, UIParent, 694, 900)
    CharacterFrame:Show()
    local _, _, _, x = ns.CharacterPanel.Frame():GetPoint(1)
    Equal(x, 260 + 2, "depois dos dois")
end

T["ignora frames escondidos, de dentro da janela e longe dela"] = function()
    local ns, state = Start()
    PlaceCharacterFrame()
    local hidden = SideFrame(state, CharacterFrame, 642, 692)
    hidden.shown = false
    SideFrame(state, CharacterFrame, 400, 630)  -- dentro da janela
    SideFrame(state, UIParent, 1200, 1400)      -- longe (ex.: minimapa)
    SideFrame(state, UIParent, 620, 1900)       -- largo demais (fundo de tela)
    local below = SideFrame(state, UIParent, 642, 700)
    below.top, below.bottom = 90, 10            -- abaixo da janela
    CharacterFrame:Show()
    local _, _, _, x = ns.CharacterPanel.Frame():GetPoint(1)
    Equal(x, 2, "colado na janela")
end

T["frame protegido ou com erro não some com o painel"] = function()
    local ns, state = Start()
    PlaceCharacterFrame()
    local forbidden = SideFrame(state, UIParent, 642, 692)
    forbidden.IsForbidden = function() return true end
    forbidden.GetLeft = function() error("Attempt to access forbidden object") end
    local broken = SideFrame(state, CharacterFrame, 642, 692)
    broken.GetRight = function() error("broken addon frame") end
    CharacterFrame:Show()
    local panel = ns.CharacterPanel.Frame()
    Equal(panel.shown, true, "visível")
    local point, _, _, x = panel:GetPoint(1)
    Equal(point, "TOPLEFT", "ancorado")
    Equal(x, 2, "colado na janela")
end

T["se o cálculo do encaixe falhar, o painel fica colado e visível"] = function()
    local ns = Start()
    PlaceCharacterFrame()
    CharacterFrame.GetEffectiveScale = function() error("falha inesperada") end
    CharacterFrame:Show()
    local panel = ns.CharacterPanel.Frame()
    Equal(panel.shown, true, "visível")
    local _, _, _, x = panel:GetPoint(1)
    Equal(x, 2, "posição de reserva")
    Equal(#panel.rows, #ns.SLOTS, "linhas preenchidas")
end

T["sequência longa de vizinhos não empurra o painel para longe"] = function()
    local ns, state = Start()
    PlaceCharacterFrame()
    local left = 642
    for _ = 1, 6 do
        SideFrame(state, UIParent, left, left + 200)
        left = left + 202
    end
    CharacterFrame:Show()
    local _, _, _, x = ns.CharacterPanel.Frame():GetPoint(1)
    Equal(x, 420, "limite do deslocamento")
end

T["fica acima dos outros filhos da janela de personagem"] = function()
    local ns = Start()
    CharacterFrame.level = 5
    CharacterFrame:Show()
    Equal(ns.CharacterPanel.Frame().level, 25, "nível do painel")
end

T["opção desligada esconde o painel"] = function()
    local ns = Start({ db = { characterPanel = false } })
    CharacterFrame:Show()
    Equal(ns.CharacterPanel.Frame(), nil, "não criado")
    ns.db.characterPanel = true
    ns.Fire("SETTINGS_CHANGED")
    Equal(ns.CharacterPanel.Frame().shown, true, "ligado na hora")
    ns.db.characterPanel = false
    ns.Fire("SETTINGS_CHANGED")
    Equal(ns.CharacterPanel.Frame().shown, false, "desligado na hora")
end

return T
