local function T(key, fallback) return DamageLifeLocale and DamageLifeLocale:Get(key, fallback) or fallback end
local DLUI = {}
local applyLanguage
local layoutToggle, syncLayoutToggle

local window = CreateFrame("Frame", "DamageLifeConfigFrame", UIParent)

window:SetSize(880, 570); window:SetPoint("CENTER", UIParent, "CENTER", 0, 0); window:SetFrameStrata("DIALOG")


window:SetClampedToScreen(false); window:SetMovable(true); window:EnableMouse(true); window:RegisterForDrag("LeftButton")
DamageLifeTheme:StyleWindow(window)
window:Hide()

local titleFrame = CreateFrame("Frame", nil, window)
titleFrame:SetSize(880, 34); titleFrame:SetPoint("TOP", window, "TOP", 0, 0)
titleFrame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" }); titleFrame:SetBackdropColor(0.12, 0.13, 0.15, 0.97)
titleFrame:SetMovable(true); titleFrame:SetClampedToScreen(false)
titleFrame:EnableMouse(true); titleFrame:RegisterForDrag("LeftButton")
DamageLifeTheme:CreateGradientLine(titleFrame, "BOTTOM", 0, 880, 2)
local title = titleFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"); title:SetPoint("CENTER", -18, 0)
title:SetText("|cfff1ede8Damage|r|cffff7a1fLife|r")

local close = CreateFrame("Button", nil, titleFrame); close:SetSize(42, 26); close:SetPoint("RIGHT", -8, 0)
close:SetFontString(close:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")); close:GetFontString():SetAllPoints(); close:SetText("X")
close:SetScript("OnClick", function() window:Hide() end)
close:SetScript("OnEnter", function(self) self:GetFontString():SetTextColor(1, 1, 1) end)
close:SetScript("OnLeave", function(self) self:GetFontString():SetTextColor(1, 0.82, 0) end)

local sidebar = CreateFrame("Frame", nil, window); sidebar:SetSize(145, 536); sidebar:SetPoint("TOPLEFT", window, "TOPLEFT", 0, -34)
sidebar:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 8, insets = { left = 2, right = 2, top = 2, bottom = 2 } }); sidebar:SetBackdropColor(0.085, 0.095, 0.11, 0.96); sidebar:SetBackdropBorderColor(0.22, 0.25, 0.29, 0.90)
local content = CreateFrame("Frame", nil, window)
content:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 0, 0)
content:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", 0, 0)



local statusFrame = CreateFrame("Frame", nil, window); statusFrame:Hide()

local languageDefs = {
    { key = "ruRU", label = "Русский", colors = {{1,1,1}, {0.05,0.25,0.75}, {0.75,0.05,0.08}} },
    { key = "enUS", label = "English", usa = true },
    { key = "deDE", label = "Deutsch", colors = {{0.03,0.03,0.03}, {0.75,0.02,0.03}, {1,0.75,0.05}} },
    { key = "frFR", label = "Français", vertical = true, colors = {{0.03,0.2,0.65}, {1,1,1}, {0.8,0.04,0.08}} },
    { key = "esES", label = "Español", colors = {{0.75,0.02,0.04}, {1,0.78,0.08}, {0.75,0.02,0.04}} },
}
local languageNormalFont = _G.DamageLifeLanguageNormal or CreateFont("DamageLifeLanguageNormal")
languageNormalFont:SetFont("Fonts\\FRIZQT__.TTF", 14, ""); languageNormalFont:SetTextColor(0.94, 0.94, 0.94, 1)
local languageHighlightFont = _G.DamageLifeLanguageHighlight or CreateFont("DamageLifeLanguageHighlight")
languageHighlightFont:SetFont("Fonts\\FRIZQT__.TTF", 14, ""); languageHighlightFont:SetTextColor(1, 0.82, 0, 1)
local function updateFlag(flag, definition)
    for _, texture in ipairs(flag.usaLayers or {}) do texture:Hide() end
    for i, stripe in ipairs(flag.stripes or {}) do
        stripe:Hide()
        local color = definition.colors and definition.colors[i]
        if color then stripe:SetVertexColor(color[1], color[2], color[3], 1); stripe:ClearAllPoints()
        if definition.vertical then
            stripe:SetPoint("TOPLEFT", 2 + (i - 1) * ((flag.flagWidth - 4) / 3), -2); stripe:SetSize((flag.flagWidth - 4) / 3, flag.flagHeight - 4)
        else
            stripe:SetPoint("TOPLEFT", 2, -2 - (i - 1) * ((flag.flagHeight - 4) / 3)); stripe:SetSize(flag.flagWidth - 4, (flag.flagHeight - 4) / 3)
        end
        stripe:Show()
        end
    end
    if definition.usa then for _, texture in ipairs(flag.usaLayers or {}) do texture:Show() end end
end
local function addFlag(parent, width, height, definition)
    local flag = CreateFrame("Frame", nil, parent); flag:SetSize(width, height)
    flag:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 5, insets = { left = 1, right = 1, top = 1, bottom = 1 } })
    flag:SetBackdropColor(0, 0, 0, 1); flag:SetBackdropBorderColor(0.65, 0.52, 0.18, 1)
    flag.flagWidth, flag.flagHeight, flag.stripes, flag.usaLayers = width, height, {}, {}
    for i = 1, 3 do
        local stripe = flag:CreateTexture(nil, "ARTWORK"); stripe:SetTexture("Interface\\Buttons\\WHITE8X8")
        flag.stripes[i] = stripe
    end
    local innerWidth, innerHeight = width - 4, height - 4
    for i = 1, 7 do
        local stripe = flag:CreateTexture(nil, "ARTWORK"); stripe:SetTexture("Interface\\Buttons\\WHITE8X8")
        stripe:SetVertexColor(i % 2 == 1 and 0.72 or 1, i % 2 == 1 and 0.03 or 1, i % 2 == 1 and 0.06 or 1, 1)
        stripe:SetPoint("TOPLEFT", 2, -2 - (i - 1) * (innerHeight / 7)); stripe:SetSize(innerWidth, innerHeight / 7 + 0.2)
        flag.usaLayers[#flag.usaLayers + 1] = stripe
    end
    local canton = flag:CreateTexture(nil, "OVERLAY"); canton:SetTexture("Interface\\Buttons\\WHITE8X8"); canton:SetVertexColor(0.03, 0.16, 0.43, 1)
    canton:SetPoint("TOPLEFT", 2, -2); canton:SetSize(innerWidth * 0.46, innerHeight * 0.57); flag.usaLayers[#flag.usaLayers + 1] = canton
    for row = 1, 2 do for column = 1, 3 do
        local star = flag:CreateTexture(nil, "OVERLAY"); star:SetTexture("Interface\\Buttons\\WHITE8X8"); star:SetVertexColor(1, 1, 1, 0.95)
        star:SetSize(1.2, 1.2); star:SetPoint("TOPLEFT", 3 + column * 2.3, -2.3 - row * 2.1); flag.usaLayers[#flag.usaLayers + 1] = star
    end end
    updateFlag(flag, definition)
    return flag
end
local languageButton = CreateFrame("Button", nil, statusFrame)
languageButton:SetSize(206, 26); languageButton:SetPoint("CENTER", 0, -1)
languageButton:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" }); languageButton:SetBackdropColor(0.02, 0.015, 0.01, 0.55)
local languageButtonFlag = addFlag(languageButton, 25, 17, languageDefs[1]); languageButtonFlag:SetPoint("LEFT", 10, 0)
local languageButtonText = languageButton:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); languageButtonText:SetPoint("LEFT", 44, 0); languageButtonText:SetText("Русский")
languageButtonText:SetFont("Fonts\\FRIZQT__.TTF", 14, ""); languageButtonText.lsKeepFont = true

local languagePopup = CreateFrame("Frame", nil, statusFrame)
languagePopup:SetSize(206, 146); languagePopup:SetPoint("BOTTOMRIGHT", statusFrame, "TOPRIGHT", -7, 4); languagePopup:SetFrameStrata("TOOLTIP")
languagePopup:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 9, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
languagePopup:SetBackdropColor(0.018, 0.012, 0.008, 0.97); languagePopup:SetBackdropBorderColor(0.7, 0.5, 0.08, 1); languagePopup:Hide()
local languageButtons = {}
local function selectLanguage(definition)
    DamageLifeDB.language = definition.key
    languageButtonText:SetText(definition.label)
    updateFlag(languageButtonFlag, definition)
    for key, button in pairs(languageButtons) do DamageLifeTheme:SetNavSelected(button, key == definition.key) end
    languagePopup:Hide()
    if DamageLifeTheme and DamageLifeTheme.SetFont then DamageLifeTheme:SetFont(DamageLifeDB.fontKey or "FRITZ") end
    if applyLanguage then applyLanguage() end
end
for i, definition in ipairs(languageDefs) do
    local languageDefinition = definition
    local row = CreateFrame("Button", nil, languagePopup); row:SetSize(196, 27); row:SetPoint("TOPLEFT", 5, -5 - (i - 1) * 27); row:SetText(languageDefinition.label)
    DamageLifeTheme:StyleNavButton(row)
    row:SetNormalFontObject(languageNormalFont); row:SetHighlightFontObject(languageHighlightFont)
    local rowText = row:GetFontString(); rowText:ClearAllPoints(); rowText:SetPoint("LEFT", 43, 0); rowText:SetJustifyH("LEFT"); rowText.lsKeepFont = true
    local flag = addFlag(row, 25, 17, languageDefinition); flag:SetPoint("LEFT", 9, 0)
    row:SetScript("OnClick", function() selectLanguage(languageDefinition) end); languageButtons[languageDefinition.key] = row
end
languageButton:SetScript("OnClick", function()
    if languagePopup:IsShown() then languagePopup:Hide() else languagePopup:Show() end
end)

local minimized = false
local function clampWindowToReachableTitle()
    if not window or not window.GetLeft then return end
    local left, bottom = window:GetLeft(), window:GetBottom()
    if not left or not bottom then return end
    local ratio = UIParent:GetEffectiveScale() / window:GetEffectiveScale()
    local sw, sh = UIParent:GetWidth() * ratio, UIParent:GetHeight() * ratio
    local ww, wh = window:GetWidth(), window:GetHeight()


    local visibleX, visibleY = 110, 28
    local minLeft = -(ww - visibleX)
    local maxLeft = sw - visibleX
    local minBottom = 18 - (wh - visibleY)
    local maxBottom = sh - 18 - wh
    if left < minLeft then left = minLeft elseif left > maxLeft then left = maxLeft end
    if bottom < minBottom then bottom = minBottom elseif bottom > maxBottom then bottom = maxBottom end

    if left ~= window:GetLeft() or bottom ~= window:GetBottom() then
        window:ClearAllPoints(); window:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left, bottom)
    end
    titleFrame:ClearAllPoints(); titleFrame:SetPoint("TOP", window, "TOP", 0, 0)
    DamageLifeDB.uiWindowX, DamageLifeDB.uiWindowY = left, bottom
    DamageLifeDB.uiWindowAnchor = {"TOPLEFT", "TOPLEFT", left, bottom + wh - sh}
end
local function restoreWindowPosition()
    local x, y = tonumber(DamageLifeDB.uiWindowX), tonumber(DamageLifeDB.uiWindowY)
    local anchor = DamageLifeDB.uiWindowAnchor
    window:ClearAllPoints()
    if type(anchor) == "table" and anchor[1] and anchor[2] then
        window:SetPoint(anchor[1], UIParent, anchor[2], anchor[3] or 0, anchor[4] or 0)
    elseif x and y then window:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y)
    else window:SetPoint("CENTER", UIParent, "CENTER", 0, 0) end
    clampWindowToReachableTitle()
end


do
    local drag
    local function moveToCursor()
        if not drag then return end
        local x, y = GetCursorPosition()
        local scale = window:GetEffectiveScale()
        local left = drag.left + (x - drag.x) / scale
        local top = drag.top + (y - drag.y) / scale
        local screenHeight = UIParent:GetHeight() * UIParent:GetEffectiveScale() / scale
        window:ClearAllPoints()
        window:SetPoint("TOPLEFT", UIParent, "TOPLEFT", left, top - screenHeight)
    end
    local function finishDrag()
        if not drag then return end
        moveToCursor()
        drag = nil
        titleFrame:SetScript("OnUpdate", nil)
        clampWindowToReachableTitle()
        if DLUI.positionQuickSettings then DLUI.positionQuickSettings() end
    end
    titleFrame:SetScript("OnDragStart", function(self)
        local left, top = window:GetLeft(), window:GetTop()
        if not left or not top then return end
        local x, y = GetCursorPosition()
        drag = {left=left, top=top, x=x, y=y}
        self:SetScript("OnUpdate", function()
            if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then finishDrag()
            else moveToCursor() end
        end)
    end)
    titleFrame:SetScript("OnDragStop", finishDrag)
    titleFrame:SetScript("OnHide", finishDrag)
end
local minimize = CreateFrame("Button", nil, titleFrame); minimize:SetSize(34, 26); minimize:SetPoint("RIGHT", close, "LEFT", -2, 0)
minimize.lsThemeStyled = true
minimize:SetFontString(minimize:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")); minimize:GetFontString():SetAllPoints(); minimize:SetText("—")
minimize:SetScript("OnClick", function(self)
    minimized = not minimized

    local left, top = window:GetLeft(), window:GetTop()
    local ratio = UIParent:GetEffectiveScale() / window:GetEffectiveScale()
    window:ClearAllPoints()
    window:SetPoint("TOPLEFT", UIParent, "TOPLEFT", left or 0, (top or 570) - UIParent:GetHeight() * ratio)
    window:SetHeight(minimized and 34 or 570)
    if minimized then
        if DLUI.quickSettings then DLUI.quickSettings:Hide() end
        sidebar:Hide(); content:Hide(); window:EnableMouse(false)
    else
        sidebar:Show(); content:Show(); window:EnableMouse(true)
    end
    clampWindowToReachableTitle()
end)
minimize:SetScript("OnEnter", function(self) self:GetFontString():SetTextColor(1, 1, 1) end)
minimize:SetScript("OnLeave", function(self) self:GetFontString():SetTextColor(1, 0.82, 0) end)
layoutToggle = CreateFrame("CheckButton", "LSGlobalPanelLayoutToggle", titleFrame, "InterfaceOptionsCheckButtonTemplate")
layoutToggle:SetSize(25, 25); layoutToggle:SetPoint("RIGHT", minimize, "LEFT", -5, 0)
layoutToggle:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
    GameTooltip:SetText(T("LAYOUT_MODE", "Расстановка плашки"), 1, 0.82, 0)
    GameTooltip:AddLine(T("LAYOUT_MODE_HINT", "Показывает и открепляет плашку боевого события."), 1, 1, 1, true)
    GameTooltip:Show()
end)
layoutToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)

local pages, menuButtons, refreshers = {}, {}, {}
local selectedPage = "GENERAL"
local function createSafeScrollFrame(name, parent)
    local scroll = CreateFrame("ScrollFrame", name, parent)
    scroll:EnableMouseWheel(true)


    local bar = CreateFrame("Frame", name .. "ScrollBar", scroll)
    bar:SetWidth(14)
    bar:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -2, -2)
    bar:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -2, 2)
    bar:EnableMouse(true); bar:EnableMouseWheel(true)
    local track = bar:CreateTexture(nil, "BACKGROUND")
    track:SetTexture("Interface\\Buttons\\WHITE8X8"); track:SetAllPoints(bar)
    track:SetVertexColor(0.12, 0.10, 0.07, 0.72)
    local thumb = bar:CreateTexture(nil, "ARTWORK")
    thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
    thumb:SetVertexColor(1, 0.82, 0.05, 0.95); thumb:SetWidth(10)
    scroll.lsScrollBar, scroll.lsScrollTrack = bar, track
    local grabOffset
    local function geometry()
        local range = math.max(0, scroll:GetVerticalScrollRange() or 0)
        local height = math.max(1, bar:GetHeight() or 1)
        local viewport = math.max(1, scroll:GetHeight() or 1)
        local size = math.min(height, math.max(28, height * viewport / (viewport + range)))
        return range, size, math.max(0, height - size)
    end
    local function syncBar()
        local range, size, travel = geometry()
        local offset = math.max(0, math.min(range, scroll:GetVerticalScroll() or 0))
        thumb:SetHeight(size); thumb:ClearAllPoints()
        thumb:SetPoint("TOP", bar, "TOP", 0, -(range > 0 and offset / range * travel or 0))
        bar:Show()
    end
    local function setOffset(value)
        local range = math.max(0, scroll:GetVerticalScrollRange() or 0)
        value = math.max(0, math.min(range, value))
        if math.abs((scroll:GetVerticalScroll() or 0) - value) > 0.01 then scroll:SetVerticalScroll(value) end
        syncBar()
    end
    local function cursorFromTop()
        local _, y = GetCursorPosition()
        local top = bar:GetTop()
        if not top or not y then return nil end
        return top - y / math.max(0.01, bar:GetEffectiveScale() or 1)
    end
    local function drag()
        local y = cursorFromTop()
        local range, size, travel = geometry()
        if y and grabOffset and travel > 0 then setOffset((y - grabOffset) / travel * range) end
    end
    bar:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then return end
        local y = cursorFromTop()
        local range, size, travel = geometry()
        if not y or range <= 0 or travel <= 0 then return end
        local pos = math.max(0, math.min(range, scroll:GetVerticalScroll() or 0)) / range * travel
        grabOffset = y >= pos and y <= pos + size and (y - pos) or size / 2
        drag()
    end)
    bar:SetScript("OnMouseUp", function(_, button) if button == "LeftButton" then grabOffset = nil end end)
    bar:SetScript("OnHide", function() grabOffset = nil end)
    bar:SetScript("OnUpdate", function()
        if not grabOffset then return end
        if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then grabOffset = nil; return end
        drag()
    end)
    local function wheel(_, delta) setOffset((scroll:GetVerticalScroll() or 0) - delta * 48) end
    bar:SetScript("OnMouseWheel", wheel)
    scroll:SetScript("OnMouseWheel", wheel)
    scroll.lsRebind = function(self)
        self:SetScript("OnScrollRangeChanged", function() setOffset(self:GetVerticalScroll() or 0) end)
        self:SetScript("OnVerticalScroll", syncBar)
        self:SetScript("OnShow", syncBar)
        self:SetScript("OnHide", function() grabOffset = nil end)
        setOffset(self:GetVerticalScroll() or 0)
    end
    scroll:lsRebind()
    return scroll
end

local function makePage(key, scrollable)
    if scrollable then
        local scroll = createSafeScrollFrame("DamageLifePageScroll" .. key, content)
        scroll:SetPoint("TOPLEFT", 8, -4); scroll:SetPoint("BOTTOMRIGHT", -2, 4)
        local p = CreateFrame("Frame", nil, scroll)
        p:SetSize(690, 620)
        p:SetPoint("TOPLEFT", 0, 0)
        p.lsScrollFrame = scroll
        scroll:SetScrollChild(p)
        scroll:lsRebind()
        scroll:Hide(); p:Hide()
        pages[key] = p
        return p
    end
    local p = CreateFrame("Frame", nil, content); p:SetPoint("TOPLEFT", 12, -8); p:SetPoint("BOTTOMRIGHT", -20, 8); p:Hide(); pages[key] = p; return p
end







local function parseTitleColor(color)
    if type(color) == "table" then return color[1] or 1, color[2] or 0.82, color[3] or 0, color[4] or 1 end
    local hex = type(color) == "string" and color:match("^|cff([%x][%x][%x][%x][%x][%x])")
    if not hex then return 1, 0.82, 0, 1 end
    return tonumber(hex:sub(1,2), 16) / 255, tonumber(hex:sub(3,4), 16) / 255, tonumber(hex:sub(5,6), 16) / 255, 1
end
local function pageTitle(page, text, note, color)
    local titleColor = color or "|cffff7a1f"
    local h = page:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge"); h:SetPoint("TOP", 0, -10); h:SetText(text or "")
    h:SetTextColor(parseTitleColor(titleColor))
    local n = page:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall"); n:SetPoint("TOPLEFT", 0, -47); n:SetWidth(690); n:SetJustifyH("LEFT"); n:SetTextColor(0.88, 0.88, 0.88); n:SetText(note or "")
    page.lsTitle, page.lsNote, page.lsTitleColor = h, n, titleColor
end
local function check(parent, name, text, x, y, key, callback)
    local c = CreateFrame("CheckButton", name, parent, "InterfaceOptionsCheckButtonTemplate"); c:SetPoint("TOPLEFT", x, y); _G[name .. "Text"]:SetText(text); c.settingKey = key
    c:SetScript("OnClick", function(self)
        if key then
            local target, leaf = DamageLifeDB, key
            local parentKey, childKey = string.match(key, "^([^.]+)%.(.+)$")
            if parentKey then
                DamageLifeDB[parentKey] = DamageLifeDB[parentKey] or {}
                target, leaf = DamageLifeDB[parentKey], childKey
            end
            target[leaf] = self:GetChecked() and true or false
        end
        if callback then callback(self:GetChecked()) end
    end); return c
end
local function slider(parent, name, label, x, y, width, low, high, step, key, divisor, callback)
    local s = CreateFrame("Slider", name, parent, "OptionsSliderTemplate"); s:SetPoint("TOPLEFT", x, y); s:SetWidth(width); s:SetMinMaxValues(low, high); s:SetValueStep(step or 1)
    _G[name .. "Low"]:SetText(low); _G[name .. "High"]:SetText(high); divisor = divisor or 1; s.lsLabel, s.lsDivisor = label, divisor
    s:SetScript("OnValueChanged", function(self, value)
        value = math.floor(value / (step or 1) + 0.5) * (step or 1); DamageLifeDB[key] = value / divisor
        _G[name .. "Text"]:SetText(self.lsLabel .. ": " .. (value / divisor)); if callback then callback(value / divisor) end
    end); return s
end
local function utf8Length(text)
    local _, count = string.gsub(text or "", "[^\128-\193]", "")
    return count
end

local function utf8Truncate(text, maximum)
    text = text or ""
    local position, count, bytes = 1, 0, #text
    while position <= bytes and count < maximum do
        local first = string.byte(text, position)
        local length = first < 128 and 1 or (first < 224 and 2 or (first < 240 and 3 or 4))
        if position + length - 1 > bytes then break end
        position, count = position + length, count + 1
    end
    return string.sub(text, 1, position - 1)
end




local focusedEditor
local editorFocusWatcher = CreateFrame("Frame")
local function watchFocusedEditor(self)
    if not focusedEditor or not focusedEditor:HasFocus() or not IsMouseButtonDown then self:SetScript("OnUpdate", nil); return end
    local leftDown, rightDown = IsMouseButtonDown("LeftButton"), IsMouseButtonDown("RightButton")
    local outside = (leftDown and not focusedEditor.lsLeftMouseDown) or (rightDown and not focusedEditor.lsRightMouseDown)
    focusedEditor.lsLeftMouseDown, focusedEditor.lsRightMouseDown = leftDown, rightDown
    if outside and (not MouseIsOver or not MouseIsOver(focusedEditor)) then focusedEditor:ClearFocus() end
end

local function edit(parent, x, y, width, text, onSave, options)
    options = options or {}
    local e = CreateFrame("EditBox", nil, parent); e:SetPoint("TOPLEFT", x, y); e:SetSize(width, 26); e:SetAutoFocus(false); e:SetText(text or "")
    e:SetFontObject(ChatFontNormal); e:SetTextInsets(8, 8, 0, 0)
    e:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 8, edgeSize = 8, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    e:SetBackdropColor(0.015, 0.02, 0.025, 0.92); e:SetBackdropBorderColor(0.35, 0.4, 0.42, 1)
    e:SetScript("OnEditFocusGained", function(self)
        focusedEditor = self; editorFocusWatcher:SetScript("OnUpdate", watchFocusedEditor)
        self:SetBackdropBorderColor(0.2, 0.9, 0.55, 1)
        self.lsLeftMouseDown = IsMouseButtonDown and IsMouseButtonDown("LeftButton") or false
        self.lsRightMouseDown = IsMouseButtonDown and IsMouseButtonDown("RightButton") or false
    end)
    if options.maxLetters then
        local maximum = options.maxLetters


        e:SetMaxLetters(maximum * 4)
        local badge = CreateFrame("Frame", nil, e)
        badge:SetHeight(17); badge:SetPoint("BOTTOMRIGHT", e, "TOPRIGHT", 0, 1)
        badge:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 8, edgeSize = 7, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
        badge:SetBackdropColor(0.02, 0.02, 0.02, 0.94); badge:SetBackdropBorderColor(0.6, 0.48, 0.08, 1)
        badge:SetFrameLevel(e:GetFrameLevel() + 5)
        local badgeText = badge:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        badgeText:SetPoint("CENTER", 0, 0)
        local updating = false
        local function updateLimit(self)
            if updating then return end
            local value = self:GetText() or ""
            local length = utf8Length(value)
            if length > maximum then
                updating = true
                self:SetText(utf8Truncate(value, maximum))
                self:SetCursorPosition(#self:GetText())
                updating = false
                length = maximum
                onSave(self:GetText())
            end
            local label = length >= maximum and ("ЛИМИТ: " .. maximum .. "/" .. maximum) or (length .. "/" .. maximum)
            badgeText:SetText(label)
            badge:SetWidth(math.max(48, badgeText:GetStringWidth() + 14))
            if length >= maximum then
                badgeText:SetTextColor(1, 0.25, 0.18); badge:SetBackdropBorderColor(1, 0.2, 0.12, 1); badge:Show()
            elseif self:HasFocus() then
                badgeText:SetTextColor(1, 0.82, 0.1); badge:SetBackdropBorderColor(0.6, 0.48, 0.08, 1); badge:Show()
            else badge:Hide() end
        end
        e:SetScript("OnTextChanged", updateLimit)
        e:HookScript("OnEditFocusGained", updateLimit)
        e.limitBadge, e.UpdateLimitBadge = badge, updateLimit
        updateLimit(e)
    end
    local function save(self) onSave(self:GetText()); self:ClearFocus() end
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEnterPressed", save); e:SetScript("OnEditFocusLost", function(self)
        if focusedEditor == self then focusedEditor = nil; editorFocusWatcher:SetScript("OnUpdate", nil) end
        self:SetBackdropBorderColor(0.35, 0.4, 0.42, 1); onSave(self:GetText())
        if self.UpdateLimitBadge then self:UpdateLimitBadge() end
    end); return e
end


local function forcePageVisible(frame)
    if not frame then return end




    if frame.Show then frame:Show() end
    if frame.SetAlpha then frame:SetAlpha(1) end

    if frame.GetRegions then
        local regions = { frame:GetRegions() }
        for i = 1, #regions do
            local region = regions[i]
            if region then
                if region.Show then region:Show() end
                if region.SetAlpha then region:SetAlpha(1) end
            end
        end
    end

    if frame.GetChildren then
        local children = { frame:GetChildren() }
        for i = 1, #children do
            local child = children[i]
            if child then
                if child.Show then child:Show() end
                if child.SetAlpha then child:SetAlpha(1) end
            end
        end
    end
end

local function restoreGeneralControl(control, name)
    if not control then return end
    if control.Show then control:Show() end
    if control.SetAlpha then control:SetAlpha(1) end
    if control.Enable then control:Enable() end

    if control.GetRegions then
        local regions = { control:GetRegions() }
        for i = 1, #regions do
            local region = regions[i]
            if region then
                if region.Show then region:Show() end
                if region.SetAlpha then region:SetAlpha(1) end
            end
        end
    end

    local text = name and _G[name .. "Text"]
    if text then
        text:Show()
        text:SetAlpha(1)
        if text.SetTextColor then text:SetTextColor(1, 1, 1, 1) end
    end
end

local function restoreGeneralSlider(sliderFrame, name)
    restoreGeneralControl(sliderFrame, name)
    if not sliderFrame then return end

    local label = _G[name .. "Text"]
    if label then label:SetTextColor(1, 0.82, 0.05, 1); label:SetAlpha(1); label:Show() end

    local lowLabel = _G[name .. "Low"]
    local highLabel = _G[name .. "High"]
    if lowLabel then lowLabel:SetTextColor(1, 1, 1, 1); lowLabel:SetAlpha(1); lowLabel:Show() end
    if highLabel then highLabel:SetTextColor(1, 1, 1, 1); highLabel:SetAlpha(1); highLabel:Show() end

    if sliderFrame.GetThumbTexture then
        local thumb = sliderFrame:GetThumbTexture()
        if thumb then
            thumb:Show()
            if thumb.SetAlpha then thumb:SetAlpha(1) end
            if thumb.SetVertexColor then thumb:SetVertexColor(1, 0.82, 0.05, 1) end
        end
    end
end

DLUI.general = makePage("GENERAL")
DLUI.general:SetFrameStrata("DIALOG")
DLUI.general:SetFrameLevel(1000)
DLUI.general:ClearAllPoints()
DLUI.general:SetPoint("TOPLEFT", content, "TOPLEFT", 28, -12)
DLUI.general:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -28, 12)
DLUI.generalBackdrop = DLUI.general:CreateTexture(nil, "BACKGROUND")
DLUI.generalBackdrop:SetAllPoints(DLUI.general)
DLUI.generalBackdrop:SetTexture("Interface\\Buttons\\WHITE8X8")
DLUI.generalBackdrop:SetVertexColor(0.008, 0.006, 0.004, 0.90)
pageTitle(DLUI.general, "Основные параметры", "Главные параметры DamageLife, места подсчёта и быстрые действия.")
DLUI.general.lsTitle:SetDrawLayer("OVERLAY")
DLUI.general.lsNote:SetDrawLayer("OVERLAY")
DLUI.generalEnabled = check(DLUI.general, "LSGeneralEnabled", "Включить DamageLife", 6, -75, "enabled", function(enabled)
    if DamageLife.SetEnabled then DamageLife:SetEnabled(enabled) end
    if DLUI.general.SetDetailsExpanded then DLUI.general:SetDetailsExpanded(true) end
end)
DLUI.generalPreservedChildren, DLUI.generalPreservedRegions = {}, {}
for _, child in ipairs({ DLUI.general:GetChildren() }) do DLUI.generalPreservedChildren[child] = true end
for _, region in ipairs({ DLUI.general:GetRegions() }) do DLUI.generalPreservedRegions[region] = true end
DLUI.generalFilterTitle = DLUI.general:CreateFontString(nil, "ARTWORK", "GameFontNormal")
DLUI.generalFilterTitle:SetPoint("TOPLEFT", 390, -78); DLUI.generalFilterTitle:SetText("Где считать боевые события")
DLUI.generalFilterDefs = {
    { "allowWorld", "Открытый мир" },
    { "allowBattlegrounds", "Поля боя" },
    { "allowArenas", "Арены" },
    { "allowDungeons", "Подземелья" },
    { "allowRaids", "Рейды" },
}
DLUI.generalFilterChecks = {}
for i, definition in ipairs(DLUI.generalFilterDefs) do
    DLUI.generalFilterChecks[definition[1]] = check(DLUI.general, "LSGeneralFilter" .. i, definition[2], 380, -105 - (i - 1) * 34, definition[1])
end
DLUI.low = slider(DLUI.general, "LSLowHealth", "Порог начала боевого события", 20, -175, 330, 1, 30, 1, "lowPercent")
DLUI.safe = slider(DLUI.general, "LSSafeHealth", "Безопасный порог", 20, -245, 330, 31, 100, 1, "safePercent")
DLUI.windowTime = slider(DLUI.general, "LSRescueWindow", "Окно события, сек.", 20, -315, 330, 3, 30, 1, "rescueWindow")
DLUI.generalStats = DLUI.general:CreateFontString(nil, "ARTWORK", "GameFontHighlight"); DLUI.generalStats:SetPoint("TOPLEFT", 6, -365)
DLUI.test = CreateFrame("Button", nil, DLUI.general, "UIPanelButtonTemplate"); DLUI.test:SetSize(165, 26); DLUI.test:SetPoint("TOPLEFT", 6, -405); DLUI.test:SetText("Проверить анонс"); DLUI.test:SetScript("OnClick", function() if DamageLife and DamageLife.PreviewPhrase then DamageLife:PreviewPhrase(1) else SlashCmdList.DAMAGELIFE("test") end end)
DLUI.reset = CreateFrame("Button", nil, DLUI.general, "UIPanelButtonTemplate"); DLUI.reset:SetSize(175, 26); DLUI.reset:SetPoint("LEFT", DLUI.test, "RIGHT", 10, 0); DLUI.reset:SetText("Сбросить статистику"); DLUI.reset:SetScript("OnClick", function() DamageLife:ResetStats() end)



function DLUI.hideLegacyGeneralOverlay()
    local legacy = _G.DamageLifeGeneralIndependentControls
    if legacy then legacy:Hide() end
end

DLUI.general.detailObjects = {}
for _, child in ipairs({ DLUI.general:GetChildren() }) do if not DLUI.generalPreservedChildren[child] then table.insert(DLUI.general.detailObjects, child) end end
for _, region in ipairs({ DLUI.general:GetRegions() }) do if not DLUI.generalPreservedRegions[region] then table.insert(DLUI.general.detailObjects, region) end end
function DLUI.general:SetDetailsExpanded(expanded)



    for _, object in ipairs(self.detailObjects) do object:Show() end
    if self.lsTitle then self.lsTitle:Show() end
    if self.lsNote then self.lsNote:Show() end
end
refreshers.GENERAL = function()
    DLUI.general:Show()
    DLUI.generalEnabled:Show()
    DLUI.low:Show(); DLUI.safe:Show(); DLUI.windowTime:Show(); DLUI.generalStats:Show(); DLUI.test:Show(); DLUI.reset:Show()
    if DLUI.general.lsTitle then DLUI.general.lsTitle:Show() end
    if DLUI.general.lsNote then DLUI.general.lsNote:Show() end
    DLUI.generalEnabled:SetChecked(DamageLifeDB.enabled and true or false)
    DLUI.low:SetValue(DamageLifeDB.lowPercent or 5)
    DLUI.safe:SetValue(DamageLifeDB.safePercent or 50)
    DLUI.windowTime:SetValue(DamageLifeDB.rescueWindow or 12)
    for key, filterCheck in pairs(DLUI.generalFilterChecks) do
        filterCheck:Show()
        filterCheck:SetChecked(DamageLifeDB[key] and true or false)
    end
    DLUI.generalFilterTitle:Show()
    DLUI.generalStats:SetText("Всего боевых событий: " .. (DamageLifeDB.stats.totalDamageEvents or 0) .. "    Применений способностей: " .. (DamageLifeDB.stats.abilityCasts or 0) .. "    Рекорд серии: " .. (DamageLifeDB.stats.bestStreak or 0))
    DLUI.general:SetDetailsExpanded(true)
    forcePageVisible(DLUI.general)
    DLUI.hideLegacyGeneralOverlay()
    for _, object in ipairs(DLUI.general.detailObjects or {}) do
        forcePageVisible(object)
    end

    restoreGeneralControl(DLUI.generalEnabled, "LSGeneralEnabled")
    restoreGeneralSlider(DLUI.low, "LSLowHealth")
    restoreGeneralSlider(DLUI.safe, "LSSafeHealth")
    restoreGeneralSlider(DLUI.windowTime, "LSRescueWindow")

    for i, definition in ipairs(DLUI.generalFilterDefs) do
        restoreGeneralControl(DLUI.generalFilterChecks[definition[1]], "LSGeneralFilter" .. i)
    end

    if DLUI.generalFilterTitle then
        DLUI.generalFilterTitle:Show()
        DLUI.generalFilterTitle:SetAlpha(1)
        DLUI.generalFilterTitle:SetTextColor(1, 0.82, 0.05, 1)
    end

    if DLUI.test then
        DLUI.test:Show(); DLUI.test:SetAlpha(1); DLUI.test:Enable()
        if DLUI.test.GetFontString and DLUI.test:GetFontString() then DLUI.test:GetFontString():SetTextColor(1,1,1,1) end
    end
    if DLUI.reset then
        DLUI.reset:Show(); DLUI.reset:SetAlpha(1); DLUI.reset:Enable()
        if DLUI.reset.GetFontString and DLUI.reset:GetFontString() then DLUI.reset:GetFontString():SetTextColor(1,1,1,1) end
    end
end



DLUI.targetWindowsPage = makePage("TARGET_WINDOWS")
pageTitle(DLUI.targetWindowsPage, "Окна целей", "Настройка количества, расположения и режима предпросмотра окон анализа целей.")
DLUI.targetWindowsEnabled = check(DLUI.targetWindowsPage, "DamageLifeTargetWindowsEnabled", "Показывать окна целей", 8, -78, "targetAnalysisEnabled", function(enabled)
    if DamageLifeTargetWindowManager then
        if enabled then DamageLifeTargetWindowManager:Refresh()
        else DamageLifeTargetWindowManager:HidePreview(); DamageLifeTargetWindowManager:Refresh() end
    end
end)
DLUI.targetWindowsCount = slider(DLUI.targetWindowsPage, "LSTargetWindowCount", "Количество окон целей", 20, -145, 330, 1, 5, 1, "targetWindowCount", 1, function(value)
    value = math.max(1, math.min(5, math.floor(value + 0.5)))
    DamageLifeDB.targetWindowCount = value
    if DamageLifeTargetWindowManager then DamageLifeTargetWindowManager:SetCount(value) end
end)
DLUI.targetWindowsShow = CreateFrame("Button", nil, DLUI.targetWindowsPage, "UIPanelButtonTemplate")
DLUI.targetWindowsShow:SetSize(155, 28); DLUI.targetWindowsShow:SetPoint("TOPLEFT", 20, -215); 



if not DLUI.targetWindowsSwitchTest then
    DLUI.targetWindowsSwitchTest = CreateFrame("Button", nil, DLUI.targetWindowsPage, "UIPanelButtonTemplate")
    DLUI.targetWindowsSwitchTest:SetSize(145, 26)
    DLUI.targetWindowsSwitchTest:SetPoint("TOPLEFT", 190, -215)
    DLUI.targetWindowsSwitchTest:SetText("Тест SWITCH")
    DLUI.targetWindowsSwitchTest:SetScript("OnClick", function()
        if DamageLifeTW_TestSwitchOverlay then DamageLifeTW_TestSwitchOverlay() end
    end)
    if DamageLifeTheme and DamageLifeTheme.StyleButton then DamageLifeTheme:StyleButton(DLUI.targetWindowsSwitchTest) end
