-- Equipamento do personagem por slot da BiS list.
local _, ns = ...

local Equipped = {}
ns.Equipped = Equipped

-- Slots na ordem de exibição, com o inventory slot do jogo e o rótulo.
ns.SLOTS = {
    { key = "head",     inv = 1,  label = "Head" },
    { key = "neck",     inv = 2,  label = "Neck" },
    { key = "shoulder", inv = 3,  label = "Shoulder" },
    { key = "back",     inv = 15, label = "Back" },
    { key = "chest",    inv = 5,  label = "Chest" },
    { key = "wrist",    inv = 9,  label = "Wrist" },
    { key = "hands",    inv = 10, label = "Hands" },
    { key = "waist",    inv = 6,  label = "Waist" },
    { key = "legs",     inv = 7,  label = "Legs" },
    { key = "feet",     inv = 8,  label = "Feet" },
    { key = "finger1",  inv = 11, label = "Finger 1" },
    { key = "finger2",  inv = 12, label = "Finger 2" },
    { key = "trinket1", inv = 13, label = "Trinket 1" },
    { key = "trinket2", inv = 14, label = "Trinket 2" },
    { key = "weapon",   inv = 16, label = "Main Hand" },
    { key = "offhand",  inv = 17, label = "Off Hand" },
    { key = "ranged",   inv = 18, label = "Ranged" },
}

ns.SLOT_BY_KEY = {}
for _, slot in ipairs(ns.SLOTS) do ns.SLOT_BY_KEY[slot.key] = slot end

local cache -- [slot] = itemId|false

local function Read()
    cache = {}
    for _, slot in ipairs(ns.SLOTS) do
        cache[slot.key] = GetInventoryItemID("player", slot.inv) or false
    end
end

-- Id do item equipado no slot (chave da BiS list), ou nil.
function Equipped.Get(slot)
    if not cache then Read() end
    return cache[slot] or nil
end

-- { [slot] = itemId } de tudo que está equipado.
function Equipped.All()
    if not cache then Read() end
    local out = {}
    for key, id in pairs(cache) do
        if id then out[key] = id end
    end
    return out
end

-- O item está equipado em algum slot?
function Equipped.IsWorn(itemId)
    if not cache then Read() end
    for _, id in pairs(cache) do
        if id == itemId then return true end
    end
    return false
end

ns.RegisterEvent("PLAYER_EQUIPMENT_CHANGED", function()
    cache = nil
    ns.Fire("GEAR_CHANGED")
end)
