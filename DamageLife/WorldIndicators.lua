
DamageLifeWorldIndicators = {}
local W = DamageLifeWorldIndicators
local peers, allies, evidence, plates, mapFrames = {}, {}, {}, {}, {}
local PREFIX, TTL = "DLWorld1", 65
local labels = {HELP="HELP!", DEFEND="DEFEND", ONMYWAY="ON MY WAY"}
local lastHello, lastSignal, nextRoster, elapsed = -100, -100, 0, 0
local pendingHello
local function config()
    DamageLifeDB=DamageLifeDB or {}
    local c=DamageLifeDB.worldIndicators or {}; DamageLifeDB.worldIndicators=c
    if c.healers==nil then c.healers=true end
    if c.map==nil then c.map=true end

    if not c.compactMarkerDefaults then
        for _,key in ipairs({"plusSize","friendlySize","enemySize","previousPlusSize"}) do
            if c[key]==36 then c[key]=28 end
        end
        if c.healerOffset==18 then c.healerOffset=10 end
        c.compactMarkerDefaults=true
    end
    c.plusSize=math.max(16,math.min(80,tonumber(c.plusSize) or 28))
    if c.previousPlusSize and c.previousPlusSize~=c.plusSize then c.friendlySize=c.plusSize;c.enemySize=c.plusSize end
    c.previousPlusSize=c.plusSize
    c.friendlySize=math.max(16,math.min(80,tonumber(c.friendlySize) or c.plusSize))
    c.enemySize=math.max(16,math.min(80,tonumber(c.enemySize) or c.plusSize))
    c.healerOffset=math.max(8,math.min(60,tonumber(c.healerOffset) or 10))
    c.memberScale=math.max(50,math.min(250,tonumber(c.memberScale) or 100))
    c.allyScale=math.max(50,math.min(250,tonumber(c.allyScale) or 100))
    c.healThreshold=math.max(10,math.min(300,tonumber(c.healThreshold) or 50))
    if c.healByAmount==nil then c.healByAmount=true end
    return c
end
W.Config=config
local function inBG() return select(2,IsInInstance())=="pvp" end
local function enabled() return not DamageLifeDB or DamageLifeDB.enabled~=false end
local function fullName(unit)
    local name,realm=UnitName(unit)
    if not name then return nil end
    return realm and realm~="" and name.."-"..realm or name
end
local function normalize(name)
    if type(name)~="string" then return nil end
    local base,realm=name:match("^([^%-]+)%-(.+)$")
    if realm and GetRealmName and realm:gsub("%s","")==GetRealmName():gsub("%s","") then return base end
    return name
end
local function roster()
    allies={}
    local function add(name,class)
        name=normalize(name); if name then allies[name]=class or true end
    end
    add(fullName("player"),select(2,UnitClass("player")))
    local raid=GetNumRaidMembers and GetNumRaidMembers() or 0
    for i=1,(raid>0 and raid or (GetNumPartyMembers and GetNumPartyMembers() or 0)) do
        local unit=(raid>0 and "raid" or "party")..i
        add(fullName(unit),select(2,UnitClass(unit)))
    end
    for i=1,(GetNumBattlefieldPositions and GetNumBattlefieldPositions() or 0) do
        local _,_,name=GetBattlefieldPosition(i)
        name=normalize(name); if name and not allies[name] then add(name) end
    end
    for name in pairs(peers) do if not allies[name] then peers[name]=nil end end
end
local function resolve(name, collection)
    name=normalize(name); if not name then return end
    if collection[name] then return name end
    local short,found=name:match("^[^%-]+")
    for key in pairs(collection) do
        if key:match("^[^%-]+")==short then
            if found then return nil end
            found=key
        end
    end
    return found
end
local function channel()
    if inBG() then return "BATTLEGROUND" end
