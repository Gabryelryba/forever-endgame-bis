-- Janela principal: BiS de cada slot para a spec escolhida.
local _, ns = ...

local Theme, W = ns.Theme, ns.Widgets
local C = Theme.colors

local UI = {}
ns.UI = UI

local WIDTH, HEIGHT = 470, 600

local frame -- criado na primeira abertura

local function Create()
    frame = W.Window("ForeverEndgameBiSFrame", WIDTH, HEIGHT, "Forever Endgame BiS", ns.db.window)

    -- Rodapé com crédito e data da extração.
    local footer = W.Text(frame, Theme.fonts.muted)
    footer:SetPoint("BOTTOMLEFT", 10, 8)
    footer:SetPoint("BOTTOMRIGHT", -10, 8)
    local meta = ns.Meta or {}
    footer:SetText(string.format("Data: wowtbc.gg · scraped %s · v%s", meta.scrapedAt or "?", ns.version))
    frame.footer = footer

    -- Área central (preenchida pelas próximas partes da janela).
    local body = CreateFrame("Frame", nil, frame)
    body:SetPoint("TOPLEFT", 10, -36)
    body:SetPoint("BOTTOMRIGHT", -10, 26)
    frame.body = body

    frame:SetScript("OnShow", function() UI.Refresh() end)
end

function UI.Frame()
    return frame
end

function UI.IsShown()
    return frame ~= nil and frame:IsShown()
end

function UI.Refresh()
    if not UI.IsShown() then return end
    if UI.OnRefresh then UI.OnRefresh(frame) end
end

function UI.Show()
    if not frame then Create() end
    frame:Show()
end

function UI.Hide()
    if frame then frame:Hide() end
end

function UI.Toggle()
    if UI.IsShown() then UI.Hide() else UI.Show() end
end

ns.Commands.Register("toggle", UI.Toggle)
