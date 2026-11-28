


local ADDON = ...
local DL = _G.DamageLifeBGTimers or {}
_G.DamageLifeBGTimers = DL

local GetTime = GetTime
local floor = math.floor
local function strlower(value)
    value = tostring(value or ""):gsub("[A-Z]", function(ch) return string.char(ch:byte()+32) end)
    return (value:gsub("[\208\209][\128-\191]", function(ch)
        local a,b=ch:byte(1,2)
        if a==208 and b>=144 and b<=159 then return string.char(208,b+32) end
        if a==208 and b>=160 and b<=175 then return string.char(209,b-32) end
        if a==208 and b==129 then return string.char(209,145) end
        return ch
    end))
end
local strfind = string.find
local strmatch = string.match
local tonumber = tonumber
local tostring = tostring
local type = type
local ipairs = ipairs
local pairs = pairs
local format = string.format
local select = select

local db
local active = false
local inBG = false
local currentMap = nil
local nodes = {}
local bars = {}
local anchor
local victoryClock
local lastScan = 0
local lastWorldStateUpdate = 0
local lastTacticalUpdate = 0
local previewUntil = 0
local objectives, objectivePanel, objectiveRows = {}, nil, {}
local renderObjectives
local layoutMode = false

local FACTION = {
    alliance = {r=0.05, g=0.25, b=0.85},
    horde    = {r=0.80, g=0.06, b=0.08},
    neutral  = {r=0.18, g=0.18, b=0.18},
}

local MAPS = {
    ArathiBasin = {cap=60, types={"farm","blacksmith","lumbermill","mine","stables"}, scoreMode="ab", maxBars=8},
    EyeOfTheStorm = {cap=0, types={"tower","farm","blacksmith","stables"}, scoreMode="eots", maxBars=8},
    AlteracValley = {cap=240, types={"tower","graveyard","avmine"}, scoreMode=nil, maxBars=8},
    IsleOfConquest = {cap=60, types={"tower","graveyard","workshop","hangar","docks","refinery","quarry"}, scoreMode=nil, maxBars=8},
    WarsongGulch = {cap=9, types={}, scoreMode="wsg", maxBars=4},
    StrandOfTheAncients = {cap=0, types={"graveyard"}, scoreMode=nil, maxBars=8},
    BattleForGilneas = {cap=60, types={"base"}, scoreMode=nil, maxBars=8},
    TwinPeaks = {cap=60, types={}, scoreMode="wsg", maxBars=4},
}


local NODE_STATES = {
    farm       = {neutral=31, alliance=33, allianceHalf=32, horde=35, hordeHalf=34},
    blacksmith = {neutral=26, alliance=28, allianceHalf=27, horde=30, hordeHalf=29},
    lumbermill = {neutral=21, alliance=23, allianceHalf=22, horde=25, hordeHalf=24},
    mine       = {neutral=16, alliance=18, allianceHalf=17, horde=20, hordeHalf=19},
    stables    = {neutral=36, alliance=38, allianceHalf=37, horde=40, hordeHalf=39},
    tower      = {neutral=6, alliance=11, allianceHalf=9, horde=10, hordeHalf=12},
    graveyard = {neutral=8, alliance=15, allianceHalf=4, horde=13, hordeHalf=14},
    avmine = {neutral=1, alliance=3, horde=2},
    workshop = {neutral=135, alliance=136, allianceHalf=137, horde=138, hordeHalf=139},
    hangar = {neutral=140, alliance=141, allianceHalf=142, horde=143, hordeHalf=144},
    docks = {neutral=145, alliance=146, allianceHalf=147, horde=148, hordeHalf=149},
    refinery = {neutral=150, alliance=151, allianceHalf=152, horde=153, hordeHalf=154},
    quarry = {neutral=155, alliance=156, allianceHalf=157, horde=158, hordeHalf=159},
    base       = {neutral=41, alliance=43, allianceHalf=42, horde=45, hordeHalf=44},
}

local NODE_LABELS = {
    farm="Ферма", blacksmith="Кузница", lumbermill="Лесопилка",
    mine="Золотой рудник", stables="Конюшни", tower="Башня",
}

local function ensureDB()
    DamageLifeDB = DamageLifeDB or {}
    db = DamageLifeDB.bgTimers
    if type(db) ~= "table" then
        db = {}
        DamageLifeDB.bgTimers = db
    end
    if db.enabled == nil then db.enabled = true end
    if db.showAnchor == nil then db.showAnchor = true end
    if db.showCapture == nil then db.showCapture = true end
    if db.showVictory == nil then db.showVictory = true end
    db.clockScale = math.max(0.6, math.min(1.8, tonumber(db.clockScale) or 1))
    db.panelScale = math.max(0.5, math.min(1.5, tonumber(db.panelScale) or 1))
    if db.showTactical == nil then db.showTactical = true end
    if db.showObjectives == nil then db.showObjectives = true end
    if db.x == nil then db.x = 0 end
    if db.y == nil then db.y = -180 end
    return db
end

local function isPvP()
    local _, instance = IsInInstance()
    if instance == "pvp" then return true end
    if GetBattlefieldStatus then
        for i = 1, 3 do
            local status = GetBattlefieldStatus(i)
            if status == "active" then return true end
        end
    end
    return false
end



local function normalizeMapName(name)
    if not name then return nil end
    local s = strlower(tostring(name))

    if s == "arathibasin" or strfind(s, "arathi", 1, true) or strfind(s, "арати", 1, true) or strfind(s, "arathibecken", 1, true) then return "ArathiBasin" end
    if s == "eyeofthestorm" or strfind(s, "eye of the storm", 1, true) or strfind(s, "око бури", 1, true) or strfind(s, "auge des sturms", 1, true) then return "EyeOfTheStorm" end
    if s == "warsonggulch" or strfind(s, "warsong", 1, true) or strfind(s, "ущель", 1, true) or strfind(s, "kriegshymnen", 1, true) then return "WarsongGulch" end
    if s == "alteracvalley" or strfind(s, "alterac", 1, true) or strfind(s, "альтерак", 1, true) or strfind(s, "alteractal", 1, true) then return "AlteracValley" end
    if s == "isleofconquest" or strfind(s, "isle of conquest", 1, true) or strfind(s, "остров завоевания", 1, true) or strfind(s, "остров завоеваний", 1, true) then return "IsleOfConquest" end
    if s == "strandoftheancients" or strfind(s, "strand of the ancients", 1, true) or strfind(s, "берег древних", 1, true) then return "StrandOfTheAncients" end
    if s == "battleforgilneas" or strfind(s, "battle for gilneas", 1, true) or strfind(s, "битва за гилнеас", 1, true) then return "BattleForGilneas" end
    if s == "twinpeaks" or strfind(s, "twin peaks", 1, true) or strfind(s, "две вершины", 1, true) then return "TwinPeaks" end
    return nil
end