end
function W:Receive(prefix,message,distribution,sender)
    if prefix~=PREFIX or not enabled() or not config().map or not inBG() or distribution~=channel() then return false end
    if type(message)~="string" or #message>64 then return false end
    local version,kind,class=message:match("^(%d+)|([A-Z]+)|([A-Z]+)$")
    if version~="1" or (kind~="HELLO" and not labels[kind]) or not RAID_CLASS_COLORS[class] then return false end
    local name=resolve(sender,allies); if not name then return false end
    if type(allies[name])=="string" and allies[name]~=class then return false end
    local now=GetTime(); local peer=peers[name]
    if not peer then peer={}; peers[name]=peer; pendingHello=now+1 end
    peer.seen=now; peer.class=class
    if kind~="HELLO" then
        if peer.signalAt and now-peer.signalAt<10 then return false end
        peer.signalAt=now; peer.untilTime=now+5; peer.signal=kind
    end
    return true
end
local function send(kind)
    if not enabled() or not config().map or not channel() or not SendAddonMessage then return false end
    local class=select(2,UnitClass("player")); if not class or not RAID_CLASS_COLORS[class] then return false end
    local message="1|"..kind.."|"..class
    SendAddonMessage(PREFIX,message,channel())
    W:Receive(PREFIX,message,channel(),fullName("player"))
    return true
end
function W:Signal(kind)
    if not labels[kind] then return false end
    if GetTime()-lastSignal<10 then return false end
    if send(kind) then
        lastSignal=GetTime()
        if DamageLifeTeam then DamageLifeTeam:Request(kind) end
        return true
    end
    return false
end
function W:Peer(name)
    local key=resolve(name,peers); local peer=key and peers[key]
    if peer and GetTime()-peer.seen<=TTL then return peer end
end


function W:MarkSignal(name,kind)
    if not enabled() or not config().map or not inBG() or not labels[kind] then return false end
    local peer=self:Peer(name); if not peer then return false end
    peer.signal=kind; peer.untilTime=GetTime()+5; return true
end




local healFamilies={2061,2060,2050,139,596,32546,34861,47540,331,8004,1064,61295,
    635,19750,20473,5185,8936,774,33763,48438,18562,740,33076,64843,974}
local healingNames, evidenceCount = nil, 0
function W:SetHealThreshold(value)
    local c=config(); local threshold=math.max(10,math.min(300,tonumber(value) or 50))
    if c.healThreshold==threshold then return end
    c.healThreshold=threshold
    for _,rec in pairs(evidence) do rec.healAt=nil; rec.healing=0; rec.healStart=nil end
end
local function healingSpell(event)
    if not healingNames then
        healingNames={}
        if GetSpellInfo then for _,id in ipairs(healFamilies) do
            local name=GetSpellInfo(id); if name then healingNames[name]=true end
        end end
    end
    return event.spellName and healingNames[event.spellName]
end
function W:Observe(event)
    if not enabled() or not config().healers or not event.sourceGUID or not event.sourceName then return end
    if not event.sourceFlags or not bit or bit.band(event.sourceFlags,COMBATLOG_OBJECT_TYPE_PLAYER or 0x400)==0 then return end
    if event.type~="SPELL_CAST_SUCCESS" and event.type~="SPELL_HEAL" and event.type~="SPELL_PERIODIC_HEAL" then return end
    local e=evidence[event.sourceGUID]
    if not e then
        if evidenceCount>=128 then
            local oldest,at
            for guid,rec in pairs(evidence) do if not at or rec.at<at then oldest,at=guid,rec.at end end
            if oldest then evidence[oldest]=nil; evidenceCount=evidenceCount-1 end
        end
        e={spells={},spellCount=0}; evidence[event.sourceGUID]=e; evidenceCount=evidenceCount+1
    end
    local now=GetTime()
    if not e.healStart or now-e.healStart>30 then e.healStart=now; e.healing=0 end
    if (event.type=="SPELL_HEAL" or event.type=="SPELL_PERIODIC_HEAL")
        and event.destGUID and event.destGUID~=event.sourceGUID and healingSpell(event) then
        local effective=math.max(0,(tonumber(event.amount) or 0)-(tonumber(event.overhealing) or 0))
        e.healing=math.min(10000000,e.healing+effective)
        local hp=UnitHealthMax and UnitHealthMax("player") or 0
        if effective>0 and hp>0 and e.healing>=hp*config().healThreshold/100 then e.healAt=now end
    end
    if not e.spells[event.spellId or 0] and e.spellCount>=32 then e.spells={}; e.spellCount=0 end
    if not e.spells[event.spellId or 0] then e.spellCount=e.spellCount+1 end
    e.flags=event.sourceFlags
    e.name=event.sourceName; e.at=GetTime(); e.spells[event.spellId or 0]=true
