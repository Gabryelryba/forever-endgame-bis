-- Painel de configurações (interface de opções do jogo) e /febis settings.
local _, ns = ...

local Theme, W = ns.Theme, ns.Widgets
local C = Theme.colors

local Options = {}
ns.Options = Options

local PANEL_NAME = "Forever Endgame BiS"
local AUTO = "__auto__"

local panel, category

local function Changed()
    ns.Fire("SETTINGS_CHANGED")
end

local function Header(parent, text, anchor, offset)
    local fs = W.Text(parent, Theme.fonts.accent)
    fs:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, offset or -18)
    fs:SetText(text)
    fs:SetTextColor(C.accent[1], C.accent[2], C.accent[3])
    return fs
end

local function Build()
    panel = CreateFrame("Frame", "ForeverEndgameBiSOptions")
    panel.name = PANEL_NAME
    panel:Hide()

    local title = W.Text(panel, Theme.fonts.title)
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(PANEL_NAME)

    local about = W.Text(panel, Theme.fonts.muted)
    about:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    local meta = ns.Meta or {}
    about:SetText(string.format("Level 60 BiS lists from wowtbc.gg (scraped %s) · v%s", meta.scrapedAt or "?", ns.version))

    local open = W.Button(panel, "Open window", 110, 22, function() ns.UI.Show() end)
    open:SetPoint("TOPLEFT", about, "BOTTOMLEFT", 0, -12)

    -- Lista e spec ---------------------------------------------------------
    local listHeader = Header(panel, "BiS list", open, -20)
    local listHint = W.Text(panel, Theme.fonts.muted)
    listHint:SetPoint("TOPLEFT", listHeader, "BOTTOMLEFT", 0, -8)
    listHint:SetText("One list per slot: wowtbc.gg's Full list first, then items only on its Realistic list.")

    local specLabel = W.Text(panel, Theme.fonts.normal)
    specLabel:SetPoint("TOPLEFT", listHint, "BOTTOMLEFT", 0, -14)
    specLabel:SetText("Your spec:")
    local spec = W.Dropdown(panel, 180, function(value)
        ns.Player.SetOverride(value ~= AUTO and value or false)
        Options.Refresh()
    end)
    spec:SetPoint("LEFT", specLabel, "RIGHT", 10, 0)
    local specHint = W.Text(panel, Theme.fonts.muted)
    specHint:SetPoint("TOPLEFT", specLabel, "BOTTOMLEFT", 0, -10)
    specHint:SetText("Feral Tank, Survival Melee and Shockadin are picked here or in the window.")

    -- Tooltip e bolsas ---------------------------------------------------
    local showHeader = Header(panel, "Display", specHint, -20)
    local bagMarks = W.Checkbox(panel, "Upgrade arrows on bag items", function(checked)
        ns.db.bagMarks = checked
        Changed()
    end)
    bagMarks:SetPoint("TOPLEFT", showHeader, "BOTTOMLEFT", 0, -8)

    local characterPanel = W.Checkbox(panel, "Panel beside the Character window", function(checked)
        ns.db.characterPanel = checked
        Changed()
    end)
    characterPanel:SetPoint("TOPLEFT", bagMarks, "BOTTOMLEFT", 0, -6)
    characterPanel:SetWidth(420)

    local minimap = W.Checkbox(panel, "Minimap button", function(checked)
        ns.Minimap.SetHidden(not checked)
    end)
    minimap:SetPoint("TOPLEFT", characterPanel, "BOTTOMLEFT", 0, -6)

    local unlisted = W.Checkbox(panel, "Tooltip: note endgame items that are not on your list", function(checked)
        ns.db.tooltip.showUnlisted = checked
        Changed()
    end)
    unlisted:SetPoint("TOPLEFT", minimap, "BOTTOMLEFT", 0, -6)
    unlisted:SetWidth(420)

    local otherSpecs = W.Checkbox(panel, "Tooltip: show the item's rank for your other specs", function(checked)
        ns.db.tooltip.showOtherSpecs = checked
        Changed()
    end)
    otherSpecs:SetPoint("TOPLEFT", unlisted, "BOTTOMLEFT", 0, -6)
    otherSpecs:SetWidth(420)

    panel.controls = {
        spec = spec, bagMarks = bagMarks, characterPanel = characterPanel, minimap = minimap,
        unlisted = unlisted, otherSpecs = otherSpecs,
    }
    panel:SetScript("OnShow", Options.Refresh)

    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        category = Settings.RegisterCanvasLayoutCategory(panel, PANEL_NAME)
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
end

function Options.Panel()
    return panel
end

function Options.Refresh()
    if not panel then return end
    local c = panel.controls
    local p = ns.Player.Get()
    local items = { { value = AUTO, text = "Automatic (talents)" } }
    for _, s in ipairs(ns.Player.SpecsOf(p.class)) do
        items[#items + 1] = { value = s.key, text = s.name }
    end
    c.spec:SetItems(items)
    c.spec:SetValue(p.source == "override" and p.spec or AUTO)
    c.bagMarks:SetChecked(ns.db.bagMarks)
    c.characterPanel:SetChecked(ns.db.characterPanel ~= false)
    c.minimap:SetChecked(not ns.db.minimap.hide)
    c.unlisted:SetChecked(ns.db.tooltip.showUnlisted)
    c.otherSpecs:SetChecked(ns.db.tooltip.showOtherSpecs)
end

function Options.Open()
    if not panel then Build() end
    if Settings and Settings.OpenToCategory and category then
        Settings.OpenToCategory(category.GetID and category:GetID() or category.ID or PANEL_NAME)
    elseif InterfaceOptionsFrame_OpenToCategory then
        -- Chamado duas vezes: na primeira abertura o cliente antigo não rola até o painel.
        InterfaceOptionsFrame_OpenToCategory(panel)
        InterfaceOptionsFrame_OpenToCategory(panel)
    else
        panel:Show()
    end
end

ns.On("READY", function() if not panel then Build() end end)
ns.On("SETTINGS_CHANGED", Options.Refresh)
ns.On("SPEC_CHANGED", Options.Refresh)

ns.Commands.Register("settings", Options.Open)
