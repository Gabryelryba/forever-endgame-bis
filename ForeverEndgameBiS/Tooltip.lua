-- Linhas do Forever Endgame BiS nos tooltips de item: posição na BiS list da
-- spec do personagem e comparação com o item equipado.
local _, ns = ...

local Tooltip = {}
ns.Tooltip = Tooltip

local GOLD = { 0.90, 0.72, 0.30 }
local WHITE = { 1, 1, 1 }
local GREY = { 0.62, 0.62, 0.62 }
local GREEN = { 0.25, 0.85, 0.35 }
local YELLOW = { 1, 0.82, 0.25 }
local RED = { 0.95, 0.35, 0.30 }

local function Percent(value)
    return string.format("%+.1f%%", value)
end

local function DeltaText(result)
    if result.mode ~= "delta" or result.delta == nil then return nil end
    if result.delta == 0 then return nil end
    return Percent(result.delta)
end

local function RankText(result)
    local text = result.isBis and "Best in slot" or string.format("#%d of %d", result.rank, result.total)
    local delta = DeltaText(result)
    if delta then text = text .. " · " .. delta end
    -- Itens que só existem na lista Realistic (camada 2).
    if result.list == "realistic" then text = text .. " · Realistic" end
    return text
end

-- Posição com a etiqueta de fonte do item (só na linha principal).
local function RankWithSource(result, itemId)
    local tag = ns.Sources and ns.Sources.Tag(itemId) or ""
    local text = RankText(result)
    return tag ~= "" and (text .. " · " .. tag) or text
end

local function GainText(result)
    if result.gain == nil then return "" end
    if result.mode == "delta" then return " (" .. Percent(result.gain) .. ")" end
    local positions = math.abs(result.gain)
    return string.format(" (%s%d %s)", result.gain > 0 and "+" or "-", positions,
        positions == 1 and "position" or "positions")
end

local function VerdictLine(result)
    local verdict = result.verdict
    if verdict == "equipped" then
        return { left = "Equipped", color = WHITE }
    end
    local other = result.equippedId and ns.ItemName(result.equippedId) or nil
    if verdict == "upgrade" then
        if not result.equippedId then
            return { left = "Upgrade: slot is empty", color = GREEN }
        elseif result.equippedRank == nil then
            return { left = "Upgrade: " .. other .. " is not on the list", color = GREEN }
        end
        return { left = "Upgrade over " .. other .. GainText(result), color = GREEN }
    elseif verdict == "sidegrade" then
        return { left = "Same rank as " .. other, color = YELLOW }
    end
    return { left = "Below " .. other .. GainText(result), color = RED }
end

local function EnchantLine(ctx, result)
    local group = ns.Ranking.Group(ctx.class, ctx.spec, result.group)
    local enchantId = group and ns.Ranking.Enchant(ctx.class, ctx.spec, group.slots[1])
    local enchant = enchantId and ns.Enchants and ns.Enchants[enchantId]
    if not enchant then return nil end
    return { left = "Enchant: " .. enchant.name, color = GREY }
end

