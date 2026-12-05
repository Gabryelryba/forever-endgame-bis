-- Forever Endgame BiS: núcleo do addon.
-- Namespace compartilhado, mensagens no chat, eventos (do jogo e internos),
-- SavedVariables com valores padrão e utilitários de item.
local addonName, ns = ...

ns.name = addonName

-- Acesso global só para depuração no jogo (/dump ForeverEndgameBiS.version).
_G.ForeverEndgameBiS = ns

local function AddonMetadata(field)
    local getter = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    return getter and getter(addonName, field) or nil
end

ns.version = AddonMetadata("Version") or "dev"

---------------------------------------------------------------------------
-- Chat
---------------------------------------------------------------------------

local CHAT_PREFIX = "|cffe6b84cForever Endgame BiS|r: "

function ns.Print(...)
    local parts = {}
    for i = 1, select("#", ...) do
        parts[i] = tostring((select(i, ...)))
    end
    DEFAULT_CHAT_FRAME:AddMessage(CHAT_PREFIX .. table.concat(parts, " "))
end

function ns.Printf(fmt, ...)
    ns.Print(string.format(fmt, ...))
end

---------------------------------------------------------------------------
-- Chamada protegida: um handler com erro não impede os demais de rodar.
---------------------------------------------------------------------------

local function ReportError(err)
    local handler = geterrorhandler and geterrorhandler()
    if handler then
        handler(err)
    else
        ns.Print("|cffff4040error:|r " .. tostring(err))
    end
end

local function SafeCall(fn, ...)
    local args, count = { ... }, select("#", ...)
    xpcall(function() return fn(unpack(args, 1, count)) end, ReportError)
end

-- Copia a lista antes de iterar, para que um handler possa se registrar ou
-- se remover durante o disparo sem pular ninguém.
local function Snapshot(list)
    local copy = {}
    for i, fn in ipairs(list) do copy[i] = fn end
    return copy
end

local function RemoveFrom(list, fn)
    for i = #list, 1, -1 do
        if list[i] == fn then table.remove(list, i) end
    end
end

---------------------------------------------------------------------------
-- Mensagens internas (ex.: "GEAR_CHANGED", "SPEC_CHANGED", "SETTINGS_CHANGED")
---------------------------------------------------------------------------

local listeners = {}

function ns.On(message, fn)
    listeners[message] = listeners[message] or {}
    table.insert(listeners[message], fn)
end

function ns.Off(message, fn)
    if listeners[message] then RemoveFrom(listeners[message], fn) end
end

function ns.Fire(message, ...)
    local list = listeners[message]
    if not list then return end
    for _, fn in ipairs(Snapshot(list)) do
        SafeCall(fn, ...)
    end
end

---------------------------------------------------------------------------
-- Eventos do jogo
---------------------------------------------------------------------------

local eventFrame = CreateFrame("Frame")
local eventHandlers = {}

-- Registra fn(event, ...) para um evento do jogo. Retorna false se o cliente
-- não conhece o evento (eventos variam entre versões do cliente).
function ns.RegisterEvent(event, fn)
    if not eventHandlers[event] then
        local ok = pcall(eventFrame.RegisterEvent, eventFrame, event)
        if not ok then return false end
        eventHandlers[event] = {}
    end
    table.insert(eventHandlers[event], fn)
    return true
end

function ns.UnregisterEvent(event, fn)
    local list = eventHandlers[event]
    if not list then return end
    RemoveFrom(list, fn)
    if #list == 0 then
        eventHandlers[event] = nil
        eventFrame:UnregisterEvent(event)
    end
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
    local list = eventHandlers[event]
    if not list then return end
    for _, fn in ipairs(Snapshot(list)) do
        SafeCall(fn, event, ...)
    end
end)

---------------------------------------------------------------------------
-- SavedVariables
---------------------------------------------------------------------------

ns.DB_VERSION = 3

-- Configurações da conta (ForeverEndgameBiSDB).
ns.ACCOUNT_DEFAULTS = {
    dbVersion = ns.DB_VERSION,
    bagMarks = true,           -- setas de upgrade nas bolsas
    characterPanel = true,     -- painel ao lado da janela de personagem
    minimap = { hide = false, angle = 215 },
    window = {},               -- posição da janela principal
    tooltip = {
        showUnlisted = true,   -- linha cinza "Not on the <Spec> list"
        showOtherSpecs = false -- outras specs da mesma classe
    },
}

-- Configurações do personagem (ForeverEndgameBiSChar).
ns.CHAR_DEFAULTS = {
    specOverride = false,      -- false = usar a spec detectada pelos talentos
}

