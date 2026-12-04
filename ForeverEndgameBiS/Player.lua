-- Classe e spec do personagem.
-- A spec vem, nesta ordem: do override salvo pelo jogador (ForeverEndgameBiSChar),
-- da API de talentos do cliente, ou da primeira spec da classe (padrão).
local _, ns = ...

local Player = {}
ns.Player = Player

-- Spec (chave do wowtbc.gg) de cada aba de talento, na ordem do jogo.
-- Specs sem aba própria (feral-tank, survival-melee, shockadin) só por override.
Player.TAB_SPECS = {
    WARRIOR = { "arms", "fury", "protection" },
    PALADIN = { "holy", "protection", "retribution" },
    HUNTER  = { "beast-mastery", "marksmanship", "survival" },
    ROGUE   = { "assassination", "combat", "subtlety" },
    PRIEST  = { "discipline", "holy", "shadow" },
    SHAMAN  = { "elemental", "enhancement", "restoration" },
    MAGE    = { "arcane", "fire", "frost" },
    WARLOCK = { "affliction", "demonology", "destruction" },
    DRUID   = { "balance", "feral-dps", "restoration" },
}

-- Druida com quatro especializações (API estilo Retail): Feral e Guardian separados.
local DRUID_FOUR_SPECS = { "balance", "feral-dps", "feral-tank", "restoration" }

function Player.IsValidSpec(class, spec)
    return type(spec) == "string" and ns.BisLists ~= nil and ns.BisLists[class] ~= nil
        and ns.BisLists[class][spec] ~= nil
end

-- Specs da classe na ordem do site (ns.SpecList), como { key, name }.
function Player.SpecsOf(class)
    for _, entry in ipairs(ns.SpecList or {}) do
        if entry.class == class then return entry.specs end
    end
    return {}
end

function Player.SpecName(class, spec)
    for _, s in ipairs(Player.SpecsOf(class)) do
        if s.key == spec then return s.name end
    end
    return spec
end

-- Pontos gastos numa aba de talento. A assinatura de GetTalentTabInfo muda
-- entre versões do cliente: pointsSpent é o 3º retorno no Classic original e
-- o 5º nas versões que começam pelo id da aba.
local function TabPoints(tab)
    if not GetTalentTabInfo then return nil end
    local ok, a, b, c, d, e = pcall(GetTalentTabInfo, tab)
    if not ok then return nil end
    if type(a) == "number" and type(e) == "number" then return e end
    if type(c) == "number" then return c end
    if type(e) == "number" then return e end
    return nil
end

local function FromTalentTabs(class)
    local tabs = Player.TAB_SPECS[class]
    if not tabs then return nil end
    local best, bestPoints, total = nil, 0, 0
    for i = 1, #tabs do
        local points = TabPoints(i)
        if points == nil then return nil end
        total = total + points
        if points > bestPoints then best, bestPoints = i, points end
    end
    if total == 0 or not best then return nil end
    return tabs[best]
end

local function FromSpecialization(class)
    local getter = GetSpecialization
        or (C_SpecializationInfo and C_SpecializationInfo.GetSpecialization)
    if not getter then return nil end
    local ok, index = pcall(getter)
    if not ok or type(index) ~= "number" or index < 1 then return nil end
    local count = GetNumSpecializations and select(2, pcall(GetNumSpecializations))
    if class == "DRUID" and count == 4 then return DRUID_FOUR_SPECS[index] end
    local tabs = Player.TAB_SPECS[class]
    return tabs and tabs[index] or nil
end

-- Spec detectada pelos talentos e o método usado ("specialization",
-- "talents"), ou nil quando o cliente não informa.
function Player.Detect(class)
    local spec = FromSpecialization(class)
    if Player.IsValidSpec(class, spec) then return spec, "specialization" end
    spec = FromTalentTabs(class)
    if Player.IsValidSpec(class, spec) then return spec, "talents" end
    return nil, nil
end

local current -- último resultado de Player.Get()

local function Compute()
    local className, class = UnitClass("player")
    local info = { class = class, className = className }
    local detected, method = Player.Detect(class)
    info.detected, info.method = detected, method

    local override = ns.char and ns.char.specOverride
    if override and Player.IsValidSpec(class, override) then
        info.spec, info.source = override, "override"
    elseif detected then
        info.spec, info.source = detected, "talents"
    else
        local first = Player.SpecsOf(class)[1]
        info.spec, info.source = first and first.key or nil, "default"
    end
    return info
end

-- { class, className, spec, source = "override"|"talents"|"default", detected, method }
function Player.Get()
    if not current then current = Compute() end
    return current
end

-- Recalcula e avisa ("SPEC_CHANGED") só se a spec mudou.
function Player.Refresh()
    local before = current and current.spec
    current = Compute()
    if current.spec ~= before then ns.Fire("SPEC_CHANGED", current) end
    return current
end

-- Fixa a spec do personagem (false/nil volta para a detecção automática).
function Player.SetOverride(spec)
    local class = Player.Get().class
    if spec and not Player.IsValidSpec(class, spec) then return false end
    ns.char.specOverride = spec or false
    Player.Refresh()
    return true
end

local function OnTalentEvent()
    if ns.char then Player.Refresh() end
end

ns.On("READY", function() Player.Refresh() end)
for _, event in ipairs({ "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED",
    "ACTIVE_TALENT_GROUP_CHANGED", "ACTIVE_COMBAT_CONFIG_CHANGED",
    "PLAYER_SPECIALIZATION_CHANGED" }) do
    ns.RegisterEvent(event, OnTalentEvent)
end
