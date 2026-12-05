local stubs = require("wow_stubs")

local MODULES = { "Player", "Equipped", "Ranking", "Tooltip", "Commands", "Theme", "Sources", "Widgets", "UI",
    "UIControls", "Minimap" }

local function Equal(actual, expected, label)
    if actual ~= expected then
        error(string.format("%s: esperado %s, veio %s", label or "valor",
            tostring(expected), tostring(actual)), 2)
    end
end

local function Start(opts)
    opts = opts or {}
    local state = stubs.Install({ class = "WARRIOR", talents = { 0, 31, 0 }, db = opts.db })
    Minimap = stubs.NewWidget(state, "Frame")
    Minimap.width = 140
    Minimap.GetCenter = function() return 1000, 600 end
    Minimap.GetEffectiveScale = function() return 1 end
    GetCursorPosition = function() return state.cursorX or 1000, state.cursorY or 700 end
    local ns = stubs.LoadAddon(MODULES)
    stubs.Login(state)
    return ns, state
end

local T = {}

T["botão do minimapa aparece no login e abre a janela"] = function()
    local ns = Start()
    local button = ns.Minimap.Button()
    assert(button, "botão criado")
    Equal(button.shown, true, "visível")
    stubs.Click(button, "LeftButton")
    Equal(ns.UI.IsShown(), true, "janela aberta")
    stubs.Click(button, "LeftButton")
    Equal(ns.UI.IsShown(), false, "janela fechada")
end

T["botão escondido pela configuração não é criado"] = function()
    local ns = Start({ db = { minimap = { hide = true } } })
    Equal(ns.Minimap.Button(), nil, "sem botão")
    SlashCmdList.FOREVERENDGAMEBIS("minimap")
    Equal(ns.db.minimap.hide, false, "mostrado")
    Equal(ns.Minimap.Button().shown, true, "visível")
end

T["/febis minimap alterna e salva"] = function()
    local ns = Start()
    SlashCmdList.FOREVERENDGAMEBIS("minimap")
    Equal(ns.db.minimap.hide, true, "escondido")
    Equal(ns.Minimap.Button().shown, false, "invisível")
end

T["arrastar salva o ângulo"] = function()
    local ns, state = Start()
    local button = ns.Minimap.Button()
    button.scripts.OnDragStart(button)
    state.cursorX, state.cursorY = 1000, 700 -- acima do centro: 90 graus
    button.scripts.OnUpdate(button)
    Equal(math.floor(ns.db.minimap.angle + 0.5), 90, "ângulo")
    button.scripts.OnDragStop(button)
    Equal(button.scripts.OnUpdate, nil, "parou de seguir o cursor")
end

T["compartimento e atalho abrem a janela"] = function()
    local ns = Start()
    ForeverEndgameBiS_OnAddonCompartmentClick()
    Equal(ns.UI.IsShown(), true, "compartimento")
    ForeverEndgameBiS_Toggle()
    Equal(ns.UI.IsShown(), false, "atalho")
    Equal(BINDING_NAME_FOREVERENDGAMEBIS_TOGGLE, "Open or close the window", "nome do atalho")
end

return T
