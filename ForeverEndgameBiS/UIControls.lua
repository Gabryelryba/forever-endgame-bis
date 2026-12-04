-- Seletores da janela principal: classe, spec, "minha spec", lista
-- Completa/Realistic e a linha de informação sobre a spec do personagem.
local _, ns = ...

local Theme, W, UI = ns.Theme, ns.Widgets, ns.UI
local C = Theme.colors

local POPUP = "FOREVERENDGAMEBIS_SET_SPEC"

local SOURCE_LABEL = {
    override = "saved",
    talents = "from talents",
    default = "default, pick yours",
}

local function ClassName(class)
    local names = LOCALIZED_CLASS_NAMES_MALE
    return (names and names[class]) or (class:sub(1, 1) .. class:sub(2):lower())
end

local function CurrentView()
    local ctx = UI.ViewContext()
    return ctx.class, ctx.spec
end

local function SetView(class, spec)
    local p = ns.Player.Get()
    if class == p.class and spec == p.spec then
        UI.view = nil
    else
        UI.view = { class = class, spec = spec }
    end
    UI.expanded = {}
    UI.Refresh()
end

local function AskSaveSpec(spec)
    local p = ns.Player.Get()
    if spec == p.spec then return end
    if StaticPopupDialogs and StaticPopup_Show then
        StaticPopupDialogs[POPUP] = StaticPopupDialogs[POPUP] or {
            text = "Use %s as your spec for tooltips and bag arrows?",
            button1 = YES or "Yes",
            button2 = NO or "No",
            OnAccept = function(_, data) ns.Player.SetOverride(data) end,
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
        }
        StaticPopup_Show(POPUP, ns.Player.SpecName(p.class, spec), nil, spec)
    end
end

function UI.CreateControls(parent)
    local classDropdown, specDropdown

    classDropdown = W.Dropdown(parent, 120, function(class)
        local p = ns.Player.Get()
        local spec = (class == p.class) and p.spec or (ns.Player.SpecsOf(class)[1] or {}).key
        SetView(class, spec)
    end)
    classDropdown:SetPoint("TOPLEFT", 0, 0)
    local classItems = {}
    for _, entry in ipairs(ns.SpecList or {}) do
        classItems[#classItems + 1] = {
            value = entry.class, text = ClassName(entry.class), color = Theme.ClassColor(entry.class),
        }
    end
    classDropdown:SetItems(classItems)

    specDropdown = W.Dropdown(parent, 130, function(spec)
        local class = CurrentView()
        SetView(class, spec)
        if class == ns.Player.Get().class then AskSaveSpec(spec) end
    end)
    specDropdown:SetPoint("LEFT", classDropdown, "RIGHT", 6, 0)

    local mine = W.Button(parent, "My spec", 64, 22, function()
        UI.view = nil
        UI.expanded = {}
        UI.Refresh()
    end)
    mine:SetPoint("LEFT", specDropdown, "RIGHT", 6, 0)

    local variant = W.Toggle(parent, {
        { value = "full", text = "Full" }, { value = "realistic", text = "Realistic" },
    }, 116, 22, function(value)
        ns.db.variant = value
        ns.Fire("SETTINGS_CHANGED")
    end)
    variant:SetPoint("TOPRIGHT", 0, 0)

    local info = W.Text(parent, Theme.fonts.small)
    info:SetPoint("TOPLEFT", classDropdown, "BOTTOMLEFT", 2, -10)
    info:SetPoint("RIGHT", -90, 0)

    local auto = W.Button(parent, "Use talents", 84, 18, function()
        ns.Player.SetOverride(false)
        UI.Refresh()
    end)
    auto:SetPoint("TOPRIGHT", variant, "BOTTOMRIGHT", 0, -6)

    parent.classDropdown, parent.specDropdown = classDropdown, specDropdown
    parent.mine, parent.variant, parent.info, parent.auto = mine, variant, info, auto
end

function UI.UpdateControls(parent)
    if not parent.classDropdown then return end
    local class, spec = CurrentView()
    local p = ns.Player.Get()

    parent.classDropdown:SetValue(class)
    local specItems = {}
    for _, s in ipairs(ns.Player.SpecsOf(class)) do
        specItems[#specItems + 1] = { value = s.key, text = s.name }
    end
    parent.specDropdown:SetItems(specItems)
    parent.specDropdown:SetValue(spec)
    parent.variant:SetValue(ns.db.variant or "full")

    local mineText = string.format("Your spec: %s%s|r (%s)", Theme.Hex(Theme.ClassColor(p.class)),
        ns.Player.SpecName(p.class, p.spec), SOURCE_LABEL[p.source] or p.source)
    if class ~= p.class then
        parent.info:SetText(mineText .. "  ·  viewing " .. ClassName(class))
    elseif spec ~= p.spec then
        parent.info:SetText(mineText .. "  ·  viewing " .. ns.Player.SpecName(class, spec))
    else
        parent.info:SetText(mineText)
    end
    parent.info:SetTextColor(C.muted[1], C.muted[2], C.muted[3])
    parent.mine:SetShown(UI.view ~= nil)
    parent.auto:SetShown(p.source == "override")
end
