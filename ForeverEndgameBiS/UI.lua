-- Janela principal: BiS de cada slot para a spec escolhida.
local _, ns = ...

local Theme, W = ns.Theme, ns.Widgets
local C = Theme.colors

local UI = {}
ns.UI = UI

local WIDTH, HEIGHT = 470, 600
local CONTROLS_HEIGHT = 58 -- seletores de classe/spec e lista (UI.lua, parte de H3.3)
local MAIN_ROW, ALT_ROW = 38, 22
local LABEL_WIDTH = 66

local frame -- criado na primeira abertura

-- Spec mostrada na janela: { class, spec }. nil = a do personagem.
UI.view = nil
UI.expanded = {}
UI.slotOffsets = {} -- [slot] = posição vertical da linha do slot na lista

function UI.ViewContext()
    local p = ns.Player.Get()
    local view = UI.view or { class = p.class, spec = p.spec }
    local own = view.class == p.class
    return {
        class = view.class,
        spec = view.spec,
        own = own,
        equipped = function(slot)
            if not own then return nil end
            return ns.Equipped.Get(slot)
        end,
    }
end

---------------------------------------------------------------------------
-- Interação com itens
---------------------------------------------------------------------------

local function ShowItemTooltip(row)
    if not row.itemId then return end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetHyperlink("item:" .. row.itemId)
    GameTooltip:Show()
end

local function HideTooltip()
    GameTooltip:Hide()
end

-- Shift+clique linka no chat, Ctrl+clique abre o provador; clique simples na
-- linha principal expande/recolhe as alternativas.
local function OnRowClick(row)
    if not row.itemId then return end
    if IsShiftKeyDown and IsShiftKeyDown() then
        if ChatEdit_InsertLink then ChatEdit_InsertLink(ns.ItemLink(row.itemId)) end
    elseif IsControlKeyDown and IsControlKeyDown() then
        if DressUpItemLink then DressUpItemLink(ns.ItemLink(row.itemId)) end
    elseif row.slot then
        UI.expanded[row.slot] = not UI.expanded[row.slot]
        UI.Refresh()
    end
end

---------------------------------------------------------------------------
-- Linhas
---------------------------------------------------------------------------

local pools = { main = {}, alt = {} }
local used = { main = 0, alt = 0 }

local function NewMainRow(parent)
    local row = W.ItemRow(parent, MAIN_ROW, 26)
    row.label = W.Text(row, Theme.fonts.muted)
    row.label:SetPoint("TOPLEFT", 8, -6)
    row.label:SetWidth(LABEL_WIDTH - 8)
    row.icon:SetPoint("LEFT", LABEL_WIDTH, 0)
    row.name:SetPoint("TOPLEFT", LABEL_WIDTH + 34, -5)
    row.name:SetPoint("RIGHT", -110, 0)
    row.sub:SetPoint("BOTTOMLEFT", LABEL_WIDTH + 34, 6)
    row.sub:SetPoint("RIGHT", -110, 0)
    row.right:SetPoint("TOPRIGHT", -8, -6)
    row.right:SetWidth(100)
    row.enchant = W.Text(row, Theme.fonts.small, "RIGHT")
    row.enchant:SetPoint("BOTTOMRIGHT", -8, 6)
    row.enchant:SetWidth(100)
    row:SetScript("OnClick", OnRowClick)
    row:SetScript("OnEnter", ShowItemTooltip)
    row:SetScript("OnLeave", HideTooltip)
    return row
end

local function NewAltRow(parent)
    local row = W.ItemRow(parent, ALT_ROW, 16)
    row.icon:SetPoint("LEFT", LABEL_WIDTH + 10, 0)
    row.name:SetFontObject(Theme.fonts.small)
    row.name:SetPoint("LEFT", LABEL_WIDTH + 34, 0)
    row.name:SetPoint("RIGHT", -160, 0)
    row.right:SetPoint("RIGHT", -8, 0)
    row.right:SetWidth(150)
    row:SetScript("OnClick", OnRowClick)
    row:SetScript("OnEnter", ShowItemTooltip)
    row:SetScript("OnLeave", HideTooltip)
    return row