local function DeepCopy(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for k, v in pairs(value) do copy[k] = DeepCopy(v) end
    return copy
end

-- Preenche em `target` só as chaves que faltam, sem sobrescrever o que o
-- jogador já salvou.
function ns.ApplyDefaults(target, defaults)
    for key, value in pairs(defaults) do
        local current = target[key]
        if current == nil then
            target[key] = DeepCopy(value)
        elseif type(value) == "table" and type(current) == "table" then
            ns.ApplyDefaults(current, value)
        end
    end
    return target
end

local function InitSavedVariables()
    if type(ForeverEndgameBiSDB) ~= "table" then ForeverEndgameBiSDB = {} end
    if type(ForeverEndgameBiSChar) ~= "table" then ForeverEndgameBiSChar = {} end
    ns.db = ns.ApplyDefaults(ForeverEndgameBiSDB, ns.ACCOUNT_DEFAULTS)
    ns.char = ns.ApplyDefaults(ForeverEndgameBiSChar, ns.CHAR_DEFAULTS)
    -- Migrações de formato, comparando a versão salva.
    local saved = ForeverEndgameBiSDB.dbVersion or 1
    if saved < 2 then
        -- v2: lista única Full + Realistic; a escolha de variante deixou de existir.
        ns.db.variant = nil
    end
    if saved < 3 then
        -- v3: a linha "Not on the <Spec> list" passou a vir ligada (revisão em jogo).
        ns.db.tooltip.showUnlisted = true
    end
    ns.db.dbVersion = ns.DB_VERSION
end

---------------------------------------------------------------------------
-- Itens
---------------------------------------------------------------------------

local QUALITY_FALLBACK = {
    [0] = "ff9d9d9d", [1] = "ffffffff", [2] = "ff1eff00",
    [3] = "ff0070dd", [4] = "ffa335ee", [5] = "ffff8000",
}
local QUESTION_MARK_ICON = 134400

local asked = {} -- ids já pedidos ao servidor nesta sessão

-- Pede ao servidor os dados de um item, uma única vez por sessão: pedir de
-- novo a cada redesenho entraria em loop para itens que o servidor não carrega.
function ns.RequestItem(id)
    if not id or asked[id] then return end
    asked[id] = true
    if C_Item and C_Item.RequestLoadItemDataByID then
        C_Item.RequestLoadItemDataByID(id)
    end
end

local function ApiItemInfo(id)
    local getter = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not getter then return nil end
    return getter(id)
end

-- Dados do item gerados pelo scraper (Data/Items.lua), se já existirem.
local function DataItem(id)
    return ns.Items and ns.Items[id] or nil
end

function ns.ItemIdFromLink(link)
    if type(link) == "number" then return link end
    if type(link) ~= "string" then return nil end
    return tonumber(link:match("item:(%d+)"))
end

function ns.ItemName(id)
    local name = ApiItemInfo(id)
    if name then return name end
    ns.RequestItem(id)
    local data = DataItem(id)
    return data and data.name or ("item:" .. tostring(id))
end

function ns.ItemQuality(id)
    local _, _, quality = ApiItemInfo(id)
    if quality then return quality end
    ns.RequestItem(id)
    local data = DataItem(id)
    return data and data.quality or 1
end

-- "|cffRRGGBB" da qualidade.
function ns.QualityColor(quality)
    local colors = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
    if colors and colors.hex then return colors.hex end
    return "|c" .. (QUALITY_FALLBACK[quality] or QUALITY_FALLBACK[1])
end

function ns.ItemLink(id)
    local _, link = ApiItemInfo(id)
    if link then return link end
    ns.RequestItem(id)
    return string.format("%s|Hitem:%d::::::::::::|h[%s]|h|r",
        ns.QualityColor(ns.ItemQuality(id)), id, ns.ItemName(id))
end

function ns.ItemIcon(id)
    local getter = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
    local icon = getter and getter(id)
    if icon then return icon end
    local data = DataItem(id)
    if data and data.icon then return "Interface\\Icons\\" .. data.icon end
    return QUESTION_MARK_ICON
end

---------------------------------------------------------------------------
-- Ciclo de vida
---------------------------------------------------------------------------

-- Aplica Data/Overrides.lua por cima de Data/Items.lua: uma tabela mescla os
-- campos, false remove o item.
function ns.ApplyOverrides()
    if not ns.Items or not ns.Overrides then return end
    for id, override in pairs(ns.Overrides) do
        if override == false then
            ns.Items[id] = nil
        elseif ns.Items[id] then
            for key, value in pairs(override) do ns.Items[id][key] = value end
        else
            ns.Items[id] = override
        end
    end
end

local function OnAddonLoaded(event, loadedName)
    if loadedName ~= addonName then return end
    ns.UnregisterEvent(event, OnAddonLoaded)
    ns.ApplyOverrides()
    InitSavedVariables()
    ns.Fire("LOADED")
end

local function OnPlayerLogin(event)
    ns.UnregisterEvent(event, OnPlayerLogin)
    ns.Printf("v%s loaded.", ns.version)
    ns.Fire("READY")
end

local function OnItemInfoReceived(_, itemId, success)
    if success ~= false then ns.Fire("ITEM_LOADED", itemId) end
end

ns.RegisterEvent("ADDON_LOADED", OnAddonLoaded)
ns.RegisterEvent("PLAYER_LOGIN", OnPlayerLogin)
ns.RegisterEvent("GET_ITEM_INFO_RECEIVED", OnItemInfoReceived)
