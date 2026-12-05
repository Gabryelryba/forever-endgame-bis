-- Motor de ranking: posição de um item na BiS list e veredito contra o equipado.
--
-- Lista única por slot, em duas camadas:
--   camada 1 = itens da lista Full, na ordem de pontuação da Full;
--   camada 2 = itens que só existem na Realistic, na ordem de pontuação dela.
-- Um item das duas listas fica na camada 1. A ordem é (camada, pontuação), então
-- qualquer item da Full fica acima de qualquer item que só está na Realistic.
--
-- Pontuação de um item dentro da sua lista:
--   order "delta"    -> o delta (% em relação ao BiS; BiS = 0, pode ser positivo);
--   order "position" -> menos a posição na lista do site (1º = -1).
-- Anéis (finger1/2) e trinkets (trinket1/2) formam um grupo único: vale a melhor
-- pontuação do item entre os dois slots, e a comparação é contra o pior dos dois
-- equipados. Um item equipado fora da lista (ou slot vazio) fica abaixo de tudo.
local _, ns = ...

local Ranking = {}
ns.Ranking = Ranking

-- Grupo de comparação -> slots da BiS list que ele junta.
Ranking.GROUPS = {
    { key = "head", slots = { "head" } },
    { key = "neck", slots = { "neck" } },
    { key = "shoulder", slots = { "shoulder" } },
    { key = "back", slots = { "back" } },
    { key = "chest", slots = { "chest" } },
    { key = "wrist", slots = { "wrist" } },
    { key = "hands", slots = { "hands" } },
    { key = "waist", slots = { "waist" } },
    { key = "legs", slots = { "legs" } },
    { key = "feet", slots = { "feet" } },
    { key = "finger", slots = { "finger1", "finger2" } },
    { key = "trinket", slots = { "trinket1", "trinket2" } },
    { key = "weapon", slots = { "weapon" } },
    { key = "offhand", slots = { "offhand" } },
    { key = "ranged", slots = { "ranged" } },
}

-- Listas na ordem das camadas.
Ranking.LAYERS = { "full", "realistic" }

local VERDICT_ORDER = { equipped = 4, upgrade = 3, sidegrade = 2, downgrade = 1 }

local cache = {} -- [class .. "/" .. spec] = índice | false

function Ranking.Reset()
    cache = {}
end

local function SpecLists(class, spec)
    return ns.BisLists and ns.BisLists[class] and ns.BisLists[class][spec] or nil
end

