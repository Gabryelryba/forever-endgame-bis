-- Stubs mínimos da API do WoW para carregar os arquivos do addon fora do jogo.
local M = {}

-- Reinstala os globais e devolve o estado observável pelos testes.
function M.Install(opts)
    opts = opts or {}
    local state = { chat = {}, registered = {}, requested = {}, errors = {}, frames = {} }

    DEFAULT_CHAT_FRAME = {
        AddMessage = function(_, msg) table.insert(state.chat, msg) end,
    }

    CreateFrame = function()
        local frame = { scripts = {} }
        function frame:RegisterEvent(event)
            if opts.unknownEvents and opts.unknownEvents[event] then
                error("Attempt to register unknown event \"" .. event .. "\"")
            end
            state.registered[event] = true
        end
        function frame:UnregisterEvent(event) state.registered[event] = nil end
        function frame:SetScript(name, fn) self.scripts[name] = fn end
        table.insert(state.frames, frame)
        return frame
    end

    geterrorhandler = function()
        return function(err) table.insert(state.errors, err) end
    end

    C_AddOns = {
        GetAddOnMetadata = function(_, field)
            return field == "Version" and "0.1.0" or nil
        end,
    }

    local items = opts.items or {}
    C_Item = {
        GetItemInfo = function(id)
            local item = items[id]
            if not item then return nil end
            return item.name, item.link, item.quality
        end,
        GetItemIconByID = function(id) return items[id] and items[id].icon or nil end,
        RequestLoadItemDataByID = function(id) table.insert(state.requested, id) end,
    }

    ITEM_QUALITY_COLORS = nil
    ForeverEndgameBiSDB = opts.db
    ForeverEndgameBiSChar = opts.char
    _G.ForeverEndgameBiS = nil

    -- Personagem: opts.class = "WARRIOR", opts.talents = {pontos por aba},
    -- opts.specialization = índice estilo Retail, opts.inventory = {[invSlot] = itemId}.
    state.class = opts.class or "WARRIOR"
    state.talents = opts.talents
    state.specialization = opts.specialization
    state.inventory = opts.inventory or {}
    UnitClass = function() return state.class:sub(1, 1) .. state.class:sub(2):lower(), state.class end
    GetTalentTabInfo = function(tab)
        if not state.talents then return nil end
        return "Tab" .. tab, "icon", state.talents[tab] or 0, "file"
    end
    GetSpecialization = opts.specialization ~= nil and function() return state.specialization end or nil
    GetNumSpecializations = opts.numSpecializations and function() return opts.numSpecializations end or nil
    C_SpecializationInfo = nil
    GetInventoryItemID = function(_, inv) return state.inventory[inv] end
    SlashCmdList = {}

    return state
end

-- Carrega o addon como o .toc: Core, dados e os módulos pedidos, com o mesmo ns.
local DATA_FILES = { "Meta", "BisLists", "Items", "Enchants", "Overrides" }
function M.LoadAddon(modules, ns)
    ns = ns or {}
    M.LoadAddonFile("ForeverEndgameBiS/Core.lua", ns)
    for _, name in ipairs(DATA_FILES) do
        M.LoadAddonFile("ForeverEndgameBiS/Data/" .. name .. ".lua", ns)
    end
    for _, name in ipairs(modules or {}) do
        M.LoadAddonFile("ForeverEndgameBiS/" .. name .. ".lua", ns)
    end
    return ns
end

-- ADDON_LOADED + PLAYER_LOGIN.
function M.Login(state)
    M.FireEvent(state, "ADDON_LOADED", "ForeverEndgameBiS")
    M.FireEvent(state, "PLAYER_LOGIN")
end

-- Carrega um arquivo do addon como o cliente faz: chunk(addonName, ns).
function M.LoadAddonFile(path, ns)
    local chunk = assert(loadfile(path))
    chunk("ForeverEndgameBiS", ns)
    return ns
end

-- Dispara um evento do jogo no frame de eventos do Core.
function M.FireEvent(state, event, ...)
    for _, frame in ipairs(state.frames) do
        local handler = frame.scripts.OnEvent
        if handler then handler(frame, event, ...) end
    end
end

return M
