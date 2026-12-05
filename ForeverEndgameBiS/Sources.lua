-- Etiquetas de fonte dos itens (quest, masmorra, craft, BoE, vendor, PvP,
-- mundo), a partir do `kind` que o scraper grava em Data/Items.lua.
local _, ns = ...

local Sources = {}
ns.Sources = Sources

Sources.LABEL = {
    quest = "Quest",
    dungeon = "Dungeon",
    crafted = "Crafted",
    boe = "BoE",
    vendor = "Vendor",
    pvp = "PvP",
    world = "World",
}

Sources.COLOR = {
    quest   = { 0.98, 0.80, 0.20 },
    dungeon = { 0.40, 0.62, 0.98 },
    crafted = { 0.45, 0.85, 0.45 },
    boe     = { 0.30, 0.78, 0.78 },
    vendor  = { 0.96, 0.62, 0.30 },
    pvp     = { 0.90, 0.40, 0.45 },
    world   = { 0.68, 0.68, 0.72 },
}

function Sources.KindOf(id)
    local item = ns.Items and ns.Items[id]
    return item and item.kind or nil
end

-- Texto colorido da etiqueta do item (ex.: "|cff66a0faDungeon|r"), ou "" sem fonte.
function Sources.Tag(id)
    local kind = Sources.KindOf(id)
    local label = kind and Sources.LABEL[kind]
    if not label then return "" end
    return ns.Theme.Hex(Sources.COLOR[kind]) .. label .. "|r"
end
