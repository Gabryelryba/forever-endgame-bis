-- Botão no minimapa (arrastável em volta do minimapa) e entrada no
-- compartimento de addons do cliente.
local _, ns = ...

local Minimap_ = {}
ns.Minimap = Minimap_

local ICON = "Interface\\Icons\\INV_Helmet_36"
local button

local function Radius()
    local width = Minimap and Minimap:GetWidth() or 140
    return (width > 0 and width or 140) / 2 + 10
end

local function Place()
    if not button then return end
    local angle = math.rad(ns.db.minimap.angle or 215)
    local r = Radius()
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * r, math.sin(angle) * r)
end
Minimap_.Place = Place

-- Ângulo (graus) do cursor em relação ao centro do minimapa.
local function CursorAngle()
    local mx, my = Minimap:GetCenter()
    local scale = Minimap:GetEffectiveScale()
    local cx, cy = GetCursorPosition()
    return math.deg(math.atan2(cy / scale - my, cx / scale - mx)) % 360
end

local function Create()
    button = CreateFrame("Button", "ForeverEndgameBiSMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    background:SetSize(20, 20)
    background:SetPoint("CENTER", 0, 0)

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(ICON)
    icon:SetSize(18, 18)
    icon:SetPoint("CENTER", 0, 0)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    button.icon = icon

    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(52, 52)
    border:SetPoint("TOPLEFT", 0, 0)

    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    button:SetScript("OnClick", function(_, mouse)
        if mouse == "RightButton" and ns.Options then
            ns.Options.Open()
        else
            ns.UI.Toggle()
        end
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Forever Endgame BiS", 0.90, 0.72, 0.30)
        GameTooltip:AddLine("Left-click: open or close the window", 1, 1, 1)
        GameTooltip:AddLine("Right-click: settings", 1, 1, 1)
        GameTooltip:AddLine("Drag: move this button", 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    button:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            ns.db.minimap.angle = CursorAngle()
            Place()
        end)
    end)
    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    Place()
end

function Minimap_.Button()
    return button
end

function Minimap_.Refresh()
    if ns.db.minimap.hide then
        if button then button:Hide() end
    else
        if not button then Create() end
        button:Show()
        Place()
    end
end

function Minimap_.SetHidden(hidden)
    ns.db.minimap.hide = hidden and true or false
    Minimap_.Refresh()
    ns.Fire("SETTINGS_CHANGED")
end

function Minimap_.Toggle()
    Minimap_.SetHidden(not ns.db.minimap.hide)
end

ns.On("READY", Minimap_.Refresh)

ns.Commands.Register("minimap", function()
    Minimap_.Toggle()
    ns.Print(ns.db.minimap.hide and "minimap button hidden (/febis minimap to show)." or "minimap button shown.")
end)

-- Compartimento de addons (## AddonCompartmentFunc no .toc) e atalho de teclado (Bindings.xml).
function ForeverEndgameBiS_OnAddonCompartmentClick()
    ns.UI.Toggle()
end

function ForeverEndgameBiS_Toggle()
    ns.UI.Toggle()
end

BINDING_HEADER_FOREVERENDGAMEBIS = "Forever Endgame BiS"
BINDING_NAME_FOREVERENDGAMEBIS_TOGGLE = "Open or close the window"