local function OtherSpecLines(ctx, lines)
    for _, spec in ipairs(ns.Player.SpecsOf(ctx.class)) do
        if spec.key ~= ctx.spec then
            local other = {
                class = ctx.class, spec = spec.key, equipped = ctx.equipped,
            }
            local result = ns.Ranking.Compare(ctx.itemId, other)
            if result then
                lines[#lines + 1] = { left = spec.name .. ": " .. RankText(result), color = GREY }
            end
        end
    end
end

-- Linhas para um item ({ left, right, color }), ou lista vazia se não há o que mostrar.
function Tooltip.Lines(itemId, ctx)
    ctx = ctx or ns.Ranking.PlayerContext()
    local lines = {}
    if not itemId or not ctx.class or not ctx.spec then return lines end
    ctx.itemId = itemId
    local settings = (ns.db and ns.db.tooltip) or {}
    local specName = ns.Player.SpecName(ctx.class, ctx.spec)
    local header = {
        left = "Endgame BiS", right = specName,
        color = GOLD, rightColor = GREY,
    }

    local result = ns.Ranking.Compare(itemId, ctx)
    if result then
        lines[1] = header
        lines[2] = { left = RankWithSource(result, itemId), color = result.isBis and GOLD or WHITE }
        lines[3] = VerdictLine(result)
        local enchant = EnchantLine(ctx, result)
        if enchant then lines[#lines + 1] = enchant end
    elseif settings.showUnlisted and ns.Items and ns.Items[itemId] then
        -- Item de endgame conhecido, mas fora da lista desta spec.
        lines[1] = header
        lines[2] = { left = "Not on the " .. specName .. " list", color = GREY }
    end

    if settings.showOtherSpecs then
        local before = #lines
        OtherSpecLines(ctx, lines)
        if before == 0 and #lines > 0 then table.insert(lines, 1, header) end
    end
    return lines
end

local function Annotate(tooltip, itemId)
    local lines = Tooltip.Lines(itemId)
    if #lines == 0 then return end
    -- Proteção contra duas chamadas no mesmo preenchimento do tooltip.
    local mark = tooltip.febisMark
    if mark and mark.id == itemId and mark.lines == tooltip:NumLines() then return end
    tooltip:AddLine(" ")
    for _, line in ipairs(lines) do
        local c = line.color or WHITE
        if line.right then
            local rc = line.rightColor or c
            tooltip:AddDoubleLine(line.left, line.right, c[1], c[2], c[3], rc[1], rc[2], rc[3])
        else
            tooltip:AddLine(line.left, c[1], c[2], c[3], true)
        end
    end
    tooltip.febisMark = { id = itemId, lines = tooltip:NumLines() }
    tooltip:Show()
end

local reported = false

local function ItemIdOf(tooltip, data)
    if type(data) == "table" and type(data.id) == "number" then return data.id end
    if tooltip.GetItem then
        local _, link = tooltip:GetItem()
        return ns.ItemIdFromLink(link)
    end
    return nil
end

-- Tooltips de comparação ("Equipped"/"Currently Equipped") do jogo.
local COMPARISON_NAMES = {
    "ShoppingTooltip1", "ShoppingTooltip2", "ItemRefShoppingTooltip1", "ItemRefShoppingTooltip2",
}

-- Tooltips que recebem o bloco: o principal, o de link no chat e os de
-- comparação ao lado deles (identificados também pelo nome, para cobrir
-- variações do cliente).
function Tooltip.IsSupported(tooltip)
    if not tooltip then return false end
    if tooltip == GameTooltip or tooltip == ItemRefTooltip then return true end
    for _, name in ipairs(COMPARISON_NAMES) do
        if tooltip == _G[name] then return true end
    end
    local name = tooltip.GetName and tooltip:GetName()
    return type(name) == "string" and name:find("ShoppingTooltip%d") ~= nil
end

-- Chamado pelos hooks.
function Tooltip.OnItem(tooltip, data)
    if not Tooltip.IsSupported(tooltip) then return end
    if not ns.db then return end
    local ok, err = pcall(function()
        local itemId = ItemIdOf(tooltip, data)
        if itemId then Annotate(tooltip, itemId) end
    end)
    if not ok and not reported then
        reported = true -- um hook quebrado erraria a cada hover: reporta só o primeiro
        local handler = geterrorhandler and geterrorhandler()
        if handler then handler(err) end
    end
end

local hooked = false

function Tooltip.Hook()
    if hooked then return end
    hooked = true
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, Tooltip.OnItem)
    else
        local tooltips = { GameTooltip, ItemRefTooltip }
        for _, name in ipairs(COMPARISON_NAMES) do tooltips[#tooltips + 1] = _G[name] end
        for _, tooltip in pairs(tooltips) do
            if tooltip and tooltip.HookScript then
                tooltip:HookScript("OnTooltipSetItem", Tooltip.OnItem)
            end
        end
    end
end

-- Um frame depois do login, para o bloco ficar abaixo das linhas de addons
-- que fazem hook no carregamento (preços, contagem de itens).
ns.On("READY", function()
    if C_Timer and C_Timer.After then
        C_Timer.After(0, Tooltip.Hook)
    else
        Tooltip.Hook()
    end
end)
