
DamageLifeTeam = {}
local T=DamageLifeTeam
local PREFIX,PROTOCOL="DLTeam1","1"
local members,byGUID,peers,seen,requests,buckets={},{},{},{},{},{}
local queue,cursor,queueOwner={},1,nil
local sequence,lastHello,lastRequest,lastSound=0,-100,-100,-100
local pendingHello,nextRoster,elapsed=0,0,0
local history,notices={},{}
local outgoing={at=0,n=0}
local control,defense,interrupt={},{},{}
local VERSION=(GetAddOnMetadata and GetAddOnMetadata("DamageLife","Version")) or "dev"
local BUILD="team-20261008"
local function now() return GetTime() end
function T:Config()
    DamageLifeDB=DamageLifeDB or {}; DamageLifeDB.teamplay=DamageLifeDB.teamplay or {}
    local c=DamageLifeDB.teamplay
    if c.enabled==nil then c.enabled=false end
    if c.sound==nil then c.sound=true end
    return c
end
local function enabled() return DamageLifeDB and DamageLifeDB.enabled~=false and T:Config().enabled end
local function channel()
    if select(2,IsInInstance())=="pvp" then return "BATTLEGROUND" end
    if GetNumRaidMembers()>0 then return "RAID" end
    if GetNumPartyMembers()>0 then return "PARTY" end
end
local function norm(name)
    if type(name)~="string" then return end
    local n,r=name:match("^([^%-]+)%-(.+)$")
    if r and GetRealmName and r:gsub("%s","")==GetRealmName():gsub("%s","") then return n end
    return name
end
local function unitName(unit)
    local n,r=UnitName(unit); if not n then return end
    return norm(r and r~="" and n.."-"..r or n)
end
local function selfGUID() return UnitGUID("player") end
local function resolve(name)
    name=norm(name); if not name then return end
    if members[name] then return members[name] end

    if name:find("-",1,true) then return end
    local result
    for n,m in pairs(members) do if n:match("^[^%-]+$")==name or n:match("^([^%-]+)%-")==name then
        if result then return end; result=m
    end end
    return result
end
function T:Roster()
    members={}; byGUID={}
    local function add(unit,leader)
        local name,guid=unitName(unit),UnitGUID(unit)
        if name and guid then local m={name=name,guid=guid,unit=unit,leader=leader}; members[name]=m; byGUID[guid]=m end
    end
    local raid=GetNumRaidMembers()
    if raid>0 then
        for i=1,raid do local _,rank=GetRaidRosterInfo(i); add("raid"..i,rank==2) end
    else
        add("player",GetNumPartyMembers()==0 or (IsPartyLeader and IsPartyLeader()))
        for i=1,GetNumPartyMembers() do add("party"..i,(UnitIsPartyLeader and UnitIsPartyLeader("party"..i)) or (GetPartyLeaderIndex and GetPartyLeaderIndex()==i)) end
    end
    for guid in pairs(peers) do if not byGUID[guid] then peers[guid]=nil; requests[guid]=nil end end
    for guid in pairs(buckets) do if not byGUID[guid] then buckets[guid]=nil end end
    if queueOwner and not byGUID[queueOwner] then queue={}; cursor=1; queueOwner=nil end
end
local function leader()
    for guid,m in pairs(byGUID) do if m.leader then return guid end end
end
local function fresh(guid)
    local p=peers[guid]; return p and now()-p.at<35 and p.protocol==PROTOCOL and p.build==BUILD
end
local function emit(kind,...)
    if not enabled() or not channel() or not SendAddonMessage then return false end
    if kind=="EVENT" then
        if now()-outgoing.at>=1 then outgoing.at=now(); outgoing.n=0 end
        if outgoing.n>=5 then return false end; outgoing.n=outgoing.n+1
    end
    local values={PROTOCOL,kind,...}; for i,v in ipairs(values) do values[i]=tostring(v) end
    local text=table.concat(values,"|"); if #text>240 then return false end
    SendAddonMessage(PREFIX,text,channel()); return true
