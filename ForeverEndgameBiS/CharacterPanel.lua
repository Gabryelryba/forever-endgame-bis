-- Painel ao lado da janela de personagem (CharacterFrame): para cada slot, o
-- item equipado com a posição dele na lista da spec e, quando há algo melhor,
-- o melhor item da lista. Clicar numa linha abre a janela principal no slot.
local _, ns = ...

local Theme, W = ns.Theme, ns.Widgets
local C = Theme.colors

local Panel = {}
ns.CharacterPanel = Panel

local WIDTH = 300
local TITLE_HEIGHT = 26
local LABEL_WIDTH = 46
local MIN_ROW, MAX_ROW = 26, 32

local SHORT_LABEL = {
    head = "Head", neck = "Neck", shoulder = "Shoulder", back = "Back", chest = "Chest",
    wrist = "Wrist", hands = "Hands", waist = "Waist", legs = "Legs", feet = "Feet",
    finger1 = "Ring 1", finger2 = "Ring 2", trinket1 = "Trink. 1", trinket2 = "Trink. 2",
    weapon = "Main", offhand = "Off", ranged = "Ranged",
}

local frame
local dismissed = false -- fechado pelo botão: só volta na próxima abertura da janela de personagem

local function Enabled()
    return ns.db and ns.db.characterPanel ~= false
end