end
DLUI.targetWindowsShow:SetText("Показать")
DLUI.targetWindowsShow:SetScript("OnClick", function(self)
    if not DamageLifeTargetWindowManager then return end
    if DamageLifeTargetWindowManager:IsPreview() then
        DamageLifeTargetWindowManager:HidePreview()
        self:SetText(T("SHOW_SHORT", "Показать"))
    else
        DamageLifeTargetWindowManager:ShowPreview()
        self:SetText(T("TARGET_WINDOWS_HIDE", "Скрыть"))
    end
end)
DLUI.targetWindowsReset = CreateFrame("Button", nil, DLUI.targetWindowsPage, "UIPanelButtonTemplate")
DLUI.targetWindowsReset:SetSize(190, 28); DLUI.targetWindowsReset:SetPoint("TOPLEFT", 350, -215); DLUI.targetWindowsReset:SetText("Сбросить положения")
DLUI.targetWindowsReset:SetScript("OnClick", function()
    if DamageLifeTargetWindowManager then DamageLifeTargetWindowManager:ResetPositions(); DamageLifeTargetWindowManager:Refresh() end
end)
DLUI.targetIconMode = check(DLUI.targetWindowsPage,"DamageLifeTargetIconMode","Компактные значки способностей",20,-300,"targetWindowIconMode",function()
    if DamageLifeTargetWindowManager then DamageLifeTargetWindowManager:Refresh() end
end)
DLUI.targetNotifTitle = DLUI.targetWindowsPage:CreateFontString(nil, "ARTWORK", "GameFontNormal")
DLUI.targetNotifTitle:SetPoint("TOPLEFT", 20, -350); DLUI.targetNotifTitle:SetText("Уведомления целей")
DLUI.targetNotifChecks = {}
DLUI.targetNotifDefs = {
    { key="enabled", label="Включить уведомления" },
    { key="vulnerable", label="Цель стала уязвимой" },
    { key="lastDefense", label="Последняя защита закончилась" },
    { key="defenseRegained", label="Цель снова получила защиту" },
    { key="execute", label="EXECUTE WINDOW" },
    { key="priority", label="Цель стала приоритетной / SWITCH" },
    { key="lowHP", label="Низкий HP" },
    { key="chat", label="Дублировать уведомления в чат" },
    { key="sound", label=T("TARGET_NOTIF_SOUND", "Звук уведомлений") },
}
for i, def in ipairs(DLUI.targetNotifDefs) do
    local col = (i-1) % 2; local row = math.floor((i-1)/2)
    local cb = check(DLUI.targetWindowsPage, "LSTargetNotif"..i, def.label, 20 + col*285, -375 - row*32, "targetNotifications."..def.key)
    local label = _G[cb:GetName() .. "Text"]
    label:SetWidth(250); label:SetWordWrap(true); label:SetJustifyH("LEFT")
    cb:SetScript("OnClick", function(self)
        DamageLifeDB.targetNotifications = DamageLifeDB.targetNotifications or {}
        DamageLifeDB.targetNotifications[def.key] = self:GetChecked() and true or false
    end)
    DLUI.targetNotifChecks[def.key] = cb
end
DLUI.targetNotifExecute = slider(DLUI.targetWindowsPage, "LSTargetExecutePct", "Порог EXECUTE, % HP", 20, -545, 250, 5, 50, 5, "targetExecutePercent", 1, function(value)
    DamageLifeDB.targetNotifications = DamageLifeDB.targetNotifications or {}
    DamageLifeDB.targetNotifications.executePercent = value
end)
DLUI.targetWindowsHint = DLUI.targetWindowsPage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.targetWindowsHint:SetPoint("TOPLEFT", 20, -248); DLUI.targetWindowsHint:SetWidth(620); DLUI.targetWindowsHint:SetHeight(42); DLUI.targetWindowsHint:SetJustifyH("LEFT"); DLUI.targetWindowsHint:SetJustifyV("TOP")
DLUI.targetWindowsHint:SetText("«Показать» — предпросмотр 1–5 окон. «Тест SWITCH» — текст и звук. Закрепление и размер настраиваются ниже; для перемещения снимите закрепление.")
DLUI.targetWindowsLocked = check(DLUI.targetWindowsPage, "DLTargetWindowsLocked", "Закрепить окна целей", 20, -605, "targetWindowLocked", function(value)
    if DamageLifeTargetWindowManager then DamageLifeTargetWindowManager:SetLayout(value) end
end)
DLUI.switchLocked = check(DLUI.targetWindowsPage, "DLSwitchLocked", "Закрепить текст SWITCH", 340, -605, "switchOverlayLocked", function(value)
    if DamageLifeTW_SetSwitchLayout then DamageLifeTW_SetSwitchLayout(value) end
end)
DLUI.targetWindowsScale = slider(DLUI.targetWindowsPage, "DLTargetWindowsScale", "Масштаб окон и текста, %", 20, -670, 260, 60, 150, 5, "targetWindowScale", 100, function(value)
    if DamageLifeTargetWindowManager then DamageLifeTargetWindowManager:SetLayout(nil, value) end
end)
DLUI.switchFontSize = slider(DLUI.targetWindowsPage, "DLSwitchFontSize", "Размер шрифта SWITCH", 340, -670, 260, 12, 36, 1, "switchOverlayFontSize", 1, function(value)
    if DamageLifeTW_SetSwitchLayout then DamageLifeTW_SetSwitchLayout(nil, value) end
end)
DLUI.targetLayoutHint = DLUI.targetWindowsPage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.targetLayoutHint:SetPoint("TOPLEFT", 20, -712); DLUI.targetLayoutHint:SetWidth(620); DLUI.targetLayoutHint:SetJustifyH("LEFT")
DLUI.targetLayoutHint:SetText("Снимите закрепление и перетащите нужное окно левой кнопкой мыши. Для карточек нажмите «Показать». Положение и размер сохраняются после выхода из игры.")
refreshers.TARGET_WINDOWS = function()
    DLUI.targetIconMode:SetChecked(DamageLifeDB.targetWindowIconMode ~= false)
    DLUI.targetWindowsLocked:SetChecked(DamageLifeDB.targetWindowLocked == true)
    DLUI.switchLocked:SetChecked(DamageLifeDB.switchOverlayLocked ~= false)
    DLUI.targetWindowsScale:SetValue((DamageLifeDB.targetWindowScale or 0.9) * 100)
    DLUI.switchFontSize:SetValue(DamageLifeDB.switchOverlayFontSize or 18)
    DLUI.targetWindowsEnabled:SetChecked(DamageLifeDB.targetAnalysisEnabled ~= false)
    DLUI.targetWindowsCount:SetValue(DamageLifeDB.targetWindowCount or 1)




    DamageLifeDB.targetNotifications = DamageLifeDB.targetNotifications or {}
    local tn = DamageLifeDB.targetNotifications
    local defaults = {
        enabled = true,
        vulnerable = true,
        lastDefense = true,
        defenseRegained = true,
        execute = true,
        priority = true,
        lowHP = false,
        chat = false,
        sound = true,
    }
    for key, cb in pairs(DLUI.targetNotifChecks) do
        local value = tn[key]
        if value == nil then value = defaults[key] end
        cb:SetChecked(value == true)
    end
    DLUI.targetNotifExecute:SetValue(tonumber(tn.executePercent) or 20)

    DLUI.targetWindowsShow:SetText(DamageLifeTargetWindowManager and DamageLifeTargetWindowManager:IsPreview() and "Скрыть" or T("SHOW_SHORT", "Показать"))
end


DLUI.eventsPage = makePage("EVENTS", true); DLUI.eventsPage:SetHeight(580); pageTitle(DLUI.eventsPage, "Боевые события", "Четыре типа ключевых DPS-событий используют единый шаблон уведомлений и отдельное визуальное оформление.")
DLUI.eventsHint = DLUI.eventsPage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.eventsHint:SetPoint("TOPLEFT", 8, -78); DLUI.eventsHint:SetWidth(660); DLUI.eventsHint:SetJustifyH("LEFT")
DLUI.eventsHint:SetText("Отключённая категория не создаёт собственных уведомлений, но обычный учёт урона и статистика продолжают работать.")
DLUI.eventCategoryDefs = {
    { key = "critical", label = "Критический удар", color = {1, 0.12, 0.08}, note = "Критические попадания и критический DPS-событийный акцент." },
    { key = "burst", label = "Бурст", color = {1, 0.48, 0.08}, note = "Мощные усиления и способности для резкого давления." },
    { key = "execute", label = "Добивание", color = {1, 0.78, 0.08}, note = "Способности и события, предназначенные для завершения цели." },
    { key = "control", label = "Контроль", color = {0.35, 0.65, 1}, note = "Контролирующие способности, которые создают окно для давления." },
}
DLUI.eventCategoryChecks, DLUI.eventCategoryNotes, DLUI.eventSoundChecks = {}, {}, {}
for index, definition in ipairs(DLUI.eventCategoryDefs) do
    local y = -122 - (index - 1) * 78
    DLUI.eventCategoryChecks[definition.key] = check(DLUI.eventsPage, "LSEventCategory" .. index, definition.label, 20, y, "combatCategories." .. definition.key)
    DLUI.eventSoundChecks[definition.key] = check(DLUI.eventsPage, "LSEventSound" .. index, "Звук", 360, y, "combatSoundEnabled." .. string.upper(definition.key))
    DLUI.eventSoundChecks[definition.key]:SetScript("OnClick", function(self)
        DamageLifeDB.combatSoundEnabled = DamageLifeDB.combatSoundEnabled or {}
        DamageLifeDB.combatSoundEnabled[string.upper(definition.key)] = self:GetChecked() and true or false
    end)

    DLUI.eventCategoryChecks[definition.key]:SetScript("OnClick", function(self)
        DamageLifeDB.combatCategories = DamageLifeDB.combatCategories or {}
        DamageLifeDB.combatCategories[definition.key] = self:GetChecked() and true or false
    end)
    local text = _G[DLUI.eventCategoryChecks[definition.key]:GetName() .. "Text"]
    if text then text:SetTextColor(definition.color[1], definition.color[2], definition.color[3]) end
    DLUI.eventCategoryNotes[definition.key] = DLUI.eventsPage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    DLUI.eventCategoryNotes[definition.key]:SetPoint("TOPLEFT", 48, y - 30); DLUI.eventCategoryNotes[definition.key]:SetWidth(600); DLUI.eventCategoryNotes[definition.key]:SetText(definition.note)
end
DLUI.eventsStats = DLUI.eventsPage:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
DLUI.eventsStats:SetPoint("TOPLEFT", 20, -450); DLUI.eventsStats:SetWidth(620); DLUI.eventsStats:SetJustifyH("LEFT")
DLUI.eventsReset = CreateFrame("Button", nil, DLUI.eventsPage, "UIPanelButtonTemplate")
DLUI.eventsReset:SetSize(190, 27); DLUI.eventsReset:SetPoint("TOPLEFT", 20, -525); DLUI.eventsReset:SetText("Сбросить статистику")
DLUI.eventsReset:SetScript("OnClick", function() if DamageLife and DamageLife.ResetStats then DamageLife:ResetStats() end end)
refreshers.EVENTS = function()
    DamageLifeDB.combatCategories = DamageLifeDB.combatCategories or { critical = true, burst = true, execute = true, control = true }
    DamageLifeDB.combatSoundEnabled = DamageLifeDB.combatSoundEnabled or { CRITICAL = true, BURST = true, EXECUTE = true, CONTROL = true }
    for key, control in pairs(DLUI.eventCategoryChecks) do control:SetChecked(DamageLifeDB.combatCategories[key] ~= false) end
    for key, control in pairs(DLUI.eventSoundChecks) do control:SetChecked(DamageLifeDB.combatSoundEnabled[string.upper(key)] ~= false) end
    local c = DamageLifeDB.stats and DamageLifeDB.stats.categoryEvents or {}
    DLUI.eventsStats:SetText("Критические: " .. (c.CRITICAL or 0) .. "    Бурст: " .. (c.BURST or 0) .. "\nДобивания: " .. (c.EXECUTE or 0) .. "    Контроль: " .. (c.CONTROL or 0) .. "\nУбийства: " .. (DamageLifeDB.stats.kills or 0) .. "    Рекорд серии: " .. (DamageLifeDB.stats.bestStreak or 0))
end


DLUI.series = makePage("SERIES"); pageTitle(DLUI.series, "Серии", "Время серии и названия пятнадцати ступеней.")
DLUI.streakWindow = slider(DLUI.series, "LSStreakWindow", "Время серии, сек.", 20, -90, 280, 5, 60, 1, "streakWindow")
DLUI.streakResetInfo = DLUI.series:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.streakResetInfo:SetPoint("TOPLEFT", 335, -76); DLUI.streakResetInfo:SetWidth(300); DLUI.streakResetInfo:SetJustifyH("LEFT")
DLUI.streakResetInfo:SetText("Серия: ваши подтверждённые убийства в выбранном интервале. Сброс — смерть, истечение интервала или выход с БГ/арены.")
DLUI.streakEdits = {}
for i = 1, 15 do
    local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
    local label = DLUI.series:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"); label:SetPoint("TOPLEFT", 8 + col * 295, -155 - row * 43); label:SetText(i .. ".")
    local index = i; DLUI.streakEdits[i] = edit(DLUI.series, 32 + col * 295, -145 - row * 43, 245, "", function(value) DamageLifeDB.streakNames[index] = value end)
end
refreshers.SERIES = function() DLUI.streakWindow:SetValue(DamageLifeDB.streakWindow); for i, e in ipairs(DLUI.streakEdits) do if not e:HasFocus() then e:SetText(DamageLifeDB.streakNames[i] or "") end end end


DLUI.announce = makePage("ANNOUNCE"); pageTitle(DLUI.announce, "Анонсы и эмоции", "Боевые DPS-фразы: давление, бурст, пробитие защиты, контроль, добивание и крит. {target} — цель, {spell} — способность.")
DLUI.emoteOn = check(DLUI.announce, "LSEmoteOn", "Отправлять эмоции на ключевые DPS-события", 6, -92, "emoteEnabled")
DLUI.groupOnly = check(DLUI.announce, "LSGroupOnly", "Эмоции только в группе, рейде, БГ или арене", 300, -92, "groupEmotesOnly")
_G.LSEmoteOnText:SetWidth(250); _G.LSEmoteOnText:SetWordWrap(true)
_G.LSGroupOnlyText:SetWidth(290); _G.LSGroupOnlyText:SetWordWrap(true)
DLUI.emoteCd = slider(DLUI.announce, "LSEmoteCD", "Задержка эмоций", 20, -145, 250, 0, 30, 1, "emoteCooldown")
DLUI.targetCd = slider(DLUI.announce, "LSTargetCD", "Повтор одной цели", 350, -145, 250, 0, 60, 1, "targetCooldown")
DLUI.announceMechanics = DLUI.announce:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.announceMechanics:SetPoint("TOPLEFT", 20, -181); DLUI.announceMechanics:SetWidth(640); DLUI.announceMechanics:SetHeight(32); DLUI.announceMechanics:SetJustifyH("LEFT"); DLUI.announceMechanics:SetJustifyV("TOP")
DLUI.announceMechanics:SetText("Эти фразы не относятся к лечению или спасению. Они вызываются только боевыми DPS-событиями. Повтор одной цели ограничивается таймером.")
DLUI.phraseChecks, DLUI.phraseEdits, DLUI.phrasePreviews = {}, {}, {}
for i = 1, 8 do
    local index = i; local y = -214 - (i - 1) * 39
    DLUI.phraseChecks[i] = check(DLUI.announce, "LSPhraseCheck" .. i, "", 6, y + 9, "phraseEnabled")
    DLUI.phraseChecks[i]:SetScript("OnClick", function(self) DamageLifeDB.phraseEnabled[index] = self:GetChecked() and true or false end)
    DLUI.phraseEdits[i] = edit(DLUI.announce, 40, y + 9, 470, "", function(value) DamageLifeDB.phrases[index] = value end, { maxLetters = 100 })
    local preview = CreateFrame("Button", nil, DLUI.announce, "UIPanelButtonTemplate"); preview:SetSize(72, 22); preview:SetPoint("TOPLEFT", 520, y + 9); preview:SetText("Пример"); preview:SetScript("OnClick", function() DamageLife:PreviewPhrase(index) end)
    DLUI.phrasePreviews[i] = preview
end
refreshers.ANNOUNCE = function()
    DLUI.emoteOn:SetChecked(DamageLifeDB.emoteEnabled); DLUI.groupOnly:SetChecked(DamageLifeDB.groupEmotesOnly); DLUI.emoteCd:SetValue(DamageLifeDB.emoteCooldown); DLUI.targetCd:SetValue(DamageLifeDB.targetCooldown)
    for i = 1, 8 do DLUI.phraseChecks[i]:SetChecked(DamageLifeDB.phraseEnabled[i]); if not DLUI.phraseEdits[i]:HasFocus() then DLUI.phraseEdits[i]:SetText(DamageLifeDB.phrases[i] or "") end end
end


DLUI.display = makePage("DISPLAY"); pageTitle(DLUI.display, "Боевые события", "Плашку боевого события можно показывать, перемещать и масштабировать.")
DLUI.screenOn = check(DLUI.display, "LSScreenOn", "Экранное уведомление", 6, -75, "screenEnabled")
DLUI.localChat = check(DLUI.display, "LSLocalChat", "Локальная запись в чат", 6, -108, "localChatEnabled")
DLUI.widgetLock = CreateFrame("Button", nil, DLUI.display, "UIPanelButtonTemplate")
DLUI.widgetLock:SetSize(135, 27); DLUI.widgetLock:SetPoint("TOPLEFT", 445, -75)
DLUI.widgetLock:SetScript("OnClick", function(self)
    DamageLife:SetWidgetLocked(not DamageLifeDB.widgetLocked)
    self:SetText(DamageLifeDB.widgetLocked and T("UNLOCK_SHORT", "Открепить") or T("LOCK_SHORT", "Закрепить"))
    if syncLayoutToggle then syncLayoutToggle() end
end)
DLUI.resetPosition = CreateFrame("Button", nil, DLUI.display, "UIPanelButtonTemplate")
DLUI.resetPosition:SetSize(280, 27); DLUI.resetPosition:SetPoint("TOPLEFT", 300, -110); DLUI.resetPosition:SetText("Сбросить положение")
DLUI.resetPosition:SetScript("OnClick", function()
    DamageLife:ResetWidgetPosition()
    if DLUI.scale then DLUI.scale:SetValue(60) end
end)
DLUI.moveHint = DLUI.display:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.moveHint:SetPoint("TOPLEFT", 300, -145); DLUI.moveHint:SetWidth(280); DLUI.moveHint:SetJustifyH("LEFT")
DLUI.moveHint:SetText("Открепите плашку, перетащите её мышью и закрепите в новом месте.")
DLUI.scale = slider(DLUI.display, "LSWidgetScale", "Масштаб", 20, -240, 280, 50, 150, 5, "widgetScale", 100, function() DamageLife:RefreshWidget() end)
DLUI.previewWidget = CreateFrame("Button", nil, DLUI.display, "UIPanelButtonTemplate"); DLUI.previewWidget:SetSize(135, 27); DLUI.previewWidget:SetPoint("TOPLEFT", 300, -75); DLUI.previewWidget:SetText("Показать"); DLUI.previewWidget:SetScript("OnClick", function() if DamageLife and DamageLife.SetWidgetLocked then DamageLife:SetWidgetLocked(false) end end)

refreshers.DISPLAY = function()
    DLUI.screenOn:SetChecked(DamageLifeDB.screenEnabled); DLUI.localChat:SetChecked(DamageLifeDB.localChatEnabled)
    DLUI.widgetLock:SetText(DamageLifeDB.widgetLocked and T("UNLOCK_SHORT", "Открепить") or T("LOCK_SHORT", "Закрепить"))
    DLUI.scale:SetValue(DamageLifeDB.widgetScale * 100)
end


DLUI.voicePage = makePage("VOICE", true); DLUI.voicePage:SetHeight(560)
pageTitle(DLUI.voicePage, "Звуки уведомлений", "Один мужской голосовой пакет DamageLife. Женский и эмоциональный профили удалены из релизной версии.")

DLUI.voiceMaster = check(DLUI.voicePage, "DLVoiceMaster", "Голосовые уведомления", 20, -86, "voiceNotifications.enabled", function(enabled)
    DamageLifeDB.voiceNotifications = DamageLifeDB.voiceNotifications or {}
    DamageLifeDB.voiceNotifications.enabled = enabled and true or false
    if DamageLifeAbilitySounds then DamageLifeAbilitySounds:SetVoiceEnabled(enabled) end
end)

DLUI.switchVoiceCheck = check(DLUI.voicePage, "DLSwitchVoice", "Голос для SWITCH", 270, -86, "voiceNotifications.switch", function(enabled)
    DamageLifeDB.voiceNotifications = DamageLifeDB.voiceNotifications or {}
    DamageLifeDB.voiceNotifications.switch = enabled and true or false
    if DamageLifeAbilitySounds then DamageLifeAbilitySounds:SetSwitchVoiceEnabled(enabled) end
    if DLUI.voiceRows then
        for _, row in ipairs(DLUI.voiceRows) do if row.sound == "SWITCH" and row.check then row.check:SetChecked(enabled) end end
    end
end)

DLUI.voiceModeTitle = DLUI.voicePage:CreateFontString(nil, "ARTWORK", "GameFontNormal")
DLUI.voiceModeTitle:SetPoint("TOPLEFT", 20, -120)
DLUI.voiceModeTitle:SetText("Способ уведомлений")

DLUI.voiceModeGong = check(DLUI.voicePage, "DLVoiceModeGong", "Гонги", 20, -145, nil, function(enabled)
    if not enabled then
        if DLUI.voiceModeGong then DLUI.voiceModeGong:SetChecked(true) end
        return
    end
    if DLUI.voiceModeVoice then DLUI.voiceModeVoice:SetChecked(false) end
    DamageLifeDB.notificationSoundMode = "GONG"
    DamageLifeDB.voiceNotifications = DamageLifeDB.voiceNotifications or {}
    DamageLifeDB.voiceNotifications.notificationMode = "GONG"
    if DamageLifeAbilitySounds then DamageLifeAbilitySounds:SetNotificationMode("GONG") end
end)

DLUI.voiceModeVoice = check(DLUI.voicePage, "DLVoiceModeVoice", "Голосовые уведомления", 160, -145, nil, function(enabled)
    if not enabled then
        if DLUI.voiceModeVoice then DLUI.voiceModeVoice:SetChecked(true) end
        return
    end
    if DLUI.voiceModeGong then DLUI.voiceModeGong:SetChecked(false) end
    DamageLifeDB.notificationSoundMode = "VOICE"
    DamageLifeDB.voiceNotifications = DamageLifeDB.voiceNotifications or {}
    DamageLifeDB.voiceNotifications.notificationMode = "VOICE"
    DamageLifeDB.voiceNotifications.enabled = true
    if DLUI.voiceMaster then DLUI.voiceMaster:SetChecked(true) end
    if DamageLifeAbilitySounds then
        DamageLifeAbilitySounds:SetNotificationMode("VOICE")
        DamageLifeAbilitySounds:SetVoiceEnabled(true)
    end
end)

DLUI.voiceModeInfo = DLUI.voicePage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.voiceModeInfo:SetPoint("TOPLEFT", 20, -170)
DLUI.voiceModeInfo:SetWidth(650)
DLUI.voiceModeInfo:SetJustifyH("LEFT")
DLUI.voiceModeInfo:SetText("Выберите один режим: Гонги или голос. Голос использует мужской пакет DamageLife и работает отдельно от обычных звуков интерфейса.")

DLUI.voiceInfo = DLUI.voicePage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.voiceInfo:SetPoint("TOPLEFT", 20, -192); DLUI.voiceInfo:SetWidth(650); DLUI.voiceInfo:SetJustifyH("LEFT")
DLUI.voiceInfo:SetText("Голосовые файлы включены в аддон. Кнопки «Тест» позволяют проверить каждую запись независимо от выбранного режима.")

DLUI.voiceRows = {
    { key="voiceRescueEnabled", label="Критический удар", sound="CRITICAL" },
    { key="voiceHymnOfHopeEnabled", label="Бурст", sound="BURST" },
    { key="voiceDivineHymnEnabled", label="Добивание", sound="EXECUTE" },
    { key="voiceAllyDeathEnabled", label="Контроль", sound="CONTROL" },
    { key="voiceVulnerableEnabled", label="Цель уязвима", sound="VULNERABLE" },
    { key="voiceLastDefenseEnabled", label="Защита закончилась", sound="LAST_DEFENSE" },
    { key="voiceDefenseRegainedEnabled", label="Защита восстановлена", sound="DEFENSE_REGAINED" },
    { key="switchVoiceEnabled", label="Переключение на цель", sound="SWITCH" },
}
for index, row in ipairs(DLUI.voiceRows) do
    local col = (index - 1) % 2
    local line = math.floor((index - 1) / 2)
    local x = 20 + col * 320
    local y = -222 - line * 52
    row.check = check(DLUI.voicePage, "DLVoiceEvent" .. index, row.label, x, y, nil, function(enabled)
        if row.key == "switchVoiceEnabled" then
            DamageLifeDB.voiceNotifications = DamageLifeDB.voiceNotifications or {}
            DamageLifeDB.voiceNotifications.switch = enabled and true or false
            if DamageLifeAbilitySounds then DamageLifeAbilitySounds:SetSwitchVoiceEnabled(enabled) end
            if DLUI.switchVoiceCheck then DLUI.switchVoiceCheck:SetChecked(enabled) end
        else
            DamageLifeDB[row.key] = enabled and true or false
        end
    end)
    local rowText = _G[row.check:GetName() .. "Text"]
    if rowText then
        rowText:SetWidth(158)
        rowText:SetJustifyH("LEFT")
    end
    row.preview = CreateFrame("Button", nil, DLUI.voicePage, "UIPanelButtonTemplate")
    row.preview:SetSize(92, 23); row.preview:SetPoint("TOPLEFT", x + 178, y + 1); row.preview:SetText("Тест")
    local soundKey = row.sound
    row.preview:SetScript("OnClick", function()
        if DamageLifeAbilitySounds then DamageLifeAbilitySounds:PreviewVoice(soundKey) end
    end)
end

DLUI.voicePackLabel = DLUI.voicePage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.voicePackLabel:SetPoint("TOPLEFT", 20, -430); DLUI.voicePackLabel:SetWidth(650); DLUI.voicePackLabel:SetJustifyH("LEFT")
DLUI.voicePackLabel:SetText("Голосовой пакет: МУЖСКОЙ • 8 OGG • фиксированный для релиза")

DLUI.voiceTestSwitch = CreateFrame("Button", nil, DLUI.voicePage, "UIPanelButtonTemplate")
DLUI.voiceTestSwitch:SetSize(170, 27); DLUI.voiceTestSwitch:SetPoint("TOPLEFT", 20, -465)
DLUI.voiceTestSwitch:SetText("Тест: SWITCH")
DLUI.voiceTestSwitch:SetScript("OnClick", function()
    if DamageLifeAbilitySounds then DamageLifeAbilitySounds:PreviewVoice("SWITCH") end
end)

DLUI.voiceQualityHint = DLUI.voicePage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.voiceQualityHint:SetPoint("TOPLEFT", 205, -463); DLUI.voiceQualityHint:SetWidth(430); DLUI.voiceQualityHint:SetJustifyH("LEFT")
DLUI.voiceQualityHint:SetText("Для целей вне текущего target имя показывается текстом на экране, чтобы игрок всегда понимал, о ком уведомление.")

refreshers.VOICE = function()
    for _, row in ipairs(DLUI.voiceRows) do
        local value = DamageLifeDB[row.key]
        if row.key == "switchVoiceEnabled" then
            DamageLifeDB.voiceNotifications = DamageLifeDB.voiceNotifications or {}
            value = DamageLifeDB.voiceNotifications.switch ~= false
        end
        row.check:SetChecked(value ~= false)
    end
    DamageLifeDB.voiceNotifications = DamageLifeDB.voiceNotifications or {}
    DLUI.voiceMaster:SetChecked(DamageLifeDB.voiceNotifications.enabled ~= false)
    DLUI.switchVoiceCheck:SetChecked(DamageLifeDB.voiceNotifications.switch ~= false)

    local mode = DamageLifeDB.notificationSoundMode or (DamageLifeDB.voiceNotifications and DamageLifeDB.voiceNotifications.notificationMode)
    if mode ~= "VOICE" and mode ~= "GONG" then mode = "VOICE" end
    DamageLifeDB.notificationSoundMode = mode
    DamageLifeDB.voiceNotifications = DamageLifeDB.voiceNotifications or {}
    DamageLifeDB.voiceNotifications.notificationMode = mode
    DLUI.voiceModeGong:SetChecked(mode == "GONG")
    DLUI.voiceModeVoice:SetChecked(mode == "VOICE")
    DLUI.voicePackLabel:SetText("Голосовой пакет: МУЖСКОЙ • 8 OGG • доступен при выборе режима «Голос»")
end

syncLayoutToggle = function()
    layoutToggle:SetChecked(not DamageLifeDB.widgetLocked)
end
layoutToggle:SetScript("OnClick", function(self)
    local unlocked = self:GetChecked() and true or false
    DamageLife:SetWidgetLocked(not unlocked)
    refreshers.DISPLAY()
    syncLayoutToggle()
end)

function DamageLifeSettings_RefreshStats()
    if not DamageLifeDB or not DamageLifeDB.stats then return end
    DLUI.generalStats:SetText("Всего боевых событий: " .. (DamageLifeDB.stats.totalDamageEvents or 0) .. "    Применений способностей: " .. (DamageLifeDB.stats.abilityCasts or 0) .. "    Рекорд серии: " .. (DamageLifeDB.stats.bestStreak or 0))
end


DLUI.about = makePage("ABOUT", true); DLUI.about:SetHeight(660); pageTitle(DLUI.about, "О проекте", "Информация о DamageLife, его идее и разработке.")

languageButton:SetParent(DLUI.about)
languageButton:ClearAllPoints(); languageButton:SetSize(190, 28); languageButton:SetPoint("TOPRIGHT", -8, -7)
languagePopup:SetParent(DLUI.about)
languagePopup:ClearAllPoints(); languagePopup:SetPoint("TOPRIGHT", -8, -38)
DLUI.aboutLanguageLabel = DLUI.about:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.aboutLanguageLabel:SetPoint("TOPRIGHT", languageButton, "TOPLEFT", -8, 0)
DLUI.aboutLanguageLabel:SetText("Язык интерфейса")
DLUI.aboutLanguageLabel:SetTextColor(0.72, 0.72, 0.72)
DLUI.aboutResetWindow = CreateFrame("Button", nil, DLUI.about, "UIPanelButtonTemplate")
DLUI.aboutResetWindow:SetSize(170, 24)
DLUI.aboutResetWindow:SetPoint("BOTTOMRIGHT", -8, 8)
DLUI.aboutResetWindow:SetText("Сбросить окно")
DLUI.aboutResetWindow:SetScript("OnClick", function()
    DamageLifeDB.uiWindowX, DamageLifeDB.uiWindowY = nil, nil
    DamageLifeDB.uiWindowAnchor = nil
    restoreWindowPosition()
end)
DLUI.aboutText = DLUI.about:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
DLUI.aboutText:SetPoint("TOPLEFT", 8, -86); DLUI.aboutText:SetWidth(610); DLUI.aboutText:SetHeight(450); DLUI.aboutText:SetJustifyH("LEFT"); DLUI.aboutText:SetJustifyV("TOP")
DLUI.aboutText:SetText(
    "|cfffff2b2DamageLife|r — аддон для дамагеров, который анализирует боевые ситуации, " ..
    "помогает оценивать личный вклад в урон, добивание, бурст и контроль и превращает ключевые боевые моменты в понятные анонсы.\n\n" ..
    "|cffffcc00Автор идеи и разработка|r\n|cffff0000Vegasy (Оладушечек)|r\n\n" ..
    "|cffffcc00Тестировщики Аддона|r\n|cffffffffPandora|r\n|cffff0000Schopenhauer|r\n\n" ..
    "|cffffcc00Дата начала разработки|r\n5 августа 2026 года\n\n" ..
    "|cffffcc00Текущая версия|r\n" .. (GetAddOnMetadata("DamageLife", "Version") or "1.3.4.15") .. "\n\n" ..
    "Проект развивается через реальные боевые проверки. Главная цель — честно определять не просто общий объём урона, " ..
    "а ключевые моменты, когда действия дамагера действительно повлияли на исход боевой ситуации: бурст, добивание, контроль и давление на цель.\n\n" ..
    "|cffaaaaaaКоманда /dl открывает настройки аддона.|r"
)

DLUI.about:SetHeight(760)
DLUI.aboutContributionTitle = DLUI.about:CreateFontString(nil, "ARTWORK", "GameFontNormal")
DLUI.aboutContributionTitle:SetPoint("TOPLEFT", 8, -550)
DLUI.aboutContributionTitle:SetText("Внес вклад развития")
DLUI.aboutContributionTitle:SetTextColor(1, 0.82, 0)
DLUI.aboutContributor = DLUI.about:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
DLUI.aboutContributor:SetPoint("TOPLEFT", 8, -576)
DLUI.aboutContributor:SetText("Aelliren")
DLUI.aboutContributor:SetTextColor(1, 1, 1)
DLUI.aboutContributor:SetShadowColor(0, 0, 0, 0)
DLUI.aboutContributor:SetShadowOffset(0, 0)
DLUI.aboutDetails = DLUI.about:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
DLUI.aboutDetails:SetWidth(610); DLUI.aboutDetails:SetJustifyH("LEFT"); DLUI.aboutDetails:SetJustifyV("TOP")
function DLUI.setAboutBody(text)
    local _, last = string.find(text, "Schopenhauer|r", 1, true)
    local introduction = last and string.sub(text, 1, last) or text
    local details = last and string.gsub(string.sub(text, last + 1), "^%s+", "") or ""
    DLUI.aboutText:SetHeight(0); DLUI.aboutText:SetText(introduction)
    DLUI.aboutContributionTitle:ClearAllPoints()
    DLUI.aboutContributionTitle:SetPoint("TOPLEFT", DLUI.aboutText, "BOTTOMLEFT", 0, -12)
    DLUI.aboutContributor:ClearAllPoints()
    DLUI.aboutContributor:SetPoint("TOPLEFT", DLUI.aboutContributionTitle, "BOTTOMLEFT", 0, -4)
    DLUI.aboutDetails:ClearAllPoints()
    DLUI.aboutDetails:SetPoint("TOPLEFT", DLUI.aboutContributor, "BOTTOMLEFT", 0, -12)
    DLUI.aboutDetails:SetText(details)
    DLUI.about:SetHeight(math.max(800, 86 + DLUI.aboutText:GetStringHeight() + 12
        + DLUI.aboutContributionTitle:GetStringHeight() + 4 + DLUI.aboutContributor:GetStringHeight()
        + 12 + DLUI.aboutDetails:GetStringHeight() + 322))
end
DLUI.setAboutBody(DLUI.aboutText:GetText())


do
    local contacts = CreateFrame("Frame", nil, DLUI.about)
    contacts:SetPoint("BOTTOMLEFT", 8, 176)
    contacts:SetPoint("BOTTOMRIGHT", -8, 176)
    contacts:SetHeight(120)
    contacts:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1})
    contacts:SetBackdropColor(0.04, 0.04, 0.04, 0.95)
    contacts:SetBackdropBorderColor(0.35, 0.23, 0.10, 1)

    local heading = contacts:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    heading:SetPoint("TOPLEFT", 12, -10)
    heading:SetText("Вопросы и обратная связь")
    heading:SetTextColor(1, 0.82, 0.10)

    local hint = contacts:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", 12, -32)
    hint:SetPoint("TOPRIGHT", contacts, "TOPRIGHT", -12, -32)
    hint:SetJustifyH("LEFT")
    hint:SetText("Если возник вопрос или ошибка, напишите нам. Нажмите на ссылку и скопируйте её через Ctrl+C.")

    local function addContact(labelText, url, y)
        local label = contacts:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        label:SetPoint("TOPLEFT", 12, y - 5)
        label:SetText(labelText)

        local box = CreateFrame("EditBox", nil, contacts, "InputBoxTemplate")
        box:SetPoint("TOPLEFT", 142, y)
        box:SetPoint("TOPRIGHT", contacts, "TOPRIGHT", -14, y)
        box:SetHeight(23)
        box:SetAutoFocus(false)
        box:SetFontObject(GameFontHighlightSmall)
        box:SetTextColor(0.92, 0.77, 0.51)
        box:SetText(url)
        box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
        box:SetScript("OnEditFocusLost", function(self) self:HighlightText(0, 0) end)
        box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        box:SetScript("OnTextChanged", function(self, userInput)
            if userInput and self:GetText() ~= url then
                self:SetText(url)
                self:HighlightText()
            end
        end)
    end

    addContact("Сайт DamageLife", "https://damagelife.ru/", -55)
    addContact("Форум WoW Circle", "https://forum.wowcircle.com/showthread.php?t=1410395", -85)
end

DLUI.aboutUpdates = CreateFrame("Frame", nil, DLUI.about)
DLUI.aboutUpdates:SetPoint("BOTTOMLEFT", 8, 42)
DLUI.aboutUpdates:SetPoint("BOTTOMRIGHT", -8, 42)
DLUI.aboutUpdates:SetHeight(122)

local aboutBg = DLUI.aboutUpdates:CreateTexture(nil, "BACKGROUND")
aboutBg:SetAllPoints(); aboutBg:SetTexture("Interface\\Buttons\\WHITE8X8"); aboutBg:SetVertexColor(0.03, 0.03, 0.03, 0.94)
local aboutBorder = DLUI.aboutUpdates:CreateTexture(nil, "BORDER")
aboutBorder:SetPoint("TOPLEFT", 0, 0); aboutBorder:SetPoint("TOPRIGHT", 0, 0); aboutBorder:SetHeight(1); aboutBorder:SetTexture("Interface\\Buttons\\WHITE8X8"); aboutBorder:SetVertexColor(0.55, 0.40, 0.10, 0.85)

local auTitle = DLUI.aboutUpdates:CreateFontString(nil, "ARTWORK", "GameFontNormal")
auTitle:SetPoint("TOPLEFT", 12, -10); auTitle:SetText("GitHub / обновления")
auTitle:SetTextColor(1, 0.82, 0.10)

local auVersion = DLUI.aboutUpdates:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
auVersion:SetPoint("TOPLEFT", 12, -34); auVersion:SetWidth(265); auVersion:SetJustifyH("LEFT")

local auStatus = DLUI.aboutUpdates:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
auStatus:SetPoint("TOPLEFT", 300, -38); auStatus:SetWidth(350); auStatus:SetHeight(44); auStatus:SetJustifyH("LEFT"); auStatus:SetJustifyV("TOP")

local auURL = CreateFrame("EditBox", nil, DLUI.aboutUpdates, "InputBoxTemplate")
auURL:SetPoint("BOTTOMLEFT", 12, 13); auURL:SetSize(490, 24); auURL:SetAutoFocus(false); auURL:SetFontObject(GameFontHighlightSmall); auURL:SetTextColor(0.78, 0.78, 0.78)
auURL:SetText(_G.DamageLifeUpdateChecker and _G.DamageLifeUpdateChecker.GetReleasePage() or "")
auURL:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
auURL:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
auURL:SetScript("OnEditFocusLost", function(self) self:HighlightText(0, 0) end)
DLUI.aboutUpdates.urlBox = auURL

local auCheck = CreateFrame("Button", nil, DLUI.aboutUpdates, "UIPanelButtonTemplate")
auCheck:SetPoint("TOPRIGHT", -12, -8); auCheck:SetSize(170, 26); auCheck:SetText("Проверить игроков")
auCheck:SetScript("OnClick", function()
    local checker = _G.DamageLifeUpdateChecker
    if checker and checker.RequestPeerCheck then
        if checker.RequestPeerCheck(true) then
            auStatus:SetText("Проверка запущена. DamageLife сравнивает версии игроков и сообщит о более новой версии в чат.")
            auStatus:SetTextColor(0.85, 0.85, 0.85)
        else
            auStatus:SetText(checker.manualDeadline > (GetTime and GetTime() or 0) and "Проверка уже выполняется. Ожидаю ответы игроков." or "Нет доступного игрока или канала. Выберите союзника целью и повторите проверку.")
            auStatus:SetTextColor(1, 0.65, 0.35)
        end
    end
end)