end
local function knownHealer(guid,record)
    local runtime=DamageLifeDPSRuntime
    local spec,class
    if runtime and runtime.GetTargetSpec then spec,class=runtime.GetTargetSpec(guid) end
    local db=DamageLife_GetSpecializationDatabase and DamageLife_GetSpecializationDatabase()
    if class and spec and db and db[class] and db[class][spec] then
        local confidence="CONFIRMED"
        if DamageLifeTW and DamageLifeTW.targetWindowSpecEvidence then
            local _,source=DamageLifeTW.targetWindowSpecEvidence(guid);confidence=source=="CONFIRMED" and "CONFIRMED" or "OBSERVED"
        end
        return db[class][spec].role=="HEALER",confidence
    end
    if config().healByAmount and record.healAt and GetTime()-record.healAt<=60 then return true,"HEALING" end
    if not db or not DamageLifeSpecDetector then return false end
    for classToken,specs in pairs(db) do
        local detected=DamageLifeSpecDetector:DetectFromEvidence(classToken,record.spells,{})
        if detected and specs[detected] and specs[detected].role=="HEALER" then return true,"OBSERVED" end
    end
    return false
end
function W:IsHealerName(name)
    local found
    for guid,rec in pairs(evidence) do
        if GetTime()-rec.at<=120 and rec.name==name then
            if found~=nil then return false end
            found=knownHealer(guid,rec)
        end
    end
    return found==true
end
function W:GetRoleName(name,class,knownGUID)
    local record,guid=nil,knownGUID
    for id,rec in pairs(evidence) do
        if rec.name==name and GetTime()-rec.at<=120 then
            if record then return nil end
            record,guid=rec,id
        end
    end
    local database=DamageLife_GetSpecializationDatabase and DamageLife_GetSpecializationDatabase()
    local runtime=DamageLifeDPSRuntime
    local spec,knownClass
    if guid and runtime and runtime.GetTargetSpec then spec,knownClass=runtime.GetTargetSpec(guid) end
    class=knownClass or class
    if not spec and record and class and DamageLifeSpecDetector then
        spec=DamageLifeSpecDetector:DetectFromEvidence(class,record.spells,{})
    end
    if spec and database and database[class] and database[class][spec] then return database[class][spec].role end
    if record and knownHealer(guid,record) then return "HEALER" end

    if class=="MAGE" or class=="WARLOCK" or class=="HUNTER" then return "RANGED" end
    if class=="ROGUE" then return "MELEE" end
end
function W:HealerSide(name,flags)
    if resolve(name,allies) then return "FRIEND" end
    if flags and bit then
        if bit.band(flags,COMBATLOG_OBJECT_REACTION_HOSTILE or 0x40)~=0 then return "ENEMY" end
        if bit.band(flags,COMBATLOG_OBJECT_REACTION_FRIENDLY or 0x10)~=0 then return "FRIEND" end
    end
    return "UNKNOWN"