local function RowHeight()
    local h = (CharacterFrame and CharacterFrame:GetHeight()) or 0
    local fit = math.floor((h - TITLE_HEIGHT - 8) / #ns.SLOTS)
    return math.max(MIN_ROW, math.min(MAX_ROW, fit))
end

local function SetColor(fs, color)
    fs:SetTextColor(color[1], color[2], color[3])
end

-- Posição do equipado no slot: texto e cor.
function Panel.Status(slot, ctx)
    ctx = ctx or ns.Ranking.PlayerContext()
    local worn = ctx.equipped(slot)
    if not worn then return "Empty", C.bad end
    local result = ns.Ranking.Compare(worn, ctx)
    if not result then return "Not listed", C.bad end
    if result.isBis then return "BiS", C.accent end
    return "#" .. result.rank, C.warn
end

-- Melhor item da lista do slot, se for upgrade sobre o equipado; senão nil.
function Panel.Best(slot, ctx)
    ctx = ctx or ns.Ranking.PlayerContext()
    local sorted = ns.Ranking.Slot(ctx.class, ctx.spec, slot)
    local top = sorted and sorted.items[1]
    if not top then return nil end
    local result = ns.Ranking.Compare(top.id, ctx)
    if result and result.verdict == "upgrade" then return top.id end
    return nil
end

local function ShowRowTooltip(row)
    local id = row.itemId or row.bestId
    if not id then return end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetHyperlink("item:" .. id)
    GameTooltip:Show()
end

local function CreateRow(parent)
    local row = W.ItemRow(parent, MIN_ROW, 18)
    row.label = W.Text(row, Theme.fonts.muted)
    row.label:SetPoint("TOPLEFT", 6, -4)
    row.label:SetWidth(LABEL_WIDTH - 6)
    row.icon:SetPoint("TOPLEFT", LABEL_WIDTH, -3)
    row.name:SetFontObject(Theme.fonts.small)
    row.name:SetPoint("TOPLEFT", LABEL_WIDTH + 24, -4)
    row.name:SetPoint("RIGHT", -64, 0)
    row.right:SetPoint("TOPRIGHT", -6, -4)
    row.right:SetWidth(58)
    row.sub:SetPoint("BOTTOMLEFT", LABEL_WIDTH + 24, 3)
    row.sub:SetPoint("RIGHT", -6, 0)
    row:SetScript("OnClick", function(self)
        if IsShiftKeyDown and IsShiftKeyDown() and self.itemId and ChatEdit_InsertLink then
            ChatEdit_InsertLink(ns.ItemLink(self.itemId))
        elseif ns.UI.FocusSlot then
            ns.UI.FocusSlot(self.slot)
        end
    end)
    row:SetScript("OnEnter", ShowRowTooltip)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return row
end

local function Create()
    frame = CreateFrame("Frame", "ForeverEndgameBiSCharacterPanel", CharacterFrame)
    frame:SetWidth(WIDTH)
    frame:SetPoint("TOPLEFT", CharacterFrame, "TOPRIGHT", 2, 0)
    frame:EnableMouse(true)
    frame.bg = W.Fill(frame, C.window)
    W.Border(frame, C.border)

    local bar = CreateFrame("Frame", nil, frame)
    bar:SetPoint("TOPLEFT", 1, -1)
    bar:SetPoint("TOPRIGHT", -1, -1)
    bar:SetHeight(TITLE_HEIGHT)
    W.Fill(bar, C.titleBar)
    local title = W.Text(bar, Theme.fonts.accent)
    title:SetPoint("LEFT", 8, 0)
    title:SetPoint("RIGHT", -28, 0)
    frame.title = title

    local close = W.Button(bar, "x", 22, 20, function()
        dismissed = true
        frame:Hide()
    end)
    close:SetPoint("RIGHT", -3, 0)
    frame.closeButton = close

    frame.rows = {}
    for i, slot in ipairs(ns.SLOTS) do
        local row = CreateRow(frame)
        row.slot = slot.key
        frame.rows[i] = row
    end
end

function Panel.Frame()
    return frame
end

function Panel.Refresh()
    if not frame or not frame:IsShown() then return end
    local ctx = ns.Ranking.PlayerContext()
    local p = ns.Player.Get()
    frame.title:SetText(Theme.Hex(C.accent) .. "Endgame BiS|r · " .. ns.Player.SpecName(p.class, p.spec))

    local height = RowHeight()
    for i, row in ipairs(frame.rows) do
        local slot = row.slot
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -(TITLE_HEIGHT + 2) - (i - 1) * height)
        row:SetPoint("RIGHT", frame, "RIGHT", -1, 0)
        row:SetHeight(height - 1)
        Theme.Paint(row.bg, i % 2 == 0 and C.rowAlt or C.row)
        row.label:SetText(SHORT_LABEL[slot] or slot)

        local worn = ctx.equipped(slot)
        row.itemId = worn
        if worn then
            row.icon:SetTexture(ns.ItemIcon(worn))
            row.icon:Show()
            row.name:SetText(ns.QualityColor(ns.ItemQuality(worn)) .. ns.ItemName(worn) .. "|r")
        else
            row.icon:Hide()
            row.name:SetText(Theme.Hex(C.muted) .. "-|r")
        end
        local status, color = Panel.Status(slot, ctx)
        row.right:SetText(status)
        SetColor(row.right, color)

        local best = Panel.Best(slot, ctx)
        row.bestId = best
        if best then
            row.sub:SetText("Best: " .. ns.QualityColor(ns.ItemQuality(best)) .. ns.ItemName(best) .. "|r")
        else
            row.sub:SetText("")
        end
        row.worn:SetShown(status == "BiS")
    end
    frame:SetHeight(TITLE_HEIGHT + 4 + #frame.rows * height)
end

-- Mostra ou esconde conforme a janela de personagem, a opção e o botão de fechar.
function Panel.Update()
    local open = CharacterFrame and CharacterFrame:IsShown()
    if open and Enabled() and not dismissed then
        if not frame then Create() end
        frame:Show()
        Panel.Refresh()
    elseif frame then
        frame:Hide()
    end
end

local function OnCharacterShow()
    dismissed = false
    Panel.Update()
end

local hooked = false
function Panel.Hook()
    if hooked or not CharacterFrame or not CharacterFrame.HookScript then return end
    hooked = true
    CharacterFrame:HookScript("OnShow", OnCharacterShow)
    CharacterFrame:HookScript("OnHide", Panel.Update)
    if CharacterFrame:IsShown() then OnCharacterShow() end
end

local pending = false
local function RefreshSoon()
    if pending or not (frame and frame:IsShown()) then return end
    pending = true
    local function Run()
        pending = false
        Panel.Refresh()
    end
    if C_Timer and C_Timer.After then C_Timer.After(0.1, Run) else Run() end
end

ns.On("READY", Panel.Hook)
ns.On("GEAR_CHANGED", Panel.Refresh)
ns.On("SPEC_CHANGED", Panel.Refresh)
ns.On("SETTINGS_CHANGED", Panel.Update)
ns.On("ITEM_LOADED", RefreshSoon)
