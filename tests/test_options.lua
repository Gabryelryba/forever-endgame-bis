local stubs = require("wow_stubs")

local MODULES = { "Player", "Equipped", "Ranking", "Tooltip", "Commands", "Theme", "Widgets", "UI",
    "UIControls", "Minimap", "Options" }

local function Equal(actual, expected, label)
    if actual ~= expected then
        error(string.format("%s: esperado %s, veio %s", label or "valor",
            tostring(expected), tostring(actual)), 2)
    end
end

local function Start(opts)
    opts = opts or {}
    local state = stubs.Install({ class = "PALADIN", talents = { 0, 0, 31 }, db = opts.db })
    Minimap = stubs.NewWidget(state, "Frame")
    Minimap.GetCenter = function() return 0, 0 end
    Minimap.GetEffectiveScale = function() return 1 end
    state.settings = {}
    Settings = {
        RegisterCanvasLayoutCategory = function(frame, name)
            state.settings.frame, state.settings.name = frame, name
            return { GetID = function() return 42 end }
        end,
        RegisterAddOnCategory = function() state.settings.registered = true end,
        OpenToCategory = function(id) state.settings.opened = id end,
    }
    local ns = stubs.LoadAddon(MODULES)
    stubs.Login(state)
    return ns, state
end

local T = {}

T["registra o painel nas opções do jogo"] = function()
    local ns, state = Start()
    Equal(state.settings.name, "Forever Endgame BiS", "nome")
    Equal(state.settings.registered, true, "registrado")
    SlashCmdList.FOREVERENDGAMEBIS("settings")
    Equal(state.settings.opened, 42, "abre na categoria")
end

T["mostra os valores salvos"] = function()
    local ns = Start({ db = { variant = "realistic", bagMarks = false, minimap = { hide = true } } })
    local panel = ns.Options.Panel()
    panel:Hide(); panel:Show()
    local c = panel.controls
    Equal(c.variant.value, "realistic", "variante")
    Equal(c.bagMarks:GetChecked(), false, "setas")
    Equal(c.minimap:GetChecked(), false, "minimapa")
    Equal(c.spec.value, "__auto__", "spec automática")
    Equal(#c.spec.items, 1 + #ns.Player.SpecsOf("PALADIN"), "itens da spec")
end

T["cada opção salva e avisa a mudança"] = function()
    local ns = Start()
    ns.Options.Panel():Show()
    local c = ns.Options.Panel().controls
    local count = 0
    ns.On("SETTINGS_CHANGED", function() count = count + 1 end)
    stubs.Click(c.bagMarks)
    Equal(ns.db.bagMarks, false, "setas desligadas")
    stubs.Click(c.unlisted)
    Equal(ns.db.tooltip.showUnlisted, true, "fora da lista")
    stubs.Click(c.otherSpecs)
    Equal(ns.db.tooltip.showOtherSpecs, true, "outras specs")
    stubs.Click(c.variant.buttons[2])
    Equal(ns.db.variant, "realistic", "variante")
    stubs.Click(c.minimap)
    Equal(ns.db.minimap.hide, true, "minimapa escondido")
    Equal(count, 5, "SETTINGS_CHANGED")
end

T["override de spec pelo painel"] = function()
    local ns = Start()
    ns.Options.Panel():Show()
    local spec = ns.Options.Panel().controls.spec
    for i, item in ipairs(spec.items) do
        if item.value == "shockadin" then
            stubs.Click(spec)
            stubs.Click(spec.menu.rows[i])
        end
    end
    Equal(ns.char.specOverride, "shockadin", "salvo")
    Equal(spec.value, "shockadin", "mostrado")
    stubs.Click(spec)
    stubs.Click(spec.menu.rows[1])
    Equal(ns.char.specOverride, false, "automático")
    Equal(ns.Player.Get().spec, "retribution", "talentos")
end

return T