end
local function healerNames()
    local result={}
    for guid,e in pairs(evidence) do
        if GetTime()-e.at>120 then evidence[guid]=nil; evidenceCount=math.max(0,evidenceCount-1)
        else
            local name=e.name:match("^[^%-]+")
            if result[name] then result[name].ambiguous=true
            else local healer,confidence=knownHealer(guid,e); result[name]={guid=guid,healer=healer,confidence=confidence,side=W:HealerSide(e.name,e.flags)} end
        end
    end

    for _,unit in ipairs({"target","focus","mouseover"}) do
        if UnitExists(unit) and UnitIsPlayer(unit) then
            local guid=UnitGUID(unit); local name=UnitName(unit)
            if guid and name then
                local rec=evidence[guid] or {name=name,spells={},at=GetTime()}
                local old=result[name]
                if old and old.guid~=guid then old.ambiguous=true
                elseif not old then local healer,confidence=knownHealer(guid,rec); result[name]={guid=guid,healer=healer,confidence=confidence,side=UnitCanAttack("player",unit) and "ENEMY" or "FRIEND"} end
            end
        end
    end
    return result
end
local function plateName(frame)
    if LibStub then
        local lib=LibStub("LibNameplate-1.0",true)
        if lib and lib.nameplates and lib.nameplates[frame] then return lib:GetNameRegion(frame) end
    end
    local regions={frame:GetRegions()}; local native=false
    for _,r in ipairs(regions) do
        if r.GetTexture then local texture=r:GetTexture()
            if texture=="Interface\\Tooltips\\Nameplate-Border" then native=true end
        end
    end
    if not native then return end

    local text=regions[7]
    if text and text.GetObjectType and text:GetObjectType()=="FontString" then return text end
end
local function cross(frame)
    local mark=CreateFrame("Frame",nil,frame); mark:EnableMouse(false); mark:SetFrameLevel(frame:GetFrameLevel()+5)
    mark.lines={}
    for i=1,2 do
        local line=mark:CreateTexture(nil,"OVERLAY"); line:SetTexture("Interface\\Buttons\\WHITE8X8"); line:SetVertexColor(1,0.55,0.13,1); line:SetPoint("CENTER"); mark.lines[i]=line
    end
    mark.outline={}
    local points={{-.125,-.5},{.125,-.5},{.125,-.125},{.5,-.125},{.5,.125},{.125,.125},{.125,.5},{-.125,.5},{-.125,.125},{-.5,.125},{-.5,-.125},{-.125,-.125}}
    for i,a in ipairs(points) do
        local b=points[i%12+1]; local t=mark:CreateTexture(nil,"OVERLAY")
        t:SetTexture("Interface\\Buttons\\WHITE8X8"); t:SetVertexColor(1,.65,.25,1)
        mark.outline[i]={texture=t,a=a,b=b}
    end
    mark.tag=mark:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    mark.tag:SetPoint("BOTTOM",mark,"TOP",0,2);mark.tag:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf",11,"OUTLINE")
    mark:SetBackdrop({edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=2})
    mark:Hide(); return mark
