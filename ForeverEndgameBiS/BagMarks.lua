-- Setas de upgrade nos itens das bolsas padrão do jogo (e do banco): marca os
-- itens que a BiS list da spec atual considera melhores que o equipado.
local _, ns = ...

local BagMarks = {}
ns.BagMarks = BagMarks

local ARROW = "Interface\\Buttons\\UI-MicroStream-Green" -- seta do próprio cliente (apontando para baixo)

local links = setmetatable({}, { __mode = "k" })  -- [botão] = link mostrado
local arrows = setmetatable({}, { __mode = "k" }) -- [botão] = frame da seta

local function ShouldMark(link)
    if not (ns.db and ns.db.bagMarks) or not link then return false end
    local id = ns.ItemIdFromLink(link)
    return id ~= nil and ns.Ranking.IsUpgrade(id)
end

local function ArrowFor(button)
    local arrow = arrows[button]
    if arrow then return arrow end
    arrow = CreateFrame("Frame", nil, button)
    arrow:SetSize(14, 14)
    arrow:SetPoint("TOPRIGHT", button, "TOPRIGHT", -1, -1)
    if button.GetFrameLevel then arrow:SetFrameLevel((button:GetFrameLevel() or 0) + 3) end
    local tex = arrow:CreateTexture(nil, "OVERLAY")
    tex:SetAllPoints(arrow)
    tex:SetTexture(ARROW)
    tex:SetTexCoord(0, 1, 1, 0) -- inverte na vertical: seta para cima
    arrow.texture = tex
    arrows[button] = arrow
    return arrow
end

local function Update(button)
    local on = ShouldMark(links[button])
    if on then
        ArrowFor(button):Show()
    elseif arrows[button] then
        arrows[button]:Hide()
    end
end

-- Atualiza a marca de um botão de item com o link que ele mostra (nil = vazio).
function BagMarks.Paint(button, link)
    links[button] = link
    Update(button)
end

function BagMarks.HasArrow(button)
    local arrow = arrows[button]
    return arrow ~= nil and arrow:IsShown() and true or false
end

function BagMarks.Repaint()
    for button in pairs(links) do Update(button) end
end

local function ContainerLink(bag, slot)
    if C_Container and C_Container.GetContainerItemLink then
        return C_Container.GetContainerItemLink(bag, slot)
    end
    return GetContainerItemLink and GetContainerItemLink(bag, slot) or nil
end

local function PaintButton(button)
    local bag = button.GetBagID and button:GetBagID() or (button:GetParent() and button:GetParent():GetID())
    BagMarks.Paint(button, bag and ContainerLink(bag, button:GetID()) or nil)
end

-- Frames de bolsa modernos: UpdateItems + EnumerateValidItems/Items.
local function PaintFrame(frame)
    if frame.EnumerateValidItems then
        for _, button in frame:EnumerateValidItems() do PaintButton(button) end
    else
        for _, button in ipairs(frame.Items or {}) do
            if button:IsShown() then PaintButton(button) end
        end
    end
end

local hooked = false

function BagMarks.Hook()
    if hooked or not hooksecurefunc then return end
    hooked = true
    local frames = {}
    if ContainerFrameCombinedBags then frames[#frames + 1] = ContainerFrameCombinedBags end
    local i = 1
    while _G["ContainerFrame" .. i] do
        frames[#frames + 1] = _G["ContainerFrame" .. i]
        i = i + 1
    end
    local modern = false
    for _, frame in ipairs(frames) do
        if frame.UpdateItems then
            hooksecurefunc(frame, "UpdateItems", PaintFrame)
            modern = true
        end
    end
    -- Cliente com o ContainerFrame_Update antigo.
    if not modern and ContainerFrame_Update then
        hooksecurefunc("ContainerFrame_Update", function(frame)
            local name, bag = frame:GetName(), frame:GetID()
            for n = 1, frame.size or 0 do
                local button = name and _G[name .. "Item" .. n]
                if button then BagMarks.Paint(button, ContainerLink(bag, button:GetID())) end
            end
        end)
    end
    -- Banco (slots principais e bolsas do banco).
    if BankFrameItemButton_Update then
        hooksecurefunc("BankFrameItemButton_Update", function(button)
            if button.isBag then return end
            local parent = button:GetParent()
            BagMarks.Paint(button, ContainerLink(parent and parent:GetID() or -1, button:GetID()))
        end)
    end
end

ns.On("READY", BagMarks.Hook)
ns.On("GEAR_CHANGED", BagMarks.Repaint)
ns.On("SPEC_CHANGED", BagMarks.Repaint)
ns.On("SETTINGS_CHANGED", BagMarks.Repaint)
ns.On("ITEM_LOADED", BagMarks.Repaint)
