-- Componentes de interface próprios: painel, janela, botão, alternador,
-- checkbox, dropdown, área com rolagem e linha de item.
local _, ns = ...

local Theme = ns.Theme
local C = Theme.colors

local W = {}
ns.Widgets = W

---------------------------------------------------------------------------
-- Básicos
---------------------------------------------------------------------------

local function Fill(frame, color, layer)
    local tex = frame:CreateTexture(nil, layer or "BACKGROUND")
    tex:SetAllPoints(frame)
    Theme.Paint(tex, color)
    return tex
end
W.Fill = Fill

-- Borda de 1 px com quatro texturas (não depende de BackdropTemplate).
local function Border(frame, color)
    local edges = {}
    for i, spec in ipairs({
        { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
        { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false },
    }) do
        local tex = frame:CreateTexture(nil, "BORDER")
        Theme.Paint(tex, color)
        tex:SetPoint(spec[1], frame, spec[1])
        tex:SetPoint(spec[2], frame, spec[2])
        if spec[3] then tex:SetHeight(1) else tex:SetWidth(1) end
        edges[i] = tex
    end
    return edges
end
W.Border = Border

function W.Text(parent, font, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY", font or Theme.fonts.normal)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)
    return fs
end

function W.Panel(parent, width, height, color)
    local frame = CreateFrame("Frame", nil, parent)
    if width then frame:SetSize(width, height) end
    frame.bg = Fill(frame, color or C.panel)
    frame.border = Border(frame, C.border)
    return frame
end

-- Realce de hover para qualquer frame com mouse habilitado.
local function AddHover(frame)
    local hover = frame:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints(frame)
    Theme.Paint(hover, C.hover)
    return hover
end
W.AddHover = AddHover

---------------------------------------------------------------------------
-- Janela
---------------------------------------------------------------------------

-- Janela movível com título, botão de fechar, ESC para fechar e posição salva
-- em `store` (tabela das SavedVariables).
function W.Window(name, width, height, title, store)
    local frame = CreateFrame("Frame", name, UIParent)
    frame:SetSize(width, height)
    frame:SetFrameStrata("HIGH")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:Hide()
    frame.bg = Fill(frame, C.window)
    frame.border = Border(frame, C.border)

    local bar = CreateFrame("Frame", nil, frame)
    bar:SetPoint("TOPLEFT", 1, -1)
    bar:SetPoint("TOPRIGHT", -1, -1)
    bar:SetHeight(28)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    Fill(bar, C.titleBar)
    bar:SetScript("OnDragStart", function() frame:StartMoving() end)
    bar:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        if store then
            local point, _, relPoint, x, y = frame:GetPoint(1)
            store.point, store.relPoint, store.x, store.y = point, relPoint, x, y
        end
    end)
    frame.titleBar = bar

    local titleText = W.Text(bar, Theme.fonts.accent)
    titleText:SetPoint("LEFT", 10, 0)
    titleText:SetText(title)
    titleText:SetTextColor(C.accent[1], C.accent[2], C.accent[3])
    frame.title = titleText

    local close = CreateFrame("Button", nil, bar)
    close:SetSize(28, 28)
    close:SetPoint("RIGHT", 0, 0)
    local x = W.Text(close, Theme.fonts.normal, "CENTER")
    x:SetPoint("CENTER", 0, 0)
    x:SetText("x")
    x:SetTextColor(C.muted[1], C.muted[2], C.muted[3])
    AddHover(close)
    close:SetScript("OnClick", function() frame:Hide() end)
    close:SetScript("OnEnter", function() x:SetTextColor(C.text[1], C.text[2], C.text[3]) end)
    close:SetScript("OnLeave", function() x:SetTextColor(C.muted[1], C.muted[2], C.muted[3]) end)
    frame.closeButton = close

    if store and store.point then
        frame:SetPoint(store.point, UIParent, store.relPoint or store.point, store.x or 0, store.y or 0)
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    end

    if name and UISpecialFrames then table.insert(UISpecialFrames, name) end
    return frame
end

---------------------------------------------------------------------------
-- Botões
---------------------------------------------------------------------------

function W.Button(parent, text, width, height, onClick)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(width or 80, height or 22)
    button.bg = Fill(button, C.row)
    button.border = Border(button, C.border)
    AddHover(button)
    local label = W.Text(button, Theme.fonts.small, "CENTER")
    label:SetPoint("CENTER", 0, 0)
    label:SetText(text)
    button.label = label
    function button:SetLabel(value) label:SetText(value) end
    if onClick then button:SetScript("OnClick", onClick) end
    return button
end

-- Alternador segmentado: options = { {value=, text=} }, onChange(value).
function W.Toggle(parent, options, width, height, onChange)
    local toggle = CreateFrame("Frame", nil, parent)
    toggle:SetSize(width, height or 22)
    toggle.buttons = {}
    local segment = width / #options
    for i, option in ipairs(options) do
        local b = W.Button(toggle, option.text, segment - (i < #options and 1 or 0), height or 22)
        b:SetPoint("LEFT", (i - 1) * segment, 0)
        b.value = option.value
        b:SetScript("OnClick", function()
            toggle:SetValue(option.value)
            if onChange then onChange(option.value) end
        end)
        toggle.buttons[i] = b
    end
    function toggle:SetValue(value)
        self.value = value
        for _, b in ipairs(self.buttons) do
            local on = b.value == value
            Theme.Paint(b.bg, on and C.accentDim or C.row)
            local c = on and C.accent or C.muted
            b.label:SetTextColor(c[1], c[2], c[3])
        end
    end
    return toggle
end

-- Checkbox com rótulo; onChange(checked).
function W.Checkbox(parent, text, onChange)
    local check = CreateFrame("Button", nil, parent)
    check:SetSize(240, 20)
    local box = CreateFrame("Frame", nil, check)
    box:SetSize(14, 14)
    box:SetPoint("LEFT", 0, 0)
    Fill(box, C.row)
    Border(box, C.border)
    local mark = box:CreateTexture(nil, "ARTWORK")
    mark:SetPoint("TOPLEFT", 3, -3)
    mark:SetPoint("BOTTOMRIGHT", -3, 3)
    Theme.Paint(mark, C.accent)
    local label = W.Text(check, Theme.fonts.normal)
    label:SetPoint("LEFT", box, "RIGHT", 8, 0)
    label:SetText(text)
    check.label = label
    function check:SetChecked(value)
        self.checked = value and true or false
        mark:SetShown(self.checked)
    end
    function check:GetChecked() return self.checked end
    check:SetScript("OnClick", function(self)
        self:SetChecked(not self.checked)
        if onChange then onChange(self.checked) end
    end)
    check:SetChecked(false)
    return check
end

---------------------------------------------------------------------------
-- Dropdown
---------------------------------------------------------------------------

local openMenu -- só um menu aberto por vez

-- Dropdown próprio (sem UIDropDownMenu). items = { {value=, text=, color=, icon=} }.
function W.Dropdown(parent, width, onSelect)
    local dd = W.Button(parent, "", width, 22)
    dd.label:ClearAllPoints()
    dd.label:SetPoint("LEFT", 8, 0)
    dd.label:SetPoint("RIGHT", -18, 0)
    dd.label:SetJustifyH("LEFT")
    local arrow = W.Text(dd, Theme.fonts.muted, "RIGHT")
    arrow:SetPoint("RIGHT", -6, 0)
    arrow:SetText("v")
    dd.items = {}

    local menu = CreateFrame("Frame", nil, dd)
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", dd, "BOTTOMLEFT", 0, -2)
    menu:SetWidth(width)
    menu:EnableMouse(true)
    Fill(menu, C.panel)
    Border(menu, C.border)
    menu:Hide()
    menu.rows = {}
    dd.menu = menu

    local function Close()
        menu:Hide()
        if openMenu == menu then openMenu = nil end
    end

    function dd:SetItems(items)
        self.items = items
        for i, item in ipairs(items) do
            local row = menu.rows[i]
            if not row then
                row = CreateFrame("Button", nil, menu)
                row:SetHeight(20)
                AddHover(row)
                row.text = W.Text(row, Theme.fonts.small)
                row.text:SetPoint("LEFT", 8, 0)
                row.text:SetPoint("RIGHT", -8, 0)
                menu.rows[i] = row
            end
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 1, -1 - (i - 1) * 20)
            row:SetPoint("TOPRIGHT", -1, -1 - (i - 1) * 20)
            row.text:SetText(item.text)
            local c = item.color or C.text
            row.text:SetTextColor(c[1], c[2], c[3])
            row:SetScript("OnClick", function()
                Close()
                dd:SetValue(item.value)
                if onSelect then onSelect(item.value) end
            end)
            row:Show()
        end
        for i = #items + 1, #menu.rows do menu.rows[i]:Hide() end
        menu:SetHeight(#items * 20 + 2)
    end

    function dd:SetValue(value)
        self.value = value
        for _, item in ipairs(self.items) do
            if item.value == value then
                self.label:SetText(item.text)
                local c = item.color or C.text
                self.label:SetTextColor(c[1], c[2], c[3])
                return
            end
        end
        self.label:SetText("")
    end

    dd:SetScript("OnClick", function()
        if menu:IsShown() then
            Close()
        else
            if openMenu then openMenu:Hide() end
            menu:Show()
            openMenu = menu
        end
    end)
    dd:SetScript("OnHide", Close)
    return dd
end

---------------------------------------------------------------------------
-- Rolagem
---------------------------------------------------------------------------

-- Área com rolagem pela roda do mouse e uma barra fina indicando a posição.
-- Use scroll.content como pai e chame scroll:SetContentHeight(h).
function W.Scroll(parent)
    local scroll = CreateFrame("ScrollFrame", nil, parent)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    scroll.content = content

    local track = scroll:CreateTexture(nil, "ARTWORK")
    track:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 0, 0)
    track:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 0, 0)
    track:SetWidth(3)
    Theme.Paint(track, { 1, 1, 1, 0.04 })
    local thumb = scroll:CreateTexture(nil, "OVERLAY")
    thumb:SetWidth(3)
    Theme.Paint(thumb, C.border)
    scroll.thumb = thumb

    local function UpdateThumb()
        local viewH = scroll:GetHeight() or 0
        local contentH = content:GetHeight() or 0
        if contentH <= viewH or viewH <= 0 then
            thumb:Hide()
            return
        end
        local size = math.max(20, viewH * viewH / contentH)
        local maxScroll = contentH - viewH
        local offset = (scroll:GetVerticalScroll() or 0) / maxScroll * (viewH - size)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 0, -offset)
        thumb:SetHeight(size)
        thumb:Show()
    end

    function scroll:SetContentHeight(height)
        content:SetHeight(math.max(1, height))
        content:SetWidth(math.max(1, (self:GetWidth() or 1) - 6))
        local maxScroll = math.max(0, height - (self:GetHeight() or 0))
        if (self:GetVerticalScroll() or 0) > maxScroll then self:SetVerticalScroll(maxScroll) end
        UpdateThumb()
    end

    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math.max(0, (content:GetHeight() or 0) - (self:GetHeight() or 0))
        local value = math.min(maxScroll, math.max(0, (self:GetVerticalScroll() or 0) - delta * 40))
        self:SetVerticalScroll(value)
        UpdateThumb()
    end)
    scroll:SetScript("OnSizeChanged", function(self)
        content:SetWidth(math.max(1, (self:GetWidth() or 1) - 6))
        UpdateThumb()
    end)
    return scroll
end

---------------------------------------------------------------------------
-- Linha de item
---------------------------------------------------------------------------

-- Linha clicável com ícone, nome, texto à direita e uma segunda linha opcional.
function W.ItemRow(parent, height, iconSize)
    local row = CreateFrame("Button", nil, parent)
    row:SetHeight(height)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.bg = Fill(row, C.row)
    row.worn = row:CreateTexture(nil, "BACKGROUND", nil, 1)
    row.worn:SetAllPoints(row)
    Theme.Paint(row.worn, C.worn)
    row.worn:Hide()
    AddHover(row)

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(iconSize, iconSize)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    row.name = W.Text(row, Theme.fonts.normal)
    row.right = W.Text(row, Theme.fonts.small, "RIGHT")
    row.sub = W.Text(row, Theme.fonts.muted)
    return row
end