end

local function Acquire(kind, parent)
    used[kind] = used[kind] + 1
    local row = pools[kind][used[kind]]
    if not row then
        row = (kind == "main" and NewMainRow or NewAltRow)(parent)
        pools[kind][used[kind]] = row
    end
    row:Show()
    return row
end

local function ReleaseAll()
    for kind, list in pairs(pools) do
        for _, row in ipairs(list) do row:Hide() end
        used[kind] = 0
    end
end

local function SetColor(fs, color)
    fs:SetTextColor(color[1], color[2], color[3])
end

local function SourceText(id)
    local item = ns.Items and ns.Items[id]
    if not item then return "" end
    if item.source and item.sourceType and item.source ~= item.sourceType then
        return item.source .. " · " .. item.sourceType
    end
    return item.source or item.sourceType or ""
end

-- "<Etiqueta> · <fonte>", sem separador sobrando quando falta um dos dois.
local function SourceLine(id)
    local tag, text = ns.Sources.Tag(id), SourceText(id)
    if tag ~= "" and text ~= "" then return tag .. " · " .. text end
    return tag ~= "" and tag or text
end

local function RankLabel(entry)
    local text = "#" .. entry.rank
    if entry.mode == "delta" and entry.delta ~= nil and entry.delta ~= 0 then
        text = text .. string.format(" · %+.1f%%", entry.delta)
    end
    -- Itens que só existem na lista Realistic (camada 2).
    if entry.list == "realistic" then text = text .. " · Realistic" end
    return text
end

local function FillItem(row, id)
    row.itemId = id
    row.icon:SetTexture(ns.ItemIcon(id))
    row.name:SetText(ns.QualityColor(ns.ItemQuality(id)) .. ns.ItemName(id) .. "|r")
end

-- Situação do personagem no slot: "Equipped", "You: #4", "You: not listed", "Empty".
local function StatusOf(ctx, slot, topId)
    if not ctx.own then return "", C.muted end
    local worn = ctx.equipped(slot)
    if worn == topId then return "Equipped", C.good end
    if not worn then return "Empty", C.bad end
    local result = ns.Ranking.Compare(worn, ctx)
    if not result then return "You: not listed", C.bad end
    return "You: #" .. result.rank, C.warn
end

-- Desenha a lista de slots. Retorna a altura usada.
function UI.BuildList(content, width)
    ReleaseAll()
    UI.slotOffsets = {}
    local ctx = UI.ViewContext()
    local y = 0
    if not (ns.BisLists[ctx.class] and ns.BisLists[ctx.class][ctx.spec]) then return 0 end

    local stripe = false
    for _, slotInfo in ipairs(ns.SLOTS) do
        local slot = slotInfo.key
        local sorted = ns.Ranking.Slot(ctx.class, ctx.spec, slot)
        if sorted and sorted.items[1] then
            local top = sorted.items[1]
            UI.slotOffsets[slot] = y
            local row = Acquire("main", content)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
            row:SetWidth(width)
            Theme.Paint(row.bg, stripe and C.rowAlt or C.row)
            stripe = not stripe
            row.slot = slot
            local hasMore = #sorted.items > 1
            row.label:SetText((hasMore and (UI.expanded[slot] and "- " or "+ ") or "  ") .. slotInfo.label)
            FillItem(row, top.id)
            row.sub:SetText(SourceLine(top.id))
            local status, color = StatusOf(ctx, slot, top.id)
            row.right:SetText(status)
            SetColor(row.right, color)
            local enchantId = ns.Ranking.Enchant(ctx.class, ctx.spec, slot)
            local enchant = enchantId and ns.Enchants and ns.Enchants[enchantId]
            row.enchant:SetText(enchant and enchant.name or "")
            SetColor(row.enchant, C.good)
            row.worn:SetShown(ctx.own and ctx.equipped(slot) == top.id)
            y = y + MAIN_ROW + 1

            if UI.expanded[slot] then
                for i = 2, #sorted.items do
                    local entry = sorted.items[i]
                    local alt = Acquire("alt", content)
                    alt:ClearAllPoints()
                    alt:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
                    alt:SetWidth(width)
                    Theme.Paint(alt.bg, C.panel)
                    alt.slot = nil
                    FillItem(alt, entry.id)
                    local tag = ns.Sources.Tag(entry.id)
                    if tag ~= "" then alt.name:SetText(alt.name:GetText() .. "  " .. tag) end
                    alt.right:SetText(RankLabel(entry))
                    SetColor(alt.right, C.muted)
                    alt.worn:SetShown(ctx.own and ns.Equipped.IsWorn(entry.id))
                    y = y + ALT_ROW + 1
                end
            end
        end
    end
    return y