local function detectBG()
    local _, instanceType = IsInInstance()
    if instanceType ~= "pvp" then return nil end

    local candidates = {}
    if GetInstanceInfo then
        local name = GetInstanceInfo()
        if name then candidates[#candidates+1] = name end
    end
    if GetMapInfo then
        local name = GetMapInfo()
        if name then candidates[#candidates+1] = name end
    end
    if GetBattlefieldInfo then
        local name = GetBattlefieldInfo()
        if name then candidates[#candidates+1] = name end
    end
    if GetBattlefieldStatus then
        for i = 1, 3 do
            local status, mapName = GetBattlefieldStatus(i)
            if status == "active" or status == "confirm" then
                if mapName then candidates[#candidates+1] = mapName end
            end
        end
    end
    if GetRealZoneText then
        local name = GetRealZoneText()
        if name then candidates[#candidates+1] = name end
    end
    if GetZoneText then
        local name = GetZoneText()
        if name then candidates[#candidates+1] = name end
    end

    for _, name in ipairs(candidates) do
        local key = normalizeMapName(name)
        if key then return key end
    end


    if SetMapToCurrentZone and not (WorldMapFrame and WorldMapFrame:IsShown()) then SetMapToCurrentZone() end
    local mapName = GetMapInfo and GetMapInfo()
    return normalizeMapName(mapName)
end

local function getMap()
    return detectBG()
end

local function getNodeTypeByState(state, allowed)
    for _, kind in ipairs(allowed) do
        local t = NODE_STATES[kind]
        if t and (state == t.allianceHalf or state == t.alliance or state == t.hordeHalf
            or state == t.horde or state == t.neutral) then
            return kind, t
        end
    end
end

local function stateFaction(t, state)
    if state == t.allianceHalf or state == t.alliance then return "alliance" end
    if state == t.hordeHalf or state == t.horde then return "horde" end
end

local function isAssaultState(t, state)
    return state == t.allianceHalf or state == t.hordeHalf
end

local function createBar(index)
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetScale(db.panelScale or 1)
    f:SetSize(300, 25)
    f:SetFrameStrata("HIGH")
    f:Hide()
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetAllPoints()
    f.text = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.text:SetPoint("CENTER", 0, 0)
    f.text:SetWidth(288); f.text:SetWordWrap(false)
    f.text:SetJustifyH("CENTER")
    f.text:SetTextColor(1,1,1,1)
    f.text:SetShadowColor(0,0,0,1)
    f.text:SetShadowOffset(1,-1)
    f.index = index
    return f
end

local function ensureAnchor()
    if anchor then return anchor end
    anchor = CreateFrame("Frame", "DamageLifeBGTimerMover", UIParent)
    anchor:SetScale(db.panelScale or 1)
    anchor:SetClampedToScreen(true)
    anchor:SetSize(612, 25)
    anchor:SetFrameStrata("HIGH")
    anchor:SetMovable(true)
    anchor:EnableMouse(true)
    anchor:RegisterForDrag("LeftButton")
    anchor:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8", edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", edgeSize=8})
    anchor:SetBackdropColor(0.03,0.03,0.03,0.85)
    anchor:SetBackdropBorderColor(0.65,0.50,0.12,0.9)
    anchor.text = anchor:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    anchor.text:SetPoint("CENTER")
    anchor.text:SetText("DamageLife — Таймер БГ")
    anchor:SetScript("OnDragStart", function(self)
        ensureDB()
        self:StartMoving()
    end)
    anchor:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local x, y = self:GetCenter()
        if x and y then
            local scale = db.panelScale or 1
            db.x = floor(x - UIParent:GetWidth()/2/scale + 0.5)
            db.y = floor(y - UIParent:GetHeight()/2/scale + 0.5)
        end
    end)
    anchor:SetPoint("CENTER", UIParent, "CENTER", db.x or 0, db.y or -180)
    return anchor
end

local function layoutBars()
    local visible = 0
    local hasVictory=false
    for _,bar in ipairs(bars) do if bar:IsShown() and bar.kind=="victory" then hasVictory=true end end
    for _, bar in ipairs(bars) do
        if bar:IsShown() then
            local slot
            if bar.kind=="victory" then slot=bar.faction=="horde" and 1 or 0
            else slot=(hasVictory and 2 or 0)+visible; visible=visible+1 end
            bar:ClearAllPoints()
            bar:SetPoint("TOPLEFT", anchor or UIParent, "BOTTOMLEFT", (slot%2)*312, -4 - math.floor(slot/2)*28)
        end
    end
end

local function hideAll()
    if victoryClock then victoryClock:Hide() end
    for _, bar in ipairs(bars) do
        bar:Hide()
        bar.key = nil
        bar.nodeName = nil
        bar.kind = nil
    end
end

local function getBar(key)
    for _, bar in ipairs(bars) do
        if bar.key == key then return bar end
    end
    for _, bar in ipairs(bars) do
        if not bar:IsShown() then bar.key = key; return bar end
    end
    if #bars >= 24 then return nil end
    local bar = createBar(#bars+1)
    bars[#bars+1] = bar
    bar.key = key
    return bar
end

local function startStaticBar(key, text, faction, kind)
    if not active or (not inBG and not layoutMode) or not key or not text then return end
    local bar = getBar(key)
    if not bar then return end
    local host = ensureAnchor()
    if db.showAnchor or layoutMode then host:Show() else host:Hide() end
    local c = FACTION[faction] or FACTION.neutral
    bar.key, bar.nodeName, bar.kind = key, text, kind
    if kind ~= "victory" then
        bar:EnableMouse(false); bar:SetScript("OnEnter", nil); bar:SetScript("OnLeave", nil)
    end
    bar.faction = faction
    bar.endTime = nil
    bar.duration = nil
    bar.static = true
    bar.lastSec = nil
    bar.bg:SetTexture("Interface\\Buttons\\WHITE8X8")
    bar.bg:SetVertexColor(c.r,c.g,c.b,0.86)
    bar.text:SetTextColor(1,1,1,1)
    bar.text:SetText(text)
    bar:Show()
    layoutBars()
end

local function startBar(key, label, faction, duration, kind)
    if not active or (not inBG and key ~= "test") or not key or not duration or duration <= 0 then return end
    local bar = getBar(key)
    if not bar then return end
    local host = ensureAnchor()
    if db.showAnchor or layoutMode then host:Show() else host:Hide() end

    local c = FACTION[faction] or FACTION.neutral
    bar.key, bar.nodeName, bar.kind = key, label, kind
    bar:EnableMouse(false); bar:SetScript("OnEnter", nil); bar:SetScript("OnLeave", nil)
    bar.static = false
    bar.faction = faction
    bar.endTime = GetTime() + duration
    bar.duration = duration
    bar.lastSec = nil
    bar.bg:SetTexture("Interface\\Buttons\\WHITE8X8")
    bar.bg:SetVertexColor(c.r,c.g,c.b,0.86)
    bar.text:SetTextColor(1,1,1,1)
    bar:Show()
    layoutBars()
end

local function stopBar(key)
    for _, bar in ipairs(bars) do
        if bar.key == key then
            bar:Hide()
            bar.key, bar.nodeName, bar.kind = nil,nil,nil
            bar.static = false
        end
    end
    layoutBars()
end

local function secondsText(remain)
    local sec = floor(remain + 0.5)
    local m = floor(sec / 60)
    return format("%d:%02d", m, sec - m*60), sec
end

local scoreState
local function matchFinished()
    if layoutMode or previewUntil>GetTime() or not inBG then return false end
    local winner=GetBattlefieldWinner and GetBattlefieldWinner()
    return winner==0 or winner==1 or (scoreState.valid and scoreState.max>0 and (scoreState.ascore>=scoreState.max or scoreState.hscore>=scoreState.max))
end

local function updateBars()
    if not active or (not inBG and previewUntil <= 0) then return end
    local dirty = false
    local now = GetTime()
    for _, bar in ipairs(bars) do
        if bar:IsShown() and not bar.static then
            local remain = bar.endTime - now
            if matchFinished() or remain <= 0 then
                bar:Hide()
                bar.key, bar.nodeName, bar.kind = nil,nil,nil
                bar.static = false
                dirty = true
            else
                local text, sec = secondsText(remain)
                if bar.lastSec ~= sec then
                    bar.lastSec = sec
                    bar.text:SetText((bar.nodeName or "") .. "  —  " .. text)
                end
            end
        end
    end
    if dirty then layoutBars(); if renderObjectives then renderObjectives() end end
end

local function startNodeTimer(name, faction, duration)
    if not db.showCapture then return end
    startBar("node:"..tostring(name), name, faction, duration, "capture")
end

local function stopNodeTimer(name)
    stopBar("node:"..tostring(name))
end



local catalog = {
    ArathiBasin = {
        {"farm","Ферма","farm","ферм"}, {"blacksmith","Кузница","blacksmith","кузниц"},
        {"lumber","Лесопилка","lumber mill","лесопил"}, {"mine","Золотой рудник","gold mine","золот"}, {"stables","Конюшня","stables","конюш","стойл"},
    },
    EyeOfTheStorm = {
        {"mage","Башня магов","mage tower","башня магов","башню магов"}, {"draenei","Руины дренеев","draenei ruins","дрене"},
        {"fel","Руины Сквернобота","fel reaver","сквернобот"}, {"blood","Башня эльфов крови","blood elf","эльфов крови"}, {"flag","Флаг","flag","флаг"},
    },
    AlteracValley = {
        {"aid","Перевязочный пункт","aid station","перевязоч"}, {"stormGY","Кладбище Грозовой Вершины","stormpike graveyard","кладбище грозовой","кладбища грозовой"},
        {"stoneGY","Кладбище Каменного Очага","stonehearth graveyard","кладбище каменного","кладбища каменного"}, {"snow","Кладбище Снегопада","snowfall","снегопад"},
        {"iceGY","Кладбище Стылой Крови","iceblood graveyard","кладбище стылой","кладбища стылой"}, {"frostGY","Кладбище Северного Волка","frostwolf graveyard","кладбище северного","кладбища северного"},
        {"relief","Хижина Северного Волка","relief hut","хижин"},
        {"dunN","Северный бункер Дун Болдара","dun baldar north","северный бункер дун","северного бункера дун"}, {"dunS","Южный бункер Дун Болдара","dun baldar south","южный бункер дун","южного бункера дун"},
        {"icewing","Бункер Ледяного Крыла","icewing","ледяного крыла"}, {"stoneB","Бункер Каменного Очага","stonehearth bunker","бункер каменного","бункера каменного"},
        {"iceT","Башня Стылой Крови","iceblood tower","башня стылой","башню стылой","башни стылой"}, {"towerP","Смотровая башня","tower point","смотров"},
        {"frostE","Восточная башня Северного Волка","east frostwolf","frostwolf east","восточная башня","восточную башню","восточной башни"},
        {"frostW","Западная башня Северного Волка","west frostwolf","frostwolf west","западная башня","западную башню","западной башни"},
        {"mineN","Шахта Железного Рудника","iron deep","irondeep","железного рудника"}, {"mineS","Шахта Ледяных Зубов","coldtooth","ледяных зубов"},
        {"balinda","Балинда","balinda","балинд"}, {"galv","Гальвангар","galvangar","гальвангар"}, {"van","Ванндар","vanndar","ванндар"}, {"drek","Дрек'Тар","drek'thar","дрек"},
    },
    IsleOfConquest = {
        {"quarry","Каменоломня","quarry","каменолом"}, {"refinery","Нефтеперерабатывающий завод","refinery","нефте"},
        {"docks","Доки","docks","доки","доков"}, {"hangar","Ангар","hangar","ангар"}, {"workshop","Мастерская","workshop","мастерск"},
        {"aKeep","Крепость Альянса","alliance keep","крепость альянса","крепости альянса"}, {"hKeep","Крепость Орды","horde keep","крепость орды","крепости орды"},
        {"aEast","Восточные ворота Альянса","east gate of the alliance","alliance east gate","восточные ворота альянса"},
        {"aWest","Западные ворота Альянса","west gate of the alliance","alliance west gate","западные ворота альянса"},
        {"aFront","Передние ворота Альянса","north gate of the alliance","alliance north gate","front gate of the alliance","alliance front gate","северные ворота альянса","передние ворота альянса"},
        {"hEast","Восточные ворота Орды","east gate of the horde","horde east gate","восточные ворота орды"},
        {"hWest","Западные ворота Орды","west gate of the horde","horde west gate","западные ворота орды"},
        {"hSouth","Передние ворота Орды","south gate of the horde","horde south gate","front gate of the horde","horde front gate","южные ворота орды","передние ворота орды"},
        {"aBoss","Халфорд Змеевержец","halford","халфорд"}, {"hBoss","Повелитель Агмар","agmar","агмар"},
    },
    WarsongGulch = {{"aFlag","Флаг Альянса","alliance flag","флаг альянса"},{"hFlag","Флаг Орды","horde flag","флаг орды"}},
    StrandOfTheAncients = {
        {"green","Ворота Зеленого Изумруда","green emerald","зеленого изумруда","зелёного изумруда"}, {"blue","Ворота Синего Сапфира","blue sapphire","синего сапфира"},
        {"red","Ворота Красного Солнца","red sun","красного солнца"}, {"purple","Ворота Лилового Аметиста","purple amethyst","лилового аметиста"},
        {"yellow","Ворота Желтой Луны","yellow moon","желтой луны","жёлтой луны"}, {"ancient","Ворота Древних","ancient gate","ворота древних","ворот древних"},
        {"eastGY","Восточное кладбище","east graveyard","восточное кладбище","восточного кладбища"}, {"westGY","Западное кладбище","west graveyard","западное кладбище","западного кладбища"},
        {"southGY","Южное кладбище","south graveyard","южное кладбище","южного кладбища"}, {"relic","Реликвия титанов","relic","реликви"},
    },
}
local function findObjective(text)
    text=strlower(text)
    local best, length
    for _, def in ipairs(catalog[currentMap] or {}) do
        for i=3,#def do
            if strfind(text,def[i],1,true) and (not length or #def[i]>length) then best,length=def,#def[i] end
        end
    end
    return best
end
local function initializeObjectives()
    objectives={}
    for _, def in ipairs(catalog[currentMap] or {}) do objectives[def[1]]={label=def[2],state="UNKNOWN",faction="neutral"} end
end
local stateLabels={UNKNOWN="нет данных",NEUTRAL="нейтральная",CONTROLLED="контроль",ASSAULT="захват",DESTROYED="разрушено",DAMAGED="повреждено",INTACT="целы",CARRIED="несут",DROPPED="на земле",BASE="на базе",RESPAWN="возврат",TAKEN="взята"}
renderObjectives=function()
    if (not db.showObjectives and not layoutMode) or (not inBG and not layoutMode) then if objectivePanel then objectivePanel:Hide() end; return end
    local defs=catalog[currentMap] or {}
    if #defs==0 then if objectivePanel then objectivePanel:Hide() end; return end
    if not objectivePanel then objectivePanel=CreateFrame("Frame",nil,UIParent); objectivePanel:SetFrameStrata("HIGH") end
    objectivePanel:SetScale(db.panelScale or 1)
    local visible=0
    for _, bar in ipairs(bars) do if bar:IsShown() then visible=visible+1 end end
    local host=ensureAnchor()
    local x,y=host:GetCenter()
    local counts={alliance=0,horde=0,neutral=0}
    for _,def in ipairs(defs) do local o=objectives[def[1]]; local side=o and o.faction or "neutral"; counts[side]=(counts[side] or 0)+1 end
    local teamRows=math.max(counts.alliance,counts.horde)
    local panelRows=teamRows+math.ceil(counts.neutral/2)+(counts.neutral>0 and 1 or 0)
    local required=math.ceil(visible/2)*28+panelRows*26+70
    if x and y and UIParent:GetHeight()>required+20 then
        local left=math.max(10,math.min(UIParent:GetWidth()-630,x-306))
        local top=math.max(required+10,math.min(UIParent:GetHeight()-10,y+12.5))
        if math.abs(left-(x-306))>1 or math.abs(top-(y+12.5))>1 then host:ClearAllPoints(); host:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",left,top) end
    end
    objectivePanel:ClearAllPoints(); objectivePanel:SetPoint("TOPLEFT",host,"BOTTOMLEFT",0,-8-math.ceil(visible/2)*28)
    objectivePanel:SetSize(612,panelRows*26+26)
    if not objectivePanel.headers then
        objectivePanel.headers={}
        for i,label in ipairs({"Альянс","Орда","Нейтральные / нет данных"}) do
            local title=objectivePanel:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            title:SetText(label); title:SetWidth(i==3 and 596 or 284); title:SetJustifyH("LEFT")
            objectivePanel.headers[i]=title
        end
    end
    local headings=objectivePanel.headers
    local hasVictory=false
    for _,bar in ipairs(bars) do if bar:IsShown() and bar.kind=="victory" then hasVictory=true end end
    local headerHeight=hasVictory and 0 or 26
    for i=1,2 do headings[i]:ClearAllPoints(); headings[i]:SetPoint("TOPLEFT",(i-1)*312+8,0); if hasVictory then headings[i]:Hide() else headings[i]:Show() end end
    headings[3]:ClearAllPoints(); headings[3]:SetPoint("TOPLEFT",8,-headerHeight-teamRows*26-4)
    if counts.neutral>0 then headings[3]:Show() else headings[3]:Hide() end
    local positions={alliance=0,horde=0,neutral=0}
    for i,def in ipairs(defs) do
        local row=objectiveRows[i]
        if not row then
            row=CreateFrame("Frame",nil,objectivePanel); row:SetSize(300,24)
            row:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"}); row:SetBackdropColor(0.02,0.02,0.02,0.85)
            row.text=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); row.text:SetPoint("LEFT",8,0); row.text:SetWidth(190); row.text:SetWordWrap(false); row.text:SetJustifyH("LEFT")
            row.status=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); row.status:SetPoint("RIGHT",-4,0); row.status:SetWidth(98); row.status:SetJustifyH("RIGHT"); row.status:SetWordWrap(false)
            row:EnableMouse(true)
            row:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_TOP"); GameTooltip:AddLine(self.fullText or "",1,1,1,true); GameTooltip:Show() end)
            row:SetScript("OnLeave",function() GameTooltip:Hide() end)
            objectiveRows[i]=row
        end
        local o=objectives[def[1]] or {state="UNKNOWN",faction="neutral"}
        local c=FACTION[o.faction] or FACTION.neutral
        row:SetBackdropColor(c.r*0.65,c.g*0.65,c.b*0.65,0.90)
        row:ClearAllPoints(); local side=o.faction or "neutral"
        local index=positions[side] or 0; positions[side]=index+1
        local column=side=="horde" and 1 or 0
        local rowIndex=index
        if side=="neutral" then column=index%2; rowIndex=teamRows+1+math.floor(index/2) end
        row:SetPoint("TOPLEFT",column*312,-headerHeight-rowIndex*26)
        local suffix=stateLabels[o.state] or "нет данных"
        if matchFinished() then
            suffix="матч завершён"
        elseif o.state=="ASSAULT" and o.deadline and db.showCapture then
            local remain=math.ceil(o.deadline-GetTime())
            suffix=remain>0 and ("захват "..secondsText(remain)) or "проверка…"
        end
        local flagRow=currentMap=="WarsongGulch" or (currentMap=="EyeOfTheStorm" and def[1]=="flag")
        row.text:SetWidth(flagRow and 100 or 160)
        row.status:SetWidth(flagRow and 180 or 120)
        if not matchFinished() and flagRow and o.state=="CARRIED" then suffix="несёт: "..(o.carrier or "нет данных") end
        local factionLabel=o.faction=="alliance" and "Альянс" or o.faction=="horde" and "Орда" or nil
        row.fullText=def[2].." — "..(factionLabel and factionLabel..": " or "")..suffix..(not flagRow and o.carrier and (" ("..o.carrier..")") or "")
        if row.text:GetText()~=def[2] then row.text:SetText(def[2]) end
        if row.status:GetText()~=suffix then row.status:SetText(suffix) end
        row.status:SetTextColor(o.faction=="neutral" and 0.8 or 1,o.faction=="horde" and 0.45 or 0.85,o.faction=="alliance" and 1 or 0.65)
        row:Show()
    end
    for i=#defs+1,#objectiveRows do objectiveRows[i]:Hide() end
    objectivePanel:Show()
end
local function setObjective(def,state,faction,duration,carrier)
    if not def then return end
    local old=objectives[def[1]]
    local changed=not old or old.state~=state or old.faction~=(faction or "neutral")
    if changed or old.carrier~=carrier then
        objectives[def[1]]={label=def[2],state=state,faction=faction or "neutral",carrier=carrier}
    end
    local key="objective:"..def[1]
    if duration and duration>0 and changed then objectives[def[1]].deadline=GetTime()+duration end
    if state~="ASSAULT" then objectives[def[1]].deadline=nil end

    local deadline=objectives[def[1]].deadline
    if not db.showObjectives and db.showCapture and deadline and deadline>GetTime() then
        startBar(key,def[2],faction,deadline-GetTime(),"capture")
    else stopBar(key) end
end
local function scanWorldState()
    if not active or not inBG or not currentMap or layoutMode then return end
    local now=GetTime()
    if now-lastScan<0.5 then return end
    lastScan=now

    if not (WorldMapFrame and WorldMapFrame:IsShown()) and SetMapToCurrentZone then SetMapToCurrentZone() end
    local viewed=GetMapInfo and normalizeMapName(GetMapInfo())
    if viewed~=currentMap then return end
    local info=MAPS[currentMap]
    for i=1,(GetNumMapLandmarks and GetNumMapLandmarks() or 0) do
        local name,description,icon=GetMapLandmarkInfo(i)
        local def=name and findObjective(name)
        if def then
            local kind,t=getNodeTypeByState(icon,info.types)
            local previous=objectives[def[1]]
            local details=strlower(description)
            if strfind(details,"destroy",1,true) or strfind(details,"разруш",1,true) or (currentMap=="AlteracValley" and icon==6 and (def[1]~="snow")) then
                setObjective(def,"DESTROYED")
            elseif strfind(details,"damaged",1,true) or strfind(details,"поврежд",1,true) then setObjective(def,"DAMAGED")
            elseif t then
                local state=isAssaultState(t,icon) and "ASSAULT" or icon==t.neutral and "NEUTRAL" or "CONTROLLED"
                local duration=state=="ASSAULT" and info.cap>0 and info.cap or nil
                if state=="ASSAULT" and currentMap=="AlteracValley" and def[1]=="snow" and previous and previous.state=="NEUTRAL" then duration=300 end

                if not previous or previous.state=="UNKNOWN" then duration=nil end
                setObjective(def,state,stateFaction(t,icon),duration)
            end
        end
    end
    renderObjectives()
end


local SCORE = {
    ab = {
        [0]=0, [1]=10/12, [2]=10/9, [3]=10/6, [4]=10/3, [5]=30,
        max=1600,
    },
    eots = {
        [0]=0, [1]=0.5, [2]=1, [3]=2.5, [4]=5,
        max=1600,
    },
}

scoreState = {
    ascore=0, hscore=0, atime=0, htime=0,
    abases=0, hbases=0, max=0, dirty=true,
}

local function readWorldStateText(index)
    local _, state, text, icon = GetWorldStateUIInfo(index)

    if type(text) ~= "string" then text = icon end
    if not state or state <= 0 then return "" end
    return type(text) == "string" and text or ""
end

local function parseScoreWorldStates(mode)
    if not GetWorldStateUIInfo then return end
    local baseIndex = mode == "ab" and 1 or 2





    local function parse(text)
        text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")
        local bases, score, max = strmatch(text, "Bases:%s*(%d+)%s+Resources:%s*(%d+)/(%d+)")
        if not bases then
            bases, score, max = strmatch(text, "Bases:%s*(%d+)%s+Victory Points:%s*(%d+)/(%d+)")
        end
        if not bases then
            bases, score, max = strmatch(text, "Базы:%s*(%d+)%s+Ресурсы:%s*(%d+)%s*/%s*(%d+)")
        end
        if not bases then
            bases, score, max = strmatch(text, "Базы:%s*(%d+)%s+Очки победы:%s*(%d+)%s*/%s*(%d+)")
        end
        if not bases then

            bases, score, max = strmatch(text, "^[^%d]*(%d+)[^%d]+(%d+)%s*/%s*(%d+)%s*$")
        end
        return tonumber(bases), tonumber(score), tonumber(max)
    end

    local rows = {}
    for i=1,(GetNumWorldStateUI and GetNumWorldStateUI() or baseIndex+1) do
        local text=readWorldStateText(i)
        local bases, points, maximum=parse(text)
        if bases and points and maximum then rows[#rows+1]={bases,points,maximum} end
    end

    local a,h=rows[1],rows[2]
    local abases,ascore,amax=a and a[1],a and a[2],a and a[3]
    local hbases,hscore,hmax=h and h[1],h and h[2],h and h[3]

    local totalBases = mode == "ab" and 5 or 4
    if not abases or not hbases or not ascore or not hscore or not amax or amax ~= hmax
        or #rows ~= 2 or amax <= 0 or ascore > amax or hscore > amax or abases + hbases > totalBases then
        scoreState.valid=false; stopBar("victory"); return
    end
    local fresh = not scoreState.valid or scoreState.max ~= amax
    if fresh then scoreState.dirty=true end
    scoreState.valid=true

    local max = amax or hmax or SCORE[mode].max
    local now = GetTime()
    if fresh or scoreState.ascore ~= ascore or scoreState.abases ~= abases then
        scoreState.ascore, scoreState.abases, scoreState.atime = ascore, abases, now
        scoreState.dirty = true
    end
    if fresh or scoreState.hscore ~= hscore or scoreState.hbases ~= hbases then
        scoreState.hscore, scoreState.hbases, scoreState.htime = hscore, hbases, now
        scoreState.dirty = true
    end
    scoreState.max = max
end

local function showVictoryClock(faction, seconds, demo)
    if not victoryClock then
        local f = CreateFrame("Frame", "DamageLifeBGVictoryClock", UIParent)
        victoryClock = f
        f:SetSize(190, 190); f:SetFrameStrata("HIGH")
        f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
        f:SetBackdropColor(0,0,0,0.95); f:SetBackdropBorderColor(0.22,0.23,0.25,0.9)
        f.divider=f:CreateTexture(nil,"BORDER")
        f.divider:SetTexture("Interface\\Buttons\\WHITE8X8")
        f.divider:SetPoint("TOPLEFT",8,-40); f.divider:SetPoint("TOPRIGHT",-8,-40); f.divider:SetHeight(1)
        f.divider:SetVertexColor(1,0.60,0.22,1)
        for i=1,3 do
            local glow=f:CreateTexture(nil,"BORDER")
            glow:SetTexture("Interface\\Buttons\\WHITE8X8")
            glow:SetPoint("TOPLEFT",8,-40-i); glow:SetPoint("TOPRIGHT",-8,-40-i)
            glow:SetHeight(1); glow:SetVertexColor(1,0.35,0.05,0.22/i)
        end
        f:SetPoint("BOTTOMLEFT", ensureAnchor(), "TOPLEFT", 0, 6)
        f:EnableMouse(true)
        f:SetMovable(true); f:SetClampedToScreen(true); f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart",function(self)
            if layoutMode or previewUntil>GetTime() then self.dragging=true; self:StartMoving() end
        end)
        f:SetScript("OnDragStop",function(self)
            self:StopMovingOrSizing(); self.dragging=false
            local x,y=self:GetCenter(); local scale=(db.clockScale or 1)*(db.panelScale or 1)
            if x and y then db.clockX=x-UIParent:GetWidth()/2/scale; db.clockY=y-UIParent:GetHeight()/2/scale end
        end)
        f.dial=f:CreateTexture(nil,"BORDER")
        f.dial:SetTexture("Interface\\AddOns\\DamageLife\\Textures\\BGClockDial.tga")
        f.dial:SetSize(128,128); f.dial:SetPoint("CENTER",f,"CENTER",0,-14)
        for i,label in ipairs({"120","30","60","90"}) do
            local a=(i-1)*math.pi/2
            local number=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            number:SetPoint("CENTER",f,"CENTER",math.sin(a)*44,math.cos(a)*44-14)
            number:SetText(label); number:SetTextColor(0.8,0.83,0.86)
        end
        f.needle=f:CreateTexture(nil,"OVERLAY")
        f.needle:SetTexture("Interface\\AddOns\\DamageLife\\Textures\\BGClockHand.tga")
        f.needle:SetSize(128,128); f.needle:SetPoint("CENTER",f,"CENTER",0,-14)
        f.hand={f.needle}
        f.icon=f:CreateTexture(nil,"ARTWORK"); f.icon:SetSize(96,96)


        f.icon:SetTexCoord(0.05,0.60,0.02,0.60)

        f.icon:SetPoint("CENTER",f,"CENTER",0,-14); f.icon:SetVertexColor(1,1,1,0.50)
        f.time=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        f.time:SetPoint("CENTER",0,-73); f.time:SetTextColor(1,1,1)
        f.time:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf",15,"OUTLINE")
        f.time:SetShadowColor(0,0,0,1); f.time:SetShadowOffset(1,-1)
        f.label=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        f.label:SetPoint("TOP",0,-7); f.label:SetWidth(174); f.label:SetHeight(30)
        f.label:SetJustifyH("CENTER"); f.label:SetWordWrap(true)
        f.caption=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        f.caption:SetPoint("BOTTOM",0,4); f.caption:SetTextColor(0.65,0.65,0.65)
        f:SetScript("OnEnter",function(self)
            GameTooltip:SetOwner(self,"ANCHOR_TOP")
            GameTooltip:SetText("Время до победы — прогноз")
            GameTooltip:AddLine("Цвет и эмблема — команда с меньшим временем до лимита очков при текущих точках. Шкала 2 часа, не таймер принудительного окончания БГ.",1,1,1,true)
            GameTooltip:AddLine("В Оке будущие сдачи флагов не предсказываются. При равенстве или неполных данных эмблема и стрелка скрыты.",1,0.82,0,true)
            GameTooltip:Show()
        end)
        f:SetScript("OnLeave",function() GameTooltip:Hide() end)
        f:SetScript("OnUpdate",function(self,elapsed)
            if not self.deadline then return end
            self.motionElapsed=(self.motionElapsed or 0)+elapsed
            if self.motionElapsed<1/30 then return end
            elapsed=self.motionElapsed; self.motionElapsed=0
            local remaining=math.max(0,self.deadline-GetTime())
            local target=math.min(remaining,7200)/7200*2*math.pi
            self.angle=self.angle+(target-self.angle)*(1-math.exp(-elapsed*7))
            local c,s=math.cos(self.angle)*0.5,math.sin(self.angle)*0.5
            self.needle:SetTexCoord(0.5-c-s,0.5+s-c, 0.5-c+s,0.5+s+c,
                0.5+c-s,0.5-s-c, 0.5+c+s,0.5-s+c)
            local sec=math.ceil(remaining)
            if self.lastSecond~=sec then
                self.lastSecond=sec; self.time:SetText("~"..secondsText(sec))
            end
        end)
    end
    local f= victoryClock
    local mapNames={ArathiBasin="Низина Арати",EyeOfTheStorm="Око Бури",WarsongGulch="Ущелье Песни Войны",StrandOfTheAncients="Берег Древних",AlteracValley="Альтеракская долина",IsleOfConquest="Остров Завоевания"}
    f.label:SetText("Таймер БГ — "..(mapNames[currentMap] or (demo and "Предпросмотр" or "нет данных")))
    f.caption:SetText(demo and "Пример / шкала 2 ч" or "Прогноз / шкала 2 ч")
    f:SetScale((db.clockScale or 1)*(db.panelScale or 1))
    if not f.dragging then
        f:ClearAllPoints()
        if db.clockX and db.clockY then f:SetPoint("CENTER",UIParent,"CENTER",db.clockX,db.clockY)
        else f:SetPoint("BOTTOMLEFT",ensureAnchor(),"TOPLEFT",0,6) end
    end
    local winner=not demo and GetBattlefieldWinner and GetBattlefieldWinner()
    if not demo and winner~=0 and winner~=1 and scoreState.valid then
        if scoreState.ascore>=scoreState.max then winner=1 elseif scoreState.hscore>=scoreState.max then winner=0 end
    end
    if winner==0 or winner==1 then
        f.deadline=nil;f.icon:Hide();for _,dot in ipairs(f.hand) do dot:Hide() end
        f.time:SetText(winner==1 and "Победа Альянса" or "Победа Орды")
        f.caption:SetText("Матч завершён");f:Show();return
    end
    local valid=faction and type(seconds)=="number"
    f.deadline=valid and GetTime()+seconds or nil
    f.lastSecond=nil
    if valid then
        local c=FACTION[faction]
        f.icon:SetTexture("Interface\\TargetingFrame\\UI-PVP-"..(faction=="alliance" and "Alliance" or "Horde")); f.icon:Show()
        if not f:IsShown() or not f.angle then f.angle=math.min(seconds,7200)/7200*2*math.pi end
        for _,dot in ipairs(f.hand) do dot:SetVertexColor(math.min(1,c.r+0.18),math.min(1,c.g+0.18),math.min(1,c.b+0.18),1); dot:Show() end
        f.time:SetText("~"..secondsText(seconds))
    else
        f.icon:Hide(); for _,dot in ipairs(f.hand) do dot:Hide() end
        f.time:SetText(seconds=="tie" and "Равенство" or "Ожидаем данные")
        if currentMap and currentMap~="ArathiBasin" and currentMap~="EyeOfTheStorm" then
            f.time:SetText("Нет прогноза")
            f.caption:SetText("БГ без ресурсного прогноза")
        end
    end
    f:Show()
end

local function estimateVictory(mode)
    stopBar("victory")
    if not db.showVictory then
        if victoryClock then victoryClock:Hide() end
        stopBar("victory_alliance"); stopBar("victory_horde"); return
    end
    local rates = SCORE[mode]
    if not rates then return end
    local now = GetTime()
    local forecasts = {}
    for _, team in ipairs({{"alliance", "Альянс", "a"}, {"horde", "Орда", "h"}}) do
        local faction, name, prefix = team[1], team[2], team[3]
        local score, bases = scoreState[prefix.."score"], scoreState[prefix.."bases"]
        local label
        if not scoreState.valid then
            label = name .. " / ожидаем счёт"
        elseif scoreState.ascore >= scoreState.max or scoreState.hscore >= scoreState.max then
            label = name .. (score >= scoreState.max and " — лимит достигнут" or " — матч завершён")
        elseif bases == 0 then
            forecasts[faction] = math.huge
            label = name .. " — нет притока очков"
        else
            local interval = mode == "ab" and ({[1]=12,[2]=9,[3]=6,[4]=3,[5]=1})[bases] or 2
            local age = now - scoreState[prefix.."time"]
            if age > interval * 3 + 3 then
                label = name .. " / ожидаем счёт"
            else


                local seconds = math.max(1, math.ceil((scoreState.max-score) / rates[bases]
                    - math.min(math.max(0, age), interval)))
                forecasts[faction] = seconds
                label = format("%s ~%s / точек: %d", name, secondsText(seconds), bases)
            end
        end
        startStaticBar("victory_"..faction, label, faction, "victory")
        local bar = getBar("victory_"..faction)
        if bar then
            bar:EnableMouse(true)
            bar:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_TOP")
                GameTooltip:SetText("Прогноз до лимита очков")
                GameTooltip:AddLine("При сохранении текущих точек. Более короткое время — преимущество в гонке очков. ~ означает оценку, а не гарантию победы.", 1, 1, 1, true)
                if scoreState.valid then
                    GameTooltip:AddLine(format("Альянс: %d/%d; Орда: %d/%d", scoreState.ascore, scoreState.max, scoreState.hscore, scoreState.max), 1, 1, 1, true)
                end
                if mode == "eots" then GameTooltip:AddLine("Будущие сдачи флага не предсказываются. После сдачи прогноз обновляется по счёту.", 1, 0.82, 0, true) end
                GameTooltip:Show()
            end)
            bar:SetScript("OnLeave", function() GameTooltip:Hide() end)
        end
    end
    local a,h=forecasts.alliance,forecasts.horde
    if a and h and a~=h and math.abs(a-h)>2 then
        showVictoryClock(a<h and "alliance" or "horde", math.min(a,h))
    else
        showVictoryClock(nil, a and h and a<math.huge and math.abs(a-h)<=2 and "tie" or nil)
    end
    scoreState.dirty = false
end


local wsgCaps = { alliance=0, horde=0 }

local function resetScore()
    scoreState.valid=false
    scoreState.ascore, scoreState.hscore = 0,0
    scoreState.abases, scoreState.hbases = 0,0
    scoreState.atime, scoreState.htime = GetTime(), GetTime()
    scoreState.max, scoreState.dirty = 0,true
    wsgCaps.alliance, wsgCaps.horde = 0,0
end

local function flagCarrierName(message)
    local clean=message:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("|H.-|h(.-)|h","%1")
    local lower=strlower(clean)
    local patterns={
        "picked up by ()(%S+)()", "^()(%S+)() has taken the flag",
        "^()(%S+)() picked up the", "^()(%S+)() несёт флаг", "^()(%S+)() несет флаг",
        "^()(%S+)() поднял", "^()(%S+)() подобрал", "^()(%S+)() взял флаг",
        "флаг.- несёт ()(%S+)()", "флаг.- несет ()(%S+)()",
        "флаг.-поднят игроком ()(%S+)()", "флаг.-подобран игроком ()(%S+)()",
        "флаг.-у игрока ()(%S+)()", "игрок ()(%S+)() поднял", "игрок ()(%S+)() подобрал",
    }
    for _,pattern in ipairs(patterns) do
        local first,_,last=lower:match(pattern)
        if first and last then
            local name=clean:sub(first,last-1):gsub("[!.,:;]+$","")
            if name~="" then return name end
        end
    end
end
DL.ParseFlagCarrier=flagCarrierName
function DL:IsFlagCarrier(name)
    if not inBG or layoutMode or (currentMap~="WarsongGulch" and currentMap~="EyeOfTheStorm") then return false end
    for _,o in pairs(objectives) do if o.state=="CARRIED" and o.carrier==name then return true end end
    return false
end

local function handleGenericBGMessage(msg, channel)
    if not active or not inBG or layoutMode or type(msg)~="string" then return end
    local text=strlower(msg)
    local carrier=flagCarrierName(msg)
    if currentMap=="WarsongGulch" and (text:find("flags are now placed",1,true) or text:find("флаги возвращены",1,true)) then
        for _,flag in ipairs(catalog.WarsongGulch) do setObjective(flag,"BASE"); stopBar("flag:"..flag[1]) end
        renderObjectives(); return
    end
    if currentMap=="StrandOfTheAncients" and (text:find("round 2",1,true) or text:find("второй раунд",1,true)) then
        initializeObjectives(); hideAll(); renderObjectives(); return
    end
    local faction=channel=="CHAT_MSG_BG_SYSTEM_ALLIANCE" and "alliance" or channel=="CHAT_MSG_BG_SYSTEM_HORDE" and "horde" or nil
    if not faction then
        if text:find("alliance",1,true) or text:find("альянс",1,true) then faction="alliance"
        elseif text:find("horde",1,true) or text:find("орда",1,true) then faction="horde" end
    end
    local def=findObjective(text)
    if not def then return end
    local dropped=text:find("dropped",1,true) or text:find("урон",1,true) or text:find("брошен",1,true)
    local returned=text:find("returned",1,true) or text:find("возвращ",1,true) or text:find("placed at",1,true)
    local taken=carrier or text:find("picked up",1,true) or text:find("has taken the flag",1,true) or text:find("подня",1,true) or text:find("несет",1,true) or text:find("несёт",1,true)
    local captured=text:find("captured",1,true) or text:find("захвачен",1,true) or text:find("захватил",1,true) or text:find("захватили",1,true) or text:find("has taken",1,true)
    local assault=text:find("assault",1,true) or text:find("атак",1,true) or text:find("штурм",1,true)
    local defended=text:find("defended",1,true) or text:find("защитил",1,true) or text:find("защищен",1,true) or text:find("защищён",1,true)
    local destroyed=text:find("destroy",1,true) or text:find("разруш",1,true) or text:find("killed",1,true) or text:find("убит",1,true) or text:find("dead",1,true)
    local damaged=text:find("damaged",1,true) or text:find("поврежд",1,true) or text:find("under attack",1,true)
    if currentMap=="WarsongGulch" or (currentMap=="EyeOfTheStorm" and def[1]=="flag") then
        if not db.showTactical then return end
        local key="flag:"..def[1]
        if dropped then
            setObjective(def,"DROPPED",faction)
            startBar(key,def[2]..": возврат",faction,currentMap=="WarsongGulch" and 10 or 8,"tactical")
        elseif returned then setObjective(def,"BASE"); stopBar(key)
        elseif taken then
            setObjective(def,"CARRIED",faction,nil,carrier); stopBar(key)
        elseif captured then
            if currentMap=="WarsongGulch" then
                for _,flag in ipairs(catalog.WarsongGulch) do setObjective(flag,"RESPAWN"); stopBar("flag:"..flag[1]) end
            else setObjective(def,"RESPAWN") end
            startBar(key,"Появление флага",faction,currentMap=="WarsongGulch" and 23 or 8,"tactical")
        end
    elseif destroyed then setObjective(def,"DESTROYED",faction)
    elseif damaged and (currentMap=="StrandOfTheAncients" or (currentMap=="IsleOfConquest" and (def[1]=="aEast" or def[1]=="aWest" or def[1]=="aFront" or def[1]=="hEast" or def[1]=="hWest" or def[1]=="hSouth"))) then setObjective(def,"DAMAGED",faction)
    elseif captured or defended then setObjective(def,def[1]=="relic" and "TAKEN" or "CONTROLLED",faction)
    elseif assault then
        local old=objectives[def[1]]
        local duration=MAPS[currentMap].cap
        if currentMap=="IsleOfConquest" and def[1]~="quarry" and def[1]~="refinery" and def[1]~="docks" and def[1]~="hangar" and def[1]~="workshop" and def[1]~="aKeep" and def[1]~="hKeep" then duration=0 end
        if currentMap=="AlteracValley" and (def[1]=="balinda" or def[1]=="galv" or def[1]=="van" or def[1]=="drek" or def[1]=="mineN" or def[1]=="mineS") then duration=0 end
        if currentMap=="AlteracValley" and def[1]=="snow" and old and old.state=="NEUTRAL" then duration=300 end
        setObjective(def,"ASSAULT",faction,duration>0 and duration or nil)
    end
    renderObjectives()
end

local function reset()
    hideAll()
    if objectivePanel then objectivePanel:Hide() end
    objectives={}
    previewUntil = 0
    nodes = {}
    currentMap = nil
    inBG = false
    resetScore()
end

local function enter()
    ensureDB()
    local previousMap, previousBG = currentMap, inBG
    inBG = isPvP()
    currentMap = inBG and getMap() or nil
    if inBG and not currentMap and GetBattlefieldStatus then
        for i = 1, 3 do
            local status, mapName = GetBattlefieldStatus(i)
            if status == "active" or status == "confirm" then
                currentMap = normalizeMapName(mapName)
                if currentMap then break end
            end
        end
    end
    if inBG and previousBG and currentMap == previousMap then
        if db.showVictory and (not victoryClock or not victoryClock:IsShown()) then showVictoryClock(nil,nil) end
        return
    end
    hideAll()
    if objectivePanel then objectivePanel:Hide() end
    objectives={}
    previewUntil = 0
    nodes = {}
    lastScan = 0
    lastWorldStateUpdate = 0
    lastTacticalUpdate = 0
    resetScore()

    if inBG and db.showVictory then showVictoryClock(nil,nil) end
    if not inBG or not MAPS[currentMap] then
        if anchor then anchor:Hide() end
        return
    end

    if db.showAnchor then ensureAnchor():Show()
    elseif anchor then anchor:Hide() end
    initializeObjectives()
    scanWorldState()
    renderObjectives()
end

function DL:IsEnabled()
    ensureDB()
    return db.enabled ~= false
end

function DL:RefreshProfile()
    ensureDB()
    self:SetEnabled(db.enabled)
    self:SetAnchorShown(db.showAnchor)
    self:SetCaptureShown(db.showCapture)
    self:SetVictoryShown(db.showVictory)
    self:SetTacticalShown(db.showTactical)
    self:SetClockScale(db.clockScale)
    self:SetPanelScale(db.panelScale)
    if anchor then anchor:ClearAllPoints(); anchor:SetPoint("CENTER",UIParent,"CENTER",db.x,db.y) end
    renderObjectives()
end

function DL:SetEnabled(value)
    ensureDB()
    db.enabled = value and true or false
    active = db.enabled
    if active then enter()
    else reset(); if anchor then anchor:Hide() end end
end

function DL:IsAnchorShown()
    ensureDB()
    return db.showAnchor == true
end

function DL:SetAnchorShown(value)
    ensureDB()
    db.showAnchor = value and true or false
    if db.showAnchor and db.enabled and inBG then ensureAnchor():Show()
    elseif anchor then anchor:Hide() end
end

function DL:SetCaptureShown(value)
    ensureDB()
    db.showCapture = value and true or false
    if not db.showCapture then
        for _, bar in ipairs(bars) do
            if bar.kind == "capture" then bar:Hide(); bar.key=nil; bar.nodeName=nil; bar.kind=nil end
        end
        layoutBars()
    end
end

function DL:IsCaptureShown()
    ensureDB(); return db.showCapture ~= false
end

function DL:SetVictoryShown(value)
    ensureDB()
    db.showVictory = value and true or false
    if not db.showVictory then stopBar("victory"); stopBar("victory_alliance"); stopBar("victory_horde") end
    if not db.showVictory and victoryClock then victoryClock:Hide() end
    if db.showVictory and active and inBG then showVictoryClock(nil,nil) end
end

function DL:IsVictoryShown()
    ensureDB(); return db.showVictory ~= false
end

function DL:SetClockScale(value)
    ensureDB()
    db.clockScale=math.max(0.6,math.min(1.8,tonumber(value) or 1))
    if victoryClock then victoryClock:SetScale(db.clockScale*(db.panelScale or 1)) end
end
function DL:SetPanelScale(value)
    ensureDB()
    db.panelScale=math.max(0.5,math.min(1.5,tonumber(value) or 1))
    if anchor then anchor:SetScale(db.panelScale) end
    if objectivePanel then objectivePanel:SetScale(db.panelScale) end
    for _,bar in ipairs(bars) do bar:SetScale(db.panelScale) end
    if victoryClock then victoryClock:SetScale(db.clockScale*db.panelScale) end
end
function DL:GetPanelScale() ensureDB(); return db.panelScale end
function DL:GetClockScale()
    ensureDB(); return db.clockScale
end

function DL:SetTacticalShown(value)
    ensureDB()
    db.showTactical = value and true or false
    if not db.showTactical then
        for _, bar in ipairs(bars) do
            if bar.kind == "tactical" then bar:Hide(); bar.key=nil; bar.nodeName=nil; bar.kind=nil end
        end
        layoutBars()
    end
end

function DL:IsTacticalShown()
    ensureDB(); return db.showTactical ~= false
end

function DL:Test(faction)
    ensureDB()
    if not db.enabled then return end
    active = true
    previewUntil = GetTime() + 60
    startBar("test", "Тест точки", faction == "horde" and "horde" or "alliance", 60, "capture")
    if not inBG and db.showVictory then showVictoryClock(faction=="horde" and "horde" or "alliance",3600,true) end
end

function DL:GetDiagnostics()
    local total,seen=0,0
    for _,o in pairs(objectives) do total=total+1; if o.state~="UNKNOWN" then seen=seen+1 end end
    return "БГ: "..tostring(currentMap or "вне БГ").."; объектов: "..seen.."/"..total..". Статусы основаны на наблюдениях."
end
function DL:GetObjectives() return objectives end
function DL:SetObjectivesShown(value)
    ensureDB(); db.showObjectives=value and true or false
    for _,def in ipairs(catalog[currentMap] or {}) do
        local o=objectives[def[1]]
        if o then setObjective(def,o.state,o.faction,nil,o.carrier) end
    end
    renderObjectives()
end
function DL:SetLayoutPreview(value, map)
    ensureDB()
    if value then
        if not self.layoutSaved then self.layoutSaved={map=currentMap,objects=objectives} end
        layoutMode=true; currentMap=map or "ArathiBasin"; initializeObjectives()
        local host=ensureAnchor(); host:Show()
        showVictoryClock("alliance",3600,true)
        renderObjectives()
    else
        layoutMode=false
        if victoryClock then victoryClock:StopMovingOrSizing(); victoryClock.dragging=false; victoryClock:Hide() end
        if self.layoutSaved then currentMap=self.layoutSaved.map; objectives=self.layoutSaved.objects; self.layoutSaved=nil end
        if anchor then anchor:StopMovingOrSizing(); if inBG and db.showAnchor then anchor:Show() else anchor:Hide() end end
        renderObjectives()
    end
end
function DL:ResetPosition()
    ensureDB(); db.x,db.y=0,-180
    db.clockX,db.clockY=nil,nil
    if victoryClock then victoryClock:ClearAllPoints(); victoryClock:SetPoint("BOTTOMLEFT",ensureAnchor(),"TOPLEFT",0,6) end
    if anchor then anchor:ClearAllPoints(); anchor:SetPoint("CENTER",UIParent,"CENTER",0,-180) end
end
DL.supportedMaps={"ArathiBasin","EyeOfTheStorm","AlteracValley","IsleOfConquest","WarsongGulch","StrandOfTheAncients"}


if DamageLifeCombatEngine then
    DamageLifeCombatEngine:RegisterSubscriber("BGObjectiveDeaths",function(event)
        if not active or not inBG or layoutMode or event.type~="UNIT_DIED" then return end
        local def=event.destName and findObjective(event.destName)
        if not def then return end
        local key=def[1]
        if key=="balinda" or key=="galv" or key=="van" or key=="drek" or key=="aBoss" or key=="hBoss" then
            setObjective(def,"DESTROYED"); renderObjectives()
        end
    end,80)
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_ENTERING_BATTLEGROUND")
eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
eventFrame:RegisterEvent("BATTLEFIELD_STATUS")
eventFrame:RegisterEvent("WORLD_MAP_UPDATE")
eventFrame:RegisterEvent("UPDATE_WORLD_STATES")
eventFrame:RegisterEvent("CHAT_MSG_BG_SYSTEM_ALLIANCE")
eventFrame:RegisterEvent("CHAT_MSG_BG_SYSTEM_HORDE")
eventFrame:RegisterEvent("CHAT_MSG_BG_SYSTEM_NEUTRAL")

eventFrame:SetScript("OnEvent", function(_, event, ...)
    ensureDB()
    if event == "PLAYER_LOGIN" then
        active = db.enabled ~= false
        if active then enter() end
    elseif event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_ENTERING_BATTLEGROUND"
        or event == "ZONE_CHANGED_NEW_AREA" or event == "BATTLEFIELD_STATUS" then
        if db.enabled ~= false then
            active = true
            enter()
        else
            active = false
            reset()
        end
    elseif event == "WORLD_MAP_UPDATE" then
        scanWorldState()
    elseif event == "UPDATE_WORLD_STATES" then
        if active and inBG and (GetTime()-lastWorldStateUpdate) >= 0.25 then
            lastWorldStateUpdate = GetTime()
            if currentMap == "ArathiBasin" then parseScoreWorldStates("ab")
            elseif currentMap == "EyeOfTheStorm" then parseScoreWorldStates("eots") end
            if currentMap == "ArathiBasin" then estimateVictory("ab")
            elseif currentMap == "EyeOfTheStorm" then estimateVictory("eots") end
        end
    elseif event == "CHAT_MSG_BG_SYSTEM_ALLIANCE" or event == "CHAT_MSG_BG_SYSTEM_HORDE"
        or event == "CHAT_MSG_BG_SYSTEM_NEUTRAL" then
        handleGenericBGMessage(select(1,...), event)
    end
end)

eventFrame:SetScript("OnUpdate", function(_, elapsed)
    if not active then return end
    if layoutMode then return end
    DL.updateElapsed=(DL.updateElapsed or 0)+elapsed
    if DL.updateElapsed<0.1 then return end
    DL.updateElapsed=0
    if previewUntil > 0 and not inBG then
        updateBars()
        if GetTime() >= previewUntil then
            previewUntil = 0
            if victoryClock then victoryClock:Hide() end
            if anchor then anchor:Hide() end
        end
    end
    if inBG and not currentMap and GetTime()-lastScan >= 1 then
        lastScan=GetTime()


        currentMap = getMap()
        if not currentMap and GetBattlefieldStatus then
            for i = 1, 3 do
                local status, mapName = GetBattlefieldStatus(i)
                if status == "active" or status == "confirm" then
                    currentMap = normalizeMapName(mapName)
                    if currentMap then break end
                end
            end
        end
        if currentMap then
            initializeObjectives()
            if db.showAnchor then ensureAnchor():Show() end
            scanWorldState()
        end
    end
    if inBG then
        scanWorldState()
        local now = GetTime()
        if now-lastWorldStateUpdate >= 1.0 then
            lastWorldStateUpdate = now
            if currentMap == "ArathiBasin" then
                parseScoreWorldStates("ab"); estimateVictory("ab")
            elseif currentMap == "EyeOfTheStorm" then
                parseScoreWorldStates("eots"); estimateVictory("eots")
            elseif db.showVictory then
                showVictoryClock(nil,nil)
            end
        end
        updateBars()
    end
end)

ensureDB()
active = db.enabled ~= false