local auOpen = CreateFrame("Button", nil, DLUI.aboutUpdates, "UIPanelButtonTemplate")
auOpen:SetPoint("BOTTOMRIGHT", -12, 12); auOpen:SetSize(142, 26); auOpen:SetText("Ссылка в чат")
auOpen:SetScript("OnClick", function()
    local url = _G.DamageLifeUpdateChecker and _G.DamageLifeUpdateChecker.GetReleasePage() or ""
    if url == "" then
        auStatus:SetText("Страница релиза GitHub не настроена.")
        auStatus:SetTextColor(1, 0.55, 0.35)
        return
    end
    local chat = _G.DEFAULT_CHAT_FRAME or _G.ChatFrame1
    if chat and chat.AddMessage then
        chat:AddMessage("|cffd8a84eDamageLife|r: |Hurl:" .. url .. "|h|cff66ccff" .. url .. "|r|h")
    end
end)

local function refreshAboutUpdates()
    local checker = _G.DamageLifeUpdateChecker
    local installed = GetAddOnMetadata("DamageLife", "Version") or (checker and checker.GetCurrentVersion and checker.GetCurrentVersion()) or "unknown"
    auVersion:SetText("Установлено: |cffffffff" .. tostring(installed) .. (checker and checker.GetCurrentBuild and (" FIX"..checker.GetCurrentBuild()) or "") .. "|r\nОбновление: вручную с GitHub")
    local status = checker and checker.GetStatus and checker.GetStatus() or nil
    if checker and checker.manualDeadline > (GetTime and GetTime() or 0) then
        auStatus:SetText("Сравнение версий: ожидаю ответы игроков...")
    elseif status and status.latestVersion then
        if status.available then
            auStatus:SetText("У игрока версия: |cff66ff66" .. tostring(status.latestVersion) .. (status.build and (" FIX"..status.build) or "") .. "|r\nПроверьте наличие релиза на GitHub.")
        else
            auStatus:SetText("Более новой версии в полученных данных нет.")
        end
    elseif status and status.checkedPlayers then
        auStatus:SetText(status.checkedPlayers == 0 and "Ответов нет. Версию GitHub нужно проверить вручную." or ("Ответов: " .. status.checkedPlayers .. "; совпадает: " .. status.same .. "; старее: " .. status.older .. "."))
    elseif checker and checker.GetReleasePage then
        local page = checker.GetReleasePage() or ""
        auStatus:SetText("Сравнение с версиями других игроков. GitHub проверяется вручную.")
    else
        auStatus:SetText("Страница релиза не настроена.")
    end
    local url = checker and checker.GetReleasePage and checker.GetReleasePage() or ""
    if not auURL:HasFocus() and auURL:GetText() ~= url then auURL:SetText(url) end
end
DLUI.aboutUpdates.refresh = refreshAboutUpdates
refreshAboutUpdates()
refreshers.ABOUT = refreshAboutUpdates
DLUI.aboutUpdates:SetScript("OnUpdate", function(self, elapsed)
    self.refreshElapsed = (self.refreshElapsed or 0) + elapsed
    if self.refreshElapsed >= 0.5 then
        self.refreshElapsed = 0
        refreshAboutUpdates()
    end
end)




DLUI.compactClassInfo = {
    WARRIOR = { "Воин", {0.78, 0.61, 0.43}, "warriorDpsEnabled" },
    PALADIN = { "Паладин", {0.96, 0.55, 0.73}, "paladinDpsEnabled" },
    HUNTER = { "Охотник", {0.67, 0.83, 0.45}, "hunterDpsEnabled" },
    ROGUE = { "Разбойник", {1.00, 0.96, 0.41}, "rogueDpsEnabled" },
    PRIEST = { "Жрец", {1.00, 1.00, 1.00}, "priestDpsEnabled" },
    SHAMAN = { "Шаман", {0.00, 0.44, 0.87}, "shamanDpsEnabled" },
    MAGE = { "Маг", {0.41, 0.80, 0.94}, "mageDpsEnabled" },
    WARLOCK = { "Чернокнижник", {0.58, 0.51, 0.79}, "warlockDpsEnabled" },
    DRUID = { "Друид", {1.00, 0.49, 0.06}, "druidDpsEnabled" },
    DEATHKNIGHT = { "Рыцарь смерти", {0.77, 0.12, 0.23}, "deathKnightDpsEnabled" },
}
DLUI.compactMasterLabels = {
    WARRIOR = "Включить отслеживание способностей воина",
    PALADIN = "Включить отслеживание способностей паладина",
    HUNTER = "Включить отслеживание способностей охотника",
    ROGUE = "Включить отслеживание способностей разбойника",
    PRIEST = "Включить отслеживание способностей жреца",
    SHAMAN = "Включить отслеживание способностей шамана",
    MAGE = "Включить отслеживание способностей мага",
    WARLOCK = "Включить отслеживание способностей чернокнижника",
    DRUID = "Включить отслеживание способностей друида",
    DEATHKNIGHT = "Включить отслеживание способностей рыцаря смерти",
}
DLUI.compactAbilityLabels = {}





DLUI.dpsPhrases = {
    "Атакую {target} с помощью {spell}!",
    "Начинаю бурст по {target}: {spell}!",
    "Использую {spell} против {target}!",
    "Усиливаю давление на {target}: {spell}!",
    "Давлю на {target}: {spell}!",
    "Добиваю {target} с помощью {spell}!",
}
function DLUI.dpsAbility(key, class, label, spellId, icon, spellIds)
    return {
        key = key, class = class, label = label,
        setting = "dps_" .. string.lower(key) .. "_enabled",
        spellId = spellId, spellIds = spellIds or { spellId }, icon = icon,
        defaults = DLUI.dpsPhrases, groupWide = false,
    }
end



function DLUI.classifyDPSAbility(definition)
    local key = string.upper(definition.key or "")
    if string.find(key, "EXECUTE", 1, true) or string.find(key, "KILL_SHOT", 1, true) or string.find(key, "SHADOW_WORD_DEATH", 1, true) then
        return "EXECUTE"
    end
    local burstKeys = {
        BLADESTORM=true, RECKLESSNESS=true, AVENGING_WRATH=true, RAPID_FIRE=true, BESTIAL_WRATH=true,
        KILLING_SPREE=true, SHADOW_DANCE=true, ADRENALINE_RUSH=true, BLOODLUST=true,
        ICY_VEINS=true, BERSERK=true, DANCING_RUNE_WEAPON=true, ARMY_DEAD=true,
    }
    for token in pairs(burstKeys) do
        if string.find(key, token, 1, true) then return "BURST" end
    end
    local controlKeys = {
        HAMMER_JUSTICE=true, REPENTANCE=true, SILENCING_SHOT=true, FREEZING_TRAP=true,
        KIDNEY_SHOT=true, GOUGE=true, CHEAP_SHOT=true, BLIND=true, SILENCE=true, PSYCHIC_SCREAM=true,
        HEX=true, DEEP_FREEZE=true, COUNTERSPELL=true, FROST_NOVA=true, POLYMORPH=true, FEAR=true,
        CYCLONE=true, BASH=true, STRANGULATE=true, MIND_FREEZE=true, CHAINS_ICE=true,
    }
    for token in pairs(controlKeys) do
        if string.find(key, token, 1, true) then return "CONTROL" end
    end
    local healingKeys = {
        HOLY_LIGHT=true, FLASH_OF_LIGHT=true, HOLY_SHOCK=true, BEACON=true, SACRED_SHIELD=true,
        LAY_ON_HANDS=true, FLASH_HEAL=true, GREATER_HEAL=true, RENEW=true, PRAYER_OF_MENDING=true,
        PRAYER_OF_HEALING=true, CIRCLE_OF_HEALING=true, BINDING_HEAL=true, PENANCE=true,
        POWER_WORD_SHIELD=true, GUARDIAN_SPIRIT=true, DIVINE_HYMN=true, HEALING_WAVE=true,
        LESSER_HEALING_WAVE=true, CHAIN_HEAL=true, RIPTIDE=true, EARTH_SHIELD=true,
        HEALING_STREAM=true, REJUVENATION=true, REGROWTH=true, LIFEBLOOM=true, SWIFTMEND=true,
        WILD_GROWTH=true, NOURISH=true, HEALING_TOUCH=true, TRANQUILITY=true,
    }
    for token in pairs(healingKeys) do
        if string.find(key, token, 1, true) then return "HEALING" end
    end
    local utilityKeys = { DISPERSION=true, SPELL_REFLECTION=true, VANISH=true, BLINK=true, DISENGAGE=true,
        HAND_FREEDOM=true, DIVINE_SACRIFICE=true, EARTHBIND=true, PURGE=true, FERAL_CHARGE=true,
        CHARGE=true, INTERCEPT=true, DEATH_GRIP=true, WIND_SHEAR=true }
    for token in pairs(utilityKeys) do
        if string.find(key, token, 1, true) then return "UTILITY" end
    end
    return "DAMAGE"
end

function DLUI.classifyDPSAbilityUI(definition)
    local key = string.upper(definition.key or "")
    local defensiveKeys = {
        DISPERSION=true, SPELL_REFLECTION=true, DIVINE_SACRIFICE=true, VANISH=true,
        ICE_BLOCK=true, BARKSKIN=true, SURVIVAL_INSTINCTS=true, SHIELD_WALL=true,
        LAST_STAND=true, DETERRENCE=true, HAND_OF_PROTECTION=true, DIVINE_SHIELD=true,
        PAIN_SUPPRESSION=true, GUARDIAN_SPIRIT=true, MANA_TIDE=true, ASTRAL_SHIFT=true,
        DEATH_PACT=true, ICEBOUND_FORTITUDE=true, ANTI_MAGIC_SHELL=true,
        EARTH_SHIELD=true, SACRED_SHIELD=true, HAND_OF_SACRIFICE=true,
    }
    for token in pairs(defensiveKeys) do if string.find(key, token, 1, true) then return "DEFENSIVE" end end
    return definition.category or DLUI.classifyDPSAbility(definition)
end




DamageLifeClassAbilityDefinitions = {

    DLUI.dpsAbility("WARRIOR_MORTAL_STRIKE", "WARRIOR", "Смертельный удар", 47486, "Interface\\Icons\\Ability_Warrior_MortalStrike"),
    DLUI.dpsAbility("WARRIOR_BLADESTORM", "WARRIOR", "Вихрь клинков", 46924, "Interface\\Icons\\Ability_Warrior_Bladestorm"),
    DLUI.dpsAbility("WARRIOR_EXECUTE", "WARRIOR", "Казнь", 47471, "Interface\\Icons\\INV_Sword_48"),
    DLUI.dpsAbility("WARRIOR_RECKLESSNESS", "WARRIOR", "Безрассудство", 1719, "Interface\\Icons\\Spell_Shadow_UnholyFrenzy"),
    DLUI.dpsAbility("WARRIOR_OVERPOWER", "WARRIOR", "Сокрушительный удар", 7384, "Interface\\Icons\\Ability_Melee_PunishingBlow"),
    DLUI.dpsAbility("WARRIOR_HEROIC_STRIKE", "WARRIOR", "Удар героя", 47450, "Interface\\Icons\\Ability_Rogue_SinisterCalling"),
    DLUI.dpsAbility("WARRIOR_WHIRLWIND", "WARRIOR", "Вихрь", 1680, "Interface\\Icons\\Ability_Warrior_Whirlwind"),
    DLUI.dpsAbility("WARRIOR_HAMSTRING", "WARRIOR", "Подрезать сухожилия", 47465, "Interface\\Icons\\Ability_ShockWave"),
    DLUI.dpsAbility("WARRIOR_CHARGE", "WARRIOR", "Рывок", 11578, "Interface\\Icons\\Ability_Warrior_Charge"),
    DLUI.dpsAbility("WARRIOR_INTERCEPT", "WARRIOR", "Перехват", 20252, "Interface\\Icons\\Ability_Rogue_Sprint"),
    DLUI.dpsAbility("WARRIOR_PUMMEL", "WARRIOR", "Затереть", 6552, "Interface\\Icons\\INV_Gauntlets_04"),
    DLUI.dpsAbility("WARRIOR_SHOCKWAVE", "WARRIOR", "Ударная волна", 46968, "Interface\\Icons\\Ability_Warrior_Shockwave"),
    DLUI.dpsAbility("WARRIOR_CONCUSSION_BLOW", "WARRIOR", "Оглушающий удар", 12809, "Interface\\Icons\\Ability_ThunderClap"),
    DLUI.dpsAbility("WARRIOR_SPELL_REFLECTION", "WARRIOR", "Отражение заклинания", 23920, "Interface\\Icons\\Ability_Warrior_ShieldReflection"),


    DLUI.dpsAbility("PALADIN_DIVINE_STORM", "PALADIN", "Божественная буря", 53385, "Interface\\Icons\\Ability_Paladin_DivineStorm"),
    DLUI.dpsAbility("PALADIN_CRUSADER_STRIKE", "PALADIN", "Удар воина Света", 35395, "Interface\\Icons\\Spell_Holy_CrusaderStrike"),
    DLUI.dpsAbility("PALADIN_HAMMER_WRATH", "PALADIN", "Молот гнева", 48806, "Interface\\Icons\\Ability_Paladin_HammerOfWrath"),
    DLUI.dpsAbility("PALADIN_AVENGING_WRATH", "PALADIN", "Гнев карателя", 31884, "Interface\\Icons\\Spell_Holy_AvengineWrath"),
    DLUI.dpsAbility("PALADIN_JUDGEMENT", "PALADIN", "Правосудие", 20271, "Interface\\Icons\\Spell_Holy_RighteousFury"),
    DLUI.dpsAbility("PALADIN_CONSECRATION", "PALADIN", "Освящение", 48819, "Interface\\Icons\\Spell_Holy_Consecration"),
    DLUI.dpsAbility("PALADIN_EXORCISM", "PALADIN", "Экзорцизм", 48801, "Interface\\Icons\\Spell_Holy_Exorcism"),
    DLUI.dpsAbility("PALADIN_HAMMER_JUSTICE", "PALADIN", "Молот правосудия", 10308, "Interface\\Icons\\Spell_Holy_SealOfMight"),
    DLUI.dpsAbility("PALADIN_REPENTANCE", "PALADIN", "Покаяние", 20066, "Interface\\Icons\\Spell_Holy_PrimordialSiphon"),
    DLUI.dpsAbility("PALADIN_DIVINE_SACRIFICE", "PALADIN", "Божественная жертва", 64205, "Interface\\Icons\\Spell_Holy_DivineSacrifice"),
    DLUI.dpsAbility("PALADIN_HAND_FREEDOM", "PALADIN", "Длань свободы", 1044, "Interface\\Icons\\Spell_Holy_SealOfValor"),
    DLUI.dpsAbility("PALADIN_SEAL_COMMAND", "PALADIN", "Печать повиновения", 20375, "Interface\\Icons\\Ability_Paladin_SealOfCommand"),


    DLUI.dpsAbility("HUNTER_CHIMERA_SHOT", "HUNTER", "Укус химеры", 53209, "Interface\\Icons\\Ability_Hunter_ChimeraShot2"),
    DLUI.dpsAbility("HUNTER_AIMED_SHOT", "HUNTER", "Прицельный выстрел", 49050, "Interface\\Icons\\INV_Spear_07"),
    DLUI.dpsAbility("HUNTER_KILL_SHOT", "HUNTER", "Убийственный выстрел", 61006, "Interface\\Icons\\Ability_Hunter_KillShot"),
    DLUI.dpsAbility("HUNTER_RAPID_FIRE", "HUNTER", "Быстрая стрельба", 3045, "Interface\\Icons\\Ability_Hunter_RapidKilling"),
    DLUI.dpsAbility("HUNTER_STEADY_SHOT", "HUNTER", "Верный выстрел", 49052, "Interface\\Icons\\Ability_Hunter_SteadyShot"),
    DLUI.dpsAbility("HUNTER_ARCANE_SHOT", "HUNTER", "Чародейский выстрел", 49045, "Interface\\Icons\\Ability_Hunter_ArcaneShot"),
    DLUI.dpsAbility("HUNTER_SERPENT_STING", "HUNTER", "Укус змеи", 49001, "Interface\\Icons\\Ability_Hunter_CobraShot"),
    DLUI.dpsAbility("HUNTER_EXPLOSIVE_SHOT", "HUNTER", "Разрывной выстрел", 60053, "Interface\\Icons\\Ability_Hunter_ExplosiveShot"),
    DLUI.dpsAbility("HUNTER_SILENCING_SHOT", "HUNTER", "Глушащий выстрел", 34490, "Interface\\Icons\\Ability_Hunter_SilencingShot"),
    DLUI.dpsAbility("HUNTER_WING_CLIP", "HUNTER", "Подрезать крылья", 49056, "Interface\\Icons\\Ability_Rogue_FanofKnives"),
    DLUI.dpsAbility("HUNTER_FREEZING_TRAP", "HUNTER", "Замораживающая ловушка", 14311, "Interface\\Icons\\Spell_Frost_FreezingBreath"),
    DLUI.dpsAbility("HUNTER_BESTIAL_WRATH", "HUNTER", "Звериный гнев", 19574, "Interface\\Icons\\Ability_Druid_Enrage"),
    DLUI.dpsAbility("HUNTER_DISENGAGE", "HUNTER", "Отрыв", 781, "Interface\\Icons\\Ability_Rogue_Feint"),


    DLUI.dpsAbility("ROGUE_EVISCERATE", "ROGUE", "Потрошение", 48668, "Interface\\Icons\\Ability_Rogue_Eviscerate"),
    DLUI.dpsAbility("ROGUE_KILLING_SPREE", "ROGUE", "Кровавая бойня", 51690, "Interface\\Icons\\Ability_Rogue_KillingSpree"),
    DLUI.dpsAbility("ROGUE_SHADOW_DANCE", "ROGUE", "Танец теней", 51713, "Interface\\Icons\\Ability_Rogue_ShadowDance"),
    DLUI.dpsAbility("ROGUE_ADRENALINE_RUSH", "ROGUE", "Выброс адреналина", 13750, "Interface\\Icons\\Spell_Shadow_ShadowandFlame"),
    DLUI.dpsAbility("ROGUE_MUTILATE", "ROGUE", "Расправа", 48666, "Interface\\Icons\\Ability_Rogue_Mutilate"),
    DLUI.dpsAbility("ROGUE_SINISTER_STRIKE", "ROGUE", "Коварный удар", 48638, "Interface\\Icons\\Spell_Shadow_RitualOfSacrifice"),
    DLUI.dpsAbility("ROGUE_HAMMER_SHIV", "ROGUE", "Шив", 5938, "Interface\\Icons\\INV_ThrowingKnife_04"),
    DLUI.dpsAbility("ROGUE_KICK", "ROGUE", "Пинок", 1766, "Interface\\Icons\\Ability_Kick"),
    DLUI.dpsAbility("ROGUE_KIDNEY_SHOT", "ROGUE", "Парализующий удар", 408, "Interface\\Icons\\Ability_Rogue_KidneyShot"),
    DLUI.dpsAbility("ROGUE_GOUGE", "ROGUE", "Ошеломление", 1776, "Interface\\Icons\\Ability_Gouge"),
    DLUI.dpsAbility("ROGUE_CHEAP_SHOT", "ROGUE", "Подлый трюк", 1833, "Interface\\Icons\\Ability_Rogue_Ambush"),
    DLUI.dpsAbility("ROGUE_BLIND", "ROGUE", "Ослепление", 2094, "Interface\\Icons\\Spell_Shadow_MindSteal"),
    DLUI.dpsAbility("ROGUE_VANISH", "ROGUE", "Исчезновение", 26889, "Interface\\Icons\\Ability_Vanish"),


    DLUI.dpsAbility("PRIEST_MIND_BLAST", "PRIEST", "Взрыв разума", 48127, "Interface\\Icons\\Spell_Shadow_UnholyFrenzy"),
    DLUI.dpsAbility("PRIEST_SHADOW_WORD_DEATH", "PRIEST", "Слово Тьмы: Смерть", 48158, "Interface\\Icons\\Spell_Shadow_DemonicFortitude"),
    DLUI.dpsAbility("PRIEST_VAMPIRIC_TOUCH", "PRIEST", "Слово Тьмы: Боль", 48125, "Interface\\Icons\\Spell_Shadow_VampiricTouch"),
    DLUI.dpsAbility("PRIEST_MIND_FLAY", "PRIEST", "Пытка разума", 48156, "Interface\\Icons\\Spell_Shadow_MindFlay"),
    DLUI.dpsAbility("PRIEST_DEVOURING_PLAGUE", "PRIEST", "Всепожирающая чума", 48300, "Interface\\Icons\\Spell_Shadow_DevouringPlague"),
    DLUI.dpsAbility("PRIEST_HOLY_FIRE", "PRIEST", "Священный огонь", 48135, "Interface\\Icons\\Spell_Holy_SearingLight"),
    DLUI.dpsAbility("PRIEST_SILENCE", "PRIEST", "Безмолвие", 15487, "Interface\\Icons\\Spell_Shadow_ImpPhaseShift"),
    DLUI.dpsAbility("PRIEST_PSYCHIC_SCREAM", "PRIEST", "Психический крик", 10894, "Interface\\Icons\\Spell_Shadow_PsychicScream"),
    DLUI.dpsAbility("PRIEST_DISPERSION", "PRIEST", "Исчезновение", 47585, "Interface\\Icons\\Spell_Shadow_Dispersion"),


    DLUI.dpsAbility("SHAMAN_LAVA_BURST", "SHAMAN", "Выброс лавы", 60043, "Interface\\Icons\\Spell_Shaman_LavaBurst"),
    DLUI.dpsAbility("SHAMAN_STORMSTRIKE", "SHAMAN", "Удар бури", 17364, "Interface\\Icons\\Ability_Shaman_Stormstrike"),
    DLUI.dpsAbility("SHAMAN_EARTH_SHOCK", "SHAMAN", "Земной шок", 49231, "Interface\\Icons\\Spell_Nature_EarthShock"),
    DLUI.dpsAbility("SHAMAN_BLOODLUST", "SHAMAN", "Жажда крови", 2825, "Interface\\Icons\\Spell_Nature_BloodLust"),
    DLUI.dpsAbility("SHAMAN_FLAME_SHOCK", "SHAMAN", "Огненный шок", 49233, "Interface\\Icons\\Spell_Fire_FlameShock"),
    DLUI.dpsAbility("SHAMAN_FROST_SHOCK", "SHAMAN", "Ледяной шок", 49236, "Interface\\Icons\\Spell_Frost_FrostShock"),
    DLUI.dpsAbility("SHAMAN_CHAIN_LIGHTNING", "SHAMAN", "Цепная молния", 49271, "Interface\\Icons\\Spell_Nature_ChainLightning"),
    DLUI.dpsAbility("SHAMAN_LIGHTNING_BOLT", "SHAMAN", "Молния", 49238, "Interface\\Icons\\Spell_Nature_Lightning"),
    DLUI.dpsAbility("SHAMAN_WINDFURY", "SHAMAN", "Неистовство ветра", 58804, "Interface\\Icons\\Spell_Nature_Cyclone"),
    DLUI.dpsAbility("SHAMAN_WIND_SHEAR", "SHAMAN", "Пронизывающий ветер", 57994, "Interface\\Icons\\Ability_Shaman_WindShear"),
    DLUI.dpsAbility("SHAMAN_HEX", "SHAMAN", "Сглаз", 51514, "Interface\\Icons\\Spell_Shaman_Hex"),
    DLUI.dpsAbility("SHAMAN_EARTHBIND", "SHAMAN", "Тотем оков земли", 2484, "Interface\\Icons\\Spell_Nature_NatureGrasp"),
    DLUI.dpsAbility("SHAMAN_PURGE", "SHAMAN", "Развеивание", 8012, "Interface\\Icons\\Spell_Nature_Purge"),


    DLUI.dpsAbility("MAGE_FROSTBOLT", "MAGE", "Стрела ледяного огня", 47610, "Interface\\Icons\\Spell_Frost_Frostbolt02"),
    DLUI.dpsAbility("MAGE_ARCANE_BLAST", "MAGE", "Чародейская вспышка", 42897, "Interface\\Icons\\Spell_Arcane_Blast"),
    DLUI.dpsAbility("MAGE_DEEP_FREEZE", "MAGE", "Глубокая заморозка", 44572, "Interface\\Icons\\Ability_Mage_DeepFreeze"),
    DLUI.dpsAbility("MAGE_ICY_VEINS", "MAGE", "Ледяные жилы", 12472, "Interface\\Icons\\Spell_Frost_IceLance"),
    DLUI.dpsAbility("MAGE_FIREBALL", "MAGE", "Огненный шар", 42833, "Interface\\Icons\\Spell_Fire_FlameBolt"),
    DLUI.dpsAbility("MAGE_ICE_LANCE", "MAGE", "Ледяное копье", 42914, "Interface\\Icons\\Spell_Frost_IceLance"),
    DLUI.dpsAbility("MAGE_FIRE_BLAST", "MAGE", "Огненная вспышка", 42873, "Interface\\Icons\\Spell_Fire_FireBlast"),
    DLUI.dpsAbility("MAGE_PYROBLAST", "MAGE", "Огненная глыба", 42891, "Interface\\Icons\\Spell_Fire_Fireball02"),
    DLUI.dpsAbility("MAGE_LIVING_BOMB", "MAGE", "Живая бомба", 55360, "Interface\\Icons\\Ability_Mage_LivingBomb"),
    DLUI.dpsAbility("MAGE_COUNTERSPELL", "MAGE", "Антимагия", 2139, "Interface\\Icons\\Spell_Frost_IceShock"),
    DLUI.dpsAbility("MAGE_FROST_NOVA", "MAGE", "Кольцо льда", 42917, "Interface\\Icons\\Spell_Frost_FrostNova"),
    DLUI.dpsAbility("MAGE_POLYMORPH", "MAGE", "Превращение", 12826, "Interface\\Icons\\Spell_Nature_Polymorph"),
    DLUI.dpsAbility("MAGE_BLINK", "MAGE", "Скачок", 1953, "Interface\\Icons\\Spell_Arcane_Blink"),


    DLUI.dpsAbility("WARLOCK_CHAOS_BOLT", "WARLOCK", "Хаос", 47847, "Interface\\Icons\\Spell_Shadow_ChaosBolt"),
    DLUI.dpsAbility("WARLOCK_CONFLAGRATE", "WARLOCK", "Поджигание", 47843, "Interface\\Icons\\Spell_Shadow_ShadowandFlame"),
    DLUI.dpsAbility("WARLOCK_SHADOW_BOLT", "WARLOCK", "Стрела Тьмы", 47809, "Interface\\Icons\\Spell_Shadow_ShadowBolt"),
    DLUI.dpsAbility("WARLOCK_DEATH_COIL", "WARLOCK", "Лик смерти", 47860, "Interface\\Icons\\Spell_Shadow_DeathCoil"),
    DLUI.dpsAbility("WARLOCK_CORRUPTION", "WARLOCK", "Порча", 47813, "Interface\\Icons\\Spell_Shadow_AbominationExplosion"),
    DLUI.dpsAbility("WARLOCK_IMMOLATE", "WARLOCK", "Жертвенный огонь", 47811, "Interface\\Icons\\Spell_Fire_Immolation"),
    DLUI.dpsAbility("WARLOCK_INCINERATE", "WARLOCK", "Испепеление", 47838, "Interface\\Icons\\Spell_Fire_Incinerate"),
    DLUI.dpsAbility("WARLOCK_HAUNT", "WARLOCK", "Преследование", 59164, "Interface\\Icons\\Spell_Shadow_DeathCoil"),
    DLUI.dpsAbility("WARLOCK_FEAR", "WARLOCK", "Страх", 6215, "Interface\\Icons\\Spell_Shadow_Possession"),
    DLUI.dpsAbility("WARLOCK_SHADOWFLAME", "WARLOCK", "Пламя Тьмы", 47897, "Interface\\Icons\\Spell_Shadow_Shadowflame"),
    DLUI.dpsAbility("WARLOCK_SOUL_FIRE", "WARLOCK", "Ожог души", 47825, "Interface\\Icons\\Spell_Fire_SoulFire"),


    DLUI.dpsAbility("DRUID_STARFALL", "DRUID", "Звездопад", 48469, "Interface\\Icons\\Spell_Arcane_StarFire"),
    DLUI.dpsAbility("DRUID_WRATH", "DRUID", "Гнев", 48461, "Interface\\Icons\\Spell_Nature_StarFall"),
    DLUI.dpsAbility("DRUID_FERAL_CHARGE", "DRUID", "Агрессивный рывок", 49377, "Interface\\Icons\\Ability_Druid_FeralCharge"),
    DLUI.dpsAbility("DRUID_BERSERK", "DRUID", "Берсерк", 50334, "Interface\\Icons\\Ability_Druid_Berserk"),
    DLUI.dpsAbility("DRUID_MOONFIRE", "DRUID", "Лунный огонь", 48463, "Interface\\Icons\\Spell_Nature_StarFall"),
    DLUI.dpsAbility("DRUID_STARFIRE", "DRUID", "Звездный огонь", 48465, "Interface\\Icons\\Spell_Arcane_StarFire"),
    DLUI.dpsAbility("DRUID_INSECT_SWARM", "DRUID", "Рой насекомых", 48468, "Interface\\Icons\\Spell_Nature_InsectSwarm"),
    DLUI.dpsAbility("DRUID_FERAL_RIP", "DRUID", "Разорвать", 49800, "Interface\\Icons\\Ability_Druid_Rip"),
    DLUI.dpsAbility("DRUID_MAIM", "DRUID", "Калечащая атака", 49802, "Interface\\Icons\\Ability_Druid_Maim"),
    DLUI.dpsAbility("DRUID_SHRED", "DRUID", "Растерзать", 48572, "Interface\\Icons\\Spell_Shadow_VampiricAura"),
    DLUI.dpsAbility("DRUID_FERAL_CHARGE_CAT", "DRUID", "Рывок в форме кошки", 49376, "Interface\\Icons\\Ability_Druid_FeralCharge"),
    DLUI.dpsAbility("DRUID_CYCLONE", "DRUID", "Циклон", 33786, "Interface\\Icons\\Spell_Nature_EarthBind"),
    DLUI.dpsAbility("DRUID_BASH", "DRUID", "Оглушение", 8983, "Interface\\Icons\\Ability_Druid_Bash"),



    DLUI.dpsAbility("PALADIN_HOLY_LIGHT", "PALADIN", "Свет небес", 48782, "Interface\\Icons\\Spell_Holy_HolyBolt"),
    DLUI.dpsAbility("PALADIN_FLASH_OF_LIGHT", "PALADIN", "Вспышка Света", 48785, "Interface\\Icons\\Spell_Holy_FlashHeal"),
    DLUI.dpsAbility("PALADIN_HOLY_SHOCK_HEAL", "PALADIN", "Шок небес", 48825, "Interface\\Icons\\Spell_Holy_SearingLight"),
    DLUI.dpsAbility("PALADIN_BEACON_OF_LIGHT", "PALADIN", "Маяк Света", 53563, "Interface\\Icons\\Spell_Holy_BeaconOfLight"),
    DLUI.dpsAbility("PALADIN_SACRED_SHIELD", "PALADIN", "Священный щит", 53601, "Interface\\Icons\\Spell_Holy_DivineProtection"),
    DLUI.dpsAbility("PALADIN_LAY_ON_HANDS", "PALADIN", "Возложение рук", 48788, "Interface\\Icons\\Spell_Holy_LayOnHands"),
    DLUI.dpsAbility("PALADIN_DIVINE_FAVOR", "PALADIN", "Божественное одобрение", 20216, "Interface\\Icons\\Spell_Holy_Heal"),
    DLUI.dpsAbility("PALADIN_DIVINE_ILLUMINATION", "PALADIN", "Божественное просветление", 31842, "Interface\\Icons\\Spell_Holy_Illumination"),
    DLUI.dpsAbility("PALADIN_HAND_SACRIFICE", "PALADIN", "Длань жертвенности", 6940, "Interface\\Icons\\Spell_Holy_SealOfSacrifice"),


    DLUI.dpsAbility("PRIEST_FLASH_HEAL", "PRIEST", "Быстрое исцеление", 48071, "Interface\\Icons\\Spell_Holy_FlashHeal"),
    DLUI.dpsAbility("PRIEST_GREATER_HEAL", "PRIEST", "Великое исцеление", 48063, "Interface\\Icons\\Spell_Holy_GreaterHeal"),
    DLUI.dpsAbility("PRIEST_RENEW", "PRIEST", "Обновление", 48068, "Interface\\Icons\\Spell_Holy_Renew"),
    DLUI.dpsAbility("PRIEST_PRAYER_MENDING", "PRIEST", "Молитва восстановления", 48113, "Interface\\Icons\\Spell_Holy_PrayerOfMending"),
    DLUI.dpsAbility("PRIEST_PRAYER_HEALING", "PRIEST", "Молитва исцеления", 48072, "Interface\\Icons\\Spell_Holy_PrayerOfHealing"),
    DLUI.dpsAbility("PRIEST_CIRCLE_HEALING", "PRIEST", "Круг исцеления", 48089, "Interface\\Icons\\Spell_Holy_CircleOfRenewal"),
    DLUI.dpsAbility("PRIEST_BINDING_HEAL", "PRIEST", "Связующее исцеление", 48120, "Interface\\Icons\\Spell_Holy_BindingHeal"),
    DLUI.dpsAbility("PRIEST_PENANCE_HEAL", "PRIEST", "Исповедь", 53007, "Interface\\Icons\\Spell_Holy_Penance"),
    DLUI.dpsAbility("PRIEST_POWER_WORD_SHIELD", "PRIEST", "Слово силы: Щит", 48066, "Interface\\Icons\\Spell_Holy_PowerWordShield"),
    DLUI.dpsAbility("PRIEST_GUARDIAN_SPIRIT", "PRIEST", "Оберегающий дух", 47788, "Interface\\Icons\\Spell_Holy_GuardianSpirit"),
    DLUI.dpsAbility("PRIEST_DIVINE_HYMN", "PRIEST", "Божественный гимн", 64843, "Interface\\Icons\\Spell_Holy_DivineHymn"),
    DLUI.dpsAbility("PRIEST_POWER_INFUSION_HEAL", "PRIEST", "Придание сил", 10060, "Interface\\Icons\\Spell_Holy_PowerInfusion"),


    DLUI.dpsAbility("SHAMAN_HEALING_WAVE", "SHAMAN", "Волна исцеления", 49273, "Interface\\Icons\\Spell_Nature_HealingWaveGreater"),
    DLUI.dpsAbility("SHAMAN_LESSER_HEALING_WAVE", "SHAMAN", "Малая волна исцеления", 49276, "Interface\\Icons\\Spell_Nature_HealingWaveLesser"),
    DLUI.dpsAbility("SHAMAN_CHAIN_HEAL", "SHAMAN", "Цепное исцеление", 55459, "Interface\\Icons\\Spell_Nature_ChainHeal"),
    DLUI.dpsAbility("SHAMAN_RIPTIDE", "SHAMAN", "Быстрина", 61301, "Interface\\Icons\\Spell_Nature_Riptide"),
    DLUI.dpsAbility("SHAMAN_EARTH_SHIELD_HEAL", "SHAMAN", "Щит земли", 49284, "Interface\\Icons\\Spell_Nature_SkinofEarth"),
    DLUI.dpsAbility("SHAMAN_HEALING_STREAM", "SHAMAN", "Тотем целительного потока", 58757, "Interface\\Icons\\INV_Spear_04"),
    DLUI.dpsAbility("SHAMAN_MANA_TIDE", "SHAMAN", "Тотем прилива маны", 16190, "Interface\\Icons\\Spell_Frost_ManaRecharge"),
    DLUI.dpsAbility("SHAMAN_NATURE_SWIFTNESS", "SHAMAN", "Природная стремительность", 16188, "Interface\\Icons\\Spell_Nature_NaturesSwiftness"),
    DLUI.dpsAbility("SHAMAN_TIDAL_FORCE", "SHAMAN", "Сила прилива", 55166, "Interface\\Icons\\Spell_Nature_HealingWay"),
    DLUI.dpsAbility("SHAMAN_CLEANSE_SPIRIT", "SHAMAN", "Очищение духа", 51886, "Interface\\Icons\\Spell_Frost_Cleanse"),


    DLUI.dpsAbility("DRUID_REJUVENATION", "DRUID", "Омоложение", 48441, "Interface\\Icons\\Spell_Nature_Rejuvenation"),
    DLUI.dpsAbility("DRUID_REGROWTH", "DRUID", "Восстановление", 48443, "Interface\\Icons\\Spell_Nature_ResistNature"),
    DLUI.dpsAbility("DRUID_LIFEBLOOM", "DRUID", "Жизнецвет", 48451, "Interface\\Icons\\INV_Misc_Herb_Liferoot"),
    DLUI.dpsAbility("DRUID_SWIFTMEND", "DRUID", "Быстрое восстановление", 18562, "Interface\\Icons\\INV_Relics_IdolofRejuvenation"),
    DLUI.dpsAbility("DRUID_WILD_GROWTH", "DRUID", "Буйный рост", 53251, "Interface\\Icons\\Ability_Druid_WildGrowth"),
    DLUI.dpsAbility("DRUID_NOURISH", "DRUID", "Питание", 50464, "Interface\\Icons\\Ability_Druid_Nourish"),
    DLUI.dpsAbility("DRUID_HEALING_TOUCH", "DRUID", "Целительное прикосновение", 48378, "Interface\\Icons\\Spell_Nature_HealingTouch"),
    DLUI.dpsAbility("DRUID_TRANQUILITY", "DRUID", "Спокойствие", 48447, "Interface\\Icons\\Spell_Nature_Tranquility"),
    DLUI.dpsAbility("DRUID_NATURE_SWIFTNESS", "DRUID", "Природная стремительность", 17116, "Interface\\Icons\\Spell_Nature_NaturesSwiftness"),
    DLUI.dpsAbility("DRUID_TREE_OF_LIFE", "DRUID", "Древо жизни", 33891, "Interface\\Icons\\Ability_Druid_TreeofLife"),


    DLUI.dpsAbility("DEATHKNIGHT_FROST_STRIKE", "DEATHKNIGHT", "Ледяной удар", 55268, "Interface\\Icons\\Spell_DeathKnight_FrostStrike"),
    DLUI.dpsAbility("DEATHKNIGHT_HOWLING_BLAST", "DEATHKNIGHT", "Воющий ветер", 51411, "Interface\\Icons\\Spell_Frost_ArcticWinds"),
    DLUI.dpsAbility("DEATHKNIGHT_DEATH_STRIKE", "DEATHKNIGHT", "Удар смерти", 49998, "Interface\\Icons\\Spell_DeathKnight_BloodStrike"),
    DLUI.dpsAbility("DEATHKNIGHT_DANCING_RUNE_WEAPON", "DEATHKNIGHT", "Танцующее руническое оружие", 49028, "Interface\\Icons\\INV_Sword_07"),
    DLUI.dpsAbility("DEATHKNIGHT_OBLITERATE", "DEATHKNIGHT", "Уничтожение", 51425, "Interface\\Icons\\Spell_DeathKnight_Obliterate"),
    DLUI.dpsAbility("DEATHKNIGHT_DEATH_COIL", "DEATHKNIGHT", "Лик смерти", 49895, "Interface\\Icons\\Spell_Shadow_DeathCoil"),
    DLUI.dpsAbility("DEATHKNIGHT_ICY_TOUCH", "DEATHKNIGHT", "Ледяное прикосновение", 49909, "Interface\\Icons\\Spell_DeathKnight_IcyTouch"),
    DLUI.dpsAbility("DEATHKNIGHT_PLAGUE_STRIKE", "DEATHKNIGHT", "Удар чумы", 49921, "Interface\\Icons\\Spell_DeathKnight_PlagueStrike"),
    DLUI.dpsAbility("DEATHKNIGHT_DEATH_AND_DECAY", "DEATHKNIGHT", "Лик смерти и разложение", 49938, "Interface\\Icons\\Spell_Shadow_DeathAndDecay"),
    DLUI.dpsAbility("DEATHKNIGHT_STRANGULATE", "DEATHKNIGHT", "Удушение", 47476, "Interface\\Icons\\Spell_Shadow_SoulLeech_3"),
    DLUI.dpsAbility("DEATHKNIGHT_MIND_FREEZE", "DEATHKNIGHT", "Антимагия", 47528, "Interface\\Icons\\Spell_DeathKnight_MindFreeze"),
    DLUI.dpsAbility("DEATHKNIGHT_DEATH_GRIP", "DEATHKNIGHT", "Хватка смерти", 49576, "Interface\\Icons\\Spell_DeathKnight_Strangulate"),
    DLUI.dpsAbility("DEATHKNIGHT_CHAINS_ICE", "DEATHKNIGHT", "Цепи льда", 45524, "Interface\\Icons\\Spell_Frost_ChainsOfIce"),
    DLUI.dpsAbility("DEATHKNIGHT_ARMY_DEAD", "DEATHKNIGHT", "Армия мертвых", 42650, "Interface\\Icons\\Spell_DeathKnight_ArmyOfTheDead"),
}

