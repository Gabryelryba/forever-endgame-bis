local stubs = require("wow_stubs")

local MODULES = { "Player", "Equipped", "Ranking", "Tooltip", "Commands", "Theme", "Widgets", "UI" }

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

return T
