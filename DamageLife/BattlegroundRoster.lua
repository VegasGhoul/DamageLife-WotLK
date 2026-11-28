
DamageLifeBattlegroundRoster={}
local R=DamageLifeBattlegroundRoster
local frame,rows,entries=nil,{},{}
local active,dirty,previewUntil=false,true,0
local teamKnown=false
local nextRequest,nextPaint=0,0
local healthUnits={"target","focus","mouseover"}
local roleLabels={MELEE="Ближний бой",RANGED="Дальний бой",HEALER="Целитель",TANK="Танк"}
local roleIcons={MELEE="Interface\\Icons\\Ability_MeleeDamage",RANGED="Interface\\Icons\\Ability_Marksmanship",TANK="Interface\\Icons\\Ability_Defend"}
local function indicators(row,role,flag)
    flag=not not flag
    if row.indicatorsReady and row.lastRole==role and row.lastFlag==flag then return end
    row.indicatorsReady=true; row.lastRole=role; row.lastFlag=flag
    row.roleName=roleLabels[role] or "Роль пока не определена"
    row.carriesFlag=flag
    row.role:Hide(); for _,line in ipairs(row.plus) do line:Hide() end
    if role=="HEALER" then for _,line in ipairs(row.plus) do line:Show() end
    elseif roleIcons[role] then row.role:SetTexture(roleIcons[role]); row.role:Show() end
    if flag then row.flag:Show() else row.flag:Hide() end
end
local function combat() return InCombatLockdown and InCombatLockdown() end
function R:Config()
    DamageLifeDB=DamageLifeDB or {}
    DamageLifeDB.bgRoster=DamageLifeDB.bgRoster or {}
    local c=DamageLifeDB.bgRoster
    if c.enabled==nil then c.enabled=true end
    c.scale=math.max(0.5,math.min(1.5,tonumber(c.scale) or 1))
    return c
end
local function font(parent,point,x,y,width)
    local text=parent:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    text:SetPoint(point,x,y); text:SetWidth(width); text:SetJustifyH("LEFT")
    text:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf",12,"")
    return text