function DLUI.ensureDPSAbilityConfig(definition)
    DamageLifeDB = DamageLifeDB or {}
    DamageLifeDB.abilitySettings = DamageLifeDB.abilitySettings or {}
    local config = DamageLifeDB.abilitySettings[definition.key]
    if type(config) ~= "table" then
        config = {}
        DamageLifeDB.abilitySettings[definition.key] = config
    end
    if type(config.phrases) ~= "table" then config.phrases = {} end
    if type(config.phraseEnabled) ~= "table" then config.phraseEnabled = {} end
    if config.emote == nil then config.emote = false end
    if config.whisper == nil then config.whisper = false end
    local uiCategory = definition.uiCategory or definition.category or "DAMAGE"


    if definition.customAbility then
        if config.showInTargetWindow == nil then config.showInTargetWindow = false end
        if config.useInPriority == nil then config.useInPriority = false end
        if config.useInBurst == nil then config.useInBurst = false end
        if config.useInControl == nil then config.useInControl = false end
        if config.useInHealing == nil then config.useInHealing = (uiCategory == "HEALING") end
    else
        if config.showInTargetWindow == nil then
            config.showInTargetWindow = (uiCategory == "DEFENSIVE" or uiCategory == "BURST" or uiCategory == "HEALING")
        end
        if config.useInPriority == nil then config.useInPriority = (uiCategory == "DEFENSIVE" or uiCategory == "BURST" or uiCategory == "EXECUTE") end
        if config.useInBurst == nil then config.useInBurst = (uiCategory == "BURST") end
        if config.useInControl == nil then config.useInControl = (uiCategory == "CONTROL") end
        if config.useInHealing == nil then config.useInHealing = (uiCategory == "HEALING") end
    end
    for index, phrase in ipairs(definition.defaults or DLUI.dpsPhrases) do
        if config.phrases[index] == nil then config.phrases[index] = phrase end
        if index > 1 and config.phraseEnabled[index] == nil then config.phraseEnabled[index] = true end
    end
    if DamageLifeDB[definition.setting] == nil then DamageLifeDB[definition.setting] = true end
    return config
end

function DamageLifeAbilityAssignmentAllowed(spellId, flag)
    if not spellId then return true end
    for _, definition in ipairs(DamageLifeClassAbilityDefinitions or {}) do
        local matches = definition.spellId == spellId
        if not matches then
            for _, id in ipairs(definition.spellIds or {}) do if id == spellId then matches = true; break end end
        end
        if matches then
            local config = DLUI.ensureDPSAbilityConfig(definition)
            return config[flag] ~= false
        end
    end
    return true
end

DLUI.definitionsByClass = {}
for classKey in pairs(DLUI.compactClassInfo) do DLUI.definitionsByClass[classKey] = {} end
for _, definition in ipairs(DamageLifeClassAbilityDefinitions or {}) do
    if DLUI.definitionsByClass[definition.class] then table.insert(DLUI.definitionsByClass[definition.class], definition) end
end
for _, definition in ipairs(DamageLifeClassAbilityDefinitions or {}) do
    definition.category = definition.category or DLUI.classifyDPSAbility(definition)
    definition.uiCategory = DLUI.classifyDPSAbilityUI(definition)
    DLUI.ensureDPSAbilityConfig(definition)
end




DLUI.CLASS_ABILITY_FALLBACK_ICONS = {
    WARRIOR = "Interface\\Icons\\INV_Sword_27",
    PALADIN = "Interface\\Icons\\Spell_Holy_SealOfMight",
    HUNTER = "Interface\\Icons\\Ability_Hunter_BeastCall",
    ROGUE = "Interface\\Icons\\Ability_Rogue_SinisterCalling",
    PRIEST = "Interface\\Icons\\Spell_Holy_HolyProtection",
    DEATHKNIGHT = "Interface\\Icons\\Spell_Deathknight_IceTouch",
    SHAMAN = "Interface\\Icons\\Spell_Nature_Lightning",
    MAGE = "Interface\\Icons\\Spell_Frost_FrostBolt02",
    WARLOCK = "Interface\\Icons\\Spell_Shadow_ShadowBolt",
    DRUID = "Interface\\Icons\\Ability_Druid_Mangle2",
}

function DLUI.getAbilityIcon(spellId, explicitIcon, classKey)
    local icon
    if spellId then
        local _, _, spellIcon = GetSpellInfo(spellId)
        icon = spellIcon
        if not icon and GetSpellTexture then
            icon = GetSpellTexture(spellId)
        end
    end
    return icon or explicitIcon or DLUI.CLASS_ABILITY_FALLBACK_ICONS[classKey] or "Interface\\Icons\\INV_Misc_QuestionMark"
end



DLUI.classAbilityCategoryLabels = {
    ALL = "Все",
    DAMAGE = "Урон",
    HEALING = "Исцеление",
    BURST = "Бурст",
    CONTROL = "Контроль",
    EXECUTE = "Добивание",
    DEFENSIVE = "Защита",
    UTILITY = "Утилити",
}
DLUI.classAbilityCategoryColors = {
    ALL = {0.95, 0.82, 0.25},
    DAMAGE = {0.95, 0.35, 0.30},
    HEALING = {0.35, 0.85, 0.55},
    BURST = {1.00, 0.55, 0.20},
    CONTROL = {0.55, 0.75, 1.00},
    EXECUTE = {1.00, 0.25, 0.25},
    DEFENSIVE = {0.35, 0.90, 0.55},
    UTILITY = {0.75, 0.75, 0.75},
}


DLUI.classAbilityCatalog = {
 WARRIOR={{"WARRIOR_SHIELD_WALL","Стена щитов",871},{"WARRIOR_LAST_STAND","Последний рубеж",12975},{"WARRIOR_DISARM","Разоружение",676},{"WARRIOR_INTIMIDATING_SHOUT","Устрашающий крик",5246},{"WARRIOR_THUNDER_CLAP","Удар грома",47502},{"WARRIOR_TAUNT","Провокация",355},{"WARRIOR_BATTLE_SHOUT","Боевой крик",47436},{"WARRIOR_DEMORALIZING_SHOUT","Деморализующий крик",47437},{"WARRIOR_HEROIC_THROW","Героический бросок",57755}},
 PALADIN={{"PALADIN_DIVINE_SHIELD","Божественный щит",642},{"PALADIN_DIVINE_PROTECTION","Божественная защита",498},{"PALADIN_HAND_PROTECTION","Длань защиты",10278},{"PALADIN_HAND_SALVATION","Длань спасения",1038},{"PALADIN_HAND_RECKONING","Длань возмездия",62124},{"PALADIN_CLEANSE","Очищение",4987},{"PALADIN_LAY_ON_HANDS","Возложение рук",48788},{"PALADIN_HOLY_SHOCK","Шок небес",48785},{"PALADIN_FLASH_OF_LIGHT","Вспышка Света",48781}},
 HUNTER={{"HUNTER_DETERRENCE","Сдерживание",19263},{"HUNTER_DISENGAGE","Отрыв",781},{"HUNTER_WING_CLIP","Подрезать крылья",2974},{"HUNTER_INTIMIDATION","Запугивание",19577},{"HUNTER_MISDIRECTION","Перенаправление",34477},{"HUNTER_FREEZING_TRAP","Замораживающая ловушка",14311},{"HUNTER_SILENCING_SHOT","Глушащий выстрел",34490},{"HUNTER_WYVERN_STING","Укус виверны",49012}},
 ROGUE={{"ROGUE_VANISH","Исчезновение",26889},{"ROGUE_CLOAK_SHADOWS","Плащ Теней",31224},{"ROGUE_SPRINT","Спринт",11305},{"ROGUE_KIDNEY_SHOT","Удар по почкам",8643},{"ROGUE_BLIND","Ослепление",2094},{"ROGUE_GARROTE","Гаррота",48676},{"ROGUE_RUPTURE","Рваная рана",48672},{"ROGUE_ADRENALINE_RUSH","Выброс адреналина",13750},{"ROGUE_SHADOW_DANCE","Танец теней",51713}},
 PRIEST={{"PRIEST_PAIN_SUPPRESSION","Подавление боли",33206},{"PRIEST_GUARDIAN_SPIRIT","Оберегающий дух",47788},{"PRIEST_PSYCHIC_HORROR","Психический ужас",64044},{"PRIEST_MASS_DISPEL","Массовое рассеивание",32375},{"PRIEST_POWER_INFUSION","Придание сил",10060},{"PRIEST_SHADOWFIEND","Исчадие Тьмы",34433},{"PRIEST_FEAR_WARD","Защита от страха",6346},{"PRIEST_LEVITATE","Левитация",1706},{"PRIEST_FADE","Исчезновение",586},{"PRIEST_PENANCE","Исповедь",53007}},
 SHAMAN={{"SHAMAN_EARTH_SHOCK","Земной шок",47409},{"SHAMAN_WIND_SHEAR","Пронизывающий ветер",57994},{"SHAMAN_PURGE","Очищение",8012},{"SHAMAN_HEX","Сглаз",51514},{"SHAMAN_GROUNDING","Тотем заземления",8177},{"SHAMAN_EARTHGRAB","Тотем хватки земли",6474},{"SHAMAN_ASTRAL_SHIFT","Астральный сдвиг",30823},{"SHAMAN_NATURE_SWIFTNESS","Природная стремительность",16188},{"SHAMAN_HEROISM","Героизм",32182}},
 MAGE={{"MAGE_COUNTERSPELL","Антимагия",2139},{"MAGE_POLYMORPH","Превращение",12826},{"MAGE_DEEP_FREEZE","Глубокая заморозка",44572},{"MAGE_ICE_BLOCK","Ледяная глыба",45438},{"MAGE_ICE_BARRIER","Ледяной барьер",43039},{"MAGE_MIRROR_IMAGE","Зеркальное изображение",55342},{"MAGE_COMBUSTION","Возгорание",11129},{"MAGE_ICY_VEINS","Ледяные жилы",12472},{"MAGE_PRESENCE_MIND","Момент ясности",12043},{"MAGE_EVOCATION","Чародейская концентрация",12051},{"MAGE_FROST_NOVA","Кольцо льда",42917}},
 WARLOCK={{"WARLOCK_FEAR","Страх",6215},{"WARLOCK_DEATH_COIL","Лик смерти",47860},{"WARLOCK_SHADOWFURY","Неистовство Тьмы",47847},{"WARLOCK_DEMONIC_CIRCLE","Демонический круг",48020},{"WARLOCK_SHADOWFLAME","Пламя Тьмы",47897},{"WARLOCK_SOUL_LINK","Связь душ",19028},{"WARLOCK_NETHER_PROTECTION","Защита Пустоты",30301},{"WARLOCK_DEMONIC_EMPOWERMENT","Демоническое могущество",47193}},
 DRUID={{"DRUID_BARKSKIN","Дубовая кожа",22812},{"DRUID_SURVIVAL_INSTINCTS","Инстинкты выживания",61336},{"DRUID_BEAR_FORM","Облик медведя",5487},{"DRUID_TRAVEL_FORM","Походный облик",783},{"DRUID_CYCLONE","Циклон",33786},{"DRUID_ROOTS","Гнев деревьев",53308},{"DRUID_BASH","Оглушение",8983},{"DRUID_NATURES_GRASP","Хватка природы",53312},{"DRUID_TRANQUILITY","Спокойствие",48447},{"DRUID_BERSERK","Берсерк",50334},{"DRUID_INNERVATE","Озарение",29166}},
 DEATHKNIGHT={{"DEATHKNIGHT_ICEBOUND_FORTITUDE","Ледяная стойкость",48792},{"DEATHKNIGHT_ANTI_MAGIC_SHELL","Антимагический панцирь",48707},{"DEATHKNIGHT_ANTI_MAGIC_ZONE","Антимагическая зона",51052},{"DEATHKNIGHT_STRANGULATE","Удушение",47476},{"DEATHKNIGHT_MIND_FREEZE","Заморозка разума",47528},{"DEATHKNIGHT_DEATH_GRIP","Хватка смерти",49576},{"DEATHKNIGHT_CHAINS_ICE","Цепи льда",45524},{"DEATHKNIGHT_VAMPIRIC_BLOOD","Кровь вампира",55233},{"DEATHKNIGHT_DANCING_RUNE_WEAPON","Танцующее руническое оружие",49028}},
} 



DLUI.classAbilityCatalog.PALADIN = {
    {"PALADIN_HOLY_LIGHT","Свет небес",48782},
    {"PALADIN_FLASH_OF_LIGHT","Вспышка Света",48785},
    {"PALADIN_HOLY_SHOCK_HEAL","Шок небес",48825},
    {"PALADIN_BEACON_OF_LIGHT","Маяк Света",53563},
    {"PALADIN_SACRED_SHIELD","Священный щит",53601},
    {"PALADIN_LAY_ON_HANDS","Возложение рук",48788},
    {"PALADIN_DIVINE_FAVOR","Божественное одобрение",20216},
    {"PALADIN_DIVINE_ILLUMINATION","Божественное просветление",31842},
    {"PALADIN_HAND_SACRIFICE","Длань жертвенности",6940},
    {"PALADIN_DIVINE_SHIELD","Божественный щит",642},
    {"PALADIN_DIVINE_PROTECTION","Божественная защита",498},
    {"PALADIN_HAND_PROTECTION","Длань защиты",10278},
}

DLUI.classAbilityCatalog.PRIEST = {
    {"PRIEST_FLASH_HEAL","Быстрое исцеление",48071},
    {"PRIEST_GREATER_HEAL","Великое исцеление",48063},
    {"PRIEST_RENEW","Обновление",48068},
    {"PRIEST_PRAYER_MENDING","Молитва восстановления",48113},
    {"PRIEST_PRAYER_HEALING","Молитва исцеления",48072},
    {"PRIEST_CIRCLE_HEALING","Круг исцеления",48089},
    {"PRIEST_BINDING_HEAL","Связующее исцеление",48120},
    {"PRIEST_PENANCE_HEAL","Исповедь",53007},
    {"PRIEST_POWER_WORD_SHIELD","Слово силы: Щит",48066},
    {"PRIEST_GUARDIAN_SPIRIT","Оберегающий дух",47788},
    {"PRIEST_DIVINE_HYMN","Божественный гимн",64843},
    {"PRIEST_POWER_INFUSION_HEAL","Придание сил",10060},
}

DLUI.classAbilityCatalog.SHAMAN = {
    {"SHAMAN_HEALING_WAVE","Волна исцеления",49273},
    {"SHAMAN_LESSER_HEALING_WAVE","Малая волна исцеления",49276},
    {"SHAMAN_CHAIN_HEAL","Цепное исцеление",55459},
    {"SHAMAN_RIPTIDE","Быстрина",61301},
    {"SHAMAN_EARTH_SHIELD_HEAL","Щит земли",49284},
    {"SHAMAN_HEALING_STREAM","Тотем целительного потока",58757},
    {"SHAMAN_MANA_TIDE","Тотем прилива маны",16190},
    {"SHAMAN_NATURE_SWIFTNESS","Природная стремительность",16188},
    {"SHAMAN_TIDAL_FORCE","Сила прилива",55166},
    {"SHAMAN_CLEANSE_SPIRIT","Очищение духа",51886},
    {"SHAMAN_ASTRAL_SHIFT","Астральный сдвиг",30823},
}

DLUI.classAbilityCatalog.DRUID = {
    {"DRUID_REJUVENATION","Омоложение",48441},
    {"DRUID_REGROWTH","Восстановление",48443},
    {"DRUID_LIFEBLOOM","Жизнецвет",48451},
    {"DRUID_SWIFTMEND","Быстрое восстановление",18562},
    {"DRUID_WILD_GROWTH","Буйный рост",53251},
    {"DRUID_NOURISH","Питание",50464},
    {"DRUID_HEALING_TOUCH","Целительное прикосновение",48378},
    {"DRUID_TRANQUILITY","Спокойствие",48447},
    {"DRUID_NATURE_SWIFTNESS","Природная стремительность",17116},
    {"DRUID_TREE_OF_LIFE","Древо жизни",33891},
    {"DRUID_BARKSKIN","Дубовая кожа",22812},
    {"DRUID_SURVIVAL_INSTINCTS","Инстинкты выживания",61336},
}

function DLUI.abilityDefinitionExists(classKey, spellId)
 for _, def in ipairs(DLUI.definitionsByClass[classKey] or {}) do
  if def.spellId == spellId then return true end
  for _, id in ipairs(def.spellIds or {}) do if id == spellId then return true end end
 end
 return false
end



DamageLifeDB.customClassAbilities = DamageLifeDB.customClassAbilities or {}
DamageLifeDB.classAbilityCatalog = DamageLifeDB.classAbilityCatalog or {}



function DLUI.saveCatalogAbility(classKey, entry)
    if type(DamageLifeDB) ~= "table" or not classKey or type(entry) ~= "table" then return false end

    local spellId = tonumber(entry.spellId or entry[3])
    local key = entry.key or entry[1]
    local label = entry.label or entry[2]
    if not spellId or not key or not label then return false end

    DamageLifeDB.customClassAbilities = DamageLifeDB.customClassAbilities or {}
    DamageLifeDB.customClassAbilities[classKey] = DamageLifeDB.customClassAbilities[classKey] or {}

    local icon = entry.icon or DLUI.getAbilityIcon(spellId, nil, classKey)
    DamageLifeDB.customClassAbilities[classKey][tostring(spellId)] = {
        key = key,
        label = label,
        spellId = spellId,
        icon = icon,
    }



    DamageLifeDB.classAbilityCatalog = DamageLifeDB.classAbilityCatalog or {}
    DamageLifeDB.classAbilityCatalog[classKey] = DamageLifeDB.classAbilityCatalog[classKey] or {}
    local legacy = DamageLifeDB.classAbilityCatalog[classKey]
    local found = false

    for _, savedEntry in ipairs(legacy) do
        local savedSpellId = tonumber(savedEntry.spellId or savedEntry[3])
        if savedSpellId == spellId then
            savedEntry.key = key
            savedEntry.label = label
            savedEntry.spellId = spellId
            savedEntry.icon = icon
            found = true
            break
        end
    end

    if not found then
        table.insert(legacy, {
            key = key,
            label = label,
            spellId = spellId,
            icon = icon,
        })
    end

    return true
end

function DLUI.addCatalogAbility(classKey, entry)
    local spellId = tonumber(entry[3])
    if not classKey or not spellId then return nil end

    local existing
    for _, def in ipairs(DLUI.definitionsByClass[classKey] or {}) do
        if tonumber(def.spellId) == spellId then
            existing = def
            break
        end
        for _, id in ipairs(def.spellIds or {}) do
            if tonumber(id) == spellId then
                existing = def
                break
            end
        end
        if existing then break end
    end



    DLUI.saveCatalogAbility(classKey, entry)

    if existing then
        return existing
    end

    local definition = DLUI.dpsAbility(entry[1], classKey, entry[2], spellId, entry[4])
    definition.customAbility = true
    definition.icon = DLUI.getAbilityIcon(spellId, entry[4], classKey)
    definition.category = DLUI.classifyDPSAbility(definition)
    definition.uiCategory = DLUI.classifyDPSAbilityUI(definition)
    DLUI.ensureDPSAbilityConfig(definition)

    table.insert(DamageLifeClassAbilityDefinitions, definition)
    DLUI.definitionsByClass[classKey] = DLUI.definitionsByClass[classKey] or {}
    table.insert(DLUI.definitionsByClass[classKey], definition)

    return definition
end



function DamageLife_LoadCustomClassAbilities()
    if type(DamageLifeDB) ~= "table" then return end

    DamageLifeDB.customClassAbilities = DamageLifeDB.customClassAbilities or {}
    DamageLifeDB.classAbilityCatalog = DamageLifeDB.classAbilityCatalog or {}


    for classKey, entries in pairs(DamageLifeDB.classAbilityCatalog) do
        if DLUI.compactClassInfo[classKey] and type(entries) == "table" then
            for _, entry in ipairs(entries) do
                local key = entry.key or entry[1]
                local label = entry.label or entry[2]
                local spellId = tonumber(entry.spellId or entry[3])
                local icon = entry.icon or entry[4]

                if key and label and spellId then
                    DamageLifeDB.customClassAbilities[classKey] = DamageLifeDB.customClassAbilities[classKey] or {}
                    local spellKey = tostring(spellId)

                    if not DamageLifeDB.customClassAbilities[classKey][spellKey] then
                        DamageLifeDB.customClassAbilities[classKey][spellKey] = {
                            key = key,
                            label = label,
                            spellId = spellId,
                            icon = DLUI.getAbilityIcon(spellId, icon, classKey),
                        }
                    end
                end
            end
        end
    end


    for classKey, entries in pairs(DamageLifeDB.customClassAbilities) do
        if DLUI.compactClassInfo[classKey] and type(entries) == "table" then
            DLUI.definitionsByClass[classKey] = DLUI.definitionsByClass[classKey] or {}

            for _, entry in pairs(entries) do
                local key = entry.key
                local label = entry.label
                local spellId = tonumber(entry.spellId)
                local icon = entry.icon

                if key and label and spellId and not DLUI.abilityDefinitionExists(classKey, spellId) then
                    local definition = DLUI.dpsAbility(key, classKey, label, spellId, icon)
                    definition.customAbility = true
                    definition.icon = DLUI.getAbilityIcon(spellId, icon, classKey)
                    definition.category = DLUI.classifyDPSAbility(definition)
                    definition.uiCategory = DLUI.classifyDPSAbilityUI(definition)
                    DLUI.ensureDPSAbilityConfig(definition)

                    table.insert(DamageLifeClassAbilityDefinitions, definition)
                    table.insert(DLUI.definitionsByClass[classKey], definition)
                end
            end
        end
    end
end