end
local function updatePlates()
    if not enabled() or not config().healers then for _,m in pairs(plates) do m:Hide() end; return end
    local names=healerNames(); local children=WorldFrame and {WorldFrame:GetChildren()} or {}
    local visible,counts={},{}
    for _,frame in ipairs(children) do
        if frame:IsShown() then
            local region=plateName(frame); local name=region and region:GetText()
            if name then visible[frame]={region=region,name=name}; counts[name]=(counts[name] or 0)+1 end
        end
    end
    for _,frame in ipairs(children) do
        local entry=visible[frame]
        if entry then
            local nameRegion,name=entry.region,entry.name
            local info=name and names[name]
            local cfg=config()
            local allowed=info and not ((info.side=="FRIEND" and cfg.showFriendly==false) or (info.side=="ENEMY" and cfg.showEnemy==false))
            if counts[name]==1 and info and info.healer and not info.ambiguous and allowed then
                local mark=plates[frame] or cross(frame); plates[frame]=mark
                local friendly=info.side=="FRIEND"
                local size=friendly and cfg.friendlySize or cfg.enemySize; mark:SetSize(size,size)


                local parentScale=frame:GetEffectiveScale()
                if parentScale and parentScale>0 then mark:SetScale(UIParent:GetEffectiveScale()/parentScale) end
                local r,g,b=1,.48,.12
                if friendly then r,g,b=.2,1,.65 elseif info.side=="UNKNOWN" then r,g,b=.75,.75,.75 end
                local chosen=UnitGUID and UnitGUID("target")==info.guid
                mark.tag:SetText(chosen and "ЦЕЛЬ" or "")
                mark.tag:SetTextColor(r,g,b)
                mark:SetBackdropBorderColor(1,1,1,chosen and 1 or 0)
                for _,line in ipairs(mark.lines) do line:SetVertexColor(r,g,b,1) end
                for _,edge in ipairs(mark.outline) do edge.texture:SetVertexColor(r,g,b,1) end
                mark.lines[1]:SetSize(size,size/4); mark.lines[2]:SetSize(size/4,size)
                mark.confidence=info.confidence
                for _,line in ipairs(mark.lines) do if info.confidence=="CONFIRMED" then line:Show() else line:Hide() end end
                for _,edge in ipairs(mark.outline) do
                    local a,b,t=edge.a,edge.b,edge.texture
                    t:SetSize(math.max(2,math.abs(a[1]-b[1])*size),math.max(2,math.abs(a[2]-b[2])*size))
                    t:ClearAllPoints(); t:SetPoint("CENTER",mark,"CENTER",(a[1]+b[1])*size/2,(a[2]+b[2])*size/2)
                    if info.confidence=="CONFIRMED" then t:Hide() else t:Show() end
                end

                if W.StyleHealerMarker then W.StyleHealerMarker(mark,size,r,g,b,chosen) end
                mark:ClearAllPoints(); mark:SetPoint("BOTTOM",nameRegion,"TOP",0,cfg.healerOffset); mark:Show()
            elseif plates[frame] then plates[frame]:Hide() end
        elseif plates[frame] then plates[frame]:Hide() end
    end
end

local function mapOverlay(frame)
    local m=CreateFrame("Frame",nil,frame); m:SetAllPoints(frame); m:EnableMouse(false); m:SetFrameLevel(frame:GetFrameLevel()+5)
    m.letter=m:CreateFontString(nil,"OVERLAY")

    m.letter:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",16*config().memberScale/100,"OUTLINE")
    m.letter:SetPoint("CENTER"); m.letter:SetText("D")
    m.bubble=CreateFrame("Frame",nil,m); m.bubble:EnableMouse(false); m.bubble:SetSize(92,24); m.bubble:SetPoint("BOTTOMLEFT",m,"TOPRIGHT",2,2)
    m.bubble:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=8})
    m.bubble:SetBackdropColor(0.08,0.04,0.01,0.95)
    m.bubble.text=m.bubble:CreateFontString(nil,"OVERLAY"); m.bubble.text:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",12,"OUTLINE"); m.bubble.text:SetPoint("CENTER"); m.bubble.text:SetTextColor(1,0.8,0.2)
    m.texture=frame.icon or _G[frame:GetName().."Texture"]
    m.width,m.height=frame:GetWidth(),frame:GetHeight()
    m.alpha=m.texture and m.texture:GetAlpha() or 1
    m.textureWidth=m.texture and m.texture:GetWidth() or m.width
    m.textureHeight=m.texture and m.texture:GetHeight() or m.height
    mapFrames[frame]=m; return m
end
local function restore(frame,m)
    m:Hide(); if m.texture then m.texture:SetAlpha(m.alpha); m.texture:SetSize(m.textureWidth,m.textureHeight) end
    frame:SetSize(m.width,m.height)
