-- Integridade dos arquivos gerados pelo scraper (ForeverEndgameBiS/Data).
local DATA_FILES = { "Meta", "BisLists", "Items", "Enchants", "Overrides" }

local function LoadData()
    local ns = {}
    for _, name in ipairs(DATA_FILES) do
        assert(loadfile("ForeverEndgameBiS/Data/" .. name .. ".lua"))("ForeverEndgameBiS", ns)
    end
    return ns
end

local VALID_SLOTS = {
    head = true, neck = true, shoulder = true, back = true, chest = true, wrist = true,
    hands = true, waist = true, legs = true, feet = true, finger1 = true, finger2 = true,
    trinket1 = true, trinket2 = true, weapon = true, offhand = true, ranged = true,
}

local T = {}

local VALID_KINDS = { quest = true, crafted = true, pvp = true, vendor = true, dungeon = true, boe = true, world = true }

T["kind e bind dos itens têm valores válidos"] = function()
    local ns = LoadData()
    local withKind = 0
    for id, item in pairs(ns.Items) do
        if item.kind ~= nil then
            assert(VALID_KINDS[item.kind], "kind inválido em " .. id .. ": " .. tostring(item.kind))
            withKind = withKind + 1
        end
        assert(item.bind == nil or item.bind == "boe" or item.bind == "bop" or item.bind == "boq",
            "bind inválido em " .. id)
    end
    assert(withKind > 0, "nenhum item classificado")
end

T["todas as specs da SpecList têm as duas variantes"] = function()
    local ns = LoadData()
    local count = 0
    for _, entry in ipairs(ns.SpecList) do
        for _, spec in ipairs(entry.specs) do
            count = count + 1
            local lists = ns.BisLists[entry.class][spec.key]
            assert(lists, entry.class .. "/" .. spec.key .. " sem lista")
            assert(lists.full and lists.realistic, entry.class .. "/" .. spec.key .. " sem variante")
        end
    end
    assert(count == ns.Meta.specs, "SpecList tem " .. count .. ", Meta diz " .. ns.Meta.specs)
end

T["todo item das listas existe em Items e slots são válidos"] = function()
    local ns = LoadData()
    for class, specs in pairs(ns.BisLists) do
        for spec, variants in pairs(specs) do
            for variant, data in pairs(variants) do
                for slot, entry in pairs(data.slots) do
                    local where = class .. "/" .. spec .. "/" .. variant .. "/" .. slot
                    assert(VALID_SLOTS[slot], "slot inválido " .. where)
                    assert(entry.order == "delta" or entry.order == "position", "order " .. where)
                    assert(#entry.items > 0, "lista vazia " .. where)
                    for _, item in ipairs(entry.items) do
                        assert(ns.Items[item.id], "item " .. item.id .. " sem dados em " .. where)
                        if entry.order == "delta" then
                            assert(type(item.delta) == "number", "delta ausente " .. where)
                        end
                    end
                end
                for slot, enchant in pairs(data.enchants) do
                    assert(ns.Enchants[enchant], "encantamento " .. enchant .. " sem dados")
                end
            end
        end
    end
end

return T