for classKey, info in pairs(DLUI.compactClassInfo) do
    local pageKey, pageInfo = classKey, info
    local p = makePage(pageKey)
    pageTitle(p, info[1], "Выберите способность. У каждой способности своя отдельная страница настроек.", info[2])
    p.master = check(p, "LSCompactClassMaster" .. pageKey, DLUI.compactMasterLabels[pageKey], 6, -80, info[3], function(enabled)
        if p.SetDetailsExpanded then
            p.editorExpanded = enabled and (p.editorExpanded ~= false) or false
            p:SetDetailsExpanded(p.editorExpanded)
        end
    end)

    local preservedChildren, preservedRegions = {}, {}
    for _, child in ipairs({ p:GetChildren() }) do preservedChildren[child] = true end
    for _, region in ipairs({ p:GetRegions() }) do preservedRegions[region] = true end

    local abilityRows = math.max(1, math.ceil(#DLUI.definitionsByClass[pageKey] / 3))
    local editorTitleY = -261 - (abilityRows - 1) * 44


    p.abilityFilterCategory = (DamageLifeDB.classAbilityFilters and DamageLifeDB.classAbilityFilters[pageKey]) or "ALL"
    p.abilitySearch = CreateFrame("EditBox", "DamageLifeAbilitySearch"..pageKey, p, "InputBoxTemplate")
    p.abilitySearch:SetSize(235, 28)
    p.abilitySearch:SetPoint("TOPLEFT", 330, -190)
    p.abilitySearch:SetAutoFocus(false)
    p.abilitySearch:SetMaxLetters(40)
    p.abilitySearch:SetText("")
    p.abilitySearch:SetTextInsets(8, 8, 0, 0)
    p.abilitySearch:EnableMouse(true)
    p.abilitySearch:EnableKeyboard(true)
    p.abilitySearch:SetScript("OnTextChanged", function(self)
        if p.RefreshAbilityList then
            p:RefreshAbilityList()
        end
        if p.RefreshAbilityCatalog then
            p:RefreshAbilityCatalog()
        end
    end)
    p.abilitySearch:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    p.abilitySearch:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)
    p.abilitySearchHint = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    p.abilitySearchHint:SetPoint("TOPLEFT", 330, -175); p.abilitySearchHint:SetText("Поиск способности")
    p.abilitySearchResult = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    p.abilitySearchResult:SetPoint("TOPLEFT", 330, -220)
    p.abilitySearchResult:SetWidth(235)
    p.abilitySearchResult:SetJustifyH("LEFT")
    p.abilitySearchResult:SetText("")



    p.abilityListExpanded = not (DamageLifeDB and DamageLifeDB.classAbilityListCollapsed and DamageLifeDB.classAbilityListCollapsed[pageKey])
    p.abilityListToggle = CreateFrame("Button", nil, p)
    p.abilityListToggle:SetSize(92, 25)
    p.abilityListToggle:SetPoint("TOPLEFT", 555, -190)
    DamageLifeTheme:StyleNavButton(p.abilityListToggle)
    p.abilityListToggle:SetText(p.abilityListExpanded and "Скрыть список" or "Показать список")
    p.abilityListToggle:SetScript("OnClick", function()
        p.abilityListExpanded = not p.abilityListExpanded
        DamageLifeDB.classAbilityListCollapsed = DamageLifeDB.classAbilityListCollapsed or {}
        DamageLifeDB.classAbilityListCollapsed[pageKey] = not p.abilityListExpanded
        if p.RefreshAbilityList then p:RefreshAbilityList() end
    end)

    p.abilityEnabledOnly = check(p, "LSAbilityEnabledOnly" .. pageKey, "Только включённые", 15, -190, nil)
    p.abilityEnabledOnly:SetScript("OnClick", function(self) p.onlyEnabled = self:GetChecked() and true or false; if p.RefreshAbilityList then p:RefreshAbilityList() end end)
    p.categoryButtons = {}
    local categoryOrder = { "ALL", "DAMAGE", "HEALING", "BURST", "CONTROL", "EXECUTE", "DEFENSIVE", "UTILITY" }
    for categoryIndex, categoryKey in ipairs(categoryOrder) do
        local categoryButton = CreateFrame("Button", nil, p)
        local categoryRow = math.floor((categoryIndex - 1) / 4)
        local categoryCol = (categoryIndex - 1) % 4
        categoryButton:SetSize(95, 25); categoryButton:SetPoint("TOPLEFT", 5 + categoryCol * 100, -118 - categoryRow * 30)
        categoryButton:SetText(DLUI.classAbilityCategoryLabels[categoryKey])
        DamageLifeTheme:StyleNavButton(categoryButton)
        categoryButton:SetScript("OnClick", function()
            p.abilityFilterCategory = categoryKey
            DamageLifeDB.classAbilityFilters = DamageLifeDB.classAbilityFilters or {}
            DamageLifeDB.classAbilityFilters[pageKey] = categoryKey
            p:RefreshAbilityList()
        end)
        p.categoryButtons[categoryKey] = categoryButton
    end

    local editorTitle = p:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    editorTitle:SetPoint("TOPLEFT", 58, editorTitleY); editorTitle:SetWidth(560); editorTitle:SetJustifyH("LEFT")
    local editorIcon = p:CreateTexture(nil, "ARTWORK")
    editorIcon:SetSize(30, 30); editorIcon:SetPoint("TOPLEFT", 20, editorTitleY + 7)
    p.editorTitle, p.editorIcon = editorTitle, editorIcon
    local editorSeparator = CreateFrame("Frame", nil, p)
    editorSeparator:SetSize(620, 2); editorSeparator:SetPoint("TOPLEFT", 15, editorTitleY + 14)
    DamageLifeTheme:CreateGradientLine(editorSeparator, "TOP", 0, 620, 2)
    p.editorSeparator = editorSeparator

    p.abilityButtons, p.abilityChecks = {}, {}
    p.selectedAbility = DLUI.definitionsByClass[pageKey][1]
    function p:CreateAbilityRow(definition)
        if self.abilityButtons[definition.key] then return end
        local button = CreateFrame("Button", nil, self)
        button:SetSize(210, 38)
        button:SetText(DLUI.compactAbilityLabels[definition.key] or definition.label)
        button:SetScript("OnClick", function() if p.SelectAbility then p:SelectAbility(definition) end end)
        DamageLifeTheme:StyleNavButton(button)
        local buttonText=button:GetFontString(); buttonText:ClearAllPoints(); buttonText:SetPoint("LEFT",42,0); buttonText:SetPoint("RIGHT",-82,0); buttonText:SetJustifyH("LEFT"); buttonText:SetWordWrap(false)
        local icon=button:CreateTexture(nil,"OVERLAY"); icon:SetDrawLayer("OVERLAY",2); icon:SetSize(24,24); icon:SetPoint("LEFT",8,0)
        icon:SetTexture(select(3,GetSpellInfo(definition.spellId)) or definition.icon or "Interface\\Icons\\INV_Misc_QuestionMark"); icon:SetTexCoord(0.08,0.92,0.08,0.92)
        local categoryText=button:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); categoryText:SetPoint("RIGHT",-24,0); categoryText:SetJustifyH("RIGHT")
        local cat=definition.uiCategory or definition.category; categoryText:SetText(DLUI.classAbilityCategoryLabels[cat] or cat); local cc=DLUI.classAbilityCategoryColors[cat] or DLUI.classAbilityCategoryColors.DAMAGE; categoryText:SetTextColor(cc[1],cc[2],cc[3])
        local enabled=check(self,"LSAbilityEnabled"..definition.key,"",0,0,definition.setting); enabled:ClearAllPoints(); enabled:SetPoint("RIGHT",button,"RIGHT",-3,0); enabled:SetFrameLevel(button:GetFrameLevel()+3); enabled:EnableMouse(true); enabled:SetHitRectInsets(-4,-4,-4,-4)
        enabled:SetScript("OnClick",function(self) DamageLifeDB[definition.setting]=self:GetChecked() and true or false; if p.RefreshAbilityList then p:RefreshAbilityList() end end)
        self.abilityButtons[definition.key]=button; self.abilityChecks[definition.key]=enabled; button.category=cat; button.definition=definition
    end
    for _, rawDefinition in ipairs(DLUI.definitionsByClass[pageKey]) do p:CreateAbilityRow(rawDefinition) end





    p.abilityCatalogToggle = CreateFrame("Button", nil, p)
    p.abilityCatalogToggle:SetSize(82, 28)
    p.abilityCatalogToggle:SetPoint("TOPLEFT", 555, -225)
    p.abilityCatalogToggle:SetText("Добавить ▼")
    DamageLifeTheme:StyleNavButton(p.abilityCatalogToggle)




    p.abilityCatalogToggle:Hide()

    p.abilityCatalogDropdown = CreateFrame("Frame", nil, p)
    p.abilityCatalogDropdown:SetSize(350, 235)
    p.abilityCatalogDropdown:SetPoint("TOPLEFT", p.abilityCatalogToggle, "BOTTOMLEFT", 0, -4)
    p.abilityCatalogDropdown:SetFrameStrata("DIALOG")
    p.abilityCatalogDropdown:Hide()

    local catalogBg = p.abilityCatalogDropdown:CreateTexture(nil, "BACKGROUND")
    catalogBg:SetAllPoints()
    catalogBg:SetTexture("Interface\\AddOns\\DamageLife\\Textures\\PanelStone.tga")
    catalogBg:SetTexCoord(0, 1, 0, 1)
    catalogBg:SetVertexColor(0.72, 0.72, 0.72, 0.96)
    p.abilityCatalogDropdown:SetBackdrop({
        edgeFile = "Interface\\AddOns\\DamageLife\\Textures\\FrameBorder.tga",
        edgeSize = 10,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    p.abilityCatalogDropdown:SetBackdropBorderColor(0.65, 0.50, 0.18, 1)

    local catalogTitle = p.abilityCatalogDropdown:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    catalogTitle:SetPoint("TOPLEFT", 12, -8)
    catalogTitle:SetText("Добавить способность: " .. info[1])
    catalogTitle:SetTextColor(1, 0.82, 0.08)



    local catalogScrollName = "DamageLifeAbilityCatalogScroll" .. tostring(pageKey)
    local catalogScroll = CreateFrame("ScrollFrame", catalogScrollName, p.abilityCatalogDropdown, "UIPanelScrollFrameTemplate")
    catalogScroll:SetPoint("TOPLEFT", 8, -30)
    catalogScroll:SetPoint("BOTTOMRIGHT", -28, 8)

    local catalogContent = CreateFrame("Frame", nil, catalogScroll)
    catalogContent:SetSize(310, 1)
    catalogScroll:SetScrollChild(catalogContent)
    p.abilityCatalogContent = catalogContent

    function p:RefreshAbilityCatalog()
        if p.abilityCatalogDropdown then p.abilityCatalogDropdown:Hide() end
        if not p.abilityCatalogDropdown or not p.abilityCatalogDropdown:IsShown() then return end
        local searchText = string.lower((p.abilitySearch and p.abilitySearch:GetText()) or "")
        local filter = p.abilityFilterCategory or "ALL"

        for _, child in ipairs({catalogContent:GetChildren()}) do
            child:Hide()
            child:SetParent(nil)
        end

        local n = 0
        local catalog = DLUI.classAbilityCatalog[pageKey] or {}
        for _, entry in ipairs(catalog) do
            local key, label, spellId = entry[1], entry[2], entry[3]
            if not DLUI.abilityDefinitionExists(pageKey, spellId) then
                local haystack = string.lower(tostring(label) .. " " .. tostring(key) .. " " .. tostring(spellId))
                local category = DLUI.classifyDPSAbilityUI({ key = key, spellId = spellId, class = pageKey, label = label, category = "UTILITY" })
                local matchesSearch = searchText == "" or string.find(haystack, searchText, 1, true)
                local matchesCategory = filter == "ALL" or category == filter

                if matchesSearch and matchesCategory then
                    n = n + 1
                    local b = CreateFrame("Button", nil, catalogContent)
                    b:SetSize(300, 31)
                    b:SetPoint("TOPLEFT", 0, -(n - 1) * 34)
                    DamageLifeTheme:StyleNavButton(b)
                    local icon = b:CreateTexture(nil, "ARTWORK")
                    icon:SetSize(24, 24)
                    icon:SetPoint("LEFT", 8, 0)
                    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                    icon:SetTexture(select(3, GetSpellInfo(spellId)) or entry[4] or "Interface\\Icons\\INV_Misc_QuestionMark")
                    local text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                    text:SetPoint("LEFT", 40, 0)
                    text:SetPoint("RIGHT", -58, 0)
                    text:SetJustifyH("LEFT")
                    text:SetText(label)
                    local idText = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                    idText:SetPoint("RIGHT", -8, 0)
                    idText:SetText("[" .. tostring(spellId) .. "]")
                    idText:SetTextColor(0.78, 0.68, 0.40)
                    b:SetScript("OnClick", function()
                        local def = DLUI.addCatalogAbility(pageKey, entry)
                        if def then
                            p:CreateAbilityRow(def)
                            p:RefreshAbilityList()
                            p:RefreshAbilityCatalog()
                        end
                    end)
                end
            end
        end

        if n == 0 then
            local empty = catalogContent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            empty:SetPoint("TOPLEFT", 8, -8)
            empty:SetWidth(285)
            empty:SetJustifyH("LEFT")
            empty:SetText("Нет подходящих способностей для " .. info[1])
            catalogContent:SetHeight(30)
        else
            catalogContent:SetHeight(math.max(30, n * 34))
        end
    end

    p.abilityCatalogToggle:SetScript("OnClick", function()
        if p.abilityCatalogDropdown:IsShown() then
            p.abilityCatalogDropdown:Hide()
            p.abilityCatalogToggle:SetText("Добавить ▼")
        else
            p:RefreshAbilityCatalog()
            p.abilityCatalogDropdown:Show()
            p.abilityCatalogToggle:SetText("Добавить ▲")
        end
    end)

    p._spellNameCache = p._spellNameCache or {}
    function p:RefreshAbilityList()
        local search = self.abilitySearch and self.abilitySearch:GetText() or ""
        search = string.lower(search)
        local category = self.abilityFilterCategory or "ALL"
        local visibleIndex = 0
        local totalDefinitions = #DLUI.definitionsByClass[pageKey]
        for _, definition in ipairs(DLUI.definitionsByClass[pageKey]) do
            local button = self.abilityButtons[definition.key]
            local enabled = self.abilityChecks[definition.key]
            local spellName = ""
            if definition.spellId then
                local cached = self._spellNameCache[definition.spellId]
                if cached == nil then
                    cached = GetSpellInfo(definition.spellId) or false
                    self._spellNameCache[definition.spellId] = cached
                end
                spellName = cached == false and "" or cached
            end
            local visibleLabel = DLUI.compactAbilityLabels[definition.key] or definition.label or ""
            local text = string.lower(
                tostring(visibleLabel) .. " " ..
                tostring(definition.label or "") .. " " ..
                tostring(definition.key or "") .. " " ..
                tostring(definition.spellId or "") .. " " ..
                tostring(spellName)
            )
            local categoryOK = category == "ALL" or (definition.uiCategory or definition.category) == category
            local searchOK = search == "" or string.find(text, search, 1, true) ~= nil
            local enabledOK = not self.onlyEnabled or DamageLifeDB[definition.setting]
            local show = categoryOK and searchOK and enabledOK
            if show and self.abilityListExpanded then
                local col, row = visibleIndex % 3, math.floor(visibleIndex / 3)
                button:ClearAllPoints(); button:SetPoint("TOPLEFT", 5 + col * 220, -235 - row * 44); button:Show(); enabled:Show()
                visibleIndex = visibleIndex + 1
            else
                button:Hide(); enabled:Hide()
            end
        end
        for categoryKey, categoryButton in pairs(self.categoryButtons) do
            DamageLifeTheme:SetNavSelected(categoryButton, categoryKey == category)
        end
        if self.abilitySearchResult then
            if search ~= "" and visibleIndex == 0 then
                self.abilitySearchResult:SetText("Способности не найдены")
            elseif search ~= "" then
                self.abilitySearchResult:SetText("Найдено: " .. visibleIndex)
            else
                self.abilitySearchResult:SetText("")
            end
        end
        local rows = math.max(1, math.ceil(visibleIndex / 3))
        local dynamicEditorY
        if self.abilityListExpanded then
            dynamicEditorY = -301 - (rows - 1) * 44
        else

            dynamicEditorY = -235
        end
        self.abilityListToggle:SetText(self.abilityListExpanded and "Скрыть список" or "Показать список")

        self:SetEditorPosition(dynamicEditorY)
        self.lsContentHeight = math.max(600, -dynamicEditorY + 323 + 5 * 36 + 158)




        self:SetHeight(self.lsContentHeight)
        local parentScroll = self:GetParent()
        if parentScroll and parentScroll.SetScrollChild and parentScroll:GetScrollChild() ~= self then
            parentScroll:SetScrollChild(self)
        end
    end

    p.emoteCheck = check(p, "LSAbilityEmote" .. pageKey, "Объявлять применение в эмоции", 15, editorTitleY - 48, info[3])
    p.emoteCheck:SetScript("OnClick", function(self)
        local definition = p.selectedAbility
        if definition then
            local config = DLUI.ensureDPSAbilityConfig(definition)
            config.emote = self:GetChecked() and true or false
        end
    end)
    p.whisperCheck = check(p, "LSAbilityWhisper" .. pageKey, "Сообщать цели в личку", 15, editorTitleY - 83, info[3])
    p.whisperCheck:SetScript("OnClick", function(self)
        local definition = p.selectedAbility
        if definition and not definition.groupWide then
            local config = DLUI.ensureDPSAbilityConfig(definition)
            config.whisper = self:GetChecked() and true or false
        end
    end)
    p.assignmentTitle = p:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    p.assignmentTitle:SetPoint("TOPLEFT", 25, editorTitleY - 118); p.assignmentTitle:SetText("Использование способности")
    p.showTargetCheck = check(p, "LSAbilityShowTarget" .. pageKey, "Показывать в окне цели", 15, editorTitleY - 145, nil)
    p.priorityCheck = check(p, "LSAbilityPriority" .. pageKey, "Учитывать в Priority", 305, editorTitleY - 145, nil)
    p.burstUseCheck = check(p, "LSAbilityBurstUse" .. pageKey, "Учитывать в Burst", 15, editorTitleY - 178, nil)
    p.controlUseCheck = check(p, "LSAbilityControlUse" .. pageKey, "Учитывать в Control", 305, editorTitleY - 178, nil)
    p.healingUseCheck = check(p, "LSAbilityHealingUse" .. pageKey, "Учитывать в исцелении", 15, editorTitleY - 211, nil)
    local function assignmentChanged(field)
        return function(self)
            local definition = p.selectedAbility
            if definition then
                local config = DLUI.ensureDPSAbilityConfig(definition)
                config[field] = self:GetChecked() and true or false
            end
        end
    end
    p.showTargetCheck:SetScript("OnClick", assignmentChanged("showInTargetWindow"))
    p.priorityCheck:SetScript("OnClick", assignmentChanged("useInPriority"))
    p.burstUseCheck:SetScript("OnClick", assignmentChanged("useInBurst"))
    p.controlUseCheck:SetScript("OnClick", assignmentChanged("useInControl"))
    p.healingUseCheck:SetScript("OnClick", function(self)
        local definition = p.selectedAbility
        if definition then
            local config = DLUI.ensureDPSAbilityConfig(definition)
            config.useInHealing = self:GetChecked() and true or false
            if DamageLifeTargetWindowInvalidateAbilityCache then
                DamageLifeTargetWindowInvalidateAbilityCache()
            end
        end
    end)

    p.groupHint = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    p.groupHint:SetPoint("TOPLEFT", 25, editorTitleY - 248); p.groupHint:SetWidth(610); p.groupHint:SetJustifyH("LEFT")
    p.groupHint:SetText("Боевой эффект: используйте настройки фразы и звука для тестирования интерфейса.")

    local phraseHint = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    phraseHint:SetPoint("TOPLEFT", 20, editorTitleY - 281); phraseHint:SetWidth(610); phraseHint:SetJustifyH("LEFT")
    phraseHint:SetText("{target} — цель, {spell} — ссылка на способность.")
    local baseLabel = p:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    baseLabel:SetPoint("TOPLEFT", 20, editorTitleY - 311); baseLabel:SetText("Базовая")
    p.phraseHint, p.baseLabel = phraseHint, baseLabel

    p.abilityPhraseChecks, p.abilityPhraseEdits = {}, {}
    p.abilityPhraseEdits[1] = edit(p, 85, editorTitleY - 323, 550, "", function(value)
        local definition = p.selectedAbility
        if definition then
            local config = DLUI.ensureDPSAbilityConfig(definition)
            config.phrases[1] = value
        end
    end, { maxLetters = 70 })
    for phraseIndex = 2, 6 do
        local index = phraseIndex
        local y = editorTitleY - 323 - (phraseIndex - 1) * 36
        local phraseCheck = check(p, "LSAbilityPhrase" .. pageKey .. index, "", 15, y - 8, info[3])
        phraseCheck:SetScript("OnClick", function(self)
            local definition = p.selectedAbility
            if definition then
                local config = DLUI.ensureDPSAbilityConfig(definition)
                config.phraseEnabled[index] = self:GetChecked() and true or false
            end
        end)
        p.abilityPhraseChecks[index] = phraseCheck
        p.abilityPhraseEdits[index] = edit(p, 50, y, 585, "", function(value)
            local definition = p.selectedAbility
            if definition then
                local config = DLUI.ensureDPSAbilityConfig(definition)
                config.phrases[index] = value
            end
        end, { maxLetters = 70 })
    end
    local lastPhraseTop = editorTitleY - 323 - 5 * 36
    p.soundCheck = check(p, "LSAbilitySound" .. pageKey, "Свой звук способности", 15, lastPhraseTop - 45, info[3])
    p.soundCheck:SetScript("OnClick", function(self)
        local definition = p.selectedAbility
        if definition and DamageLifeAbilitySounds then DamageLifeAbilitySounds:SetEnabled(definition.key, self:GetChecked()) end
    end)
    p.soundPath = p:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    p.soundPath:SetPoint("TOPLEFT", 45, lastPhraseTop - 112); p.soundPath:SetWidth(475); p.soundPath:SetJustifyH("LEFT")
    p.soundFileLabel = p:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    p.soundFileLabel:SetPoint("TOPLEFT", 45, lastPhraseTop - 80); p.soundFileLabel:SetText("Имя файла")
    p.soundFileEdit = edit(p, 125, lastPhraseTop - 70, 330, "", function(value)
        local definition = p.selectedAbility
        if definition and DamageLifeAbilitySounds and not DamageLifeAbilitySounds:SetFileName(definition.key, "Class", value) then
            DEFAULT_CHAT_FRAME:AddMessage("|cffff5555DamageLife:|r Поддерживаются файлы .ogg, .mp3 и .wav")
        end
    end, { maxLetters = 120 })
    p.soundPreview = CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
    p.soundPreview:SetSize(110, 25); p.soundPreview:SetPoint("TOPLEFT", 525, lastPhraseTop - 48); p.soundPreview:SetText("Проверить")
    p.soundPreview:SetScript("OnClick", function()
        local definition = p.selectedAbility
        if definition and DamageLifeAbilitySounds then DamageLifeAbilitySounds:Play(definition.key, "Class", true) end
    end)
    p.lsContentHeight = math.max(600, -lastPhraseTop + 158)

    p.editorObjects = { editorTitle, editorIcon, editorSeparator, p.emoteCheck, p.whisperCheck, p.assignmentTitle, p.showTargetCheck, p.priorityCheck, p.burstUseCheck, p.controlUseCheck, p.healingUseCheck, phraseHint, baseLabel, p.abilityPhraseEdits[1], p.soundCheck, p.soundPath, p.soundFileLabel, p.soundFileEdit, p.soundPreview }
    function p:SetEditorPosition(baseY)
        editorTitle:ClearAllPoints(); editorTitle:SetPoint("TOPLEFT", 58, baseY)
        editorIcon:ClearAllPoints(); editorIcon:SetPoint("TOPLEFT", 20, baseY + 7)
        editorSeparator:ClearAllPoints(); editorSeparator:SetPoint("TOPLEFT", 15, baseY + 14)
        self.emoteCheck:ClearAllPoints(); self.emoteCheck:SetPoint("TOPLEFT", 15, baseY - 48)
        self.whisperCheck:ClearAllPoints(); self.whisperCheck:SetPoint("TOPLEFT", 15, baseY - 83)
        self.assignmentTitle:ClearAllPoints(); self.assignmentTitle:SetPoint("TOPLEFT", 25, baseY - 118)
        self.showTargetCheck:ClearAllPoints(); self.showTargetCheck:SetPoint("TOPLEFT", 15, baseY - 145)
        self.priorityCheck:ClearAllPoints(); self.priorityCheck:SetPoint("TOPLEFT", 305, baseY - 145)
        self.burstUseCheck:ClearAllPoints(); self.burstUseCheck:SetPoint("TOPLEFT", 15, baseY - 178)
        self.controlUseCheck:ClearAllPoints(); self.controlUseCheck:SetPoint("TOPLEFT", 305, baseY - 178)
        self.healingUseCheck:ClearAllPoints(); self.healingUseCheck:SetPoint("TOPLEFT", 15, baseY - 211)
        self.groupHint:ClearAllPoints(); self.groupHint:SetPoint("TOPLEFT", 25, baseY - 248)
        phraseHint:ClearAllPoints(); phraseHint:SetPoint("TOPLEFT", 20, baseY - 281)
        baseLabel:ClearAllPoints(); baseLabel:SetPoint("TOPLEFT", 20, baseY - 311)
        self.abilityPhraseEdits[1]:ClearAllPoints(); self.abilityPhraseEdits[1]:SetPoint("TOPLEFT", 85, baseY - 323)
        for i = 2, 6 do
            local y = baseY - 323 - (i - 1) * 36
            self.abilityPhraseChecks[i]:ClearAllPoints(); self.abilityPhraseChecks[i]:SetPoint("TOPLEFT", 15, y - 8)
            self.abilityPhraseEdits[i]:ClearAllPoints(); self.abilityPhraseEdits[i]:SetPoint("TOPLEFT", 50, y)
        end
        local lastPhraseTop = baseY - 323 - 5 * 36
        self.soundCheck:ClearAllPoints(); self.soundCheck:SetPoint("TOPLEFT", 15, lastPhraseTop - 45)
        self.soundPath:ClearAllPoints(); self.soundPath:SetPoint("TOPLEFT", 45, lastPhraseTop - 112)
        self.soundFileLabel:ClearAllPoints(); self.soundFileLabel:SetPoint("TOPLEFT", 45, lastPhraseTop - 80)
        self.soundFileEdit:ClearAllPoints(); self.soundFileEdit:SetPoint("TOPLEFT", 125, lastPhraseTop - 70)
        self.soundPreview:ClearAllPoints(); self.soundPreview:SetPoint("TOPLEFT", 525, lastPhraseTop - 48)
        self.editorTitleY = baseY
    end
    for i = 2, 6 do
        table.insert(p.editorObjects, p.abilityPhraseChecks[i])
        table.insert(p.editorObjects, p.abilityPhraseEdits[i])
    end
    function p:SetEditorExpanded(expanded)
        self.editorExpanded = expanded and true or false
        for _, object in ipairs(self.editorObjects) do if expanded then object:Show() else object:Hide() end end
        if not expanded then
            self.whisperCheck:Hide(); self.groupHint:Hide()
        elseif self.selectedAbility and self.selectedAbility.whisperOnly then
            self.emoteCheck:Hide(); self.groupHint:Hide(); self.whisperCheck:Show()
        elseif self.selectedAbility and self.selectedAbility.groupWide then
            self.whisperCheck:Hide(); self.groupHint:Show()
        else
            self.groupHint:Hide(); self.whisperCheck:Show()
        end
    end

    function p:SelectAbility(definition)
        if not definition then return end
        self.selectedAbility = definition
        DamageLifeDB.selectedAbilityTabs = DamageLifeDB.selectedAbilityTabs or {}
        DamageLifeDB.selectedAbilityTabs[pageKey] = definition.key
        local config = DLUI.ensureDPSAbilityConfig(definition)
        editorIcon:SetTexture(select(3, GetSpellInfo(definition.spellId)) or definition.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        editorTitle:SetText(T("ABILITY_" .. definition.key, definition.label) .. "  |cffaaaaaa[" .. (DLUI.classAbilityCategoryLabels[definition.uiCategory or definition.category] or definition.uiCategory or definition.category or "Урон") .. "]|r")
        local announceLabel = _G[p.emoteCheck:GetName() .. "Text"]
        if announceLabel then
            announceLabel:SetText(definition.announcementChannel == "YELL" and T("ABILITY_YELL", "Объявлять применение криком (/к)") or T("ABILITY_EMOTE", "Объявлять применение в эмоции"))
        end
        if definition.announcementChannel == "YELL" then
            self.groupHint:SetText(T("ABILITY_GROUP_YELL", "Боевой эффект: фраза и звук пока используются только для тестирования интерфейса."))
        else
            self.groupHint:SetText(T("ABILITY_GROUP", "Боевой эффект: используйте настройки фразы и звука для тестирования интерфейса."))
        end
        if (definition.uiCategory or definition.category) == "HEALING" then
            self.groupHint:SetText("Если включено «Учитывать в исцелении», способность участвует в системе исцеления и может отображаться в третьем разделе «ИСЦЕЛЕНИЕ» окна цели.")
        end
        for abilityKey, button in pairs(self.abilityButtons) do DamageLifeTheme:SetNavSelected(button, abilityKey == definition.key) end
        self.emoteCheck:SetChecked(config.emote)
        self.showTargetCheck:SetChecked(config.showInTargetWindow == true)
        self.priorityCheck:SetChecked(config.useInPriority == true)
        self.burstUseCheck:SetChecked(config.useInBurst == true)
        self.controlUseCheck:SetChecked(config.useInControl == true)
        local isHealingAbility = (definition.uiCategory or definition.category) == "HEALING"
        if isHealingAbility then
            self.healingUseCheck:Show()
        else
            self.healingUseCheck:Hide()
        end
        self.healingUseCheck:SetChecked(config.useInHealing == true)
        if definition.whisperOnly then
            self.emoteCheck:Hide(); self.groupHint:Hide(); self.whisperCheck:Show(); self.whisperCheck:SetChecked(config.whisper)
        elseif definition.groupWide then
            self.whisperCheck:Hide(); self.groupHint:Show()
        else
            self.groupHint:Hide(); self.whisperCheck:Show(); self.whisperCheck:SetChecked(config.whisper)
        end
        for i = 1, 6 do
            if i > 1 then self.abilityPhraseChecks[i]:SetChecked(config.phraseEnabled[i]) end
            if not self.abilityPhraseEdits[i]:HasFocus() then self.abilityPhraseEdits[i]:SetText(config.phrases[i] or "") end
        end
        if DamageLifeAbilitySounds then
            self.soundCheck:SetChecked(DamageLifeAbilitySounds:IsEnabled(definition.key))
            if not self.soundFileEdit:HasFocus() then self.soundFileEdit:SetText(DamageLifeAbilitySounds:GetFileName(definition.key, "Class")) end
            self.soundPath:SetText("Файл: " .. DamageLifeAbilitySounds:GetFolderHint(definition.key, "Class"))
        end
        self:SetEditorExpanded(DamageLifeDB[definition.setting])
    end

    p.detailObjects = {}
    for _, child in ipairs({ p:GetChildren() }) do
        if not preservedChildren[child] and child ~= p.abilitySearch and child ~= p.abilityListToggle and child ~= p.abilityCatalogToggle and child ~= p.abilityCatalogDropdown then
            table.insert(p.detailObjects, child)
        end
    end
    for _, region in ipairs({ p:GetRegions() }) do if not preservedRegions[region] then table.insert(p.detailObjects, region) end end
    function p:SetDetailsExpanded(expanded)
        for _, object in ipairs(self.detailObjects) do if expanded then object:Show() else object:Hide() end end
        if expanded and self.selectedAbility then
            DLUI.ensureDPSAbilityConfig(self.selectedAbility)
            self:SelectAbility(self.selectedAbility)
        end
    end
    local classPage = p
    refreshers[pageKey] = function()
        classPage.master:SetChecked(DamageLifeDB[pageInfo[3]])
        for _, definition in ipairs(DLUI.definitionsByClass[pageKey]) do classPage.abilityChecks[definition.key]:SetChecked(DamageLifeDB[definition.setting]) end
        local selectedKey = DamageLifeDB.selectedAbilityTabs and DamageLifeDB.selectedAbilityTabs[pageKey]
        if selectedKey then
            for _, definition in ipairs(DLUI.definitionsByClass[pageKey]) do if definition.key == selectedKey then classPage.selectedAbility = definition; break end end
        end


        classPage.editorExpanded = classPage.editorExpanded == true
        classPage:SetDetailsExpanded(classPage.editorExpanded)
        if classPage.selectedAbility then classPage:SelectAbility(classPage.selectedAbility) end
        classPage:RefreshAbilityList()
    end
    p:RefreshAbilityList()
end





function DamageLife_RefreshClassAbilityPages()
    for classKey, page in pairs(pages) do
        if page and page.abilityButtons and DLUI.definitionsByClass[classKey] then
            for _, definition in ipairs(DLUI.definitionsByClass[classKey]) do
                if not page.abilityButtons[definition.key] and page.CreateAbilityRow then
                    page:CreateAbilityRow(definition)
                end
            end
            if page.selectedAbility == nil then
                local selectedKey = DamageLifeDB.selectedAbilityTabs and DamageLifeDB.selectedAbilityTabs[classKey]
                if selectedKey then
                    for _, definition in ipairs(DLUI.definitionsByClass[classKey]) do
                        if definition.key == selectedKey then
                            page.selectedAbility = definition
                            break
                        end
                    end
                end
            end
            if page.RefreshAbilityList then page:RefreshAbilityList() end
            if page.SetHeight then page:SetHeight(page.lsContentHeight or 600) end
            local scroll = page:GetParent()
            if scroll and scroll.SetScrollChild then scroll:SetScrollChild(page) end
            if page.RefreshAbilityCatalog then page:RefreshAbilityCatalog() end
            if page.selectedAbility and page.SelectAbility then page:SelectAbility(page.selectedAbility) end
        end
    end
end




























































































































































DLUI.preferences = makePage("PREFERENCES")
pageTitle(DLUI.preferences, "Внешний вид", "Настройка внешнего вида интерфейса DamageLife.")

DLUI.fontLabel = DLUI.preferences:CreateFontString(nil, "ARTWORK", "GameFontNormal")
DLUI.fontLabel:SetPoint("TOPLEFT", 32, -104); DLUI.fontLabel:SetText("Шрифт интерфейса")
DLUI.fontHint = DLUI.preferences:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.fontHint:SetPoint("TOPLEFT", 32, -174); DLUI.fontHint:SetWidth(610); DLUI.fontHint:SetJustifyH("LEFT")
DLUI.fontHint:SetTextColor(0.72, 0.72, 0.72); DLUI.fontHint:SetText("Выбранный шрифт применяется ко всем окнам DamageLife и сохраняется для следующего входа в игру.")

DLUI.fontDefs = {
    { key = "STANDARD", label = "Standard" },
    { key = "FRITZ", label = "Fritz Quadrata Cyri" },
    { key = "MONTSERRAT", label = "Montserrat" },
    { key = "BEBAS", label = "Bebas Neue Regular" },
    { key = "AKZIDENZ", label = "Akzidenz-Grotesk Pro", needsFile = true },
    { key = "MORPHEUS", label = "Morpheus" },
}
DLUI.fontButton = CreateFrame("Button", nil, DLUI.preferences)
DLUI.fontButton:SetSize(350, 34); DLUI.fontButton:SetPoint("TOPLEFT", 32, -128); DLUI.fontButton:SetText("Fritz Quadrata Cyri")
DLUI.fontButtonText = DLUI.fontButton:GetFontString(); DLUI.fontButtonText:ClearAllPoints(); DLUI.fontButtonText:SetPoint("LEFT", 12, 0); DLUI.fontButtonText:SetPoint("RIGHT", -34, 0); DLUI.fontButtonText:SetJustifyH("LEFT")
DLUI.fontArrow = DLUI.fontButton:CreateFontString(nil, "OVERLAY", "GameFontNormal")
DLUI.fontArrow:SetPoint("RIGHT", -12, 0); DLUI.fontArrow:SetText("")
DamageLifeTheme:StyleButton(DLUI.fontButton)

DLUI.fontPopup = CreateFrame("Frame", nil, UIParent)
DLUI.fontPopup:SetSize(350, 202)
DLUI.fontPopup:SetPoint("TOPLEFT", DLUI.fontButton, "BOTTOMLEFT", 0, -3)
DLUI.fontPopup:SetFrameStrata("TOOLTIP")
DLUI.fontPopup:SetFrameLevel(200)
DLUI.fontPopup:EnableMouse(true)
DLUI.fontPopup:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 10, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
DLUI.fontPopup:SetBackdropColor(0.018, 0.012, 0.008, 0.98); DLUI.fontPopup:SetBackdropBorderColor(0.7, 0.5, 0.08, 1); DLUI.fontPopup:Hide()
DLUI.fontRows = {}
function DLUI.selectFont(definition)
    DamageLifeDB.fontKey = definition.key
    DLUI.fontButton:SetText(definition.label)
    for key, row in pairs(DLUI.fontRows) do DamageLifeTheme:SetNavSelected(row, key == definition.key) end
    DLUI.fontPopup:Hide()
    DamageLifeTheme:SetFont(definition.key)
end
for i, definition in ipairs(DLUI.fontDefs) do
    local fontDefinition = definition
    local row = CreateFrame("Button", nil, DLUI.fontPopup); row:SetSize(338, 31); row:SetPoint("TOPLEFT", 6, -6 - (i - 1) * 31); row:SetText(fontDefinition.label)
    DamageLifeTheme:StyleNavButton(row)
    row:SetFrameLevel(DLUI.fontPopup:GetFrameLevel() + 2)
    local rowText = row:GetFontString(); rowText:ClearAllPoints(); rowText:SetPoint("LEFT", 12, 0); rowText:SetPoint("RIGHT", -12, 0); rowText:SetJustifyH("LEFT")
    row:SetScript("OnClick", function() DLUI.selectFont(fontDefinition) end)
    if fontDefinition.needsFile then
        row:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText("Akzidenz-Grotesk Pro", 1, 0.82, 0)
            GameTooltip:AddLine("Для этого коммерческого шрифта нужен лицензированный файл. Пока используется Standard.", 1, 1, 1, true); GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    DLUI.fontRows[fontDefinition.key] = row
end
DLUI.fontButton:SetScript("OnClick", function() if DLUI.fontPopup:IsShown() then DLUI.fontPopup:Hide() else DLUI.fontPopup:Show() end end)

refreshers.PREFERENCES = function()
    local wanted = DamageLifeDB.fontKey or "FRITZ"
    local selectedDefinition = DLUI.fontDefs[2]
    for _, definition in ipairs(DLUI.fontDefs) do if definition.key == wanted then selectedDefinition = definition; break end end
    DLUI.selectFont(selectedDefinition)
end






DLUI.overview = makePage("OVERVIEW")
DLUI.overviewScroll = createSafeScrollFrame("LSOverviewScrollFrame", DLUI.overview)
DLUI.overviewScroll:SetPoint("TOPLEFT", 0, 0)
DLUI.overviewScroll:SetPoint("BOTTOMRIGHT", -24, 0)

DLUI.overviewChild = CreateFrame("Frame", nil, DLUI.overviewScroll)


DLUI.overviewChild:SetSize(690, 2700)
DLUI.overviewScroll:SetScrollChild(DLUI.overviewChild)
DLUI.overviewScroll:lsRebind()



local function advisorActionButton(parent, text, x, y, width, callback)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width or 150, 26)
    b:SetPoint("TOPLEFT", x, y)
    b:SetText(text)
    b:SetFrameLevel((parent:GetFrameLevel() or 0) + 20)
    b:EnableMouse(true)
    b:RegisterForClicks("LeftButtonUp")
    b:SetScript("OnClick", function(self)
        if callback then callback(self) end
    end)
    if DamageLifeTheme and DamageLifeTheme.StyleButton then DamageLifeTheme:StyleButton(b) end

    b:SetScript("OnClick", function(self) if callback then callback(self) end end)
    return b
end

local function advisorCheck(parent, name, text, x, y, section, callback)
    local c = CreateFrame("CheckButton", name, parent, "UICheckButtonTemplate")
    c:SetSize(24, 24); c:SetPoint("TOPLEFT", x, y); c:SetFrameLevel((parent:GetFrameLevel() or 0) + 20)
    local label = c:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", c, "RIGHT", 4, 0); label:SetWidth(390); label:SetJustifyH("LEFT"); label:SetText(text); label:SetTextColor(0.92,0.92,0.92,1)
    c.label = label; c:EnableMouse(true); c:RegisterForClicks("LeftButtonUp")
    c:SetScript("OnClick", function(self)
        local value = self:GetChecked() and true or false
        if DamageLifeCombatAdvisor then DamageLifeCombatAdvisor:SetEnabled(section, value) end
        if callback then callback(value) end
    end)
    return c
end

local function advisorLock(parent, name, text, x, y, section)
    local c = CreateFrame("CheckButton", name, parent, "UICheckButtonTemplate")
    c:SetSize(24,24); c:SetPoint("TOPLEFT", x,y); c:SetFrameLevel((parent:GetFrameLevel() or 0)+20)
    local label=c:CreateFontString(nil,"OVERLAY","GameFontNormal"); label:SetPoint("LEFT",c,"RIGHT",4,0); label:SetText(text); label:SetTextColor(0.92,0.92,0.92,1); c.label=label
    c:EnableMouse(true); c:RegisterForClicks("LeftButtonUp")
    c:SetScript("OnClick",function(self) if DamageLifeCombatAdvisor then DamageLifeCombatAdvisor:SetLocked(section,self:GetChecked() and true or false) end end)
    return c
end


DLUI.castAdvisorPage = makePage("CAST_ADVISOR")
pageTitle(DLUI.castAdvisorPage, "Сбитие каста", "Большое экранное предупреждение о важном прерываемом касте врага, особенно о лечении.")

DLUI.castAdvisorEnabled = advisorCheck(DLUI.castAdvisorPage, "DLCastAdvisorEnabled", "Включить предупреждения о важных кастах", 20, -78, "cast")
DLUI.castAdvisorLocked = advisorLock(DLUI.castAdvisorPage, "DLCastAdvisorLocked", "Закрепить текст", 450, -78, "cast")
DLUI.castAdvisorSize = slider(DLUI.castAdvisorPage, "DLCastAdvisorSize", "Размер текста", 20, -132, 300, 14, 40, 1, "combatAdvisorCastSize")
DLUI.castAdvisorSize.lsLabel = DLUI.castAdvisorPage:CreateFontString(nil,"OVERLAY","GameFontNormal"); DLUI.castAdvisorSize.lsLabel:SetPoint("TOP",DLUI.castAdvisorSize,"TOP",0,18); DLUI.castAdvisorSize.lsLabel:SetText("Размер текста: 26")
DLUI.castAdvisorSize:SetScript("OnValueChanged", function(self, value)
    value = math.floor(value + 0.5)
    self.lsLabel:SetText("Размер текста: " .. value)
    DamageLifeDB.combatAdvisor = DamageLifeDB.combatAdvisor or {}
    DamageLifeDB.combatAdvisor.cast = DamageLifeDB.combatAdvisor.cast or {}
    DamageLifeDB.combatAdvisor.cast.size = value
    if DamageLifeCombatAdvisor then DamageLifeCombatAdvisor:SetSize("cast", value) end
end)
DLUI.castAdvisorBold = check(DLUI.castAdvisorPage, "DLCastAdvisorBold", "Жирный текст", 20, -172, nil, function(v)
    if DamageLifeCombatAdvisor then DamageLifeCombatAdvisor:SetBold("cast", v) end
end)
DLUI.castAdvisorColor = advisorActionButton(DLUI.castAdvisorPage, "Цвет текста", 170, -170, 150, function()
    if not DamageLifeCombatAdvisor then return end
    DamageLifeCombatAdvisor:Refresh()
    local db=DamageLifeDB.combatAdvisor.cast
    local old={db.color[1],db.color[2],db.color[3]}
    if ColorPickerFrame then
        ColorPickerFrame.func=function()
            local r,g,b=ColorPickerFrame:GetColorRGB()
            DamageLifeCombatAdvisor:SetColor("cast",r,g,b,1)
        end
        ColorPickerFrame.cancelFunc=function()
            DamageLifeCombatAdvisor:SetColor("cast",old[1],old[2],old[3],1)
        end
        ColorPickerFrame:SetColorRGB(db.color[1],db.color[2],db.color[3]); ColorPickerFrame:Show()
    end
end)
DLUI.castAdvisorPreview = advisorActionButton(DLUI.castAdvisorPage, "Проверить предупреждение", 340, -170, 190, function()
    if DamageLifeCombatAdvisor then DamageLifeCombatAdvisor:Preview("cast") end
end)
DLUI.castAdvisorSound = advisorActionButton(DLUI.castAdvisorPage, "Проверить звук", 20, -208, 140, function()
    if DamageLifeCombatAdvisor then DamageLifeCombatAdvisor:TestSound() end
end)
DLUI.castAdvisorHint = DLUI.castAdvisorPage:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
DLUI.castAdvisorHint:SetPoint("TOPLEFT",20,-246); DLUI.castAdvisorHint:SetWidth(610); DLUI.castAdvisorHint:SetJustifyH("LEFT")
DLUI.castAdvisorHint:SetText("Формат: !!! СБЕЙТЕ КАСТ !!! → имя врага → класс/спек → способность. Текст можно закрепить и свободно перемещать по всему экрану.")

DLUI.castQuiet=check(DLUI.castAdvisorPage,"DLCastQuiet","Тихий режим: звук только в начале каста",20,-286,nil,function(value)
    DamageLifeCombatAdvisor:SetCastQuiet(value)
end)
DLUI.castIntervals={}
for i,value in ipairs({1.5,2,3}) do
    local interval=value
    DLUI.castIntervals[i]=advisorActionButton(DLUI.castAdvisorPage,"Повтор: "..value.." с",20+(i-1)*175,-324,165,function()
        DamageLifeCombatAdvisor:SetCastSoundInterval(interval)
        refreshers.CAST_ADVISOR()
    end)
end
DLUI.castRepeatHint=DLUI.castAdvisorPage:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
DLUI.castRepeatHint:SetPoint("TOPLEFT",20,-364); DLUI.castRepeatHint:SetWidth(610);DLUI.castRepeatHint:SetJustifyH("LEFT")


DLUI.critAdvisorPage = makePage("CRIT_ADVISOR")
pageTitle(DLUI.critAdvisorPage, "Критический ориентир", "Базовый шанс крита изученных атак и наблюдаемые криты по текущей вражеской цели.")

DLUI.critAdvisorEnabled = advisorCheck(DLUI.critAdvisorPage, "DLCritAdvisorEnabled", "Включить критический ориентир", 20, -78, "crit")
DLUI.critAdvisorLocked = advisorLock(DLUI.critAdvisorPage, "DLCritAdvisorLocked", "Закрепить текст", 450, -78, "crit")
DLUI.critAdvisorSize = slider(DLUI.critAdvisorPage, "DLCritAdvisorSize", "Размер текста", 20, -132, 300, 14, 36, 1, "combatAdvisorCritSize")
DLUI.critAdvisorSize.lsLabel = DLUI.critAdvisorPage:CreateFontString(nil,"OVERLAY","GameFontNormal"); DLUI.critAdvisorSize.lsLabel:SetPoint("TOP",DLUI.critAdvisorSize,"TOP",0,18); DLUI.critAdvisorSize.lsLabel:SetText("Размер текста: 20")
DLUI.critAdvisorSize:SetScript("OnValueChanged", function(self, value)
    value = math.floor(value + 0.5)
    self.lsLabel:SetText("Размер текста: " .. value)
    DamageLifeDB.combatAdvisor = DamageLifeDB.combatAdvisor or {}
    DamageLifeDB.combatAdvisor.crit = DamageLifeDB.combatAdvisor.crit or {}
    DamageLifeDB.combatAdvisor.crit.size = value
    if DamageLifeCombatAdvisor then DamageLifeCombatAdvisor:SetSize("crit", value) end
end)
DLUI.critAdvisorBold = check(DLUI.critAdvisorPage, "DLCritAdvisorBold", "Жирный текст", 20, -172, nil, function(v)
    if DamageLifeCombatAdvisor then DamageLifeCombatAdvisor:SetBold("crit", v) end
end)
DLUI.critAdvisorColor = advisorActionButton(DLUI.critAdvisorPage, "Цвет текста", 170, -170, 150, function()
    if not DamageLifeCombatAdvisor then return end
    DamageLifeCombatAdvisor:Refresh()
    local db=DamageLifeDB.combatAdvisor.crit
    local old={db.color[1],db.color[2],db.color[3]}
    if ColorPickerFrame then
        ColorPickerFrame.func=function()
            local r,g,b=ColorPickerFrame:GetColorRGB()
            DamageLifeCombatAdvisor:SetColor("crit",r,g,b,1)
        end
        ColorPickerFrame.cancelFunc=function()
            DamageLifeCombatAdvisor:SetColor("crit",old[1],old[2],old[3],1)
        end
        ColorPickerFrame:SetColorRGB(db.color[1],db.color[2],db.color[3]); ColorPickerFrame:Show()
    end
end)
DLUI.critAdvisorPreview=advisorActionButton(DLUI.critAdvisorPage, "Проверить крит", 340, -170, 150, function()
    if DamageLifeCombatAdvisor then DamageLifeCombatAdvisor:Preview("crit") end
end)
DLUI.critAdvisorHint=DLUI.critAdvisorPage:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
DLUI.critAdvisorHint:SetPoint("TOPLEFT",20,-212); DLUI.critAdvisorHint:SetWidth(610); DLUI.critAdvisorHint:SetJustifyH("LEFT")
DLUI.critAdvisorHint:SetText("Шанс из характеристик не учитывает все таланты и защиту цели. Урон — диапазон минимум трёх замеченных критов; это история, не прогноз. Без данных — нет данных.")

DLUI._combatAdvisorRefreshersInstalled=true
refreshers.CAST_ADVISOR=function()
    local db=DamageLifeDB.combatAdvisor or {}; local s=db.cast or {}
    DLUI.castQuiet:SetChecked(s.quiet==true)
    DLUI.castRepeatHint:SetText("Интервал: "..DamageLifeCombatAdvisor:GetCastSoundInterval().." с. Текст остаётся до конца каста. В тихом режиме повтор звука отключён.")
    DLUI.castAdvisorEnabled:SetChecked(s.enabled~=false); DLUI.castAdvisorLocked:SetChecked(s.locked~=false)
    DLUI.castAdvisorSize:SetValue(tonumber(s.size) or 26); DLUI.castAdvisorBold:SetChecked(s.bold~=false)
    if DLUI.castAdvisorColor.swatch and s.color then DLUI.castAdvisorColor.swatch:SetVertexColor(s.color[1],s.color[2],s.color[3],1) end
end
refreshers.CRIT_ADVISOR=function()
    local db=DamageLifeDB.combatAdvisor or {}; local s=db.crit or {}
    DLUI.critAdvisorEnabled:SetChecked(s.enabled~=false); DLUI.critAdvisorLocked:SetChecked(s.locked~=false)
    DLUI.critAdvisorSize:SetValue(tonumber(s.size) or 20); DLUI.critAdvisorBold:SetChecked(s.bold~=false)
    if DLUI.critAdvisorColor.swatch and s.color then DLUI.critAdvisorColor.swatch:SetVertexColor(s.color[1],s.color[2],s.color[3],1) end
end





DLUI.tacticalPage=makePage("TACTICAL")
pageTitle(DLUI.tacticalPage,"Подсказки для РДД и мили","Дистанция проверяется по изученным способностям. нет данных означает отсутствие достоверных данных.")
DLUI.tacticalEnabled=check(DLUI.tacticalPage,"DLTacticalEnabled","Дистанция, контроль и защита цели",20,-78,"tactical.enabled")
DLUI.tacticalLocked=check(DLUI.tacticalPage,"DLTacticalLocked","Закрепить строку подсказок",380,-78,"tactical.locked")
DLUI.castTarget=check(DLUI.tacticalPage,"DLCastTarget","Важные касты цели",20,-114,"tactical.target")
DLUI.castFocus=check(DLUI.tacticalPage,"DLCastFocus","Важные касты фокуса",380,-114,"tactical.focus")
DLUI.importantOnly=check(DLUI.tacticalPage,"DLImportantOnly","Только важные уведомления (без повторного звука каста)",20,-150,nil,function(v) DamageLifeProfiles:SetDetail(v and "IMPORTANT" or "FULL") end)
DLUI.tacticalRangeNote=DLUI.tacticalPage:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
DLUI.tacticalRangeNote:SetPoint("TOPLEFT",20,-198);DLUI.tacticalRangeNote:SetText("ID способности для дистанции (пусто — авто):")
DLUI.tacticalRange=edit(DLUI.tacticalPage,380,-190,180,"",function(value)
    local id=tonumber(value)
    if value=="" or (id and DamageLifeCombatAdvisor:Learned(id)) then
        DamageLifeCombatAdvisor:TacticalSettings().rangeSpell=id
    else
        DEFAULT_CHAT_FRAME:AddMessage("DamageLife: укажите ID изученной способности.")
    end
end)
DLUI.tacticalPresets={}
for i,item in ipairs({{"ARENA","Арена"},{"BG","БГ"},{"MINIMAL","Минимум уведомлений"}}) do
    local key=item[1]
    DLUI.tacticalPresets[i]=advisorActionButton(DLUI.tacticalPage,item[2],20+(i-1)*200,-235,190,function()
        DamageLifeProfiles:ApplyPreset(key);refreshers.TACTICAL();refreshers.CAST_ADVISOR()
    end)
end
DLUI.recoverWindows=advisorActionButton(DLUI.tacticalPage,"Вернуть окна на экран",20,-278,250,function() DamageLifeCompletion:RecoverWindows() end)
DLUI.presetNote=DLUI.tacticalPage:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
DLUI.presetNote:SetPoint("TOPLEFT",20,-320);DLUI.presetNote:SetWidth(620);DLUI.presetNote:SetJustifyH("LEFT")
DLUI.presetNote:SetText("Профили меняют уведомления и отслеживание фокуса. В режиме минимума остаются контроль, добивание и тактические предупреждения. Позиции и ваши фразы сохраняются.")
refreshers.TACTICAL=function()
    local t=DamageLifeCombatAdvisor:TacticalSettings()
    DLUI.tacticalEnabled:SetChecked(t.enabled~=false);DLUI.tacticalLocked:SetChecked(t.locked~=false)
    DLUI.castTarget:SetChecked(t.target~=false);DLUI.castFocus:SetChecked(t.focus==true)
    DLUI.importantOnly:SetChecked(DamageLifeDB.notificationDetail=="IMPORTANT")
    DLUI.tacticalRange:SetText(t.rangeSpell and tostring(t.rangeSpell) or "")
    if DLUI.smartTeamSounds then DLUI.smartTeamSounds:SetChecked(DamageLifeDB.smartNotifications~=false) end
    if DLUI.autoProfileToggle then DLUI.autoProfileToggle:SetChecked(DamageLifeAutoProfiles:Config().enabled) end
    if DLUI.autoProfileStatus then
        DLUI.autoProfileStatus:SetText(DamageLifeAutoProfiles:DescribeRules())
    end
end

DLUI.combatReviewButton=advisorActionButton(DLUI.tacticalPage,"Бой: цели, отметки и журнал",320,-375,300,function() DamageLifeCombatReview:Open() end)
DLUI.teamButton=advisorActionButton(DLUI.tacticalPage,"Команда: связь и сигналы",20,-375,280,function() DamageLifeTeam:Show() end)
DLUI.smartTeamSounds=check(DLUI.tacticalPage,"DLSmartSounds","Умные звуки: второстепенные события только визуально",20,-416,nil,function(v) DamageLifeDB.smartNotifications=v end)
DLUI.autoProfileToggle=check(DLUI.tacticalPage,"DLAutoProfiles","Автоматически переключать профили",20,-455,nil,function(v)
    local ok,msg=DamageLifeAutoProfiles:SetEnabled(v)
    DLUI.autoProfileToggle:SetChecked(DamageLifeAutoProfiles:Config().enabled)
    if not ok then DEFAULT_CHAT_FRAME:AddMessage("DamageLife: "..tostring(msg)) end
end)
DLUI.autoProfileNote=DLUI.tacticalPage:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
DLUI.autoProfileNote:SetPoint("TOPLEFT",20,-490); DLUI.autoProfileNote:SetWidth(620); DLUI.autoProfileNote:SetJustifyH("LEFT")
DLUI.autoProfileNote:SetText("Сохраните нужные настройки в слот на странице профилей. Здесь укажите слот 1–5 (0 — убрать правило) и нажмите режим. В бою переключение откладывается. Без правила возвращаются настройки, бывшие до включения автопрофилей.")
DLUI.autoProfileSlot=edit(DLUI.tacticalPage,25,-548,90,"1",function()end)
DLUI.autoProfileSpecialized=check(DLUI.tacticalPage,"DLAutoProfileSpec","Только текущая специализация и набор талантов",135,-548,nil,function()end)
DLUI.autoProfileStatus=DLUI.tacticalPage:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
DLUI.autoProfileStatus:SetPoint("TOPLEFT",20,-627); DLUI.autoProfileStatus:SetWidth(620); DLUI.autoProfileStatus:SetJustifyH("LEFT")
for i,item in ipairs({{"ARENA","Арена"},{"BG","БГ"},{"WORLD","Мир / подземелья"}}) do
    local key,label=item[1],item[2]
    advisorActionButton(DLUI.tacticalPage,label,20+(i-1)*200,-590,190,function()
        local ok,msg=DamageLifeAutoProfiles:SetRule(key,DLUI.autoProfileSlot:GetText(),DLUI.autoProfileSpecialized:GetChecked())
        DLUI.autoProfileStatus:SetText(ok and DamageLifeAutoProfiles:DescribeRules() or msg); if ok then DamageLifeAutoProfiles:Tick() end
    end)
end
DLUI.tacticalPage:SetHeight(710)

DLUI.overviewSections = {

    { page = DLUI.preferences,       height = 220 },
    { page = DLUI.general,           height = 470 },

    { page = DLUI.targetWindowsPage, height = 790 },
    { page = DLUI.castAdvisorPage,   height = 416 },
    { page = DLUI.critAdvisorPage,   height = 270 },
    { page = DLUI.tacticalPage,      height = 710 },
    { page = DLUI.display,           height = 290 },
    { page = DLUI.series,            height = 540 },
    { page = DLUI.announce,          height = 555 },
}

DLUI.overviewOffset = 0
for _, section in ipairs(DLUI.overviewSections) do
    section.page:SetParent(DLUI.overviewChild)
    section.page:ClearAllPoints()
    section.page:SetPoint("TOPLEFT", DLUI.overviewChild, "TOPLEFT", 0, -DLUI.overviewOffset)
    section.page:SetSize(690, section.height)


    section.page:Show()
    for _, region in ipairs({ section.page:GetRegions() }) do
        if region:IsObjectType("FontString") and region:GetWidth() > 640 then
            region:SetWidth(620)
        end
    end
    DLUI.overviewOffset = DLUI.overviewOffset + section.height
end
DLUI.overviewChild:SetHeight(DLUI.overviewOffset)

DLUI.overviewScroll:SetScript("OnMouseWheel", function(self, delta)
    local nextValue = self:GetVerticalScroll() - delta * 55
    if nextValue < 0 then nextValue = 0 end
    local maximum = self:GetVerticalScrollRange()
    if nextValue > maximum then nextValue = maximum end
    self:SetVerticalScroll(nextValue)
end)

refreshers.OVERVIEW = function()

    local generalSections = {
        "PREFERENCES",
        "GENERAL",
        "TARGET_WINDOWS",
        "CAST_ADVISOR",
        "CRIT_ADVISOR",
        "TACTICAL",
        "DISPLAY",
        "SERIES",
        "ANNOUNCE",
    }
    for _, key in ipairs(generalSections) do
        if refreshers[key] then refreshers[key]() end
        if pages[key] then pages[key]:Show() end
    end
    DLUI.overview:Show()
end


DLUI.classes = makePage("CLASSES")
DLUI.classHolder = CreateFrame("Frame", nil, DLUI.classes); DLUI.classHolder:SetPoint("TOPLEFT", 0, -98); DLUI.classHolder:SetPoint("BOTTOMRIGHT", 0, 0)
DLUI.classScrolls = {}
DLUI.classTabs, DLUI.selectedClassPage = {}, DamageLifeDB and DamageLifeDB.selectedClassTab or "WARRIOR"
DLUI.classTabDefs = {
    { "WARRIOR", "Воин" }, { "PALADIN", "Паладин" }, { "HUNTER", "Охотник" }, { "ROGUE", "Разбойник" }, { "PRIEST", "Жрец" },
    { "SHAMAN", "Шаман" }, { "MAGE", "Маг" }, { "WARLOCK", "Чернокнижник" }, { "DRUID", "Друид" }, { "DEATHKNIGHT", "Рыцарь смерти" },
}
for _, definition in ipairs(DLUI.classTabDefs) do
    local classKey = definition[1]
    local classPage = pages[classKey]
    local classScroll = createSafeScrollFrame("DamageLifeClassScroll" .. classKey, DLUI.classHolder)
    classScroll:SetPoint("TOPLEFT", 0, 0); classScroll:SetPoint("BOTTOMRIGHT", -24, 0)
    classPage:SetParent(classScroll); classPage:ClearAllPoints(); classPage:SetPoint("TOPLEFT", 0, 0)
    classPage:SetSize(660, classPage.lsContentHeight or 600); classScroll:SetScrollChild(classPage); classScroll:lsRebind()



    classScroll:Hide()
    classScroll:SetScript("OnMouseWheel", function(self, delta)
        local nextValue = self:GetVerticalScroll() - delta * 48
        if nextValue < 0 then nextValue = 0 end
        local maximum = self:GetVerticalScrollRange(); if nextValue > maximum then nextValue = maximum end
        self:SetVerticalScroll(nextValue)
    end)
    DLUI.classScrolls[classKey] = classScroll
end
function DLUI.showClassPage(key)
    DLUI.selectedClassPage = key; DamageLifeDB.selectedClassTab = key
    for _, definition in ipairs(DLUI.classTabDefs) do
        local classKey = definition[1]
        if classKey == key then DLUI.classScrolls[classKey]:Show(); pages[classKey]:Show() else DLUI.classScrolls[classKey]:Hide(); pages[classKey]:Hide() end
        DamageLifeTheme:SetNavSelected(DLUI.classTabs[classKey], classKey == key)
        local classButtonText = DLUI.classTabs[classKey] and DLUI.classTabs[classKey]:GetFontString()
        if classButtonText then
            local rgb = DLUI.compactClassInfo[classKey] and DLUI.compactClassInfo[classKey][2]
            if type(rgb) == "table" then
                classButtonText:SetTextColor(rgb[1] or 1, rgb[2] or 0.82, rgb[3] or 0, rgb[4] or 1)
            end
        end
    end
    if refreshers[key] then refreshers[key]() end
end
for i, definition in ipairs(DLUI.classTabDefs) do
    local key = definition[1]
    local column = (i - 1) % 5
    local row = math.floor((i - 1) / 5)
    local button = CreateFrame("Button", nil, DLUI.classes)
    button:SetSize(126, 38)
    button:SetPoint("TOPLEFT", 2 + column * 132, -6 - row * 40)
    button:SetText(definition[2])
    button:SetScript("OnClick", function() DLUI.showClassPage(key) end)
    DamageLifeTheme:StyleNavButton(button)
    DLUI.classTabs[key] = button
end
refreshers.CLASSES = function()
    local wanted = DamageLifeDB.selectedClassTab or DLUI.selectedClassPage or "PRIEST"
    if not pages[wanted] then wanted = "WARRIOR" end
    DLUI.showClassPage(wanted)
end

function DLUI.buildSpecializationsPage()






DLUI.specializationPage = makePage("SPECIALIZATIONS")


DLUI.specBackdrop = DLUI.specializationPage:CreateTexture(nil, "BACKGROUND")
DLUI.specBackdrop:SetAllPoints(DLUI.specializationPage)
DLUI.specBackdrop:SetTexture("Interface\\Buttons\\WHITE8X8")
DLUI.specBackdrop:SetVertexColor(0.11, 0.12, 0.135, 0.96)
pageTitle(DLUI.specializationPage, "Специализации", "PvP-база DamageLife: специализация, роль, защиты, Burst и Control. База помогает Target Windows определять спек по Inspect и наблюдаемым способностям.")
DLUI.specResetHint = DLUI.specializationPage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.specializationPage.lsNote:SetWidth(680)
DLUI.specializationPage.lsNote:SetWordWrap(true)
DLUI.specResetHint:SetPoint("TOPLEFT", 6, -83); DLUI.specResetHint:SetWidth(430); DLUI.specResetHint:SetJustifyH("LEFT")
DLUI.specResetHint:SetText("Восстановить только настройки базы специализаций из встроенной базы 3.3.5a. Остальные настройки не сбрасываются.")
DLUI.specResetHint:SetTextColor(0.62,0.62,0.62)

DLUI.specClassTabs = {}
DLUI.specSelectedClass = DamageLifeDB.specializationSelectedClass or "WARRIOR"
DLUI.specContent = CreateFrame("Frame", nil, DLUI.specializationPage)
DLUI.specContent:SetPoint("TOPLEFT", 0, -198); DLUI.specContent:SetPoint("BOTTOMRIGHT", 0, 0)

DLUI.specScroll = createSafeScrollFrame("DamageLifeSpecializationScroll", DLUI.specContent)
DLUI.specScroll:SetPoint("TOPLEFT", 0, 0); DLUI.specScroll:SetPoint("BOTTOMRIGHT", -24, 0)
DLUI.specChild = CreateFrame("Frame", nil, DLUI.specScroll); DLUI.specChild:SetSize(700, 760); DLUI.specScroll:SetScrollChild(DLUI.specChild); DLUI.specScroll:lsRebind()
DLUI.specChild:SetScript("OnMouseWheel", function(self, delta)
    local value = DLUI.specScroll:GetVerticalScroll() - delta * 48
    if value < 0 then value = 0 end
    local max = DLUI.specScroll:GetVerticalScrollRange(); if value > max then value = max end
    DLUI.specScroll:SetVerticalScroll(value)
end)

DLUI.specReset = CreateFrame("Button", nil, DLUI.specializationPage)
DLUI.specReset:SetSize(220, 28); DLUI.specReset:SetPoint("TOPRIGHT", -8, -80); DLUI.specReset:SetText("Восстановить базу")
DamageLifeTheme:StyleNavButton(DLUI.specReset)
DLUI.specReset:SetScript("OnClick", function()


    if DamageLife_ResetSpecializationDatabase then DamageLife_ResetSpecializationDatabase() end
    if refreshers.SPECIALIZATIONS then refreshers.SPECIALIZATIONS() end
end)

function DLUI.specSpellName(id)
    local name = GetSpellInfo(tonumber(id))
    return name or ("Spell " .. tostring(id))
end

DLUI.specRoleLabels = { DAMAGER="Ближний бой", RANGED="Дальний бой", HEALER="Лекарь", UNKNOWN="Неизвестно" }
DLUI.specClassTabsDefs = DLUI.classTabDefs

function DLUI.makeSpecList(card, titleText, ids, y, color)
    local title = card:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    title:SetPoint("TOPLEFT", 10, y); title:SetText(titleText); title:SetTextColor(color[1], color[2], color[3])
    local text = card:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    text:SetPoint("TOPLEFT", 10, y - 18); text:SetWidth(190); text:SetJustifyH("LEFT"); text:SetJustifyV("TOP")
    local lines = {}
    for _, id in ipairs(ids or {}) do lines[#lines + 1] = "• " .. DLUI.specSpellName(id) end
    text:SetText(table.concat(lines, "\n"))
    text:SetWordWrap(true)
    return text
end

DLUI.specCards = {}
function DLUI.rebuildSpecCards()
    for _, card in ipairs(DLUI.specCards) do card:Hide() end
    DLUI.specCards={}
    local db = DamageLife_GetSpecializationDatabase and DamageLife_GetSpecializationDatabase() or DamageLifeDB.specializationDatabase or {}
    if DLUI.specCardsDB~=db then DLUI.specCardsByClass={}; DLUI.specCardsDB=db; DLUI.specCardsGeneration=(DLUI.specCardsGeneration or 0)+1 end
    local cached=DLUI.specCardsByClass[DLUI.specSelectedClass]
    if cached then
        DLUI.specCards=cached.cards
        for _,card in ipairs(cached.cards) do card:Show() end
        DLUI.specChild:SetHeight(cached.height); DLUI.specScroll:lsRebind(); DLUI.specScroll:SetVerticalScroll(0)
        return
    end
    local totalHeight=560
    local classDb = db[DLUI.specSelectedClass] or {}
    local names = {}
    for specKey in pairs(classDb) do names[#names + 1] = specKey end
    table.sort(names)
    local classColor = (DLUI.compactClassInfo[DLUI.specSelectedClass] and DLUI.compactClassInfo[DLUI.specSelectedClass][2]) or {1,0.82,0.1}

    for index, specKey in ipairs(names) do
        local data = classDb[specKey]
        local card = CreateFrame("Frame", nil, DLUI.specChild)
        card:SetSize(216, 520); card:SetPoint("TOPLEFT", 6 + (index - 1) * 226, -8)
        card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 8, insets = {left=2,right=2,top=2,bottom=2} })
        card:SetBackdropColor(0.015,0.012,0.008,0.90); card:SetBackdropBorderColor(classColor[1],classColor[2],classColor[3],0.75)
        local title = card:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("TOP",0,-10); title:SetText(data.label or specKey); title:SetTextColor(classColor[1],classColor[2],classColor[3])
        local role = card:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall"); role:SetPoint("TOP",0,-36); role:SetText("Роль: " .. (DLUI.specRoleLabels[data.role] or data.role or "неизвестно"))
        local enable = CreateFrame("CheckButton", "DamageLifeSpecEnabled_" .. DLUI.specCardsGeneration .. "_" .. DLUI.specSelectedClass .. "_" .. specKey, card, "InterfaceOptionsCheckButtonTemplate")
        enable:SetPoint("TOPLEFT", 4, -56)
        local enableText = _G[enable:GetName() .. "Text"]
        if enableText then enableText:SetText("Учитывать специализацию") end
        enable:SetChecked(data.enabled ~= false)
        enable:SetScript("OnClick", function(self)
            local current = DamageLifeDB.specializationDatabase[DLUI.specSelectedClass] and DamageLifeDB.specializationDatabase[DLUI.specSelectedClass][specKey]
            if current then current.enabled = self:GetChecked() and true or false end
        end)

        local info = card:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
        info:SetPoint("TOPLEFT",10,-98); info:SetWidth(195); info:SetJustifyH("LEFT")
        info:SetText("Определение: " .. tostring(#(data.signatures or {})) .. " признаков")

        local y=-122
        local function section(title,ids,color)
            if not ids or #ids==0 then return end
            local list=DLUI.makeSpecList(card,title,ids,y,color)
            y=y-30-math.max(#ids*16,list:GetStringHeight() or 0)
        end
        section("ЗАЩИТЫ",data.defensives,{0.45,0.9,0.55})
        section(data.role=="HEALER" and "УСИЛЕНИЕ / МАНА" or "BURST",data.burst,{1,0.55,0.18})
        section("КОНТРОЛЬ",data.control,{0.55,0.75,1})
        section("ИСЦЕЛЕНИЕ",data.healing,{0.5,0.9,0.75})
        card:SetHeight(math.max(520,-y+74))
        totalHeight=math.max(totalHeight,card:GetHeight()+24)

        local hint = card:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
        hint:SetPoint("BOTTOMLEFT",10,10); hint:SetWidth(195); hint:SetJustifyH("LEFT")
        hint:SetText("Возможные способности PvP-ветки. Таланты, символы и питомец могут отличаться; отсутствие наблюдений указано явно.")
        hint:SetTextColor(0.65,0.65,0.65)
        DLUI.specCards[#DLUI.specCards+1] = card
    end
    DLUI.specCardsByClass[DLUI.specSelectedClass]={cards=DLUI.specCards,height=totalHeight}
    DLUI.specChild:SetHeight(totalHeight)
    DLUI.specScroll:lsRebind()
    DLUI.specScroll:SetVerticalScroll(0)
end

for i, definition in ipairs(DLUI.specClassTabsDefs) do
    local key = definition[1]
    local b = CreateFrame("Button", nil, DLUI.specializationPage)
    b:SetSize(132, 30); b:SetPoint("TOPLEFT", 2 + ((i-1)%5)*138, -122 - math.floor((i-1)/5)*36); b:SetText(definition[2])
    DamageLifeTheme:StyleNavButton(b); DLUI.specClassTabs[key]=b
    b:SetScript("OnClick", function()
        DLUI.specSelectedClass=key; DamageLifeDB.specializationSelectedClass=key
        for k,btn in pairs(DLUI.specClassTabs) do DamageLifeTheme:SetNavSelected(btn,k==key) end
        DLUI.rebuildSpecCards()
    end)
end

refreshers.SPECIALIZATIONS = function()
    DLUI.specSelectedClass = DamageLifeDB.specializationSelectedClass or DLUI.specSelectedClass or "WARRIOR"
    if not DLUI.specClassTabs[DLUI.specSelectedClass] then DLUI.specSelectedClass="WARRIOR" end
    for k,btn in pairs(DLUI.specClassTabs) do DamageLifeTheme:SetNavSelected(btn,k==DLUI.specSelectedClass) end
    DLUI.rebuildSpecCards()
end
end

DLUI.buildSpecializationsPage()
if pages["SPECIALIZATIONS"] then pages["SPECIALIZATIONS"]:Hide() end



DLUI.controlPage = makePage("CONTROL", true); DLUI.controlPage:SetHeight(720)
pageTitle(DLUI.controlPage, "Контроль", "Уведомления о применении эффектов контроля по вашей цели.")
DLUI.controlEnabled = check(DLUI.controlPage, "LSControlAlertsEnabled", "Включить уведомления контроля", 6, -78, "controlAlertsEnabled", function(enabled)
    if DamageLifeControlAlerts then DamageLifeControlAlerts:SetEnabled(enabled) end
    if DLUI.controlPage.SetDetailsExpanded then DLUI.controlPage:SetDetailsExpanded(enabled) end
end)
DLUI.controlHint = DLUI.controlPage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.controlHint:SetPoint("TOPLEFT", 20, -102); DLUI.controlHint:SetWidth(650); DLUI.controlHint:SetHeight(42); DLUI.controlHint:SetJustifyH("LEFT"); DLUI.controlHint:SetJustifyV("TOP")
DLUI.controlHint:SetText("Выберите направление и эффект контроля для настройки сообщений.")
DLUI.controlMode = "incoming"
DLUI.controlModeButtons = {}
DLUI.controlModeHint = DLUI.controlPage:CreateFontString(nil, "ARTWORK", "GameFontNormal")
DLUI.controlModeHint:SetPoint("TOPLEFT", 20, -142); DLUI.controlModeHint:SetWidth(650); DLUI.controlModeHint:SetHeight(20); DLUI.controlModeHint:Hide() DLUI.controlModeHint:SetText("Направление контроля")
for modeIndex, modeInfo in ipairs({ {key="incoming", text="Контроль на мне"}, {key="outgoing", text="Мой контроль на врага"} }) do
    local b=CreateFrame("Button", nil, DLUI.controlPage); b:SetSize(205,30); b:SetPoint("TOPLEFT", 10 + (modeIndex-1)*215, -150); b:SetText(modeInfo.text); DamageLifeTheme:StyleNavButton(b)
    b:SetScript("OnClick", function()
        DLUI.controlMode = modeInfo.key
        DamageLifeDB.selectedControlMode = modeInfo.key






        local nextDefinition = nil
        if DLUI.selectedControl then
            local selectedKey = DLUI.selectedControl.key
            for _, definition in ipairs(DLUI.controlDefinitions) do
                if definition.key == selectedKey then
                    nextDefinition = definition
                    break
                end
            end
        end
        if not nextDefinition then
            nextDefinition = DLUI.controlDefinitions[1]
        end
        DLUI.selectControl(nextDefinition)
    end)
    DLUI.controlModeButtons[modeInfo.key]=b
end
DLUI.controlModeEnabled = check(DLUI.controlPage, "LSControlModeEnabled", "Включить выбранное направление", 20, -188, nil, function(enabled)
    if DamageLifeControlAlerts then DamageLifeControlAlerts:SetModeEnabled(DLUI.controlMode, enabled) end
end)

DLUI.controlDefinitions = (DamageLifeControlAlerts and DamageLifeControlAlerts:GetDefinitions()) or {}
DLUI.controlButtons, DLUI.controlChecks = {}, {}
DLUI.selectedControl = nil
DLUI.controlRows = math.ceil(#DLUI.controlDefinitions / 3)


DLUI.controlEditorY = -382
DLUI.controlEditorIcon = DLUI.controlPage:CreateTexture(nil, "ARTWORK")
DLUI.controlEditorIcon:SetSize(32, 32); DLUI.controlEditorIcon:SetPoint("TOPLEFT", 20, DLUI.controlEditorY + 7)
DLUI.controlEditorTitle = DLUI.controlPage:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
DLUI.controlEditorTitle:SetPoint("TOPLEFT", 60, DLUI.controlEditorY); DLUI.controlEditorTitle:SetWidth(560); DLUI.controlEditorTitle:SetJustifyH("LEFT")
DLUI.controlSeparator = CreateFrame("Frame", nil, DLUI.controlPage)
DLUI.controlSeparator:SetSize(620, 2); DLUI.controlSeparator:SetPoint("TOPLEFT", 15, DLUI.controlEditorY + 14)
DamageLifeTheme:CreateGradientLine(DLUI.controlSeparator, "TOP", 0, 620, 2)
DLUI.controlMessageHint = DLUI.controlPage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.controlMessageHint:SetPoint("TOPLEFT", 20, DLUI.controlEditorY - 86); DLUI.controlMessageHint:SetWidth(620); DLUI.controlMessageHint:SetJustifyH("LEFT")
DLUI.controlMessageHint:SetText("Шаблон для всех эффектов: Контролирую {target} с помощью {spell}!")
DLUI.controlMessageLabel = DLUI.controlPage:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
DLUI.controlMessageLabel:SetPoint("TOPLEFT", 20, DLUI.controlEditorY - 126); DLUI.controlMessageLabel:SetText("Сообщение")
DLUI.controlMessageEdit = edit(DLUI.controlPage, 105, DLUI.controlEditorY - 116, 410, "", function(value)
    if not DamageLifeControlAlerts then return end
    if DLUI.selectedControl then DamageLifeControlAlerts:SetModePhrase(DLUI.controlMode, DLUI.selectedControl, 1, value)
    else DamageLifeControlAlerts:SetInterruptMessage(value) end
end, { maxLetters = 100 })

function DLUI.nestedCheck(name, text, x, y, callback)
    local c = CreateFrame("CheckButton", name, DLUI.controlPage, "InterfaceOptionsCheckButtonTemplate")
    c:SetPoint("TOPLEFT", x, y); _G[name .. "Text"]:SetText(text)
    c:SetScript("OnClick", function(self) callback(self:GetChecked() and true or false) end)
    return c
end
DLUI.controlSayCheck = DLUI.nestedCheck("LSControlSayChannel", "Сказать", 20, DLUI.controlEditorY - 28, function(enabled)
    if not DamageLifeControlAlerts then return end
    if DLUI.selectedControl then DamageLifeControlAlerts:SetModeChannelEnabled(DLUI.controlMode, DLUI.selectedControl, "say", enabled)
    else DamageLifeControlAlerts:SetInterruptChannelEnabled("say", enabled) end
end)
DLUI.controlGroupCheck = DLUI.nestedCheck("LSControlGroupChannel", "Группа", 135, DLUI.controlEditorY - 28, function(enabled)
    if not DamageLifeControlAlerts then return end
    if DLUI.selectedControl then DamageLifeControlAlerts:SetModeChannelEnabled(DLUI.controlMode, DLUI.selectedControl, "group", enabled)
    else DamageLifeControlAlerts:SetInterruptChannelEnabled("group", enabled) end
end)
DLUI.controlEmoteCheck = DLUI.nestedCheck("LSControlEmoteChannel", "Эмоция", 235, DLUI.controlEditorY - 28, function(enabled)
    if DamageLifeControlAlerts and DLUI.selectedControl then DamageLifeControlAlerts:SetModeChannelEnabled(DLUI.controlMode, DLUI.selectedControl, "emote", enabled) end
end)
DLUI.controlInterruptCheck = DLUI.nestedCheck("LSControlInterruptEnabled", "Сообщать о сбитии каста", 330, DLUI.controlEditorY - 28, function(enabled)
    if DamageLifeControlAlerts then DamageLifeControlAlerts:SetInterruptEnabled(enabled) end
end)
DLUI.controlPreview = CreateFrame("Button", nil, DLUI.controlPage)
DLUI.controlPreview:SetSize(110, 26); DLUI.controlPreview:SetPoint("TOPLEFT", 500, DLUI.controlEditorY - 4); DLUI.controlPreview:SetText("Проверить")
DLUI.controlPreview:SetScript("OnClick", function()
    if DamageLifeControlAlerts then DamageLifeControlAlerts.previewMode = DLUI.controlMode; DamageLifeControlAlerts:Preview(DLUI.selectedControl) end
end)
DamageLifeTheme:StyleButton(DLUI.controlPreview)
DLUI.controlPhraseTitle = DLUI.controlPage:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
DLUI.controlPhraseTitle:SetPoint("TOPLEFT", 20, DLUI.controlEditorY - 165); DLUI.controlPhraseTitle:SetText("Фразы для /сказать и /эмоция (до 6)")
DLUI.controlPhraseChecks, DLUI.controlPhraseEdits = {}, {}
for i=1,6 do
    local idx=i; local row=math.floor((i-1)/2); local col=(i-1)%2; local y=DLUI.controlEditorY-188-row*30; local x=20+col*330
    local c=DLUI.nestedCheck("LSControlPhrase"..i, "", x, y, function(enabled) if DamageLifeControlAlerts and DLUI.selectedControl then DamageLifeControlAlerts:SetModePhraseEnabled(DLUI.controlMode, DLUI.selectedControl, idx, enabled) end end)
    local e=edit(DLUI.controlPage, x+30, y, 290, "", function(value) if DamageLifeControlAlerts and DLUI.selectedControl then DamageLifeControlAlerts:SetModePhrase(DLUI.controlMode, DLUI.selectedControl, idx, value) end end, {maxLetters=120})
    DLUI.controlPhraseChecks[i]=c; DLUI.controlPhraseEdits[i]=e
end
DLUI.controlSoundCheck = DLUI.nestedCheck("LSControlCustomSound", "Свой звук контроля", 20, DLUI.controlEditorY - 59, function(enabled)
    if DLUI.selectedControl and DamageLifeAbilitySounds then DamageLifeAbilitySounds:SetEnabled(DLUI.selectedControl.key, enabled) end
end)
DLUI.controlSoundPath = DLUI.controlPage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.controlSoundPath:SetPoint("TOPLEFT", 50, DLUI.controlEditorY - 130); DLUI.controlSoundPath:SetWidth(455); DLUI.controlSoundPath:SetJustifyH("LEFT")
DLUI.controlSoundFileLabel = DLUI.controlPage:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
DLUI.controlSoundFileLabel:SetPoint("TOPLEFT", 50, DLUI.controlEditorY - 91); DLUI.controlSoundFileLabel:SetText("Имя файла")
DLUI.controlSoundFileEdit = edit(DLUI.controlPage, 130, DLUI.controlEditorY - 102, 300, "", function(value)
    if DLUI.selectedControl and DamageLifeAbilitySounds and not DamageLifeAbilitySounds:SetFileName(DLUI.selectedControl.key, "Control", value) then
        DEFAULT_CHAT_FRAME:AddMessage("|cffff5555DamageLife:|r Поддерживаются файлы .ogg, .mp3 и .wav")
    end
end, { maxLetters = 120 })
DLUI.controlSoundPreview = CreateFrame("Button", nil, DLUI.controlPage, "UIPanelButtonTemplate")
DLUI.controlSoundPreview:SetSize(110, 25); DLUI.controlSoundPreview:SetPoint("TOPLEFT", 500, DLUI.controlEditorY - 102); DLUI.controlSoundPreview:SetText("Проверить звук")
DLUI.controlSoundPreview:SetScript("OnClick", function()
    if DLUI.selectedControl and DamageLifeAbilitySounds then DamageLifeAbilitySounds:Play(DLUI.selectedControl.key, "Control", true) end
end)

DLUI.interruptDefinitions = (DamageLifeControlAlerts and DamageLifeControlAlerts:GetInterruptDefinitions()) or {}
DLUI.interruptTitle = DLUI.controlPage:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
DLUI.interruptTitle:SetPoint("TOPLEFT", 20, DLUI.controlEditorY - 64); DLUI.interruptTitle:SetText("Какие прерывания учитывать")
DLUI.interruptChecks = {}
for index, definition in ipairs(DLUI.interruptDefinitions) do
    local interruptDefinition = definition
    local col, row = (index - 1) % 3, math.floor((index - 1) / 3)
    local name = "LSInterruptEffect" .. definition.key
    local c = DLUI.nestedCheck(name, DamageLifeControlAlerts:GetLabel(definition), 20 + col * 215, DLUI.controlEditorY - 92 - row * 40, function(enabled)
        if DamageLifeControlAlerts then DamageLifeControlAlerts:SetInterruptEffectEnabled(interruptDefinition, enabled) end
    end)
    DLUI.interruptChecks[definition.key] = c
    c.lsLabelWidth=170
    local label=_G[name.."Text"]; label:SetWidth(170); label:SetHeight(36); label:SetWordWrap(true); label:SetJustifyH("LEFT")
end
DLUI.controlEditorObjects = { DLUI.controlEditorIcon, DLUI.controlEditorTitle, DLUI.controlSeparator, DLUI.controlSayCheck, DLUI.controlGroupCheck,
    DLUI.controlInterruptCheck, DLUI.controlEmoteCheck, DLUI.controlMessageHint, DLUI.controlMessageLabel, DLUI.controlMessageEdit, DLUI.controlPreview, DLUI.controlPhraseTitle }
DLUI.generalEditorObjects = { DLUI.interruptTitle }
for _, c in pairs(DLUI.interruptChecks) do DLUI.generalEditorObjects[#DLUI.generalEditorObjects + 1] = c end
DLUI.controlGeneralObjects = {
    DLUI.controlEditorIcon, DLUI.controlEditorTitle, DLUI.controlSeparator,
    DLUI.controlSayCheck, DLUI.controlGroupCheck, DLUI.controlInterruptCheck,
    DLUI.controlMessageHint, DLUI.controlMessageLabel, DLUI.controlMessageEdit, DLUI.controlPreview,
}
for _, object in ipairs(DLUI.generalEditorObjects) do DLUI.controlGeneralObjects[#DLUI.controlGeneralObjects + 1] = object end
DLUI.controlGeneralBottom=DLUI.controlEditorY-92-math.ceil(#DLUI.interruptDefinitions/3)*40-12
DLUI.dispelCheck = DLUI.nestedCheck("LSControlDispelNotice", "Сообщать в /сказать, когда союзник снял с вас контроль", 20, DLUI.controlGeneralBottom, function(enabled)
    if DamageLifeControlAlerts then DamageLifeControlAlerts:SetDispelEnabled(enabled) end
end)
DLUI.controlPage:SetHeight(math.max(720,-DLUI.controlGeneralBottom+180))
DLUI.generalEditorObjects[#DLUI.generalEditorObjects + 1] = DLUI.dispelCheck
DLUI.controlGeneralObjects[#DLUI.controlGeneralObjects + 1] = DLUI.dispelCheck
DLUI.controlEditorObjects[#DLUI.controlEditorObjects + 1] = DLUI.controlSoundCheck
DLUI.controlEditorObjects[#DLUI.controlEditorObjects + 1] = DLUI.controlSoundPath
DLUI.controlEditorObjects[#DLUI.controlEditorObjects + 1] = DLUI.controlSoundFileLabel
DLUI.controlEditorObjects[#DLUI.controlEditorObjects + 1] = DLUI.controlSoundFileEdit
DLUI.controlEditorObjects[#DLUI.controlEditorObjects + 1] = DLUI.controlSoundPreview
for i=1,6 do DLUI.controlEditorObjects[#DLUI.controlEditorObjects+1]=DLUI.controlPhraseChecks[i]; DLUI.controlEditorObjects[#DLUI.controlEditorObjects+1]=DLUI.controlPhraseEdits[i] end

function DLUI.showControlTooltip(button, definition)
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    local spellId = definition.iconSpellId or definition.spellIds[1]
    if spellId and GameTooltip.SetHyperlink then GameTooltip:SetHyperlink("spell:" .. spellId)
    else GameTooltip:SetText(DamageLifeControlAlerts:GetLabel(definition), 1, 0.82, 0) end
    GameTooltip:Show()
end

function DLUI.setControlEditorExpanded(expanded)
    for _, object in ipairs(DLUI.controlEditorObjects or {}) do
        if expanded then object:Show() else object:Hide() end
    end
end

function DLUI.setGeneralEditorExpanded(expanded)
    for _, object in ipairs(DLUI.controlGeneralObjects or {}) do
        if expanded then object:Show() else object:Hide() end
    end
end

function DLUI.selectControl(definition)
    DLUI.selectedControl = definition
    DamageLifeDB.selectedControlTab = definition and definition.key or "GENERAL"
    DamageLifeDB.selectedControlMode = DLUI.controlMode
    for key, button in pairs(DLUI.controlButtons) do DamageLifeTheme:SetNavSelected(button, key == DamageLifeDB.selectedControlTab) end
    if DLUI.controlModeEnabled and DamageLifeControlAlerts then DLUI.controlModeEnabled:SetChecked(DamageLifeControlAlerts:IsModeEnabled(DLUI.controlMode)) end
    for mode, button in pairs(DLUI.controlModeButtons) do DamageLifeTheme:SetNavSelected(button, mode == DLUI.controlMode) end
    if definition then
        DLUI.setGeneralEditorExpanded(false)
        DLUI.setControlEditorExpanded(true)
        DLUI.controlMessageHint:ClearAllPoints(); DLUI.controlMessageHint:SetPoint("TOPLEFT", 20, DLUI.controlEditorY - 86)
        DLUI.controlMessageLabel:ClearAllPoints(); DLUI.controlMessageLabel:SetPoint("TOPLEFT", 20, DLUI.controlEditorY - 126)
        DLUI.controlMessageEdit:ClearAllPoints(); DLUI.controlMessageEdit:SetPoint("TOPLEFT", 105, DLUI.controlEditorY - 116)
        DLUI.controlPreview:ClearAllPoints(); DLUI.controlPreview:SetPoint("TOPLEFT", 500, DLUI.controlEditorY - 4)
        DLUI.controlEditorTitle:SetText(DamageLifeControlAlerts:GetLabel(definition))
        DLUI.controlEditorIcon:SetTexture(select(3, GetSpellInfo(definition.iconSpellId or definition.spellIds[1])) or "Interface\\Icons\\INV_Misc_QuestionMark")
        local sayEnabled, groupEnabled, emoteEnabled = DamageLifeControlAlerts:GetModeChannels(DLUI.controlMode, definition)
        DLUI.controlSayCheck:SetChecked(sayEnabled); DLUI.controlGroupCheck:SetChecked(groupEnabled); DLUI.controlEmoteCheck:SetChecked(emoteEnabled)
        DLUI.controlInterruptCheck:Hide()
        DLUI.controlMessageHint:Hide(); DLUI.controlMessageLabel:Hide(); DLUI.controlMessageEdit:Hide()
        DLUI.controlModeHint:SetText(DLUI.controlMode == "incoming" and "Направление: контроль на мне" or "Направление: мой контроль на врага")
        DLUI.controlPhraseTitle:SetText(DLUI.controlMode == "incoming" and "Фразы, когда контролируют вас (до 6)" or "Фразы вашего контроля по врагу (до 6)")
        for i=1,6 do
            local text, enabled = DamageLifeControlAlerts:GetModePhrase(DLUI.controlMode, definition, i)
            DLUI.controlPhraseChecks[i]:SetChecked(enabled ~= false)
            DLUI.controlPhraseEdits[i]:SetText(text or "")
            DLUI.controlPhraseEdits[i]:SetCursorPosition(0)
        end
        DLUI.controlEmoteCheck:Show()
        if DamageLifeAbilitySounds then
            DLUI.controlSoundCheck:SetChecked(DamageLifeAbilitySounds:IsEnabled(definition.key))
            if not DLUI.controlSoundFileEdit:HasFocus() then DLUI.controlSoundFileEdit:SetText(DamageLifeAbilitySounds:GetFileName(definition.key, "Control")) end
            DLUI.controlSoundPath:ClearAllPoints(); DLUI.controlSoundPath:SetPoint("TOPLEFT", 50, DLUI.controlEditorY - 130)
            DLUI.controlSoundFileLabel:ClearAllPoints(); DLUI.controlSoundFileLabel:SetPoint("TOPLEFT", 50, DLUI.controlEditorY - 91)
            DLUI.controlSoundFileEdit:ClearAllPoints(); DLUI.controlSoundFileEdit:SetPoint("TOPLEFT", 130, DLUI.controlEditorY - 102)
            DLUI.controlSoundPreview:ClearAllPoints(); DLUI.controlSoundPreview:SetPoint("TOPLEFT", 500, DLUI.controlEditorY - 102)
            DLUI.controlSoundCheck:Show(); DLUI.controlSoundPath:Show(); DLUI.controlSoundFileLabel:Show(); DLUI.controlSoundFileEdit:Show(); DLUI.controlSoundPreview:Show()
        end
        DLUI.setControlEditorExpanded(DamageLifeControlAlerts:IsModeEffectEnabled(DLUI.controlMode, definition)); DLUI.controlInterruptCheck:Hide(); DLUI.controlMessageHint:Hide(); DLUI.controlMessageLabel:Hide(); DLUI.controlMessageEdit:Hide()
    else
        DLUI.setControlEditorExpanded(false)
        DLUI.setGeneralEditorExpanded(true)
        local interrupt = DamageLifeControlAlerts:GetInterruptSettings()
        DLUI.controlEditorTitle:SetText(T("CONTROL_GENERAL", "Общее"))
        DLUI.controlEditorIcon:SetTexture("Interface\\Icons\\Ability_Kick")
        DLUI.controlSayCheck:SetChecked(interrupt and interrupt.say ~= false)
        DLUI.controlGroupCheck:SetChecked(interrupt and interrupt.group == true)
        DLUI.controlInterruptCheck:SetChecked(interrupt and interrupt.enabled ~= false)
        local dispel = DamageLifeControlAlerts:GetDispelSettings()
        DLUI.dispelCheck:SetChecked(dispel and dispel.enabled ~= false)
        DLUI.controlSoundCheck:Hide(); DLUI.controlSoundPath:Hide(); DLUI.controlSoundFileLabel:Hide(); DLUI.controlSoundFileEdit:Hide(); DLUI.controlSoundPreview:Hide()
        for _, definition in ipairs(DLUI.interruptDefinitions) do
            local c = DLUI.interruptChecks[definition.key]
            c:SetChecked(DamageLifeControlAlerts:IsInterruptEnabled(definition)); c:Show()
        end
        DLUI.interruptTitle:Show()
        DLUI.controlMessageHint:ClearAllPoints(); DLUI.controlMessageHint:SetPoint("TOPLEFT", 20, DLUI.controlGeneralBottom - 52)
        DLUI.controlMessageLabel:ClearAllPoints(); DLUI.controlMessageLabel:SetPoint("TOPLEFT", 20, DLUI.controlGeneralBottom - 94)
        DLUI.controlMessageEdit:ClearAllPoints(); DLUI.controlMessageEdit:SetPoint("TOPLEFT", 105, DLUI.controlGeneralBottom - 106)
        DLUI.controlPreview:ClearAllPoints(); DLUI.controlPreview:SetPoint("TOPLEFT", 525, DLUI.controlGeneralBottom - 106)
        DLUI.controlMessageHint:SetText(T("CONTROL_INTERRUPT_HINT", "Сообщение при сбитии вашего каста. Доступно: {spell}, {interrupt} и {source}."))
        if not DLUI.controlMessageEdit:HasFocus() then DLUI.controlMessageEdit:SetText(interrupt and interrupt.message or "") end
        DLUI.setGeneralEditorExpanded(true)
        DLUI.setControlEditorExpanded(false)
        DLUI.controlSoundCheck:Hide(); DLUI.controlSoundPath:Hide(); DLUI.controlSoundFileLabel:Hide(); DLUI.controlSoundFileEdit:Hide(); DLUI.controlSoundPreview:Hide()
    end
end

DLUI.generalButton = CreateFrame("Button", nil, DLUI.controlPage)
DLUI.generalButton:SetSize(205, 30); DLUI.generalButton:SetPoint("TOPLEFT", 440, -150); DLUI.generalButton:SetText("Общее")
DLUI.generalButton:SetScript("OnClick", function() DLUI.selectControl(nil) end); DamageLifeTheme:StyleNavButton(DLUI.generalButton)
DLUI.controlButtons.GENERAL = DLUI.generalButton

for index, definition in ipairs(DLUI.controlDefinitions) do
    local effectDefinition = definition
    local gridIndex = index
    local col, row = (gridIndex - 1) % 3, math.floor((gridIndex - 1) / 3)
    local x, y = 5 + col * 210, -236 - row * 29
    local button = CreateFrame("Button", nil, DLUI.controlPage)
    button:SetSize(205, 28); button:SetPoint("TOPLEFT", x, y)
    button:SetText(DamageLifeControlAlerts:GetLabel(definition))
    DamageLifeTheme:StyleNavButton(button)
    local buttonText = button:GetFontString(); buttonText:ClearAllPoints(); buttonText:SetPoint("LEFT", 37, 0); buttonText:SetPoint("RIGHT", -24, 0)
    buttonText:SetJustifyH("LEFT"); buttonText:SetWordWrap(false)
    local icon = button:CreateTexture(nil, "OVERLAY")
    icon:SetSize(24, 24); icon:SetPoint("LEFT", 7, 0)
    icon:SetTexture(select(3, GetSpellInfo(definition.iconSpellId or definition.spellIds[1])) or "Interface\\Icons\\INV_Misc_QuestionMark")
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    local enabled = check(DLUI.controlPage, "LSControlAlert" .. definition.key, "", 0, 0, definition.setting)
    enabled:ClearAllPoints(); enabled:SetPoint("RIGHT", button, "RIGHT", -3, 0)
    enabled:SetFrameLevel(button:GetFrameLevel() + 3); enabled:EnableMouse(true); enabled:SetHitRectInsets(-4, -4, -4, -4)
    enabled:SetScript("OnClick", function(self)
        local isEnabled = self:GetChecked() and true or false
        if DamageLifeControlAlerts then DamageLifeControlAlerts:SetModeEffectEnabled(DLUI.controlMode, effectDefinition, isEnabled) end
        if DLUI.selectedControl and DLUI.selectedControl.key == effectDefinition.key then DLUI.selectControl(effectDefinition) end
    end)
    button:SetScript("OnClick", function() DLUI.selectControl(effectDefinition) end)
    button:SetScript("OnEnter", function(self) DLUI.showControlTooltip(self, effectDefinition) end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    DLUI.controlButtons[definition.key], DLUI.controlChecks[definition.key] = button, enabled
end

function DLUI.controlPage:SetDetailsExpanded(expanded)
    if expanded then DLUI.controlHint:Show() else DLUI.controlHint:Hide() end
    for _, button in pairs(DLUI.controlButtons) do if expanded then button:Show() else button:Hide() end end
    for _, effectCheck in pairs(DLUI.controlChecks) do if expanded then effectCheck:Show() else effectCheck:Hide() end end
    if expanded then DLUI.selectControl(DLUI.selectedControl) else DLUI.setControlEditorExpanded(false) end
end
refreshers.CONTROL = function()
    if DamageLifeControlAlerts and DamageLifeControlAlerts.GetDefinitions then
        local masterEnabled = DamageLifeDB.controlAlertsEnabled ~= false
        if type(DamageLifeDB.controlAlerts) == "table" then masterEnabled = DamageLifeDB.controlAlerts.enabled ~= false end
        DLUI.controlEnabled:SetChecked(masterEnabled)
        DLUI.controlMode = DamageLifeDB.selectedControlMode == "outgoing" and "outgoing" or "incoming"
        for mode, button in pairs(DLUI.controlModeButtons) do DamageLifeTheme:SetNavSelected(button, mode == DLUI.controlMode) end
        if DLUI.controlModeEnabled then DLUI.controlModeEnabled:SetChecked(DamageLifeControlAlerts:IsModeEnabled(DLUI.controlMode)) end
        for _, definition in ipairs(DamageLifeControlAlerts:GetDefinitions()) do
            if DLUI.controlChecks[definition.key] then DLUI.controlChecks[definition.key]:SetChecked(DamageLifeControlAlerts:IsModeEffectEnabled(DLUI.controlMode, definition)) end
        end
        local selectedKey = DamageLifeDB.selectedControlTab or "GENERAL"
        DLUI.selectedControl = nil
        if selectedKey ~= "GENERAL" then
            for _, definition in ipairs(DLUI.controlDefinitions) do if definition.key == selectedKey then DLUI.selectedControl = definition; break end end
        end
        DLUI.controlPage:SetDetailsExpanded(masterEnabled)
    end
end




DLUI.bgTimerPage = makePage("BG_TIMER", true); DLUI.bgTimerPage:SetHeight(1400)
pageTitle(DLUI.bgTimerPage, "Таймер БГ", "Показывает время до захвата точки и цветом обозначает фракцию, которая её захватывает.")
DLUI.bgTimerEnabled = CreateFrame("CheckButton", "DamageLifeBGTimerEnabled", DLUI.bgTimerPage, "InterfaceOptionsCheckButtonTemplate")
DLUI.bgTimerEnabled:SetPoint("TOPLEFT", 6, -78)
_G["DamageLifeBGTimerEnabledText"]:SetText("Включить таймеры захвата БГ")
DLUI.bgTimerEnabled:SetScript("OnClick", function(self)
    if DamageLifeBGTimers and DamageLifeBGTimers.SetEnabled then
        DamageLifeBGTimers:SetEnabled(self:GetChecked())
    end
end)

DLUI.bgTimerAnchor = CreateFrame("CheckButton", "DamageLifeBGTimerAnchor", DLUI.bgTimerPage, "InterfaceOptionsCheckButtonTemplate")
DLUI.bgTimerAnchor:SetPoint("TOPLEFT", 6, -116)
_G["DamageLifeBGTimerAnchorText"]:SetText("Показывать якорь и разрешить перемещение")
DLUI.bgTimerAnchor:SetScript("OnClick", function(self)
    if DamageLifeBGTimers and DamageLifeBGTimers.SetAnchorShown then
        DamageLifeBGTimers:SetAnchorShown(self:GetChecked())
    end
end)

DLUI.bgTimerCapture = CreateFrame("CheckButton", "DamageLifeBGTimerCapture", DLUI.bgTimerPage, "InterfaceOptionsCheckButtonTemplate")
DLUI.bgTimerCapture:SetPoint("TOPLEFT", 6, -154)
_G["DamageLifeBGTimerCaptureText"]:SetText("Таймеры захвата точек")
DLUI.bgTimerCapture:SetScript("OnClick", function(self)
    if DamageLifeBGTimers and DamageLifeBGTimers.SetCaptureShown then DamageLifeBGTimers:SetCaptureShown(self:GetChecked()) end
end)

DLUI.bgTimerVictory = CreateFrame("CheckButton", "DamageLifeBGTimerVictory", DLUI.bgTimerPage, "InterfaceOptionsCheckButtonTemplate")
DLUI.bgTimerVictory:SetPoint("TOPLEFT", 6, -190)
_G["DamageLifeBGTimerVictoryText"]:SetText("Прогноз победы и время до победы")
DLUI.bgTimerVictory:SetScript("OnClick", function(self)
    if DamageLifeBGTimers and DamageLifeBGTimers.SetVictoryShown then DamageLifeBGTimers:SetVictoryShown(self:GetChecked()) end
end)

DLUI.bgTimerTactical = CreateFrame("CheckButton", "DamageLifeBGTimerTactical", DLUI.bgTimerPage, "InterfaceOptionsCheckButtonTemplate")
DLUI.bgTimerTactical:SetPoint("TOPLEFT", 6, -226)
_G["DamageLifeBGTimerTacticalText"]:SetText("Таймеры возврата и появления флагов")
DLUI.bgTimerTactical:SetScript("OnClick", function(self)
    if DamageLifeBGTimers and DamageLifeBGTimers.SetTacticalShown then DamageLifeBGTimers:SetTacticalShown(self:GetChecked()) end
end)

DLUI.bgTimerInfo = DLUI.bgTimerPage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.bgTimerInfo:SetPoint("TOPLEFT", 36, -264)
DLUI.bgTimerInfo:SetWidth(620)
DLUI.bgTimerInfo:SetJustifyH("LEFT")
DLUI.bgTimerInfo:SetText("Арати, Альтерак и Остров Завоевания: захваты точек. Ущелье Песни Войны и Око Бури: флаги. Берег Древних: ворота, кладбища и реликвия. Все объекты — в отдельной панели; «нет данных» означает отсутствие подтверждённых наблюдений.")

DLUI.bgTimerTestAlliance = CreateFrame("Button", nil, DLUI.bgTimerPage, "UIPanelButtonTemplate")
DLUI.bgTimerTestAlliance:SetSize(150, 26)
DLUI.bgTimerTestAlliance:SetPoint("TOPLEFT", 32, -330)
DLUI.bgTimerTestAlliance:SetText("Тест: Альянс")
DLUI.bgTimerTestAlliance:SetScript("OnClick", function()
    if DamageLifeBGTimers and DamageLifeBGTimers.Test then DamageLifeBGTimers:Test("alliance") end
end)

DLUI.bgTimerTestHorde = CreateFrame("Button", nil, DLUI.bgTimerPage, "UIPanelButtonTemplate")
DLUI.bgTimerTestHorde:SetSize(150, 26)
DLUI.bgTimerTestHorde:SetPoint("LEFT", DLUI.bgTimerTestAlliance, "RIGHT", 12, 0)
DLUI.bgTimerTestHorde:SetText("Тест: Орда")
DLUI.bgTimerTestHorde:SetScript("OnClick", function()
    if DamageLifeBGTimers and DamageLifeBGTimers.Test then DamageLifeBGTimers:Test("horde") end
end)

DLUI.bgTimerStatus = DLUI.bgTimerPage:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
DLUI.bgTimerStatus:SetPoint("TOPLEFT", 36, -376)
DLUI.bgTimerStatus:SetJustifyH("LEFT")

DLUI.bgObjectives=check(DLUI.bgTimerPage,"DLBGObjectives","Показывать все тактические объекты",20,-420,nil,function(value) DamageLifeBGTimers:SetObjectivesShown(value) end)
DLUI.bgClockScale = CreateFrame("Slider", "DamageLifeBGClockScale", DLUI.bgTimerPage, "OptionsSliderTemplate")
DLUI.bgClockScale:SetPoint("TOPLEFT", 24, -492); DLUI.bgClockScale:SetWidth(280)
DLUI.bgClockScale:SetMinMaxValues(60,180); DLUI.bgClockScale:SetValueStep(5)
DamageLifeBGClockScaleLow:SetText("60%"); DamageLifeBGClockScaleHigh:SetText("180%")
DLUI.bgClockScale:SetScript("OnValueChanged", function(_,value)
    local percent=math.floor(value/5+0.5)*5
    DamageLifeBGClockScaleText:SetText("Размер часов БГ: "..percent.."%")
    DamageLifeBGTimers:SetClockScale(percent/100)
end)

DLUI.worldHealers=check(DLUI.bgTimerPage,"DLWorldHealers","Большой + над ником целителя",20,-555,nil,function(value)
    DamageLifeWorldIndicators.Config().healers=value and true or false; DamageLifeWorldIndicators:Refresh()
end)
DLUI.worldMap=check(DLUI.bgTimerPage,"DLWorldMap","Метки DamageLife и сигналы союзников на карте БГ",20,-660,nil,function(value)
    DamageLifeWorldIndicators.Config().map=value and true or false; DamageLifeWorldIndicators:Refresh()
end)
DLUI.worldSliders={}
for _,item in ipairs({{"plusSize","Размер плюса",16,80,2,-620," px"},{"memberScale","Размер D участников DamageLife",50,250,5,-735,"%"},{"allyScale","Размер обычных кружков союзников",50,250,5,-810,"%"}}) do
    local key,label,low,high,step,y,suffix=unpack(item)
    local name="DLWorldScale"..key
    local control=CreateFrame("Slider",name,DLUI.bgTimerPage,"OptionsSliderTemplate")
    control:SetPoint("TOPLEFT",24,y);control:SetWidth(360);control:SetMinMaxValues(low,high);control:SetValueStep(step)
    _G[name.."Low"]:SetText(low..suffix);_G[name.."High"]:SetText(high..suffix)
    control:SetScript("OnValueChanged",function(_,value)
        local v=math.floor(value/step+0.5)*step
        DamageLifeWorldIndicators.Config()[key]=v;_G[name.."Text"]:SetText(label..": "..v..suffix)
        DamageLifeWorldIndicators:Refresh()
    end)
    DLUI.worldSliders[key]=control
end
DLUI.worldNote=DLUI.bgTimerPage:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
DLUI.worldNote:SetPoint("TOPLEFT",24,-860);DLUI.worldNote:SetWidth(620);DLUI.worldNote:SetJustifyH("LEFT")
DLUI.worldNote:SetText("HELP! следует за меткой 5 секунд. Сигнал: /dlhelp или клавиша в меню игры → Назначение клавиш → DamageLife — сигналы БГ. Повтор — через 10 секунд. Метки D видны участникам с этой версией аддона; цвет соответствует классу. Нужны включённые игровые полосы здоровья для +.")

local function bgExtraSlider(key,label,y,low,high,step,get,set)
    local name="DamageLifeBGExtra"..key
    local control=CreateFrame("Slider",name,DLUI.bgTimerPage,"OptionsSliderTemplate")
    control:SetPoint("TOPLEFT",24,y); control:SetWidth(360)
    control:SetMinMaxValues(low,high); control:SetValueStep(step)
    _G[name.."Low"]:SetText(low.."%"); _G[name.."High"]:SetText(high.."%")
    control:SetScript("OnValueChanged",function(_,value)
        local v=math.floor(value/step+0.5)*step
        _G[name.."Text"]:SetText(label..": "..v.."%"); set(v)
    end)
    control.readSetting=get; return control
end
DLUI.bgPanelScale=bgExtraSlider("Panel","Масштаб всей панели БГ",-950,50,150,5,
    function() return DamageLifeBGTimers:GetPanelScale()*100 end,
    function(v) DamageLifeBGTimers:SetPanelScale(v/100) end)
DLUI.healAmount=check(DLUI.bgTimerPage,"DLHealAmount","Также определять целителей по объёму лечения",20,-1000,nil,function(v)
    DamageLifeWorldIndicators.Config().healByAmount=v and true or false
end)
DLUI.dispelCheck.lsLabelWidth=585
LSControlDispelNoticeText:SetWidth(585); LSControlDispelNoticeText:SetHeight(34); LSControlDispelNoticeText:SetWordWrap(true)
DLUI.healThreshold=bgExtraSlider("Heal","Порог лечения от вашего максимального HP",-1070,10,300,10,
    function() return DamageLifeWorldIndicators.Config().healThreshold end,
    function(v) DamageLifeWorldIndicators:SetHealThreshold(v) end)
local healNote=DLUI.bgTimerPage:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
healNote:SetPoint("TOPLEFT",24,-1100); healNote:SetWidth(620); healNote:SetJustifyH("LEFT")
healNote:SetText("Учитывается полезное лечение других за интервал 30 секунд. Метка по порогу действует 60 секунд. Подтверждённая специализация имеет приоритет. Самолечение, бинты и избыточное лечение не считаются.")
DLUI.bgRosterEnabled=check(DLUI.bgTimerPage,"DLBGRoster","Список противников БГ (ЛКМ — выбрать цель)",20,-1165,nil,function(v)
    DamageLifeBattlegroundRoster:Config().enabled=v and true or false; DamageLifeBattlegroundRoster:Refresh()
end)
DLUI.bgRosterScale=bgExtraSlider("Roster","Размер списка противников",-1235,50,150,5,
    function() return DamageLifeBattlegroundRoster:Config().scale*100 end,
    function(v) DamageLifeBattlegroundRoster:Config().scale=v/100; DamageLifeBattlegroundRoster:Refresh() end)
local rosterTest=CreateFrame("Button",nil,DLUI.bgTimerPage,"UIPanelButtonTemplate")
rosterTest:SetPoint("TOPLEFT",24,-1280); rosterTest:SetSize(220,26); rosterTest:SetText("Предпросмотр противников")
rosterTest:SetScript("OnClick",function() DamageLifeBattlegroundRoster:Preview() end)
local rosterNote=DLUI.bgTimerPage:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
rosterNote:SetPoint("TOPLEFT",24,-1320); rosterNote:SetWidth(620); rosterNote:SetJustifyH("LEFT")
rosterNote:SetText("Состав запрашивается ещё до старта БГ, если сервер его сообщает. Перенос — за заголовок. Изменения защищённых кнопок применяются после боя. Если здоровье неизвестно, показано тире; пояснение доступно при наведении.")

refreshers.BG_TIMER = function()
    for _,s in ipairs({DLUI.bgPanelScale,DLUI.healThreshold,DLUI.bgRosterScale}) do s:SetValue(s.readSetting()) end
    DLUI.healAmount:SetChecked(DamageLifeWorldIndicators.Config().healByAmount)
    DLUI.bgRosterEnabled:SetChecked(DamageLifeBattlegroundRoster:Config().enabled)
    local world=DamageLifeWorldIndicators.Config()
    DLUI.worldHealers:SetChecked(world.healers);DLUI.worldMap:SetChecked(world.map)
    for key,control in pairs(DLUI.worldSliders) do control:SetValue(world[key]) end
    DLUI.bgClockScale:SetValue(DamageLifeBGTimers:GetClockScale()*100)
    DLUI.bgObjectives:SetChecked(not DamageLifeDB.bgTimers or DamageLifeDB.bgTimers.showObjectives~=false)
    local enabled = DamageLifeBGTimers and DamageLifeBGTimers.IsEnabled and DamageLifeBGTimers:IsEnabled() or false
    local anchorShown = DamageLifeBGTimers and DamageLifeBGTimers.IsAnchorShown and DamageLifeBGTimers:IsAnchorShown() or false
    local captureShown = DamageLifeBGTimers and DamageLifeBGTimers.IsCaptureShown and DamageLifeBGTimers:IsCaptureShown() or false
    local victoryShown = DamageLifeBGTimers and DamageLifeBGTimers.IsVictoryShown and DamageLifeBGTimers:IsVictoryShown() or false
    local tacticalShown = DamageLifeBGTimers and DamageLifeBGTimers.IsTacticalShown and DamageLifeBGTimers:IsTacticalShown() or false
    DLUI.bgTimerEnabled:SetChecked(enabled)
    DLUI.bgTimerAnchor:SetChecked(anchorShown)
    DLUI.bgTimerCapture:SetChecked(captureShown)
    DLUI.bgTimerVictory:SetChecked(victoryShown)
    DLUI.bgTimerTactical:SetChecked(tacticalShown)
    DLUI.bgTimerStatus:SetText(enabled and "Статус: включён" or "Статус: выключен")
end

DLUI.profilesPage = makePage("PROFILES")
pageTitle(DLUI.profilesPage, "Профили", "5 локальных слотов + сверхкомпактный код DL3 для переноса настроек между персонажами.")

DLUI.profileName = CreateFrame("EditBox", "DamageLifeProfileName", DLUI.profilesPage, "InputBoxTemplate")
DLUI.profileName:SetSize(180, 24); DLUI.profileName:SetPoint("TOPLEFT", 18, -58); DLUI.profileName:SetAutoFocus(false); DLUI.profileName:SetText("Мой профиль")
DLUI.profileName:SetMaxLetters(32)
DLUI.profileName:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

DLUI.profileSlots = {}
for slot=1,5 do
    local button = CreateFrame("Button", nil, DLUI.profilesPage, "UIPanelButtonTemplate")
    button:SetSize(95, 24); button:SetPoint("TOPLEFT", 210 + (slot-1)*82, -58); button:SetText("Слот "..slot)
    button:SetScript("OnClick", function(self)
        DLUI.selectedProfileSlot = slot
        local name = DamageLifeProfiles and DamageLifeProfiles:GetSlotName(slot) or "Пустой слот"
        DLUI.profileStatus:SetText("Выбран слот "..slot..": "..name)
        if DamageLifeProfiles and DamageLifeProfiles:GetSlotName(slot) ~= "Пустой слот" then DLUI.profileName:SetText(name) end
    end)
    DLUI.profileSlots[slot] = button
end
DLUI.selectedProfileSlot = 1

DLUI.profileCodeScroll = CreateFrame("ScrollFrame", "DamageLifeProfileCodeScroll", DLUI.profilesPage)
DLUI.profileCodeScroll:SetPoint("TOPLEFT", 18, -92)
DLUI.profileCodeScroll:SetSize(620, 350)
DLUI.profileCodeScroll:EnableMouseWheel(true)

DLUI.profileCodeScrollBg = DLUI.profileCodeScroll:CreateTexture(nil, "BACKGROUND")
DLUI.profileCodeScrollBg:SetAllPoints()
DLUI.profileCodeScrollBg:SetTexture("Interface\\Buttons\\WHITE8X8")
DLUI.profileCodeScrollBg:SetVertexColor(0.012, 0.012, 0.012, 0.95)

DLUI.profileCodeScrollBorder = CreateFrame("Frame", nil, DLUI.profilesPage)
DLUI.profileCodeScrollBorder:SetPoint("TOPLEFT", 18, -92)
DLUI.profileCodeScrollBorder:SetSize(620, 350)
DLUI.profileCodeScrollBorder:SetBackdrop({
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 8,
    insets = { left = 2, right = 2, top = 2, bottom = 2 }
})
DLUI.profileCodeScrollBorder:SetBackdropBorderColor(0.65, 0.48, 0.08, 1)
DLUI.profileCodeScrollBorder:SetFrameLevel(DLUI.profileCodeScroll:GetFrameLevel() + 2)
DLUI.profileCodeScrollBorder:EnableMouse(false)

DLUI.profileCodeChild = CreateFrame("Frame", "DamageLifeProfileCodeChild", DLUI.profileCodeScroll)
DLUI.profileCodeChild:SetWidth(600)
DLUI.profileCodeChild:SetHeight(1200)
DLUI.profileCodeScroll:SetScrollChild(DLUI.profileCodeChild)

DLUI.profileBox = CreateFrame("EditBox", "DamageLifeProfileText", DLUI.profileCodeChild)
DLUI.profileBox:SetPoint("TOPLEFT", 8, -8)
DLUI.profileBox:SetWidth(584)
DLUI.profileBox:SetHeight(1180)
DLUI.profileBox:SetMultiLine(true)
DLUI.profileBox:SetAutoFocus(false)
DLUI.profileBox:SetFontObject(ChatFontNormal)
DLUI.profileBox:SetTextInsets(2, 2, 2, 2)
DLUI.profileBox:SetMaxLetters(0)
DLUI.profileBox:SetBackdrop(nil)
DLUI.profileBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

local function DL_ProfileScrollToBottom()
    if not DLUI.profileCodeScroll then return end
    local range = DLUI.profileCodeScroll:GetVerticalScrollRange() or 0
    DLUI.profileCodeScroll:SetVerticalScroll(range)
end

local function DL_ProfileScrollToTop()
    if not DLUI.profileCodeScroll then return end
    DLUI.profileCodeScroll:SetVerticalScroll(0)
end

DLUI.profileCodeScroll:SetScript("OnMouseWheel", function(self, delta)
    local range = self:GetVerticalScrollRange() or 0
    local current = self:GetVerticalScroll() or 0
    local nextValue = current - delta * 28
    if nextValue < 0 then nextValue = 0 end
    if nextValue > range then nextValue = range end
    self:SetVerticalScroll(nextValue)
end)

DLUI.profileBox:SetScript("OnMouseWheel", function(_, delta)
    local scroll = DLUI.profileCodeScroll
    if not scroll then return end
    local range = scroll:GetVerticalScrollRange() or 0
    local current = scroll:GetVerticalScroll() or 0
    local nextValue = current - delta * 28
    if nextValue < 0 then nextValue = 0 end
    if nextValue > range then nextValue = range end
    scroll:SetVerticalScroll(nextValue)
end)

DLUI.profileBox:SetScript("OnTextChanged", function()


    if DLUI.profileCodeScroll then
        local range = DLUI.profileCodeScroll:GetVerticalScrollRange() or 0
        if range > 0 then
            local current = DLUI.profileCodeScroll:GetVerticalScroll() or 0
            if current > range then DLUI.profileCodeScroll:SetVerticalScroll(range) end
        end
    end
end)


DLUI.profileStatus = DLUI.profilesPage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.profileStatus:SetPoint("TOPLEFT", 20, -458); DLUI.profileStatus:SetWidth(610); DLUI.profileStatus:SetJustifyH("LEFT")
DLUI.profileStatus:SetText("DL3-код сжимает все пользовательские настройки, включая фразы и настройки способностей. Код не обрезается по длине; служебные каталоги и боевая статистика не экспортируются.")

DLUI.exportProfile = CreateFrame("Button", nil, DLUI.profilesPage, "UIPanelButtonTemplate")
DLUI.exportProfile:SetSize(115, 28); DLUI.exportProfile:SetPoint("TOPLEFT", 18, -500); DLUI.exportProfile:SetText("Экспорт")
DLUI.exportProfile:SetScript("OnClick", function()
    if DamageLifeProfiles then
        local code = DamageLifeProfiles:Export(); DLUI.profileBox:SetText(code); DLUI.profileBox:SetFocus(); DLUI.profileBox:HighlightText()
        DLUI.profileStatus:SetText("Экспорт: "..tostring(#code).." символов. Код скопирован полностью; сохраните его отдельно.")
    end
end)

DLUI.importProfile = CreateFrame("Button", nil, DLUI.profilesPage, "UIPanelButtonTemplate")
DLUI.importProfile:SetSize(115, 28); DLUI.importProfile:SetPoint("LEFT", DLUI.exportProfile, "RIGHT", 8, 0); DLUI.importProfile:SetText("Импорт")
DLUI.importProfile:SetScript("OnClick", function()
    if not DamageLifeProfiles then return end
    local ok, message = DamageLifeProfiles:Import(DLUI.profileBox:GetText())
    DLUI.profileStatus:SetTextColor(ok and 0.3 or 1, ok and 1 or 0.25, ok and 0.3 or 0.25)
    DLUI.profileStatus:SetText(message)
end)

DLUI.saveProfile = CreateFrame("Button", nil, DLUI.profilesPage, "UIPanelButtonTemplate")
DLUI.saveProfile:SetSize(115, 28); DLUI.saveProfile:SetPoint("LEFT", DLUI.importProfile, "RIGHT", 8, 0); DLUI.saveProfile:SetText("Сохранить слот")
DLUI.saveProfile:SetScript("OnClick", function()
    if not DamageLifeProfiles then return end
    local slot = DLUI.selectedProfileSlot or 1
    local name = DLUI.profileName:GetText(); if name == "" then name = "Профиль "..slot end
    local ok = DamageLifeProfiles:SaveSlot(slot, name)
    DLUI.profileStatus:SetText(ok and ("Сохранено в слот "..slot..": "..name) or "Не удалось сохранить профиль.")
end)

DLUI.loadProfile = CreateFrame("Button", nil, DLUI.profilesPage, "UIPanelButtonTemplate")
DLUI.loadProfile:SetSize(115, 28); DLUI.loadProfile:SetPoint("TOPLEFT", 18, -536); DLUI.loadProfile:SetText("Загрузить слот")
DLUI.loadProfile:SetScript("OnClick", function()
    if not DamageLifeProfiles then return end
    local ok, message = DamageLifeProfiles:LoadSlot(DLUI.selectedProfileSlot or 1)
    DLUI.profileStatus:SetTextColor(ok and 0.3 or 1, ok and 1 or 0.25, ok and 0.3 or 0.25); DLUI.profileStatus:SetText(message)
end)

DLUI.deleteProfile = CreateFrame("Button", nil, DLUI.profilesPage, "UIPanelButtonTemplate")
DLUI.deleteProfile:SetSize(115, 28); DLUI.deleteProfile:SetPoint("LEFT", DLUI.loadProfile, "RIGHT", 8, 0); DLUI.deleteProfile:SetText("Очистить слот")
DLUI.deleteProfile:SetScript("OnClick", function()
    if not DamageLifeProfiles then return end
    local slot = DLUI.selectedProfileSlot or 1; DamageLifeProfiles:DeleteSlot(slot); DLUI.profileStatus:SetText("Слот "..slot.." очищен.")
end)

DLUI.selectProfile = CreateFrame("Button", nil, DLUI.profilesPage, "UIPanelButtonTemplate")
DLUI.selectProfile:SetSize(115, 28); DLUI.selectProfile:SetPoint("LEFT", DLUI.deleteProfile, "RIGHT", 8, 0); DLUI.selectProfile:SetText("Выделить всё")
DLUI.selectProfile:SetScript("OnClick", function() DLUI.profileBox:SetFocus(); DLUI.profileBox:HighlightText() end)



DLUI.keyPressPage = makePage("KEYPRESS", true); DLUI.keyPressPage:SetHeight(330)
pageTitle(DLUI.keyPressPage, "KEYPRESS_TITLE", "Быстрые клавиши", "KEYPRESS_NOTE", "Встроенный SnowfallKeyPress: активация биндов при нажатии клавиши.")
DLUI.keyPressEnabled = CreateFrame("CheckButton", "DamageLifeKeyPressEnabled", DLUI.keyPressPage, "InterfaceOptionsCheckButtonTemplate")
DLUI.keyPressEnabled:SetPoint("TOPLEFT", 6, -78)
_G["DamageLifeKeyPressEnabledText"]:SetText(T("KEYPRESS_ENABLE", "Включить активацию по нажатию"))
DLUI.keyPressEnabled:SetScript("OnClick", function(self)
    if DamageLifeKeyPress and DamageLifeKeyPress.SetEnabled then
        DamageLifeKeyPress:SetEnabled(self:GetChecked())
    end
end)

DLUI.keyPressAnimation = CreateFrame("CheckButton", "DamageLifeKeyPressAnimation", DLUI.keyPressPage, "InterfaceOptionsCheckButtonTemplate")
DLUI.keyPressAnimation:SetPoint("TOPLEFT", 6, -116)
_G["DamageLifeKeyPressAnimationText"]:SetText(T("KEYPRESS_ANIMATION", "Показывать анимацию нажатия"))
DLUI.keyPressAnimation:SetScript("OnClick", function(self)
    if DamageLifeKeyPress and DamageLifeKeyPress.SetAnimation then
        DamageLifeKeyPress:SetAnimation(self:GetChecked())
    end
end)

DLUI.keyPressStatus = DLUI.keyPressPage:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
DLUI.keyPressStatus:SetPoint("TOPLEFT", 36, -162)
DLUI.keyPressStatus:SetJustifyH("LEFT")

DLUI.keyPressCount = DLUI.keyPressPage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.keyPressCount:SetPoint("TOPLEFT", 36, -188)
DLUI.keyPressCount:SetJustifyH("LEFT")

DLUI.keyPressInfo = DLUI.keyPressPage:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
DLUI.keyPressInfo:SetPoint("TOPLEFT", 36, -224)
DLUI.keyPressInfo:SetWidth(540)
DLUI.keyPressInfo:SetJustifyH("LEFT")
DLUI.keyPressInfo:SetText(T("KEYPRESS_INFO", "Модуль встроен в DamageLife и не работает как отдельный аддон."))

DLUI.keyPressReset = CreateFrame("Button", nil, DLUI.keyPressPage, "UIPanelButtonTemplate")
DLUI.keyPressReset:SetSize(220, 28)
DLUI.keyPressReset:SetPoint("TOPLEFT", 32, -270)
DLUI.keyPressReset:SetText(T("KEYPRESS_RESET", "Сбросить клавиши по умолчанию"))
DLUI.keyPressReset:SetScript("OnClick", function()
    if DamageLifeKeyPress and DamageLifeKeyPress.ResetDefaults then
        DamageLifeKeyPress:ResetDefaults()
    end
    if refreshers.KEYPRESS then refreshers.KEYPRESS() end
end)


DLUI.keyPressAdvanced = CreateFrame("Button", nil, DLUI.keyPressPage, "UIPanelButtonTemplate")
DLUI.keyPressAdvanced:SetSize(220, 28)
DLUI.keyPressAdvanced:SetPoint("LEFT", DLUI.keyPressReset, "RIGHT", 12, 0)
DLUI.keyPressAdvanced:SetText("Расширенные настройки клавиш")
DLUI.keyPressAdvanced:SetScript("OnClick", function()
    if DamageLifeKeyPress and DamageLifeKeyPress.ShowConfig then DamageLifeKeyPress:ShowConfig() end
end)

DLUI.DamageLifeKeyPress_RefreshAfterLoad = CreateFrame("Frame")
DLUI.DamageLifeKeyPress_RefreshAfterLoad:RegisterEvent("PLAYER_LOGIN")
DLUI.DamageLifeKeyPress_RefreshAfterLoad:SetScript("OnEvent", function()
    if DamageLifeKeyPress and DamageLifeKeyPress.Refresh then DamageLifeKeyPress:Refresh() end
    if refreshers.KEYPRESS then refreshers.KEYPRESS() end
end)

refreshers.KEYPRESS = function()
    local enabled = DamageLifeKeyPress and DamageLifeKeyPress.IsEnabled and DamageLifeKeyPress:IsEnabled() or false
    local animation = DamageLifeKeyPress and DamageLifeKeyPress.IsAnimationEnabled and DamageLifeKeyPress:IsAnimationEnabled() or false
    DLUI.keyPressEnabled:SetChecked(enabled)
    DLUI.keyPressAnimation:SetChecked(animation)
    DLUI.keyPressStatus:SetText(T("KEYPRESS_STATUS", "Статус") .. ": " .. (enabled and T("KEYPRESS_ACTIVE", "Активен") or T("KEYPRESS_DISABLED", "Отключен")))
    if DamageLifeKeyPress and DamageLifeKeyPress.compatibility then
        DLUI.keyPressEnabled:Disable(); DLUI.keyPressAnimation:Disable()
        DLUI.keyPressStatus:SetText("Совместимость с Bartender4: его привязки не перехватываются")
    else DLUI.keyPressEnabled:Enable(); DLUI.keyPressAnimation:Enable() end
    local count = DamageLifeKeyPress and DamageLifeKeyPress.GetKeyCount and DamageLifeKeyPress:GetKeyCount() or 0
    DLUI.keyPressCount:SetText(T("KEYPRESS_KEYS", "Ускоряемых биндов") .. ": " .. tostring(count))
    DLUI.keyPressReset:SetText(T("KEYPRESS_RESET", "Сбросить клавиши по умолчанию"))
    DLUI.keyPressAdvanced:SetText(T("KEYPRESS_ADVANCED", "Расширенные настройки клавиш"))
end


DLUI.diagnostics=makePage("DIAGNOSTICS",true); DLUI.diagnostics:SetHeight(1080)
pageTitle(DLUI.diagnostics,"Диагностика и размещение","Тесты выполняются локально. Они не отправляют сообщения другим игрокам.")
DLUI.diagText=DLUI.diagnostics:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
DLUI.diagText:SetPoint("TOPLEFT",20,-80); DLUI.diagText:SetWidth(620); DLUI.diagText:SetJustifyH("LEFT")
DLUI.diagText:SetHeight(155); DLUI.diagText:SetJustifyV("TOP")
function DLUI.refreshDiagnostics() DLUI.diagText:SetText(DamageLifeCompletion:GetDiagnostics()) end
refreshers.DIAGNOSTICS=DLUI.refreshDiagnostics
DLUI.diagRefresh=advisorActionButton(DLUI.diagnostics,"Проверить цель и защиты",20,-245,190,DLUI.refreshDiagnostics)
DLUI.diagSwitch=advisorActionButton(DLUI.diagnostics,"Тест SWITCH",230,-245,190,function() DamageLifeTW_TestSwitchOverlay(); DLUI.refreshDiagnostics() end)
DLUI.diagCast=advisorActionButton(DLUI.diagnostics,"Тест прерывания",440,-245,190,function() DamageLifeCombatAdvisor:Preview("cast") end)
DLUI.diagVoiceTests={}
DLUI.diagVoiceLabels={"Критический удар","Взрывной урон","Добивание","Контроль","Смена цели","Уязвимость","Последняя защита","Защита восстановлена"}
for i,event in ipairs({"CRITICAL","BURST","EXECUTE","CONTROL","SWITCH","VULNERABLE","LAST_DEFENSE","DEFENSE_REGAINED"}) do
    local e=event
    DLUI.diagVoiceTests[i]=advisorActionButton(DLUI.diagnostics,DLUI.diagVoiceLabels[i],20+((i-1)%2)*310,-292-math.floor((i-1)/2)*32,295,function() DamageLifeAbilitySounds:PreviewVoice(e) end)
end
DLUI.layoutToolbar=CreateFrame("Frame","DamageLifeLayoutToolbar",UIParent)
DLUI.layoutToolbar:SetSize(360,42); DLUI.layoutToolbar:SetPoint("BOTTOM",UIParent,"BOTTOM",0,80); DLUI.layoutToolbar:SetFrameStrata("TOOLTIP")
DLUI.layoutToolbar:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"}); DLUI.layoutToolbar:SetBackdropColor(0.02,0.02,0.02,0.95); DLUI.layoutToolbar:Hide()
DLUI.layoutDone=advisorActionButton(DLUI.layoutToolbar,"Готово — закончить размещение",8,-8,344,function() DamageLifeCompletion:EndLayout(); DLUI.layoutToolbar:Hide(); DLUI.refreshDiagnostics() end)
DLUI.layoutBegin=advisorActionButton(DLUI.diagnostics,"Настроить расположение",20,-448,295,function()
    local ok,message=DamageLifeCompletion:BeginLayout()
    if ok then DLUI.layoutToolbar:Show() else DLUI.diagText:SetText(message) end
end)
DLUI.layoutTip=DLUI.diagnostics:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
DLUI.layoutTip:SetPoint("TOPLEFT",20,-490); DLUI.layoutTip:SetWidth(620); DLUI.layoutTip:SetJustifyH("LEFT")
DLUI.layoutTip:SetText("Перетаскивайте образцы мышью. «Готово» сохранит позиции и восстановит прежнее закрепление. Вход в бой автоматически завершает расстановку. Ниже — сброс отдельных элементов.")
DLUI.layoutResets={}
for i=1,5 do
    local index=i
    DLUI.layoutResets[i]=advisorActionButton(DLUI.diagnostics,"Окно "..i,20+(i-1)*124,-558,115,function()
        DamageLifeDB.targetWindowPositions[index]=nil
        DamageLifeTargetWindowManager:SetLayout(nil)
    end)
end
DLUI.layoutResetSwitch=advisorActionButton(DLUI.diagnostics,"Сброс SWITCH",20,-596,190,function()
    DamageLifeDB.switchOverlayPoint,DamageLifeDB.switchOverlayRelativePoint="TOP","TOP"
    DamageLifeDB.switchOverlayX,DamageLifeDB.switchOverlayY=0,-185
    DamageLifeTW_SetSwitchLayout(nil)
end)
DLUI.layoutResetWidget=advisorActionButton(DLUI.diagnostics,"Сброс плашки",230,-596,190,function() DamageLife:ResetWidgetPosition() end)
DLUI.layoutResetBG=advisorActionButton(DLUI.diagnostics,"Сброс BG",440,-596,190,function() DamageLifeBGTimers:ResetPosition() end)
DLUI.layoutResetCast=advisorActionButton(DLUI.diagnostics,"Сброс каста",20,-630,190,function() DamageLifeCombatAdvisor:ResetPosition("cast") end)
DLUI.layoutResetCrit=advisorActionButton(DLUI.diagnostics,"Сброс критов",230,-630,190,function() DamageLifeCombatAdvisor:ResetPosition("crit") end)
DLUI.layoutResetEvent=advisorActionButton(DLUI.diagnostics,"Сброс уведомления",440,-630,190,function() DamageLifeTW.ResetEventPosition() end)
DLUI.diagBGTests={}
for i,map in ipairs(DamageLifeBGTimers.supportedMaps) do
    local selected=map
    local labels={"Арати","Око Бури","Альтерак","Остров Завоевания","Ущелье Песни Войны","Берег Древних"}
    DLUI.diagBGTests[i]=advisorActionButton(DLUI.diagnostics,labels[i],20+((i-1)%2)*310,-696-math.floor((i-1)/2)*34,295,function()
        if DamageLifeCompletion:BeginLayout() then DamageLifeBGTimers:SetLayoutPreview(true,selected); DLUI.layoutToolbar:Show(); DLUI.refreshDiagnostics() end
    end)
end
DLUI.diagCardScale=slider(DLUI.diagnostics,"DLDiagCardScale","Масштаб карточек, %",20,-845,265,60,150,5,"targetWindowScale",100,function(value) DamageLifeTargetWindowManager:SetLayout(nil,value) end)
DLUI.diagSwitchSize=slider(DLUI.diagnostics,"DLDiagSwitchSize","Шрифт SWITCH",345,-845,265,12,36,1,"switchOverlayFontSize",1,function(value) DamageLifeTW_SetSwitchLayout(nil,value) end)
DLUI.diagNote=DLUI.diagnostics:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
DLUI.diagNote:SetPoint("TOPLEFT",20,-902); DLUI.diagNote:SetWidth(620); DLUI.diagNote:SetJustifyH("LEFT")
DLUI.diagNote:SetText("Тесты BG показывают перечень объектов выбранной карты. нет данных означает отсутствие наблюдений, а не захват или разрушение. Реальные таймеры запускаются только по событиям игры.")
function DLUI.showBugReport()
    if not DLUI.reportFrame then
        local f=CreateFrame("Frame","DamageLifeBugReport",UIParent)
        DLUI.reportFrame=f; f:SetSize(660,470);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG")
        f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"});f:SetBackdropColor(0.03,0.03,0.03,0.98)
        local title=f:CreateFontString(nil,"OVERLAY","GameFontNormal")
        title:SetPoint("TOPLEFT",20,-18);title:SetText("Отчёт об ошибке — нажмите Ctrl+C для копирования")
        local scroll=createSafeScrollFrame("DamageLifeBugReportScroll",f)
        scroll:SetPoint("TOPLEFT",20,-50);scroll:SetSize(610,350)
        scroll.lsScrollBar:ClearAllPoints()
        scroll.lsScrollBar:SetPoint("TOPRIGHT",scroll,"TOPRIGHT",0,0)
        scroll.lsScrollBar:SetPoint("BOTTOMRIGHT",scroll,"BOTTOMRIGHT",0,0)
        local box=CreateFrame("EditBox",nil,scroll)
        box:SetMultiLine(true);box:SetAutoFocus(false);box:SetFontObject(ChatFontNormal)
        box:SetWidth(590);box:SetHeight(1400);box:SetMaxLetters(0);scroll:SetScrollChild(box)
        box:SetScript("OnEscapePressed",function() f:Hide() end)
        DLUI.reportBox=box;DLUI.reportScroll=scroll
        advisorActionButton(f,"Выделить всё",20,-425,190,function() box:SetFocus();box:HighlightText() end)
        advisorActionButton(f,"Закрыть",440,-425,190,function() f:Hide() end)
        f:SetScript("OnHide",function() box:ClearFocus() end)
    end
    DLUI.reportBox:SetText(DamageLifeCompletion:GetBugReport())
    DLUI.reportFrame:Show();DLUI.reportScroll:SetVerticalScroll(0)
    DLUI.reportBox:SetFocus();DLUI.reportBox:HighlightText()
end
DLUI.copyBugReport=advisorActionButton(DLUI.diagnostics,"Скопировать отчёт об ошибке",20,-958,280,DLUI.showBugReport)

refreshers.DIAGNOSTICS=function()
    DLUI.refreshDiagnostics()
    DLUI.diagCardScale:SetValue((DamageLifeDB.targetWindowScale or 0.9)*100)
    DLUI.diagSwitchSize:SetValue(DamageLifeDB.switchOverlayFontSize or 18)
end

DLUI.menu = {
    {"GENERAL", "Общие"}, {"EVENTS", "Боевые события"}, {"CLASSES", "Классы"}, {"SPECIALIZATIONS", "Специализации"}, {"KEYPRESS", "Быстрые клавиши"}, {"CONTROL", "Контроль"},
    {"DIAGNOSTICS", "Диагностика"}, {"BG_TIMER", "Таймер БГ"}, {"VOICE", "Озвучка"}, {"PROFILES", "Профили"}, {"ABOUT", "О проекте"},
}
function DLUI.showPage(key)




    if key == "OVERVIEW" then key = "GENERAL" end
    if not pages[key] then key = "GENERAL" end
    selectedPage = key
    local renderKey = key == "GENERAL" and "OVERVIEW" or key

    for _, p in pairs(pages) do
        p:Hide()
        if p.lsScrollFrame then p.lsScrollFrame:Hide() end
    end

    local selected = pages[renderKey]
    if selected then
        selected:SetFrameLevel(content:GetFrameLevel() + 10)
        if selected.lsScrollFrame then selected.lsScrollFrame:Show() end
        selected:Show()
        if selected.lsScrollFrame then selected.lsScrollFrame:lsRebind() end
    end

    if key == "CLASSES" and DLUI.classScrolls then
        for _, scroll in pairs(DLUI.classScrolls) do scroll:Hide() end
    end

    for buttonKey, b in pairs(menuButtons) do
        DamageLifeTheme:SetNavSelected(b, buttonKey == key)
    end

    if refreshers[renderKey] then refreshers[renderKey]() end
end
for i, item in ipairs(DLUI.menu) do
    local b = CreateFrame("Button", nil, sidebar); b:SetSize(141, 38); b:SetPoint("TOPLEFT", 2, -4 - (i - 1) * 48); b:SetText(item[1] == "KEYPRESS" and T("KEYPRESS_TITLE", item[2]) or item[2]); b.pageKey = item[1]; b:SetScript("OnClick", function(self) DLUI.showPage(self.pageKey) end); DamageLifeTheme:StyleNavButton(b); menuButtons[item[1]] = b
end

function DLUI.setPageLanguage(page, titleKey, titleFallback, noteKey, noteFallback)
    if not page or not page.lsTitle or not page.lsNote then return end
    page.lsTitle:SetText(T(titleKey, titleFallback))
    page.lsTitle:SetTextColor(parseTitleColor(page.lsTitleColor))
    page.lsNote:SetText(T(noteKey, noteFallback))
end
function DLUI.setCheckLanguage(control, key, fallback)
    local label = control and control:GetName() and _G[control:GetName() .. "Text"]
    if label then label:SetText(T(key, fallback)) end
end
function DLUI.setSliderLanguage(control, key, fallback)
    control.lsLabel = T(key, fallback)
    local label = _G[control:GetName() .. "Text"]
    if label then label:SetText(control.lsLabel .. ": " .. (control:GetValue() / (control.lsDivisor or 1))) end
end
DLUI.classLocaleKeys = { WARRIOR = "CLASS_WARRIOR", PALADIN = "CLASS_PALADIN", HUNTER = "CLASS_HUNTER", ROGUE = "CLASS_ROGUE", PRIEST = "CLASS_PRIEST", SHAMAN = "CLASS_SHAMAN", MAGE = "CLASS_MAGE", WARLOCK = "CLASS_WARLOCK", DRUID = "CLASS_DRUID", DEATHKNIGHT = "CLASS_DEATHKNIGHT" }
DLUI.classFallbacks = { WARRIOR = "Воин", PALADIN = "Паладин", HUNTER = "Охотник", ROGUE = "Разбойник", PRIEST = "Жрец", SHAMAN = "Шаман", MAGE = "Маг", WARLOCK = "Чернокнижник", DRUID = "Друид", DEATHKNIGHT = "Рыцарь смерти" }

function DLUI.applyPreferencesLanguage()
    DLUI.setPageLanguage(DLUI.preferences, "PREFERENCES_TITLE", "Внешний вид", "PREFERENCES_NOTE", "Настройка внешнего вида интерфейса DamageLife.")
    DLUI.fontLabel:SetText(T("FONT_LABEL", "Шрифт интерфейса"))
    DLUI.fontHint:SetText(T("FONT_HINT", "Выбранный шрифт применяется ко всем окнам DamageLife и сохраняется для следующего входа в игру."))
end

function DLUI.applyClassesLanguage()
    for classKey in pairs(DLUI.compactClassInfo) do
        local className = T(DLUI.classLocaleKeys[classKey], DLUI.classFallbacks[classKey])
        DLUI.classTabs[classKey]:SetText(className)
        DLUI.setPageLanguage(pages[classKey], DLUI.classLocaleKeys[classKey], DLUI.classFallbacks[classKey], "CLASS_NOTE", "Выберите вкладку способности. У каждой способности своя отдельная страница настроек.")
        DLUI.setCheckLanguage(pages[classKey].master, "CLASS_TRACK", DLUI.compactMasterLabels[classKey])
        local masterLabel = pages[classKey].master:GetName() and _G[pages[classKey].master:GetName() .. "Text"]
        if masterLabel and (DamageLifeDB.language or "ruRU") ~= "ruRU" then masterLabel:SetText(string.format(T("CLASS_TRACK", "Enable %s ability tracking"), className)) end
        DLUI.setCheckLanguage(pages[classKey].emoteCheck, "ABILITY_EMOTE", "Объявлять применение в эмоции"); DLUI.setCheckLanguage(pages[classKey].whisperCheck, "ABILITY_WHISPER", "Сообщать цели в личку")
        pages[classKey].groupHint:SetText(T("ABILITY_GROUP", "Боевой эффект: используйте настройки фразы и звука для тестирования интерфейса.")); pages[classKey].phraseHint:SetText(T("ABILITY_HINT", "{target} — цель, {spell} — ссылка на способность.")); pages[classKey].baseLabel:SetText(T("BASE_PHRASE", "Базовая"))
        for _, definition in ipairs(DLUI.definitionsByClass[classKey]) do pages[classKey].abilityButtons[definition.key]:SetText(T("ABILITY_" .. definition.key, DLUI.compactAbilityLabels[definition.key] or definition.label)) end
        if pages[classKey].selectedAbility then pages[classKey]:SelectAbility(pages[classKey].selectedAbility) end
    end
end

function DLUI.applyControlLanguage()
    DLUI.setPageLanguage(DLUI.controlPage, "CONTROL_TITLE", "Контроль", "CONTROL_NOTE", "Уведомления о применении эффектов контроля по вашей цели.")
    DLUI.setCheckLanguage(DLUI.controlEnabled, "CONTROL_ENABLE", "Включить уведомления контроля")
    DLUI.controlHint:SetText(T("CONTROL_HINT", "Разделите контроль на две независимые категории: контроль на вас и контроль, который вы накладываете на врага."))
    if DLUI.controlModeEnabled then DLUI.setCheckLanguage(DLUI.controlModeEnabled, "CONTROL_MODE_ENABLE", "Включить выбранное направление") end
    DLUI.controlButtons.GENERAL:SetText(T("CONTROL_GENERAL", "Общее"))
    DLUI.setCheckLanguage(DLUI.controlSayCheck, "CONTROL_SAY", "Сказать")
    DLUI.setCheckLanguage(DLUI.controlGroupCheck, "CONTROL_GROUP", "Группа")
    DLUI.setCheckLanguage(DLUI.controlEmoteCheck, "CONTROL_EMOTE", "Эмоция")
    DLUI.setCheckLanguage(DLUI.controlInterruptCheck, "CONTROL_INTERRUPT", "Сообщать о сбитии каста")
    DLUI.controlMessageLabel:SetText(T("CONTROL_MESSAGE", "Сообщение"))
    for _, definition in ipairs((DamageLifeControlAlerts and DamageLifeControlAlerts:GetDefinitions()) or {}) do
        local label = DamageLifeControlAlerts:GetLabel(definition)
        if DLUI.controlButtons[definition.key] then DLUI.controlButtons[definition.key]:SetText(label) end
    end
    for _, definition in ipairs((DamageLifeControlAlerts and DamageLifeControlAlerts:GetInterruptDefinitions()) or {}) do
        local c = DLUI.interruptChecks[definition.key]
        if c and c:GetName() and _G[c:GetName() .. "Text"] then _G[c:GetName() .. "Text"]:SetText(DamageLifeControlAlerts:GetLabel(definition)) end
    end
    DLUI.interruptTitle:SetText(T("CONTROL_INTERRUPTS", "Какие прерывания учитывать"))
    DLUI.controlPreview:SetText(T("CONTROL_PREVIEW", "Проверить"))
    if selectedPage == "CONTROL" then DLUI.selectControl(DLUI.selectedControl) end
end

applyLanguage = function()
    local nav = {
        GENERAL = { "NAV_GENERAL", "Общие" }, EVENTS = { "NAV_EVENTS", "Боевые события" }, CLASSES = { "NAV_CLASSES", "Классы" },
        VOICE = { "NAV_VOICE", "Озвучка" }, PROFILES = { "NAV_PROFILES", "Профили" }, ABOUT = { "NAV_ABOUT", "О проекте" }, KEYPRESS = { "KEYPRESS_TITLE", "Быстрые клавиши" },
    }
    nav.CONTROL = { "NAV_CONTROL", "Контроль" }
    nav.BG_TIMER = { "NAV_BG_TIMER", "Таймер БГ" }
    for key, values in pairs(nav) do if menuButtons[key] then menuButtons[key]:SetText(T(values[1], values[2])) end end

    DLUI.applyPreferencesLanguage()

    DLUI.setPageLanguage(DLUI.bgTimerPage, "BG_TIMER_TITLE", "Таймер БГ", "BG_TIMER_NOTE", "Показывает время до захвата точки и цветом обозначает фракцию, которая её захватывает.")
    _G["DamageLifeBGTimerEnabledText"]:SetText(T("BG_TIMER_ENABLE", "Включить таймеры захвата БГ"))
    _G["DamageLifeBGTimerAnchorText"]:SetText(T("BG_TIMER_ANCHOR", "Показывать якорь и разрешить перемещение"))
    if refreshers.BG_TIMER then refreshers.BG_TIMER() end

    DLUI.setPageLanguage(DLUI.profilesPage, "PROFILES_TITLE", "Профили", "PROFILES_NOTE", "Экспортируйте настройки в текст или импортируйте их на другом персонаже.")
    DLUI.setPageLanguage(DLUI.keyPressPage, "KEYPRESS_TITLE", "Быстрые клавиши", "KEYPRESS_NOTE", "Встроенный SnowfallKeyPress: активация биндов при нажатии клавиши.")
    _G["DamageLifeKeyPressEnabledText"]:SetText(T("KEYPRESS_ENABLE", "Включить активацию по нажатию"))
    _G["DamageLifeKeyPressAnimationText"]:SetText(T("KEYPRESS_ANIMATION", "Показывать анимацию нажатия"))
    DLUI.keyPressInfo:SetText(T("KEYPRESS_INFO", "Модуль встроен в DamageLife и не работает как отдельный аддон."))
    DLUI.keyPressReset:SetText(T("KEYPRESS_RESET", "Сбросить клавиши по умолчанию"))
    if refreshers.KEYPRESS then refreshers.KEYPRESS() end
    DLUI.exportProfile:SetText(T("PROFILES_EXPORT", "Экспорт")); DLUI.importProfile:SetText(T("PROFILES_IMPORT", "Импорт")); DLUI.selectProfile:SetText(T("PROFILES_SELECT", "Выделить всё"))

    DLUI.setPageLanguage(DLUI.general, "GENERAL_TITLE", "Основные параметры", "GENERAL_NOTE", "Главные параметры DamageLife, места подсчёта и быстрые действия.")
    DLUI.setPageLanguage(DLUI.targetWindowsPage, "TARGET_WINDOWS_TITLE", "Окна целей", "TARGET_WINDOWS_NOTE", "Настройка количества, расположения и режима предпросмотра окон анализа целей.")
    DLUI.setCheckLanguage(DLUI.targetWindowsEnabled, "TARGET_WINDOWS_ENABLE", "Показывать окна целей")
    DLUI.setSliderLanguage(DLUI.targetWindowsCount, "TARGET_WINDOWS_COUNT", "Количество окон целей")
    DLUI.targetWindowsShow:SetText(DamageLifeTargetWindowManager and DamageLifeTargetWindowManager:IsPreview() and T("TARGET_WINDOWS_HIDE", "Скрыть") or T("TARGET_WINDOWS_SHOW", "Показать"))
    DLUI.targetWindowsReset:SetText(T("TARGET_WINDOWS_RESET", "Сбросить положения"))
    DLUI.targetWindowsHint:SetText("«Показать» — предпросмотр 1–5 окон. «Тест SWITCH» — текст и звук. Закрепление и размер настраиваются ниже; для перемещения снимите закрепление.")

    DLUI.setPageLanguage(DLUI.eventsPage, "EVENTS_TITLE", "Боевые события", "EVENTS_NOTE", "Четыре типа ключевых DPS-событий используют единый шаблон уведомлений и отдельное визуальное оформление.")
    DLUI.setCheckLanguage(DLUI.generalEnabled, "GENERAL_ENABLE", "Включить DamageLife")
    DLUI.generalFilterTitle:SetText(T("GENERAL_WHERE", "Где считать боевые события"))
    local filterLanguages = { allowWorld = {"WORLD", "Открытый мир"}, allowBattlegrounds = {"BATTLEGROUNDS", "Поля боя"}, allowArenas = {"ARENAS", "Арены"}, allowDungeons = {"DUNGEONS", "Подземелья"}, allowRaids = {"RAIDS", "Рейды"} }
    for key, values in pairs(filterLanguages) do DLUI.setCheckLanguage(DLUI.generalFilterChecks[key], values[1], values[2]) end
    DLUI.setSliderLanguage(DLUI.low, "LOW_THRESHOLD", "Порог начала боевого события"); DLUI.setSliderLanguage(DLUI.safe, "SAFE_THRESHOLD", "Безопасный порог"); DLUI.setSliderLanguage(DLUI.windowTime, "RESCUE_WINDOW", "Окно события, сек.")
    DLUI.test:SetText(T("TEST_ANNOUNCE", "Проверить анонс")); DLUI.reset:SetText(T("RESET_STATS", "Сбросить статистику"))

    DLUI.setPageLanguage(DLUI.series, "SERIES_TITLE", "Серии", "SERIES_NOTE", "Время серии и названия пятнадцати ступеней.")
    DLUI.setSliderLanguage(DLUI.streakWindow, "STREAK_WINDOW", "Время серии, сек."); DLUI.streakResetInfo:SetText(T("SERIES_RESET", "Серия: ваши подтверждённые убийства в выбранном интервале. Сброс — смерть, истечение интервала или выход с БГ/арены."))
    DLUI.setPageLanguage(DLUI.announce, "ANNOUNCE_TITLE", "Анонсы и эмоции", "ANNOUNCE_NOTE", "DPS-фразы для ключевых боевых моментов. Используйте {target} как имя цели и {spell} как способность.")
    DLUI.setCheckLanguage(DLUI.emoteOn, "EMOTE_ENABLE", "Отправлять эмоции на ключевые DPS-события"); DLUI.setCheckLanguage(DLUI.groupOnly, "EMOTE_GROUP", "Эмоции только в группе, рейде, БГ или арене")
    DLUI.setSliderLanguage(DLUI.emoteCd, "EMOTE_DELAY", "Задержка эмоций"); DLUI.setSliderLanguage(DLUI.targetCd, "TARGET_REPEAT", "Повтор одной цели")
    for _, button in ipairs(DLUI.phrasePreviews) do button:SetText(T("PREVIEW", "Пример")) end

    DLUI.setPageLanguage(DLUI.display, "SAVES_TITLE", "Боевые события", "SCREEN_NOTE", "Плашку боевого события можно показывать, перемещать и масштабировать.")
    DLUI.setCheckLanguage(DLUI.screenOn, "SCREEN_ENABLE", "Экранное уведомление"); DLUI.setCheckLanguage(DLUI.localChat, "LOCAL_CHAT", "Локальная запись в чат")
    DLUI.widgetLock:SetText(DamageLifeDB.widgetLocked and T("UNLOCK_SHORT", "Открепить") or T("LOCK_SHORT", "Закрепить")); DLUI.resetPosition:SetText(T("RESET_POSITION", "Сбросить положение"))
    DLUI.setSliderLanguage(DLUI.scale, "WIDGET_SCALE", "Масштаб"); DLUI.previewWidget:SetText(T("SHOW_SHORT", "Показать"))
    syncLayoutToggle()


    DLUI.setPageLanguage(DLUI.about, "ABOUT_TITLE", "О проекте", "ABOUT_NOTE", "Информация о DamageLife, его идее и разработке.")
    if DLUI.aboutLanguageLabel then DLUI.aboutLanguageLabel:SetText(T("LANGUAGE", "Язык")) end
    local aboutFallback = "|cffffcc00DamageLife|r — аддон для дамагеров, который анализирует боевые ситуации, помогает оценивать личный вклад в урон, добивание, бурст и контроль и превращает ключевые боевые моменты в понятные анонсы.\n\n|cffffcc00Автор идеи и разработка|r\n|cffff0000Vegasy (Оладушечек)|r\n\n|cffffcc00Тестировщики Аддона:|r\n|cffffffffPandora|r\n|cffff0000Schopenhauer|r\n\n|cffffcc00Дата начала разработки|r\n5 августа 2026 года\n\n|cffffcc00Текущая версия|r\n%s\n\nПроект развивается через реальные боевые проверки. Главная цель — честно определять не просто общий объём урона, а ключевые моменты, когда действия дамагера действительно повлияли на исход боевой ситуации: бурст, добивание, контроль и давление на цель.\n\nКоманды: /dl — открыть настройки."
    DLUI.setAboutBody(string.format(T("ABOUT_BODY", aboutFallback), GetAddOnMetadata("DamageLife", "Version") or "1.3.4.15"))

    DLUI.applyControlLanguage()

    DLUI.setPageLanguage(DLUI.voicePage, "VOICE_TITLE", "Озвучка способностей", "VOICE_NOTE", "Отдельные голосовые уведомления для боевых событий и важных боевых действий.")
    for _, row in ipairs(DLUI.voiceRows) do
        row.preview:SetText(T("VOICE_PREVIEW", "Тест"))
    end

    DLUI.applyClassesLanguage()
end



do


    local sleeve = CreateFrame("ScrollFrame", "DamageLifeQuickSettingsSleeve", window)
    sleeve:SetSize(270, 420); sleeve:EnableMouse(false)
    local track = CreateFrame("Frame", nil, sleeve)
    track:SetSize(540, 420)
    sleeve:SetScrollChild(track)
    local dock = CreateFrame("Frame", "DamageLifeQuickSettings", track)
    DLUI.quickSettings = dock
    dock:SetSize(270, 420); dock:SetFrameStrata("DIALOG")
    dock:EnableMouse(true)
    DamageLifeTheme:StyleWindow(dock)
    local function applySlide(progress)
        local eased = 1 - (1 - progress) ^ 3
        sleeve:SetHorizontalScroll(dock.opensLeft and 270 * eased or 270 * (1 - eased))
        dock:SetAlpha(0.4 + 0.6 * eased)
    end
    function DLUI.positionQuickSettings()
        local ratio = UIParent:GetEffectiveScale() / window:GetEffectiveScale()
        local right = window:GetRight()
        sleeve:ClearAllPoints(); dock:ClearAllPoints()
        if right and right + 278 > UIParent:GetWidth() * ratio and (window:GetLeft() or 0) >= 278 then
            dock.opensLeft = true
            sleeve:SetPoint("TOPRIGHT", window, "TOPLEFT", -8, 0)
            dock:SetPoint("TOPLEFT", track, "TOPLEFT", 270, 0)
        else
            dock.opensLeft = false
            sleeve:SetPoint("TOPLEFT", window, "TOPRIGHT", 8, 0)
            dock:SetPoint("TOPLEFT", track, "TOPLEFT", 0, 0)
        end
        applySlide(dock.slideProgress or 1)
    end
    DLUI.positionQuickSettings()
    local heading = dock:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    heading:SetPoint("TOPLEFT", 14, -14); heading:SetText("Быстрые настройки")
    local dismiss = CreateFrame("Button", nil, dock, "UIPanelButtonTemplate")
    dismiss:SetSize(24, 24); dismiss:SetPoint("TOPRIGHT", -8, -7); dismiss:SetText("")

    local cross=dismiss:CreateTexture(nil,"OVERLAY")
    cross:SetSize(18,18); cross:SetPoint("CENTER")
    cross:SetTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
    cross:SetTexCoord(0.25,0.75,0.25,0.75)
    dismiss:SetScript("OnClick", function() dock:Hide() end)
    local targetPage = CreateFrame("Frame", nil, dock)
    targetPage:SetPoint("TOPLEFT", 0, -75); targetPage:SetSize(270, 330)
    local soundPage = CreateFrame("Frame", nil, dock)
    soundPage:SetPoint("TOPLEFT", 0, -75); soundPage:SetSize(270, 330)
    local function button(parent, text, x, y, width, action)
        local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
        b:SetSize(width, 28); b:SetPoint("TOPLEFT", x, y); b:SetText(text)
        b:SetScript("OnClick", action); return b
    end
    local tabs = {}
    local function selectTab(index)
        if index == 1 then targetPage:Show(); soundPage:Hide() else targetPage:Hide(); soundPage:Show() end
        for i,b in ipairs(tabs) do DamageLifeTheme:SetNavSelected(b, i == index) end
    end
    tabs[1] = button(dock, "Окна целей", 12, -40, 120, function() selectTab(1) end)
    tabs[2] = button(dock, "Уведомления", 138, -40, 120, function() selectTab(2) end)
    for _,b in ipairs(tabs) do DamageLifeTheme:StyleNavButton(b) end
    local controls = {}
    local function mirror(parent, name, label, y, original, read)
        local c = check(parent, name, label, 12, y, nil)
        _G[name.."Text"]:SetWidth(215); _G[name.."Text"]:SetJustifyH("LEFT")
        c:SetScript("OnClick", function(self)
            original:SetChecked(self:GetChecked())
            original:GetScript("OnClick")(original)
        end)
        controls[#controls+1] = {widget=c, read=read}
    end
    mirror(targetPage, "DLQuickEnabled", "Показывать окна", -6, DLUI.targetWindowsEnabled, function() return DamageLifeDB.targetAnalysisEnabled ~= false end)
    mirror(targetPage, "DLQuickLocked", "Закрепить окна", -44, DLUI.targetWindowsLocked, function() return DamageLifeDB.targetWindowLocked == true end)
    mirror(targetPage, "DLQuickIcons", "Компактные значки", -82, DLUI.targetIconMode, function() return DamageLifeDB.targetWindowIconMode ~= false end)
    local scale = slider(targetPage, "DLQuickScale", "Масштаб, %", 22, -150, 222, 60, 150, 5, "targetWindowScale", 100, function(value)
        if not dock.syncing then DLUI.targetWindowsScale:SetValue(value * 100) end
    end)
    scale:HookScript("OnValueChanged", function(_, value)
        DLQuickScaleText:SetText("Масштаб: " .. math.floor(value + 0.5) .. "%")
    end)
    local preview = button(targetPage, "Предпросмотр", 14, -196, 242, function()
        DLUI.targetWindowsShow:GetScript("OnClick")(DLUI.targetWindowsShow)
    end)
    button(targetPage, "Сбросить положения", 14, -234, 242, function()
        DLUI.targetWindowsReset:GetScript("OnClick")(DLUI.targetWindowsReset)
    end)
    mirror(soundPage, "DLQuickNotify", "Уведомления целей", -6, DLUI.targetNotifChecks.enabled, function() return not DamageLifeDB.targetNotifications or DamageLifeDB.targetNotifications.enabled ~= false end)
    mirror(soundPage, "DLQuickSound", "Звук уведомлений целей", -44, DLUI.targetNotifChecks.sound, function() return not DamageLifeDB.targetNotifications or DamageLifeDB.targetNotifications.sound ~= false end)
    button(soundPage, "Тест SWITCH: текст и звук", 14, -100, 242, function()
        DLUI.targetWindowsSwitchTest:GetScript("OnClick")(DLUI.targetWindowsSwitchTest)
    end)
    local note = soundPage:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    note:SetPoint("TOPLEFT", 18, -152); note:SetWidth(232); note:SetJustifyH("LEFT")
    note:SetText("Здесь — уведомления окон целей. Остальные голосовые события настраиваются во вкладке «Озвучка».")
    dock:SetScript("OnShow", function(self)
        DLUI.positionQuickSettings()
        self.syncing = true
        for _,c in ipairs(controls) do c.widget:SetChecked(c.read()) end
        scale:SetValue((DamageLifeDB.targetWindowScale or 0.9) * 100)
        self.syncing = nil
        if DamageLifeDB.project and DamageLifeDB.project.reduceMotion then self.slideProgress=1;applySlide(1);self:SetScript("OnUpdate",nil);return end
        self.elapsed = 0; self.slideProgress = 0; applySlide(0)
        self:SetScript("OnUpdate", function(frame, elapsed)
            frame.elapsed = frame.elapsed + elapsed
            frame.slideProgress = math.min(frame.elapsed / 0.24, 1)
            applySlide(frame.slideProgress)
            if frame.slideProgress >= 1 then frame:SetScript("OnUpdate", nil) end
        end)
    end)
    dock:SetScript("OnHide", function(self)
        self:SetScript("OnUpdate", nil)
        self.slideProgress = 1; applySlide(1)
    end)

    for _,original in ipairs({DLUI.targetWindowsEnabled, DLUI.targetWindowsLocked, DLUI.targetIconMode, DLUI.targetNotifChecks.enabled, DLUI.targetNotifChecks.sound}) do
        original:HookScript("OnClick", function()
            for _,c in ipairs(controls) do c.widget:SetChecked(c.read()) end
        end)
    end
    DLUI.targetWindowsScale:HookScript("OnValueChanged", function(_, value)
        if not dock.syncing then dock.syncing = true; scale:SetValue(value); dock.syncing = nil end
    end)
    selectTab(1); dock:Hide()
    DLUI.quickToggle = button(titleFrame, "Настройки ›", 12, -3, 116, function()
        if minimized then return end
        if dock:IsShown() then dock:Hide() else dock:Show() end
    end)
end

DamageLifeTheme:StyleTree(window, close)
DamageLifeTheme:ApplyFontTree(window)


do
    local driver = CreateFrame("Frame", nil, window)
    local duration = 0.18
    local elapsed = 0
    local function position(offset)
        content:ClearAllPoints()
        content:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", offset, 0)
        content:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", offset, 0)
    end
    local function finish()
        driver:SetScript("OnUpdate", nil)
        position(0); content:SetAlpha(1)
    end
    function DLUI.animateNavigation()


        finish()
        if not window:IsShown() or minimized or (DamageLifeDB.project and DamageLifeDB.project.reduceMotion) then return end
        elapsed = 0
        position(8); content:SetAlpha(0.72)
        driver:SetScript("OnUpdate", function(_, delta)
            elapsed = math.min(duration, elapsed + delta)
            local remaining = (1 - elapsed / duration) ^ 3
            position(8 * remaining)
            content:SetAlpha(1 - 0.28 * remaining)
            if elapsed >= duration then finish() end
        end)
    end
    driver:SetScript("OnHide", finish)
    content:HookScript("OnHide", finish)
    local function hookNavigation(parent)
        for _,child in ipairs({parent:GetChildren()}) do
            if child.lsSelectedTexture and child:GetScript("OnClick") then
                child:HookScript("OnClick", DLUI.animateNavigation)
            end
            hookNavigation(child)
        end
    end
    hookNavigation(sidebar)
    hookNavigation(content)
    DLUI.navigationAnimator = driver
end
window:SetScript("OnShow", function()
    minimized = false
    window:SetHeight(570); window:EnableMouse(true); sidebar:Show(); content:Show()
    restoreWindowPosition()
    window:SetAlpha(0.65)
    window.fadeElapsed = 0
    window:SetScript("OnUpdate", function(self, elapsed)
        self.fadeElapsed = self.fadeElapsed + elapsed
        self:SetAlpha(0.65 + 0.35 * math.min(self.fadeElapsed / 0.16, 1))
        if self.fadeElapsed >= 0.16 then self:SetScript("OnUpdate", nil) end
    end)
    if selectedPage == "OVERVIEW" or not pages[selectedPage] then selectedPage = "GENERAL" end
    local wanted = DamageLifeDB.language or "ruRU"
    for _, definition in ipairs(languageDefs) do
        if definition.key == wanted then selectLanguage(definition); break end
    end
    DLUI.showPage(selectedPage)
    if selectedPage == "GENERAL" and pages.GENERAL then
        content:Show()
        pages.GENERAL:Show()
        pages.GENERAL:SetFrameStrata("DIALOG")
        pages.GENERAL:SetFrameLevel(1000)
        forcePageVisible(pages.GENERAL)
        for _, object in ipairs(pages.GENERAL.detailObjects or {}) do
            forcePageVisible(object)
        end
        DLUI.hideLegacyGeneralOverlay()
    end
end)
tinsert(UISpecialFrames, "DamageLifeConfigFrame")
function DamageLife_OpenConfig() if window:IsShown() then window:Hide() else window:Show() end end



if DamageLifeKeyPress then
    DamageLifeKeyPress.refreshPage = function()
        if refreshers and refreshers.KEYPRESS then refreshers.KEYPRESS() end
    end
end







local function DL_ProfileNormalizeCode(s)
    if not s then return "" end

    s = string.gsub(s, "\r", "")
    s = string.gsub(s, "\n", "")
    s = string.gsub(s, "^%s+", "")
    s = string.gsub(s, "%s+$", "")
    return s
end

local function DL_ProfileInstallCodeBox(parent, editBox, width, height)
    if not parent or not editBox then return nil end
    width = width or 620
    height = height or 34

    if editBox.DLProfileCodeHost then
        return editBox.DLProfileCodeHost
    end

    local host = CreateFrame("ScrollFrame", nil, parent)
    host:SetWidth(width)
    host:SetHeight(height)
    host:EnableMouseWheel(true)
    host:SetHorizontalScroll(0)

    local child = CreateFrame("Frame", nil, host)
    child:SetHeight(height)
    child:SetWidth(width + 200)
    host:SetScrollChild(child)

    editBox:SetParent(child)
    editBox:ClearAllPoints()
    editBox:SetPoint("LEFT", child, "LEFT", 6, 0)
    editBox:SetHeight(height)
    editBox:SetWidth(width + 190)
    editBox:SetMultiLine(false)
    editBox:SetAutoFocus(false)
    editBox:SetMaxLetters(0)


    editBox:SetScript("OnTextChanged", function(self)
        local value = self:GetText() or ""
        local normalized = DL_ProfileNormalizeCode(value)
        if normalized ~= value then
            local cursor = self:GetCursorPosition() or string.len(normalized)
            self:SetText(normalized)
            if cursor > string.len(normalized) then
                cursor = string.len(normalized)
            end
            self:SetCursorPosition(cursor)
        end
        local textWidth = math.max(width + 20, string.len(normalized) * 7)
        child:SetWidth(textWidth)
        host:SetScrollChild(child)
    end)

    host:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math.max(0, child:GetWidth() - self:GetWidth())
        local current = self:GetHorizontalScroll()
        local nextValue = current - (delta * 28)
        if nextValue < 0 then nextValue = 0 end
        if nextValue > maxScroll then nextValue = maxScroll end
        self:SetHorizontalScroll(nextValue)
    end)

    editBox.DLProfileCodeHost = host
    editBox.DLProfileCodeChild = child
    return host
end

local function DL_ProfileReadCode(editBox)
    if not editBox then return "" end
    return DL_ProfileNormalizeCode(editBox:GetText() or "")
end



DamageLifeAboutUpdates = DamageLifeAboutUpdates or {}
function DamageLifeAboutUpdates.GetVersion()
    return _G.DamageLifeUpdateChecker and _G.DamageLifeUpdateChecker.GetCurrentVersion() or "1.3.4.15"
end
function DamageLifeAboutUpdates.GetStatus()
    return _G.DamageLifeUpdateChecker and _G.DamageLifeUpdateChecker.GetStatus() or nil
end
function DamageLifeAboutUpdates.GetReleasePage()
    return _G.DamageLifeUpdateChecker and _G.DamageLifeUpdateChecker.GetReleasePage() or ""
end