end
local function updateMapFrame(frame)
    local c=config(); local m=mapFrames[frame]
    if not frame:IsVisible() or not inBG() or not enabled() or not c.map then if m then restore(frame,m) end; return end
    m=m or mapOverlay(frame)
    local name=frame.name or (frame.unit and fullName(frame.unit))
    local peer=W:Peer(name)
    if peer then
        frame:SetSize(m.width,m.height)
        if m.texture then m.texture:SetAlpha(0) end
        local color=RAID_CLASS_COLORS[peer.class]
        m.letter:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",16*c.memberScale/100,"OUTLINE")
        m.letter:SetTextColor(color.r,color.g,color.b); m.letter:Show(); m:Show()
        if peer.untilTime and peer.untilTime>GetTime() then
            m.bubble.text:SetText(labels[peer.signal]); m.bubble:SetBackdropBorderColor(1,0.45+0.25*math.sin(GetTime()*7),0.05,1); m.bubble:Show()
        else m.bubble:Hide() end
    else
        if m.texture then m.texture:SetAlpha(m.alpha); m.texture:SetSize(m.textureWidth*c.allyScale/100,m.textureHeight*c.allyScale/100) end
        m:Hide(); frame:SetSize(m.width*c.allyScale/100,m.height*c.allyScale/100)
    end
end
function W:UpdateMaps()
    for _,prefix in ipairs({"WorldMapRaid","WorldMapParty","BattlefieldMinimapRaid","BattlefieldMinimapParty"}) do
        for i=1,(prefix:find("Raid") and 40 or 4) do local frame=_G[prefix..i]; if frame then updateMapFrame(frame) end end
    end
end
function W:Refresh() updatePlates(); self:UpdateMaps() end
local f=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_ENTERING_WORLD","CHAT_MSG_ADDON","RAID_ROSTER_UPDATE","PARTY_MEMBERS_CHANGED"}) do f:RegisterEvent(event) end
f:SetScript("OnEvent",function(_,event,...)
    if event=="CHAT_MSG_ADDON" then W:Receive(...)
    else
        if event=="PLAYER_ENTERING_WORLD" then peers={}; evidence={}; evidenceCount=0; lastHello=-100; lastSignal=-100 end
        roster(); nextRoster=GetTime()+2; W:Refresh()
    end
end)
f:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt; if elapsed<0.1 then return end; elapsed=0
    local now=GetTime()
    if now>=nextRoster then roster(); nextRoster=now+2 end
    if inBG() and now-lastHello>=2 and (now-lastHello>=20 or (pendingHello and now>=pendingHello)) then
        if send("HELLO") then lastHello=now end; pendingHello=nil
    end
    W:UpdateMaps()
    W.plateElapsed=(W.plateElapsed or 0)+0.1
    if W.plateElapsed>=0.25 then W.plateElapsed=0; updatePlates() end
end)
if DamageLifeCombatEngine then DamageLifeCombatEngine:RegisterSubscriber("WorldHealerEvidence",function(event) W:Observe(event) end,90) end
BINDING_HEADER_DAMAGELIFE_WORLD="DamageLife — сигналы БГ"
BINDING_NAME_DAMAGELIFE_HELP="Нужна помощь (HELP!)"
BINDING_NAME_DAMAGELIFE_DEFEND="Защищаю точку (DEFEND)"
BINDING_NAME_DAMAGELIFE_ONMYWAY="Иду на помощь (ON MY WAY)"
SLASH_DAMAGELIFEHELP1="/dlhelp"
SlashCmdList.DAMAGELIFEHELP=function()
    if not W:Signal("HELP") then DEFAULT_CHAT_FRAME:AddMessage("DamageLife: сигнал доступен на БГ при включённых метках, не чаще раза в 10 секунд.") end
end

function W:EvidenceReason(name)
    for guid,rec in pairs(evidence) do
        if rec.name==name and GetTime()-rec.at<=120 then
            local healer,confidence=knownHealer(guid,rec)
            if healer then return confidence=="CONFIRMED" and "Специализация подтверждена осмотром" or confidence=="HEALING" and "Предположение по объёму полезного лечения" or "Предположение по замеченным способностям" end
        end
    end
end
if GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnTooltipSetUnit",function(self)
        local _,unit=self:GetUnit()
        local name=unit and UnitName(unit); local reason=name and W:EvidenceReason(name)
        if reason then self:AddLine("DamageLife: "..reason,1,.6,.2,true) end
    end)
end
