-- Motor de ranking: posição de um item na BiS list e veredito contra o equipado.
--
-- Pontuação de um item num slot:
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

local VERDICT_ORDER = { equipped = 4, upgrade = 3, sidegrade = 2, downgrade = 1 }

local cache = {} -- [class .. "/" .. spec .. "/" .. variant] = índice

function Ranking.Reset()
    cache = {}
end

local function VariantData(class, spec, variant)
    local lists = ns.BisLists and ns.BisLists[class] and ns.BisLists[class][spec]
    return lists and lists[variant] or nil
end

-- Monta um grupo: lista ordenada { {id, score, delta, rank} } e mapa por id.
local function BuildGroup(data, group)
    local byId, order, mode = {}, {}, "delta"
    local present = false
    for _, slot in ipairs(group.slots) do
        local entry = data.slots[slot]
        if entry then
            present = true
            if entry.order ~= "delta" then mode = "position" end
        end
    end
    if not present then return nil end

    for _, slot in ipairs(group.slots) do
        local entry = data.slots[slot]
        if entry then
            for position, item in ipairs(entry.items) do
                local score = (mode == "delta") and item.delta or -position
                local known = byId[item.id]
                if not known then
                    known = { id = item.id, score = score, delta = mode == "delta" and item.delta or nil,
                        firstSeen = #order + 1 }
                    byId[item.id] = known
                    order[#order + 1] = known
                elseif score > known.score then
                    known.score = score
                    known.delta = mode == "delta" and item.delta or nil
                end
            end
        end
    end

    -- Ordem estável: maior pontuação primeiro; empate mantém a ordem do site.
    table.sort(order, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        return a.firstSeen < b.firstSeen
    end)
    for rank, item in ipairs(order) do item.rank = rank end
    return { key = group.key, slots = group.slots, mode = mode, items = order, byId = byId }
end

-- Índice de uma spec/variante: grupos montados e, por item, os grupos onde aparece.
function Ranking.Index(class, spec, variant)
    local cacheKey = tostring(class) .. "/" .. tostring(spec) .. "/" .. tostring(variant)
    local index = cache[cacheKey]
    if index ~= nil then return index or nil end
    local data = VariantData(class, spec, variant)
    if not data then
        cache[cacheKey] = false
        return nil
    end
    index = { groups = {}, byItem = {}, slots = {} }
    -- Listas de um slot só, ordenadas, para a janela (que mostra os slots como o site).
    for slot in pairs(data.slots) do
        index.slots[slot] = BuildGroup(data, { key = slot, slots = { slot } })
    end
    for _, group in ipairs(Ranking.GROUPS) do
        local built = BuildGroup(data, group)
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

-- Lista ordenada de um grupo, para exibição: { mode, items = { {id, rank, delta, score} } }.
function Ranking.Group(class, spec, variant, groupKey)
    local index = Ranking.Index(class, spec, variant)
    return index and index.groups[groupKey] or nil
end

-- Lista ordenada de um slot da BiS list (finger1, trinket2...), para exibição.
function Ranking.Slot(class, spec, variant, slot)
    local index = Ranking.Index(class, spec, variant)
    return index and index.slots[slot] or nil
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

-- Contexto padrão: o personagem, a variante escolhida e o equipamento atual.
function Ranking.PlayerContext()
    local p = ns.Player and ns.Player.Get() or {}
    return {
        class = p.class,
        spec = p.spec,
        variant = (ns.db and ns.db.variant) or "full",
        equipped = function(slot) return ns.Equipped and ns.Equipped.Get(slot) or nil end,
    }
end

-- Resultado de um item num grupo, contra o equipado nos slots do grupo.
local function CompareInGroup(group, itemId, equipped)
    local entry = group.byId[itemId]
    local result = {
        group = group.key, mode = group.mode, rank = entry.rank, total = #group.items,
        delta = entry.delta, score = entry.score, isBis = entry.rank == 1,
    }

    -- Pior equipado entre os slots do grupo (vazio ou fora da lista = abaixo de tudo).
    local worstId, worstEntry, worn = nil, nil, false
    local first = true
    for _, slot in ipairs(group.slots) do
        local id = equipped(slot)
        if id == itemId then worn = true end
        local eq = id and group.byId[id] or nil
        if first or (worstEntry and (not eq or eq.score < worstEntry.score)) then
            worstId, worstEntry = id, eq
        end
        first = false
    end

    result.equippedId = worstId
    result.equippedRank = worstEntry and worstEntry.rank or nil
    result.equippedDelta = worstEntry and worstEntry.delta or nil

    if worn then
        result.verdict = "equipped"
    elseif not worstEntry then
        result.verdict = "upgrade"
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
-- item não está na lista da spec. Campos: group, mode, rank, total, delta, isBis,
-- verdict ("equipped"|"upgrade"|"sidegrade"|"downgrade"), gain (pontos de % ou
-- posições; nil quando o equipado está fora da lista), equippedId, equippedRank,
-- equippedDelta.
function Ranking.Compare(itemId, ctx)
    ctx = ctx or Ranking.PlayerContext()
    if not itemId or not ctx.class or not ctx.spec then return nil end
    local index = Ranking.Index(ctx.class, ctx.spec, ctx.variant or "full")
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

-- O item é upgrade para o personagem (spec e variante atuais)?
function Ranking.IsUpgrade(itemId)
    local result = Ranking.Compare(itemId)
    return result ~= nil and result.verdict == "upgrade"
end
