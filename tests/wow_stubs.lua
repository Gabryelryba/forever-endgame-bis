-- Stubs mínimos da API do WoW para carregar os arquivos do addon fora do jogo.
local M = {}

-- Reinstala os globais e devolve o estado observável pelos testes.
function M.Install(opts)
    opts = opts or {}
    local state = { chat = {}, registered = {}, requested = {}, errors = {}, frames = {} }

    DEFAULT_CHAT_FRAME = {
        AddMessage = function(_, msg) table.insert(state.chat, msg) end,
    }

    state.unknownEvents = opts.unknownEvents
    CreateFrame = function(kind, name, parent)
        local frame = M.NewWidget(state, kind, parent)
        if name then _G[name] = frame end
        table.insert(state.frames, frame)
        return frame
    end
    UIParent = M.NewWidget(state, "Frame")
    UISpecialFrames = {}
    RAID_CLASS_COLORS = nil
    GameTooltip = M.NewWidget(state, "GameTooltip")
    ItemRefTooltip = M.NewWidget(state, "GameTooltip")
    StaticPopupDialogs = {}
    StaticPopup_Show = function(which, a, b, data) state.popup = { which = which, data = data } end
    ChatEdit_InsertLink = function(link) state.insertedLink = link; return true end
    DressUpItemLink = function(link) state.dressedLink = link end
    IsShiftKeyDown = function() return state.shift end
    IsControlKeyDown = function() return state.ctrl end
    C_Timer = { After = function(_, fn) fn() end }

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

-- Widget falso: aceita qualquer método. Setters comuns guardam o valor, getters
-- devolvem o que foi guardado, e métodos desconhecidos não fazem nada.
local Widget = {}

function Widget:SetScript(name, fn) self.scripts[name] = fn end
function Widget:GetScript(name) return self.scripts[name] end
function Widget:HookScript(name, fn)
    local old = self.scripts[name]
    self.scripts[name] = function(...) if old then old(...) end fn(...) end
end
function Widget:RegisterEvent(event)
    if self.state.unknownEvents and self.state.unknownEvents[event] then
        error("Attempt to register unknown event \"" .. event .. "\"")
    end
    self.state.registered[event] = true
end
function Widget:UnregisterEvent(event) self.state.registered[event] = nil end
function Widget:Show()
    local was = self.shown
    self.shown = true
    if not was and self.scripts.OnShow then self.scripts.OnShow(self) end
end
function Widget:Hide()
    local was = self.shown
    self.shown = false
    if was and self.scripts.OnHide then self.scripts.OnHide(self) end
end
function Widget:SetShown(value) if value then self:Show() else self:Hide() end end
function Widget:IsShown() return self.shown end
function Widget:IsVisible() return self.shown end
function Widget:SetText(text) self.text = text end
function Widget:GetText() return self.text end
function Widget:SetTextColor(r, g, b) self.textColor = { r, g, b } end
function Widget:SetSize(w, h) self.width, self.height = w, h end
function Widget:SetWidth(w) self.width = w end
function Widget:SetHeight(h) self.height = h end
function Widget:GetWidth() return self.width or 0 end
function Widget:GetHeight() return self.height or 0 end
function Widget:SetPoint(...) self.points[#self.points + 1] = { ... } end
function Widget:ClearAllPoints() self.points = {} end
function Widget:GetPoint(i) local p = self.points[i or 1]; if p then return unpack(p) end end
function Widget:SetVerticalScroll(v) self.scroll = v end
function Widget:GetVerticalScroll() return self.scroll or 0 end
function Widget:GetParent() return self.parent end
function Widget:SetTexture(t) self.texture = t end
function Widget:GetTexture() return self.texture end
function Widget:NumLines() return #self.lines end
function Widget:AddLine(text) self.lines[#self.lines + 1] = text end
function Widget:AddDoubleLine(l, r) self.lines[#self.lines + 1] = l .. " | " .. r end
function Widget:SetOwner() self.lines = {} end
function Widget:SetHyperlink(link) self.hyperlink = link end
function Widget:GetChildren()
    local frames = {}
    for _, child in ipairs(self.children or {}) do
        if child.kind ~= "Texture" and child.kind ~= "FontString" then frames[#frames + 1] = child end
    end
    return unpack(frames)
end
function Widget:GetLeft() return self.left end
function Widget:GetRight() return self.right end
function Widget:GetTop() return self.top end
function Widget:GetBottom() return self.bottom end
function Widget:GetEffectiveScale() return 1 end
function Widget:GetAlpha() return 1 end
function Widget:GetObjectType() return self.kind end
function Widget:GetFrameLevel() return self.level or 1 end
function Widget:SetFrameLevel(level) self.level = level end
function Widget:CreateTexture() return M.NewWidget(self.state, "Texture", self) end
function Widget:CreateFontString() return M.NewWidget(self.state, "FontString", self) end

local function Noop() end

function M.NewWidget(state, kind, parent)
    local w = { state = state, kind = kind, parent = parent, scripts = {}, points = {}, lines = {}, shown = true,
        children = {} }
    if parent and rawget(parent, "children") then table.insert(parent.children, w) end
    if kind == "Frame" or kind == "Button" or kind == "ScrollFrame" or kind == "GameTooltip" then
        w.shown = true
    end
    -- Só nomes de método (com maiúscula) caem no Noop; campos ausentes ficam nil.
    return setmetatable(w, { __index = function(_, key)
        if Widget[key] then return Widget[key] end
        if type(key) == "string" and key:match("^%u") then return Noop end
        return nil
    end })
end

-- Simula um clique num botão falso.
function M.Click(widget, button)
    local fn = widget.scripts.OnClick
    assert(fn, "widget sem OnClick")
    fn(widget, button or "LeftButton")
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