end
local function build()
    if frame or combat() then return end
    frame=CreateFrame("Frame","DamageLifeEnemyRoster",UIParent)
    frame:SetSize(464,50); frame:SetClampedToScreen(true); frame:SetMovable(true)
    frame:SetFrameStrata("MEDIUM")
    local drag=CreateFrame("Frame",nil,frame); drag:SetPoint("TOPLEFT"); drag:SetPoint("TOPRIGHT"); drag:SetHeight(26)
    drag:EnableMouse(true); drag:RegisterForDrag("LeftButton")
    drag:SetScript("OnDragStart",function() if not combat() then if DamageLifeProject and DamageLifeCompletion.layout then DamageLifeProject:Checkpoint() end;frame:StartMoving() end end)
    drag:SetScript("OnDragStop",function()
        frame:StopMovingOrSizing()
        if DamageLifeProject and DamageLifeCompletion.layout then DamageLifeProject:StoreLayout(frame) end
        local x,y=frame:GetCenter(); local c=R:Config()
        if x and y then c.x=x-UIParent:GetWidth()/2/c.scale; c.y=y-UIParent:GetHeight()/2/c.scale end
    end)
    frame.title=font(drag,"TOPLEFT",8,-7,448); frame.title:SetTextColor(1,0.5,0.15)
    local filter=CreateFrame("Button",nil,frame,"UIPanelButtonTemplate")
    filter:SetSize(220,23);filter:SetPoint("BOTTOMLEFT",8,35);frame.filter=filter
    filter:SetScript("OnClick",function()
        if combat() then return end
        R:Config().healersOnly=not R:Config().healersOnly;dirty=true
    end)
    frame.note=font(frame,"BOTTOMLEFT",8,4,448); frame.note:SetHeight(32); frame.note:SetWordWrap(true)
    for i=1,40 do
        local row=CreateFrame("Button",nil,frame,"SecureActionButtonTemplate")
        rows[i]=row; row:SetSize(220,24)
        row:SetPoint("TOPLEFT",8+math.floor((i-1)/20)*228,-29-((i-1)%20)*26)
        row:RegisterForClicks("LeftButtonUp")
        row:SetAttribute("type","macro")
        row.bg=row:CreateTexture(nil,"BACKGROUND"); row.bg:SetAllPoints()
        row.bg:SetTexture("Interface\\Buttons\\WHITE8X8"); row.bg:SetVertexColor(0.13,0.14,0.16,0.8)
        row.bar=row:CreateTexture(nil,"BORDER"); row.bar:SetTexture("Interface\\Buttons\\WHITE8X8")
        row.bar:SetPoint("TOPLEFT"); row.bar:SetHeight(24)
        row.nameText=font(row,"LEFT",5,0,98); row.nameText:SetWordWrap(false)
        row.focus=font(row,"LEFT",130,0,20); row.focus:SetTextColor(1,.6,.2); row.focus:SetJustifyH("RIGHT")
        row.health=font(row,"RIGHT",-25,0,40); row.health:SetJustifyH("RIGHT")
        row.role=row:CreateTexture(nil,"OVERLAY"); row.role:SetSize(17,17); row.role:SetPoint("LEFT",108,0); row.role:SetTexCoord(.08,.92,.08,.92)
        row.plus={}
        for j=1,2 do
            local line=row:CreateTexture(nil,"OVERLAY"); line:SetTexture("Interface\\Buttons\\WHITE8X8")
            line:SetVertexColor(1,.5,.1,1); line:SetSize(j==1 and 14 or 4,j==1 and 4 or 14)
            line:SetPoint("CENTER",row.role,"CENTER"); row.plus[j]=line; line:Hide()
        end
        row.flag=row:CreateTexture(nil,"OVERLAY"); row.flag:SetSize(17,17); row.flag:SetPoint("RIGHT",-3,0)
        row.flag:SetTexture("Interface\\Icons\\INV_BannerPVP_02"); row.flag:Hide(); row.role:Hide()
        row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
        row:SetScript("OnEnter",function(self)
            if not self.enemy then return end
            GameTooltip:SetOwner(self,"ANCHOR_LEFT"); GameTooltip:SetText(self.enemy)
            GameTooltip:AddLine("ЛКМ — выбрать цель. Здоровье известно только для доступной игровой цели.",1,0.8,0.6,true)
            if self.focusCount then GameTooltip:AddLine("Союзников с этой целью: "..self.focusCount,1,.6,.2) end
            local reason=DamageLifeWorldIndicators and DamageLifeWorldIndicators:EvidenceReason(self.enemy); if reason then GameTooltip:AddLine(reason,1,.6,.2,true) end
            GameTooltip:AddLine(self.roleName or "Роль пока не определена",1,0.8,0.6)
            if self.carriesFlag then GameTooltip:AddLine("Несёт флаг",1,0.5,0.1) end
            if self.health:GetText()=="—" then GameTooltip:AddLine("Здоровье: нет данных",0.8,0.8,0.8) end
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave",function() GameTooltip:Hide() end)
        row:Hide()
    end
    frame:Hide()
end
local function safeName(name)
    return type(name)=="string" and #name>0 and #name<=100 and not name:find("[%s%z%c/;|%[%]]")
end
function R:ReadScores()
    if not active or not GetNumBattlefieldScores or not GetBattlefieldScore then return end
    local count=math.min(80,GetNumBattlefieldScores() or 0)
    local board,shortCounts={},{}
    for i=1,count do
        local name,_,_,_,_,faction,_,_,_,class=GetBattlefieldScore(i)
        if safeName(name) and (faction==0 or faction==1) then
            board[#board+1]={name=name,faction=faction,class=class}
            local short=name:match("^[^%-]+")
            shortCounts[short]=(shortCounts[short] or 0)+1
        end
    end
    local own,conflict=nil,false
    local friends={}
    local function observe(unit)
        local name,realm=UnitName(unit);if not name then return end
        local full=realm and realm~="" and name.."-"..realm or name
        for _,entry in ipairs(board) do
            local short=entry.name:match("^[^%-]+")
            if entry.name==full or (full==name and short==name and shortCounts[name]==1) then
                friends[entry.name]=true
                if own~=nil and own~=entry.faction then conflict=true else own=entry.faction end
            end
        end
    end
    observe("player")
    local raid=GetNumRaidMembers and GetNumRaidMembers() or 0
    for i=1,math.min(40,raid>0 and raid or (GetNumPartyMembers and GetNumPartyMembers() or 0)) do observe((raid>0 and "raid" or "party")..i) end
    teamKnown=own~=nil and not conflict

    if not teamKnown then entries={};dirty=true;return end
    local n,seen=0,{}
    for i=1,count do
        local name,_,_,_,_,faction,_,_,_,class=GetBattlefieldScore(i)
        if (faction==0 or faction==1) and faction~=own and not friends[name] and safeName(name) and not seen[name] and n<40 then
            n=n+1; seen[name]=true
            local e=entries[n] or {}; entries[n]=e; e.name=name; e.class=class
        end
    end
    for i=#entries,n+1,-1 do entries[i]=nil end
    table.sort(entries,function(a,b) return a.name<b.name end)
    dirty=true
end
local function render()
    if combat() then return end
    build(); if not frame then return end
    local c=R:Config()
    frame:SetScale(c.scale); frame:ClearAllPoints()
    frame:SetPoint("CENTER",UIParent,"CENTER",c.x or 430,c.y or 60)
    if not active and previewUntil<=GetTime() and not (DamageLifeCompletion and DamageLifeCompletion.layout) then frame:Hide(); dirty=false; return end
    local demo=not active
    local display={}
    for _,e in ipairs(entries) do
        local role=DamageLifeWorldIndicators and DamageLifeWorldIndicators:GetRoleName(e.name,e.class)
        if not c.healersOnly or role=="HEALER" then display[#display+1]=e end
    end
    local count=demo and 5 or #display
    frame.filter:SetText(c.healersOnly and "Целители / показать всех" or "Все / только целители")
    frame:SetSize(count>20 and 464 or 236,94+math.min(20,count)*26)
    frame.title:SetWidth(count>20 and 448 or 220); frame.note:SetWidth(count>20 and 448 or 220)
    frame.title:SetText((demo and "ПРЕДПРОСМОТР" or "ПРОТИВНИКИ").." / "..count)
    frame.note:SetText(not demo and not teamKnown and "Ожидаем подтверждение команды" or count==0 and (c.healersOnly and "Целители пока не определены" or "Ожидаем состав от сервера") or "ЛКМ — цель. Перенос за заголовок.")
    for i,row in ipairs(rows) do
        local e=display[i]
        if demo and i<=5 then e={name="Пример "..i,class=({"PRIEST","WARRIOR","DRUID","MAGE","SHAMAN"})[i]} end
        if i<=count and e then
            row.enemy=e.name; row.class=e.class; row.focus:SetText(demo and tostring(i) or ""); row.focusCount=demo and i or 0
            row.nameText:SetText(e.name); row.health:SetText(demo and (100-i*9).."%" or "—"); row.bar:Hide()
            indicators(row,demo and ({"HEALER","MELEE","TANK","RANGED","HEALER"})[i] or nil,demo and i==2)
            row:SetAttribute("macrotext",not demo and "/targetexact "..e.name or nil)
            local col=RAID_CLASS_COLORS[e.class] or {r=0.8,g=0.8,b=0.8}
            row.nameText:SetTextColor(col.r,col.g,col.b)
            row:Show()
        else row.enemy=nil; row:SetAttribute("macrotext",nil); row:Hide() end
    end
    frame:Show(); dirty=false
end
local function unitName(unit)
    local name,realm=UnitName(unit)
    if name and realm and realm~="" then return name.."-"..realm end
    return name
end
function R:FocusCounts()
    local counts,seen={},{}
    local raid=GetNumRaidMembers and GetNumRaidMembers() or 0
    local n=raid>0 and raid or (GetNumPartyMembers and GetNumPartyMembers() or 0)
    for i=0,math.min(40,n) do
        local unit=i==0 and "player" or (raid>0 and "raid" or "party")..i
        local guid=UnitGUID and UnitGUID(unit)
        if guid and not seen[guid] then
            seen[guid]=true; local target=unit.."target"
            if UnitExists(target) and (not UnitIsPlayer or UnitIsPlayer(target)) then
                local name=unitName(target); if name then counts[name]=(counts[name] or 0)+1 end
            end
        end
    end
    return counts
end
local function paint()
    if not frame or not active then return end
    local counts=R:FocusCounts()
    local selected=unitName("target")
    if R:Config().healersOnly then
        local signature=""
        for _,e in ipairs(entries) do
            if DamageLifeWorldIndicators:GetRoleName(e.name,e.class)=="HEALER" then signature=signature..e.name..";" end
        end
        if signature~=R.healerSignature then R.healerSignature=signature;dirty=true end
    end
    frame.filter:EnableMouse(not combat())
    for _,row in ipairs(rows) do
        if row.enemy then
            local targetName=selected and selected:match("^[^%-]+")
            local selectedRow=selected==row.enemy
            if not selectedRow and targetName and not selected:find("-",1,true) then
                local matches=0
                for _,e in ipairs(entries) do if e.name:match("^[^%-]+") == targetName then matches=matches+1 end end
                selectedRow=matches==1 and row.enemy:match("^[^%-]+") == targetName
            end
            row.bg:SetVertexColor(selectedRow and .60 or .13,selectedRow and .30 or .14,selectedRow and .06 or .16,.85)
            row.focusCount=counts[row.enemy] or 0
            local focusText=row.focusCount>0 and tostring(row.focusCount) or ""
            if row.focus:GetText()~=focusText then row.focus:SetText(focusText) end
            local unit
            for _,candidate in ipairs(healthUnits) do
                if UnitExists(candidate) and unitName(candidate)==row.enemy then unit=candidate; break end
            end
            if unit and UnitHealthMax(unit)>0 then
                local fraction=math.max(0,math.min(1,UnitHealth(unit)/UnitHealthMax(unit)))
                local healthText=math.floor(fraction*100+0.5).."%"
                if row.health:GetText()~=healthText then row.health:SetText(healthText) end
                row.bar:SetWidth(math.max(1,220*fraction)); row.bar:SetVertexColor(0.65,0.27,0.05,0.7); row.bar:Show()
            else if row.health:GetText()~="—" then row.health:SetText("—") end; row.bar:Hide() end
            local role=DamageLifeWorldIndicators and DamageLifeWorldIndicators:GetRoleName(row.enemy,row.class,unit and UnitGUID(unit))
            local flag=DamageLifeBGTimers and DamageLifeBGTimers:IsFlagCarrier(row.enemy)
            if unit and UnitBuff then
                for i=1,40 do
                    local name,_,_,_,_,_,_,_,_,_,id=UnitBuff(unit,i)
                    if not name then break end
                    if id==23333 or id==23335 or id==34976 then flag=true; break end
                end
            end
            indicators(row,role,flag)
        end
    end
    if dirty and combat() then frame.note:SetText("Изменения списка — после боя") end
end
function R:Refresh()
    local was=active
    active=select(2,IsInInstance())=="pvp" and self:Config().enabled and DamageLifeDB.enabled~=false
    if not active then entries={}; if was then previewUntil=0 end end
    if active then if not was then nextRequest=0 end; self:ReadScores() end
    dirty=true; render()
end
function R:EndPreview()
    previewUntil=0;dirty=true;if not combat() then render() end
end
function R:Preview()
    if combat() or active then return end
    previewUntil=GetTime()+20; dirty=true; render()
end
local driver=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","ZONE_CHANGED_NEW_AREA","UPDATE_BATTLEFIELD_SCORE","PLAYER_REGEN_ENABLED","RAID_ROSTER_UPDATE","PARTY_MEMBERS_CHANGED"}) do driver:RegisterEvent(event) end
driver:SetScript("OnEvent",function(_,event)
    if event=="UPDATE_BATTLEFIELD_SCORE" then R:ReadScores()
    else
        if event=="PLAYER_ENTERING_WORLD" then active=false; entries={}; previewUntil=0 end
        R:Refresh()
    end
end)
driver:SetScript("OnUpdate",function()
    local now=GetTime()
    if now<nextPaint then return end; nextPaint=now+0.5
    local wanted=select(2,IsInInstance())=="pvp" and R:Config().enabled and DamageLifeDB.enabled~=false
    if not not wanted~=not not active then R:Refresh() end
    if active and now>=nextRequest then
        nextRequest=now+5
        if SetBattlefieldScoreFaction then SetBattlefieldScoreFaction() end
        if RequestBattlefieldScoreData then RequestBattlefieldScoreData() end
    end
    if previewUntil>0 and now>=previewUntil then previewUntil=0; dirty=true end
    if dirty then render() end
    if active then paint() end
end)
SLASH_DAMAGELIFEROSTER1="/dlbg"
SlashCmdList.DAMAGELIFEROSTER=function() R:Preview() end
