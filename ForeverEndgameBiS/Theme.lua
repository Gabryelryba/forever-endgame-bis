-- Tema visual próprio do Forever Endgame BiS: cores planas e sóbrias, sem
-- texturas de outros addons. Só usa texturas sólidas (SetColorTexture) e as
-- fontes padrão do cliente.
local _, ns = ...

local Theme = {}
ns.Theme = Theme

Theme.colors = {
    window   = { 0.07, 0.075, 0.09, 0.96 },
    titleBar = { 0.11, 0.115, 0.135, 1 },
    panel    = { 0.10, 0.105, 0.125, 1 },
    row      = { 0.12, 0.125, 0.145, 1 },
    rowAlt   = { 0.105, 0.11, 0.13, 1 },
    hover    = { 1, 1, 1, 0.07 },
    border   = { 0.22, 0.23, 0.27, 1 },
    accent   = { 0.90, 0.72, 0.30, 1 },   -- dourado do nome do addon
    accentDim = { 0.90, 0.72, 0.30, 0.25 },
    text     = { 0.92, 0.92, 0.92, 1 },
    muted    = { 0.60, 0.61, 0.65, 1 },
    good     = { 0.30, 0.85, 0.40, 1 },
    warn     = { 1.00, 0.80, 0.25, 1 },
    bad      = { 0.95, 0.38, 0.32, 1 },
    worn     = { 0.30, 0.85, 0.40, 0.14 }, -- fundo de item equipado
}

Theme.fonts = {
    title  = "GameFontNormalLarge",
    normal = "GameFontHighlight",
    small  = "GameFontHighlightSmall",
    muted  = "GameFontDisableSmall",
    accent = "GameFontNormal",
}

-- "|cffRRGGBB" de uma cor do tema.
function Theme.Hex(color)
    return string.format("|cff%02x%02x%02x", math.floor(color[1] * 255 + 0.5),
        math.floor(color[2] * 255 + 0.5), math.floor(color[3] * 255 + 0.5))
end

function Theme.Paint(texture, color)
    texture:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
end

-- Cor da classe (RAID_CLASS_COLORS), com fallback no texto normal.
function Theme.ClassColor(class)
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return { c.r, c.g, c.b, 1 } end
    return Theme.colors.text
end
