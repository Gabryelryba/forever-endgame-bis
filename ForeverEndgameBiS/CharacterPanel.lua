-- Painel ao lado da janela de personagem (CharacterFrame): para cada slot, o
-- item equipado com a posição dele na lista da spec e, quando há algo melhor,
-- o melhor item da lista. Clicar numa linha abre a janela principal no slot.
local _, ns = ...

local Theme, W = ns.Theme, ns.Widgets
local C = Theme.colors

local Panel = {}
ns.CharacterPanel = Panel

local WIDTH = 320
local TITLE_HEIGHT = 26
local LABEL_WIDTH = 62
local MIN_ROW, MAX_ROW = 26, 32
local GAP = 2 -- espaço entre a janela de personagem (ou o vizinho) e o painel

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

---------------------------------------------------------------------------
-- Encaixe: o painel fica depois de outros frames visíveis encostados à
-- direita da janela de personagem (painéis de outros addons, partes da
-- própria janela que passam da borda), em vez de ficar por cima deles.
---------------------------------------------------------------------------

-- Bordas de um frame em coordenadas de tela: left, right, top, bottom (ou nil).
local function ScreenRect(f)
    if not (f.GetLeft and f.GetRight and f.GetTop and f.GetBottom) then return nil end
    local left, right, top, bottom = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
    if not (left and right and top and bottom) then return nil end
    local scale = (f.GetEffectiveScale and f:GetEffectiveScale()) or 1
    return left * scale, right * scale, top * scale, bottom * scale
end

local function IsOurs(f)
    local p = f
    while p do
        if p == frame then return true end
        p = p.GetParent and p:GetParent() or nil
    end
    return ns.UI and ns.UI.Frame and f == ns.UI.Frame()
end

local function Visible(f)
    if f.IsVisible and not f:IsVisible() then return false end
    if f.GetAlpha and (f:GetAlpha() or 1) <= 0.01 then return false end
    if f.GetObjectType and f:GetObjectType() == "GameTooltip" then return false end
    return true
end

-- Frames candidatos: filhos da janela de personagem (até 3 níveis) e filhos de UIParent.
local function Candidates()
    local list = {}
    local function Walk(parent, depth)
        if depth > 3 or not parent.GetChildren then return end
        for _, child in ipairs({ parent:GetChildren() }) do
            list[#list + 1] = child
            Walk(child, depth + 1)
        end
    end
    Walk(CharacterFrame, 1)
    if UIParent and UIParent.GetChildren then
        for _, child in ipairs({ UIParent:GetChildren() }) do list[#list + 1] = child end
    end
    return list
end

-- Distância (em unidades da janela de personagem) entre a borda direita dela
-- e o fim do último frame visível encostado em sequência do lado direito.
function Panel.DockOffset()
    local cfLeft, cfRight, cfTop, cfBottom = ScreenRect(CharacterFrame)
    if not cfRight then return GAP end
    local scale = (CharacterFrame.GetEffectiveScale and CharacterFrame:GetEffectiveScale()) or 1
    local edge = cfRight
    local candidates = Candidates()
    Panel.neighbors = {}
    local moved = true
    while moved do
        moved = false
        for _, f in ipairs(candidates) do
            if f ~= CharacterFrame and not IsOurs(f) and Visible(f) then
                local left, right, top, bottom = ScreenRect(f)
                -- Começa perto da borda atual, termina depois dela, e divide altura com a janela.
                -- Frames muito largos (fundos de tela, barras) não contam: empurrariam o painel para fora.
                if left and right - left <= 400 * scale
                    and left >= cfRight - 60 * scale and left <= edge + 6 * scale and right > edge + 1
                    and bottom < cfTop and top > cfBottom then
                    edge = right
                    moved = true
                    local name = f.GetName and f:GetName()
                    Panel.neighbors[#Panel.neighbors + 1] = name or "(unnamed frame)"
                end
            end
        end
    end
    return (edge - cfRight) / scale + GAP
end

function Panel.Dock()
    if not frame then return end
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", CharacterFrame, "TOPRIGHT", Panel.DockOffset(), 0)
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
    frame:SetPoint("TOPLEFT", CharacterFrame, "TOPRIGHT", GAP, 0)
    -- Acima dos outros filhos da janela de personagem, para nada atravessar o painel.
    if frame.SetFrameLevel and CharacterFrame.GetFrameLevel then
        frame:SetFrameLevel((CharacterFrame:GetFrameLevel() or 0) + 20)
    end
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
        Panel.Dock()
        Panel.Refresh()
    elseif frame then
        frame:Hide()
    end
end

local function OnCharacterShow()
    dismissed = false
    Panel.Update()
    -- Painéis de outros addons às vezes aparecem um instante depois: encaixa de novo.
    if C_Timer and C_Timer.After then
        C_Timer.After(0.2, Panel.Dock)
        C_Timer.After(1, Panel.Dock)
    end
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

-- /febis panel: mostra quais frames vizinhos o painel encontrou ao se encaixar.
ns.Commands.Register("panel", function()
    if not frame then
        ns.Print("panel not created yet: open the Character window first.")
        return
    end
    Panel.Dock()
    local list = Panel.neighbors or {}
    ns.Printf("panel offset %.0f; neighbors on the right: %s", Panel.DockOffset(),
        #list > 0 and table.concat(list, ", ") or "none")
end)
ns.On("GEAR_CHANGED", Panel.Refresh)
ns.On("SPEC_CHANGED", Panel.Refresh)
ns.On("SETTINGS_CHANGED", Panel.Update)
ns.On("ITEM_LOADED", RefreshSoon)
