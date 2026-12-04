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

    return state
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