end
local function safeText(s) return tostring(s or "неизвестно"):gsub("|","/"):gsub("[\r\n]"," "):sub(1,100) end
local function nameFor(guid) return safeText(byGUID[guid] and byGUID[guid].name or "неизвестный игрок") end
function T:Notify(text,priority,key)
    local time=now(); key=key or text
    if seen["notice:"..key] and time-seen["notice:"..key]<3 then return end
    seen["notice:"..key]=time
    notices[#notices+1]={text=text,priority=priority or 1,at=time}
    table.sort(notices,function(a,b) if a.priority==b.priority then return a.at>b.at end; return a.priority>b.priority end)
    while #notices>4 do table.remove(notices) end
    if (priority or 1)>=3 and self:Config().sound and time-lastSound>=3 then
        lastSound=time
        if DamageLifeAbilitySounds and DamageLifeAbilitySounds:IsVoiceEnabled() then DamageLifeAbilitySounds:PlayGong("CONTROL",false) end
    end
end
local function buildCatalog()
    if DamageLifeControlAlerts then
        for _,d in ipairs(DamageLifeControlAlerts:GetDefinitions()) do for _,id in ipairs(d.spellIds) do control[id]=true end end
        for _,d in ipairs(DamageLifeControlAlerts:GetInterruptDefinitions()) do for _,id in ipairs(d.spellIds) do interrupt[id]=true end end
    end
    for _,spec in ipairs(DamageLifeSpecDatabase and DamageLifeSpecDatabase.specs or {}) do
        for _,id in ipairs(spec.defensive or {}) do defense[id]=true end
    end
end
function T:Learned(id)
    if not interrupt[id] then return false end
    local name=GetSpellInfo(id); if not name then return false end
    for i=1,1024 do local n=GetSpellName(i,BOOKTYPE_SPELL or "spell"); if not n then break end; if n==name then return true end end
    return false
end
function T:OwnState()
    if UnitIsDeadOrGhost("player") then return "DEAD" end
    local id=tonumber(self:Config().interruptSpell)
    if not id or not self:Learned(id) then return "UNKNOWN" end
    local start,duration,active=GetSpellCooldown(id)
    if active==0 or not start or not duration then return "UNKNOWN" end
    if start>0 and duration>0 and start+duration>now() then return "COOLDOWN" end
    return "READY"
end
function T:InterruptChoices()
    local choices={}
    for id in pairs(interrupt) do if self:Learned(id) then choices[#choices+1]=id end end
    table.sort(choices); return choices
end
function T:Hello()
    if not enabled() or not selfGUID() then return end
    local p={at=now(),protocol=PROTOCOL,version=VERSION,build=BUILD,state=self:OwnState()}; peers[selfGUID()]=p
    emit("HELLO",VERSION,BUILD,p.state); lastHello=now()
    if queueOwner==selfGUID() then self:BroadcastQueue() end
end
local states={READY=true,COOLDOWN=true,DEAD=true,UNKNOWN=true}
function T:Status(guid)
    local m=byGUID[guid]; if not m then return "LEFT" end
    if not UnitIsConnected(m.unit) then return "OFFLINE" end
    if UnitIsDeadOrGhost(m.unit) then return "DEAD" end
    local p=peers[guid]
    if not p or now()-p.at>=35 then return "NO_LINK" end
    if p.protocol~=PROTOCOL or p.build~=BUILD then return "INCOMPATIBLE" end
    if now()-p.at>8 then return "UNKNOWN" end
    return p.state
end
function T:SetQueue(names)
    if not enabled() or leader()~=selfGUID() then return false,"Очередь задаёт лидер группы." end
    local list,used={},{}
    for name in tostring(names):gmatch("[^,]+") do
        local m=resolve(name:match("^%s*(.-)%s*$"))
        if not m or used[m.guid] or not fresh(m.guid) then return false,"Нужны уникальные имена участников с совместимой связью." end
        used[m.guid]=true; list[#list+1]=m.guid
    end
    if #list>8 then return false,"Не более 8 участников очереди." end
    queue=list; cursor=1; queueOwner=selfGUID(); self:BroadcastQueue(); return true
end
function T:BroadcastQueue()
    if leader()==selfGUID() then emit("QUEUE",table.concat(queue,","),cursor) end
end
function T:Skip()
    if not enabled() or #queue==0 or (leader()~=selfGUID() and queue[cursor]~=selfGUID()) then return false end
    if leader()==selfGUID() then cursor=cursor%#queue+1; self:BroadcastQueue()
    else emit("SKIP",queue[cursor]) end
    return true
end
function T:Event(kind,source,dest,spell,remote)
    if not byGUID[source] then return false end
    if kind=="INT" and not interrupt[spell] or kind=="CC" and not control[spell] or kind=="DEF" and not defense[spell] then return false end
    if kind~="INT" and kind~="CC" and kind~="DEF" then return false end
    local key=kind..":"..source..":"..dest..":"..spell
    if seen[key] and now()-seen[key]<2 then return false end; seen[key]=now()
    local label=kind=="INT" and "Прерывание" or kind=="CC" and "Контроль" or "Защита"
    local text=label..": "..nameFor(source).." - "..safeText(GetSpellInfo(spell) or spell)
    history[#history+1]={text=text,at=now(),remote=remote}; if #history>12 then table.remove(history,1) end
    self:Notify(text,1,key)
    if kind=="INT" and leader()==selfGUID() then
        for i,guid in ipairs(queue) do if guid==source then cursor=i%#queue+1; self:BroadcastQueue(); break end end
    end
    return true
end
function T:Observe(e)
    if not enabled() then return end
    if e.sourceGUID==selfGUID() and (e.type=="SPELL_CAST_SUCCESS" or e.type=="SPELL_INTERRUPT") and interrupt[e.spellId] then pendingHello=now()+.1 end
    local kind=e.type=="SPELL_INTERRUPT" and "INT" or e.type=="SPELL_AURA_APPLIED" and (control[e.spellId] and "CC" or defense[e.spellId] and "DEF")
    if not kind or not e.sourceGUID or not e.destGUID then return end
    if self:Event(kind,e.sourceGUID,e.destGUID,e.spellId,false) and e.sourceGUID==selfGUID() then emit("EVENT",kind,e.destGUID,e.spellId) end
end
function T:Request(kind)
    if not enabled() or not channel() or now()-lastRequest<10 then return false end
    kind=kind or "HELP"; if kind~="HELP" and kind~="PROTECT" and kind~="DEFEND" and kind~="ONMYWAY" then return false end
    lastRequest=now(); sequence=sequence+1
    local target=kind=="PROTECT" and UnitGUID("target") or selfGUID()
    if not byGUID[target] then target=selfGUID() end
    local id=tostring(sequence); requests[selfGUID()]={id=id,kind=kind,target=target,at=now(),ack={}}
    emit("REQUEST",kind,id,target)
    if kind=="PROTECT" and DamageLifeWorldIndicators then DamageLifeWorldIndicators:MarkSignal(byGUID[target].name,"HELP") end
    self:Notify("Отправлено: "..kind,1,"request-self"..id); return true
end
function T:Acknowledge()
    if not enabled() then return false end
    local target,latest
    for guid,r in pairs(requests) do if guid~=selfGUID() and now()-r.at<5 and not r.ack[selfGUID()] and (not latest or r.at>latest) then target=guid; latest=r.at end end
    if not target then return false end
    local r=requests[target]; r.ack[selfGUID()]=true; emit("ACK",target,r.id)
    self:Notify("Помощь подтверждена: "..nameFor(r.target or target),1,"ack-self"..target..r.id); return true
end
function T:Receive(prefix,text,distribution,sender)
    if prefix~=PREFIX or not enabled() or distribution~=channel() or type(text)~="string" or #text>240 then return false end
    local m=resolve(sender); if not m or m.guid==selfGUID() then return false end
    local b=buckets[m.guid]; if not b or now()-b.at>=1 then b={at=now(),n=0}; buckets[m.guid]=b end
    b.n=b.n+1; if b.n>12 then return false end
    local parts={}; for v in (text.."|"):gmatch("(.-)|") do parts[#parts+1]=v end
    local protocol,kind=parts[1],parts[2]
    if kind=="HELLO" and #parts==5 and #parts[3]<=24 and #parts[4]<=32 and states[parts[5]] then
        local first=not peers[m.guid]; peers[m.guid]={at=now(),protocol=protocol,version=safeText(parts[3]),build=parts[4],state=parts[5]}
        if first then pendingHello=now()+1 end
        return true
    end
    if protocol~=PROTOCOL or not fresh(m.guid) then return false end
    if kind=="EVENT" and #parts==5 then
        if not parts[4]:match("^0x%x+$") or #parts[4]>20 then return false end
        return self:Event(parts[3],m.guid,parts[4],tonumber(parts[5]),true)
    elseif kind=="QUEUE" and #parts==4 and m.guid==leader() then
        local list,used={},{}
        for guid in parts[3]:gmatch("[^,]+") do if not byGUID[guid] or used[guid] then return false end; used[guid]=true; list[#list+1]=guid end
        local index=tonumber(parts[4]); if #list>8 or not index or index%1~=0 or index<1 or index>math.max(1,#list) then return false end
        queue=list; cursor=index; queueOwner=m.guid; return true
    elseif kind=="SKIP" and #parts==3 and leader()==selfGUID() and queue[cursor]==m.guid and parts[3]==m.guid then
        cursor=cursor%#queue+1; self:BroadcastQueue(); return true
    elseif kind=="REQUEST" and (#parts==4 or #parts==5) and (parts[3]=="HELP" or parts[3]=="PROTECT" or parts[3]=="DEFEND" or parts[3]=="ONMYWAY") and parts[4]:match("^%d+$") and #parts[4]<=10 then
        local target=parts[5] or m.guid
        if not byGUID[target] or (parts[3]~="PROTECT" and target~=m.guid) then return false end
        local r=requests[m.guid]; if r and now()-r.at<10 then return false end
        requests[m.guid]={id=parts[4],kind=parts[3],target=target,at=now(),ack={}}
        local labels={HELP="Нужна помощь",PROTECT="Нужна защита",DEFEND="Защищаю",ONMYWAY="Иду на точку"}
        if parts[3]=="PROTECT" and DamageLifeWorldIndicators then DamageLifeWorldIndicators:MarkSignal(byGUID[target].name,"HELP") end
        self:Notify(nameFor(m.guid)..": "..labels[parts[3]]..(target~=m.guid and " для "..nameFor(target) or ""),(parts[3]=="HELP" or parts[3]=="PROTECT") and 3 or 1,"request:"..m.guid..parts[4]); return true
    elseif kind=="ACK" and #parts==4 then
        local r=requests[parts[3]]
        if not r or r.id~=parts[4] or now()-r.at>=5 or r.ack[m.guid] or parts[3]==m.guid then return false end
        r.ack[m.guid]=true
        self:Notify(nameFor(m.guid).." помогает "..nameFor(r.target or parts[3]),(parts[3]==selfGUID() or r.target==selfGUID()) and 3 or 1,"ack:"..m.guid..parts[4]); return true
    end
    return false
end
function T:Snapshot()
    local rows={}
    for guid,m in pairs(byGUID) do local p=peers[guid]; rows[#rows+1]={name=m.name,guid=guid,state=self:Status(guid),version=p and p.version or "неизвестна"} end
    table.sort(rows,function(a,b)return a.name<b.name end)
    return rows,queue,cursor,history,requests
end
local panel,overlay
local labels={READY="КД готов",COOLDOWN="перезарядка",DEAD="мёртв",UNKNOWN="неизвестно",NO_LINK="нет связи",OFFLINE="не в сети",INCOMPATIBLE="несовместимая сборка",LEFT="вышел"}
function T:Render()
    for i=#notices,1,-1 do if now()-notices[i].at>=5 then table.remove(notices,i) end end
    if overlay then
        local lines={}; if enabled() then
            if queue[cursor] then lines[#lines+1]="Прерывание: "..nameFor(queue[cursor]).." / "..(labels[self:Status(queue[cursor])] or "неизвестно") end
            if notices[1] then lines[#lines+1]=notices[1].text end
        end
        overlay.text:SetText(table.concat(lines,"\n")); if #lines>0 then overlay:Show() else overlay:Hide() end
    end
    if panel and panel:IsShown() then
        local rows=self:Snapshot(); local lines={"ИГРОК - СВЯЗЬ / ПРЕРЫВАНИЕ - ВЕРСИЯ"}
        for _,r in ipairs(rows) do lines[#lines+1]=safeText(r.name).." - "..(labels[r.state] or r.state).." - "..r.version end
        lines[#lines+1]="\nПОСЛЕДНИЕ СОБЫТИЯ (наблюдение / сообщение союзника)"
        for i=#history,math.max(1,#history-7),-1 do lines[#lines+1]=(history[i].remote and "[союзник] " or "[бой] ")..history[i].text end
        panel.roster:SetText(table.concat(lines,"\n")); if panel.rosterChild then panel.rosterChild:SetHeight(math.max(235,panel.roster:GetStringHeight()+24)) end
    end
end
local function text(parent,value,x,y)
    local f=parent:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); f:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf",13,""); f:SetPoint("TOPLEFT",x,y); f:SetJustifyH("LEFT"); f:SetText(value); return f
end
function T:Show()
    if not panel then
        local font="Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf"
        panel=CreateFrame("Frame","DamageLifeTeamPanel",UIParent); panel:SetSize(660,650); panel:SetPoint("CENTER"); panel:SetFrameStrata("DIALOG");panel:SetClampedToScreen(true)
        if DamageLifeTheme then DamageLifeTheme:StyleWindow(panel) else panel:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1});panel:SetBackdropColor(.04,.05,.06,.98);panel:SetBackdropBorderColor(1,.4,.05,1) end
        panel:EnableMouse(true);panel:SetMovable(true);panel:RegisterForDrag("LeftButton");panel:SetScript("OnDragStart",function(self)self:StartMoving()end);panel:SetScript("OnDragStop",function(self)self:StopMovingOrSizing()end)
        local heading=text(panel,"DAMAGE LIFE / КОМАНДА",20,-20);heading:SetFont(font,17,"");heading:SetTextColor(1,.55,.15)
        local function button(label,x,y,fn,width)
            local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate");b:SetSize(width or 194,32);b:SetPoint("TOPLEFT",x,y);b:SetText(label);b:SetScript("OnClick",fn)
            if DamageLifeTheme then DamageLifeTheme:StyleButton(b) end
            b:GetFontString():SetFont(font,12,"");return b
        end
        button("Закрыть",548,-15,function()panel:Hide()end,92)
        panel.toggle=button("Включить команду",20,-66,function()T:Config().enabled=not T:Config().enabled;T:Hello();T:Render();panel.status:SetText(enabled() and "Совместная работа включена" or "Совместная работа выключена");panel.toggle:SetText(enabled() and "Выключить команду" or "Включить команду")end)
        button("Нужна защита",232,-66,function()T:Request("PROTECT")end)
        button("Подтвердить помощь",444,-66,function()if not T:Acknowledge() then panel.status:SetText("Нет нового запроса помощи от союзника")end end)
        button("Пропустить очередь",20,-108,function()if not T:Skip() then panel.status:SetText("Пропустить ход может лидер или текущий участник очереди")end end)
        button("Обновить связь",232,-108,function()if now()-lastHello>=3 then T:Hello();T:Render() end end)
        panel.sound=button("Звук сигналов: вкл.",444,-108,function()T:Config().sound=not T:Config().sound;panel.sound:SetText(T:Config().sound and "Звук сигналов: вкл." or "Звук сигналов: выкл.")end)
        panel.status=text(panel,"",20,-153);panel.status:SetWidth(620);panel.status:SetTextColor(.78,.8,.84)
        text(panel,"Очередь прерываний: лидер вводит до 8 имён через запятую",20,-185)
        local edit=CreateFrame("EditBox",nil,panel,"InputBoxTemplate");edit:SetSize(402,32);edit:SetPoint("TOPLEFT",26,-211);edit:SetAutoFocus(false);edit:SetMaxLetters(220);edit:SetFont(font,13,"");edit:SetScript("OnEscapePressed",function(self)self:ClearFocus()end)
        if DamageLifeTheme then DamageLifeTheme:StyleEditBox(edit) end
        button("Применить очередь",444,-211,function()local ok,msg=T:SetQueue(edit:GetText());edit:ClearFocus();panel.status:SetText(ok and "Очередь сохранена" or msg)end)
        text(panel,"Ваше прерывание: нажмите, чтобы выбрать изученную способность",20,-263)
        panel.spell=button("Выбрать прерывание",20,-289,function()
            local choices=T:InterruptChoices();local index=0
            for i,id in ipairs(choices) do if id==T:Config().interruptSpell then index=i end end
            if #choices==0 then panel.status:SetText("Нет изученного прерывания в книге заклинаний");return end
            local id=choices[index%#choices+1];T:Config().interruptSpell=id;panel.spell:SetText(GetSpellInfo(id));T:Hello()
        end,620)
        text(panel,"УЧАСТНИКИ И ПОСЛЕДНИЕ СОБЫТИЯ",20,-343):SetTextColor(1,.55,.15)
        local scroll=CreateFrame("ScrollFrame","DamageLifeTeamRosterScroll",panel,"UIPanelScrollFrameTemplate");scroll:SetPoint("TOPLEFT",20,-370);scroll:SetSize(592,225)
        local child=CreateFrame("Frame",nil,scroll);child:SetSize(580,235);scroll:SetScrollChild(child);panel.rosterChild=child
        panel.roster=text(child,"",0,0);panel.roster:SetWidth(575);panel.roster:SetSpacing(4)
        local foot=text(panel,"Сигнал виден 5 секунд. Повторный запрос - через 10 секунд.\nГотовность прерывания не учитывает дистанцию до цели.",20,-610);foot:SetFont(font,11,"");foot:SetTextColor(.65,.69,.74)
        UISpecialFrames=UISpecialFrames or {};table.insert(UISpecialFrames,"DamageLifeTeamPanel")
    end
    panel.spell:SetText(GetSpellInfo(tonumber(self:Config().interruptSpell) or 0) or "Выбрать прерывание")
    panel.toggle:SetText(enabled() and "Выключить команду" or "Включить команду")
    panel.sound:SetText(self:Config().sound and "Звук сигналов: вкл." or "Звук сигналов: выкл.")
    panel.status:SetText(enabled() and "Совместная работа включена" or "Совместная работа выключена")
    panel:Show();self:Roster();self:Render()
end

local frame=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","RAID_ROSTER_UPDATE","PARTY_MEMBERS_CHANGED","CHAT_MSG_ADDON"}) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent",function(_,event,...)
    if event=="CHAT_MSG_ADDON" then T:Receive(...); return end
    if event=="PLAYER_LOGIN" then
        buildCatalog()
        overlay=CreateFrame("Frame",nil,UIParent); overlay:SetSize(620,60); overlay:SetPoint("TOP",0,-150); overlay:EnableMouse(false)
        overlay.text=text(overlay,"",0,0); overlay.text:SetWidth(620); overlay.text:SetJustifyH("CENTER"); overlay.text:SetTextColor(1,.6,.2)
    end
    if event=="PLAYER_ENTERING_WORLD" then peers={}; requests={}; seen={}; notices={}; queue={}; cursor=1; queueOwner=nil; buckets={}; lastHello=-100 end
    T:Roster(); pendingHello=now()+1
end)
frame:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt; if elapsed<.25 then return end; elapsed=0
    if now()>=nextRoster then T:Roster(); nextRoster=now()+2 end
    if enabled() and channel() and (now()-lastHello>=5 or pendingHello>0 and now()>=pendingHello and now()-lastHello>=1) then T:Hello(); pendingHello=0 end
    for key,time in pairs(seen) do if now()-time>15 then seen[key]=nil end end
    for guid,r in pairs(requests) do if now()-r.at>15 then requests[guid]=nil end end
    if queueOwner and queueOwner~=leader() then queue={}; cursor=1; queueOwner=nil end
    T:Render()
end)
if DamageLifeCombatEngine then DamageLifeCombatEngine:RegisterSubscriber("Teamplay",function(e)T:Observe(e)end,95) end
SLASH_DAMAGELIFETEAM1="/dlteam"; SlashCmdList.DAMAGELIFETEAM=function()T:Show()end
BINDING_NAME_DAMAGELIFE_PROTECT="DamageLife: запросить защиту"
BINDING_NAME_DAMAGELIFE_ACK="DamageLife: подтвердить помощь"
BINDING_NAME_DAMAGELIFE_SKIP="DamageLife: пропустить очередь прерывания"