-- Itens de uma lista (variante) para os slots de um grupo, com pontuação.
-- Devolve { mode, items = { {id, score, delta, firstSeen} }, byId } ou nil.
local function BuildLayer(data, slots)
    if not data then return nil end
    local mode, present = "delta", false
    for _, slot in ipairs(slots) do
        local entry = data.slots[slot]
        if entry then
            present = true
            if entry.order ~= "delta" then mode = "position" end
        end
    end
    if not present then return nil end

    local byId, items = {}, {}
    for _, slot in ipairs(slots) do
        local entry = data.slots[slot]
        if entry then
            for position, item in ipairs(entry.items) do
                local score = (mode == "delta") and item.delta or -position
                local delta = mode == "delta" and item.delta or nil
                local known = byId[item.id]
                if not known then
                    known = { id = item.id, score = score, delta = delta, firstSeen = #items + 1 }
                    byId[item.id] = known
                    items[#items + 1] = known
                elseif score > known.score then
                    known.score, known.delta = score, delta
                end
            end
        end
    end
    return { mode = mode, items = items, byId = byId }
end

-- Grupo combinado: { key, slots, mode, items = { {id, tier, list, mode, score, delta, rank} }, byId }.
-- `mode` do grupo é o da camada 1 (ou da 2, se só houver ela).
local function BuildGroup(lists, key, slots)
    local byId, order, groupMode = {}, {}, nil
    for tier, variant in ipairs(Ranking.LAYERS) do
        local layer = BuildLayer(lists[variant], slots)
        if layer then
            groupMode = groupMode or layer.mode
            for _, item in ipairs(layer.items) do
                if not byId[item.id] then
                    local entry = {
                        id = item.id, tier = tier, list = variant, mode = layer.mode,
                        score = item.score, delta = item.delta, firstSeen = item.firstSeen,
                    }
                    byId[item.id] = entry
                    order[#order + 1] = entry
                end
            end
        end
    end
    if #order == 0 then return nil end

    -- Ordem estável: camada, maior pontuação, e no empate a ordem do site.
    table.sort(order, function(a, b)
        if a.tier ~= b.tier then return a.tier < b.tier end
        if a.score ~= b.score then return a.score > b.score end
        return a.firstSeen < b.firstSeen
    end)
    for rank, item in ipairs(order) do item.rank = rank end
    return { key = key, slots = slots, mode = groupMode, items = order, byId = byId }
end

-- Índice de uma spec: grupos combinados, listas por slot e, por item, os grupos onde aparece.
function Ranking.Index(class, spec)
    local cacheKey = tostring(class) .. "/" .. tostring(spec)
    local index = cache[cacheKey]
    if index ~= nil then return index or nil end
    local lists = SpecLists(class, spec)
    if not lists then
        cache[cacheKey] = false
        return nil
    end
    index = { groups = {}, byItem = {}, slots = {} }
    -- Listas de um slot só, para a janela (que mostra os slots como o site).
    local slotKeys = {}
    for _, variant in ipairs(Ranking.LAYERS) do
        for slot in pairs(lists[variant] and lists[variant].slots or {}) do slotKeys[slot] = true end
    end
    for slot in pairs(slotKeys) do
        index.slots[slot] = BuildGroup(lists, slot, { slot })
    end
    for _, group in ipairs(Ranking.GROUPS) do
        local built = BuildGroup(lists, group.key, group.slots)
        if built then
            index.groups[group.key] = built
            for id in pairs(built.byId) do
                index.byItem[id] = index.byItem[id] or {}
                table.insert(index.byItem[id], built)
            end
        end
    end
    cache[cacheKey] = index
    return index
end

-- Lista ordenada de um grupo de comparação, para exibição.
function Ranking.Group(class, spec, groupKey)
    local index = Ranking.Index(class, spec)
    return index and index.groups[groupKey] or nil
end

-- Lista ordenada de um slot da BiS list (finger1, trinket2...), para exibição.
function Ranking.Slot(class, spec, slot)
    local index = Ranking.Index(class, spec)
    return index and index.slots[slot] or nil
end

-- Encantamento recomendado do slot: o da Full, com o da Realistic como reserva.
function Ranking.Enchant(class, spec, slot)
    local lists = SpecLists(class, spec)
    if not lists then return nil end
    for _, variant in ipairs(Ranking.LAYERS) do
        local data = lists[variant]
        local id = data and data.enchants and data.enchants[slot]
        if id then return id end
    end
    return nil
end

-- Grupo de comparação que contém um slot da BiS list.
function Ranking.GroupOfSlot(slot)
    for _, group in ipairs(Ranking.GROUPS) do
        for _, s in ipairs(group.slots) do
            if s == slot then return group.key end
        end
    end
    return nil
end

-- Contexto padrão: o personagem e o equipamento atual.
function Ranking.PlayerContext()
    local p = ns.Player and ns.Player.Get() or {}
    return {
        class = p.class,
        spec = p.spec,
        equipped = function(slot) return ns.Equipped and ns.Equipped.Get(slot) or nil end,
    }
end

-- a está acima de b na lista combinada?
local function Above(a, b)
    if a.tier ~= b.tier then return a.tier < b.tier end
    return a.score > b.score
end

-- Resultado de um item num grupo, contra o equipado nos slots do grupo.
local function CompareInGroup(group, itemId, equipped)
    local entry = group.byId[itemId]
    local result = {
        group = group.key, mode = entry.mode, rank = entry.rank, total = #group.items,
        delta = entry.delta, score = entry.score, tier = entry.tier, list = entry.list,
        isBis = entry.rank == 1,
    }

    -- Pior equipado entre os slots do grupo (vazio ou fora da lista = abaixo de tudo).
    local worstId, worstEntry, worn = nil, nil, false
    local first = true
    for _, slot in ipairs(group.slots) do
        local id = equipped(slot)
        if id == itemId then worn = true end
        local eq = id and group.byId[id] or nil
        if first or (worstEntry and (not eq or Above(worstEntry, eq))) then
            worstId, worstEntry = id, eq
        end
        first = false
    end

    result.equippedId = worstId
    result.equippedRank = worstEntry and worstEntry.rank or nil
    result.equippedDelta = worstEntry and worstEntry.delta or nil
    result.equippedList = worstEntry and worstEntry.list or nil

    if worn then
        result.verdict = "equipped"
    elseif not worstEntry then
        result.verdict = "upgrade"
    elseif entry.tier ~= worstEntry.tier then
        -- Camadas diferentes: a camada decide, sem número de ganho.
        result.verdict = entry.tier < worstEntry.tier and "upgrade" or "downgrade"
    else
        local diff = entry.score - worstEntry.score
        result.gain = diff
        if diff > 0 then
            result.verdict = "upgrade"
        elseif diff == 0 then
            result.verdict = "sidegrade"
        else
            result.verdict = "downgrade"
        end
    end
    return result
end

local function Better(a, b)
    if not b then return true end
    local va, vb = VERDICT_ORDER[a.verdict], VERDICT_ORDER[b.verdict]
    if va ~= vb then return va > vb end
    return (a.gain or math.huge) > (b.gain or math.huge)
end

-- Veredito de um item para um contexto (padrão: o personagem). Retorna nil se o
-- item não está na lista da spec. Campos: group, mode, rank, total, delta, tier,
-- list ("full"|"realistic"), isBis, verdict ("equipped"|"upgrade"|"sidegrade"|
-- "downgrade"), gain (pontos de % ou posições; nil quando o equipado está fora da
-- lista, o slot está vazio ou os dois estão em camadas diferentes), equippedId,
-- equippedRank, equippedDelta, equippedList.
function Ranking.Compare(itemId, ctx)
    ctx = ctx or Ranking.PlayerContext()
    if not itemId or not ctx.class or not ctx.spec then return nil end
    local index = Ranking.Index(ctx.class, ctx.spec)
    local groups = index and index.byItem[itemId]
    if not groups then return nil end
    local equipped = ctx.equipped or function() return nil end
    local best
    for _, group in ipairs(groups) do
        local result = CompareInGroup(group, itemId, equipped)
        if Better(result, best) then best = result end
    end
    return best
end

-- O item é upgrade para o personagem (spec atual)?
function Ranking.IsUpgrade(itemId)
    local result = Ranking.Compare(itemId)
    return result ~= nil and result.verdict == "upgrade"
end