end

---------------------------------------------------------------------------
-- Janela
---------------------------------------------------------------------------

local function Create()
    frame = W.Window("ForeverEndgameBiSFrame", WIDTH, HEIGHT, "Forever Endgame BiS", ns.db.window)

    -- Rodapé com crédito e data da extração.
    local footer = W.Text(frame, Theme.fonts.muted)
    footer:SetPoint("BOTTOMLEFT", 10, 8)
    footer:SetPoint("BOTTOMRIGHT", -10, 8)
    local meta = ns.Meta or {}
    footer:SetText(string.format("Data: wowtbc.gg · scraped %s · v%s", meta.scrapedAt or "?", ns.version))
    frame.footer = footer

    local body = CreateFrame("Frame", nil, frame)
    body:SetPoint("TOPLEFT", 10, -36)
    body:SetPoint("BOTTOMRIGHT", -10, 26)
    frame.body = body

    -- Faixa dos seletores (preenchida por UI.CreateControls, se existir).
    local controls = CreateFrame("Frame", nil, body)
    controls:SetPoint("TOPLEFT", 0, 0)
    controls:SetPoint("TOPRIGHT", 0, 0)
    controls:SetHeight(CONTROLS_HEIGHT)
    frame.controls = controls
    if UI.CreateControls then UI.CreateControls(controls) end

    local scroll = W.Scroll(body)
    scroll:SetPoint("TOPLEFT", controls, "BOTTOMLEFT", 0, -4)
    scroll:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", 0, 0)
    scroll:SetSize(WIDTH - 20, HEIGHT - 36 - 26 - CONTROLS_HEIGHT - 4)
    frame.scroll = scroll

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
    if UI.UpdateControls then UI.UpdateControls(frame.controls) end
    local width = WIDTH - 26
    local height = UI.BuildList(frame.scroll.content, width)
    frame.scroll:SetContentHeight(height)
end

function UI.Show()
    if not frame then Create() end
    frame:Show()
end

function UI.Hide()
    if frame then frame:Hide() end
end

-- Abre a janela na spec do personagem, com o slot expandido e rolado até ele.
function UI.FocusSlot(slot)
    UI.view = nil
    UI.expanded = { [slot] = true }
    if UI.IsShown() then UI.Refresh() else UI.Show() end
    local offset = UI.slotOffsets[slot]
    if offset and frame and frame.scroll then
        local scroll = frame.scroll
        local maxScroll = math.max(0, (scroll.content:GetHeight() or 0) - (scroll:GetHeight() or 0))
        scroll:SetVerticalScroll(math.min(offset, maxScroll))
    end
end

function UI.Toggle()
    if UI.IsShown() then UI.Hide() else UI.Show() end
end

-- Redesenho agrupado: vários ITEM_LOADED seguidos viram um só refresh.
local pending = false
local function RefreshSoon()
    if pending or not UI.IsShown() then return end
    pending = true
    local function Run()
        pending = false
        UI.Refresh()
    end
    if C_Timer and C_Timer.After then C_Timer.After(0.1, Run) else Run() end
end

ns.On("ITEM_LOADED", RefreshSoon)
ns.On("GEAR_CHANGED", UI.Refresh)
ns.On("SPEC_CHANGED", UI.Refresh)
ns.On("SETTINGS_CHANGED", UI.Refresh)

ns.Commands.Register("toggle", UI.Toggle)
