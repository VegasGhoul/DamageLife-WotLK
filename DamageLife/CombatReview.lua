
DamageLifeCombatReview = {}
local C = DamageLifeCombatReview
C.slots = {}
local font = "Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf"
function C:Config()
    DamageLifeDB.combatReview = DamageLifeDB.combatReview or {}
    local c = DamageLifeDB.combatReview
    c.zone = c.zone or {enabled=false, x=0, y=0, width=500, height=280}
    return c
end
function C:CanAdvise()
    if not DamageLifeDB or DamageLifeDB.enabled==false or UnitIsDeadOrGhost("player") then return false end
    if select(2,IsInInstance())=="pvp" and GetBattlefieldWinner then
        local winner=GetBattlefieldWinner()
        if winner==0 or winner==1 then return false end
    end
    return true
end
function C:Record(kind, reason, name)
    local c=self:Config()
    if not c.diagnostics then return end
    local key=kind..":"..tostring(name)..":"..tostring(reason)
    if self.lastRecord==key then return end
    self.lastRecord=key
    c.history=c.history or {}
    if #c.history>=200 then table.remove(c.history,1) end
    c.history[#c.history+1]={time=date("%H:%M:%S"),kind=kind,reason=reason,name=name}
end
function C:Journal()
    local lines={"Последние решения (до 200). Запись включается отдельно; остаётся после /reload."}
    for _,e in ipairs(self:Config().history or {}) do
        lines[#lines+1]=e.time.." / "..e.kind.." / "..(e.name or "").." / "..(e.reason or "")
    end
    return table.concat(lines,"\n")
end

local shareKinds = {"Совет", "Совет снят", "Защита", "Пропуск", "Пауза"}
function C:ShareSummary()
    local history = self:Config().history
    if type(history) ~= "table" then return end
    local counts = {}
    for _, kind in ipairs(shareKinds) do counts[kind] = 0 end
    local total, other = 0, 0
    for index = math.max(1, #history - 199), #history do
        local entry = history[index]
        if type(entry) == "table" then
            total = total + 1
            local kind = entry.kind
            if type(kind) == "string" and counts[kind] then
                counts[kind] = counts[kind] + 1
            else
                other = other + 1
            end
        end
    end
    if total == 0 then return end
    local lines = {"DamageLife · Сводка боевого журнала", "Записей в журнале — " .. total}
    for _, kind in ipairs(shareKinds) do
        if counts[kind] > 0 then lines[#lines + 1] = kind .. " — " .. counts[kind] end
    end
    if other > 0 then lines[#lines + 1] = "Прочие записи — " .. other end
    return table.concat(lines, "\n")
end


function C:GroupTargets(add)
    local raid=GetNumRaidMembers and GetNumRaidMembers() or 0
    local n=raid>0 and raid or (GetNumPartyMembers and GetNumPartyMembers() or 0)
    for i=1,math.min(40,n) do add((raid>0 and "raid" or "party")..i.."target") end
end
function C:FindUnit(guid)
    if not guid then return end
    local found
    local function test(unit) if not found and UnitExists(unit) and UnitGUID(unit)==guid then found=unit end end
    for _,u in ipairs({"target","focus","mouseover"}) do test(u) end
    self:GroupTargets(test)
    return found
end
function C:Assign(slot)
    if not DamageLifeTW.targetWindowIsEnemyPlayer("target") then
        DEFAULT_CHAT_FRAME:AddMessage("DamageLife: сначала выберите живого вражеского игрока."); return false
    end
    self.slots[slot]={guid=UnitGUID("target"),name=UnitName("target")}
    local other=slot==1 and 2 or 1
    if self.slots[other] and self.slots[other].guid==self.slots[slot].guid then self.slots[other]=nil end
    self:Config().manual=true
    DamageLifeTargetWindowManager:Refresh()
    DEFAULT_CHAT_FRAME:AddMessage("DamageLife: "..(slot==1 and "давление — " or "контроль — ")..self.slots[slot].name)
    return true
end
function C:UpdateManual(frames)
    if not self:Config().manual then return false end
    for i,frame in ipairs(frames) do
        if i<=2 then
            local slot=self.slots[i]
            local unit=slot and self:FindUnit(slot.guid)
            if unit and DamageLifeTW.targetWindowIsEnemyPlayer(unit) then
                DamageLifeTW.targetWindowUpdateCard(frame,i,unit,false)
                frame.status:SetText(i==1 and "ЦЕЛЬ ДАВЛЕНИЯ" or "ЦЕЛЬ КОНТРОЛЯ")
            else
                DamageLifeTW.targetWindowClearCard(frame)
                frame.unitGUID=nil; frame:SetHeight(156)
                frame.classIcon:Hide();frame.roleIcon:Hide();frame.spec:Show();frame.healTitle:Hide();frame.defTitle:Hide();frame.burstTitle:Hide()
                frame.name:SetText(slot and slot.name or (i==1 and "Цель давления" or "Цель контроля"))
                frame.hp:SetText("");frame.spec:SetText("");frame.role:SetText("")
                frame.bar:SetValue(0);frame.priority:SetText("");frame.switchText:SetText("")
                frame.summary:SetText(slot and "Цель недоступна: актуальных данных нет" or "Выберите противника и назначьте его в /dlcombat")
                frame.status:SetText(i==1 and "ЦЕЛЬ ДАВЛЕНИЯ" or "ЦЕЛЬ КОНТРОЛЯ")
                if frame.mainState then frame.mainState:Hide() end
                for _,key in ipairs({"attentionText","attentionGlow","attentionBar","attentionFlash","threatBadge"}) do if frame[key] then frame[key]:Hide() end end
                frame:Show()
            end
        else frame:Hide() end
    end
    return true
end

local immunity={[642]=true,[45438]=true}

local maintenance={[974]=true,[32593]=true,[32594]=true,[49283]=true,[49284]=true,[49222]=true,
 [52127]=true,[52129]=true,[52131]=true,[52134]=true,[52136]=true,[52138]=true,[24398]=true,[33736]=true,[57960]=true}
function C:DefensePriority(id,seconds)
    if immunity[id] then return 100 end
    if maintenance[id] or (seconds and seconds>60) then return 0 end
    return 50
end
local specNames={ARMS="Оружие",FURY="Неистовство",PROTECTION="Защита",HOLY="Свет",RETRIBUTION="Воздаяние",
 DISCIPLINE="Послушание",SHADOW="Тьма",ASSASSINATION="Ликвидация",COMBAT="Бой",SUBTLETY="Скрытность",
 ARCANE="Тайная магия",FIRE="Огонь",FROST="Лёд",BLOOD="Кровь",UNHOLY="Нечестивость",
 BEAST_MASTERY="Повелитель зверей",BEASTMASTERY="Повелитель зверей",MARKSMANSHIP="Стрельба",SURVIVAL="Выживание",
 ELEMENTAL="Стихии",ENHANCEMENT="Совершенствование",RESTORATION="Исцеление",BALANCE="Баланс",FERAL="Сила зверя",FERAL_COMBAT="Сила зверя",
 AFFLICTION="Колдовство",DEMONOLOGY="Демонология",DESTRUCTION="Разрушение"}
function C:SpecName(spec)
    return specNames[string.upper(tostring(spec or ""))] or "Специализация неизвестна"
end
function C:DurationText(seconds)
    seconds=math.max(0,math.ceil(seconds))
    if seconds<60 then return seconds.."с" end
    return string.format("%d:%02d",math.floor(seconds/60),seconds%60)
end
function C:MainDefense(unit)
    local guid=unit and UnitGUID(unit)
    if not guid then return end
    local ids=DamageLifeTW.targetWindowRefreshAuraCache(unit,guid,false)
    local best,bestPriority
    local _,class=UnitClass(unit)
    local spec=DamageLifeTW.targetWindowDetectSpec(unit,guid,class)
    local data=DamageLifeTW.targetWindowRoleData(class,spec)
    for id in pairs(ids or {}) do
        local important=immunity[id]
        if not important then
            for _,def in ipairs(data and data.defensives or {}) do if def==id then important=true;break end end
        end
        local priority=self:DefensePriority(id,DamageLifeTW.targetWindowAuraRemaining(guid,id))
        if important and priority>0 and (not bestPriority or priority>bestPriority or (priority==bestPriority and id<best)) then best,bestPriority=id,priority end
    end
    if best then
        local seconds=DamageLifeTW.targetWindowAuraRemaining(guid,best)
        local text=(immunity[best] and "НЕУЯЗВИМОСТЬ: " or "ЗАЩИТА: ")..(GetSpellInfo(best) or tostring(best))
        return text..(seconds and (" / "..math.ceil(seconds).." с") or " / действует"),best,seconds,immunity[best]
    end
end
function C:PressureText()
    if not self:CanAdvise() or not UnitAffectingCombat("player") or not DamageLifeTW.targetWindowIsEnemyPlayer("target") then
        self.pressureKey=nil;return ""
    end
    local text,id=self:MainDefense("target")
    local key=id and (UnitGUID("target")..":"..id)
    if key~=self.pressureKey then
        self.pressureKey=key;self.pressureAt=GetTime()
        if key then self:Record("Защита",text,UnitName("target")) end
    end
    if text and GetTime()-(self.pressureAt or 0)<3 then return text end
    return ""
end
function C:DecorateCard(frame,unit)
    frame.classIcon:Show();frame.roleIcon:Show();frame.defTitle:Show();frame.burstTitle:Show()
    if not frame.mainState then
        frame.mainState=frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        frame.mainState:SetFont(font,14,"OUTLINE");frame.mainState:SetPoint("TOPLEFT",58,-40)
        frame.mainState:SetWidth(345);frame.mainState:SetHeight(16);frame.mainState:SetJustifyH("LEFT")
    end
    local text=self:MainDefense(unit)
    frame.mainState:SetText(text or "");frame.mainState:SetTextColor(1,.8,.3)
    if text then frame.mainState:Show();frame.spec:Hide() else frame.mainState:Hide();frame.spec:Show() end
end


function C:RestorePosition(frame)
    if not frame or not frame.dlSafeAnchor then return end
    local a=frame.dlSafeAnchor;frame.dlSafeAnchor=nil
    frame:ClearAllPoints();frame:SetPoint(unpack(a))
end
local notifications={}
function C:Place(frame)
    if not frame then return end
    self:RestorePosition(frame)
    if frame.IsProtected and frame:IsProtected() then return end
    notifications[frame]=true
    local scale=frame:GetEffectiveScale()/UIParent:GetEffectiveScale()
    local x,y=frame:GetCenter(); if not x then return end
    x,y=x*scale,y*scale
    local w,h=frame:GetWidth()*scale,frame:GetHeight()*scale
    local sw,sh=UIParent:GetWidth(),UIParent:GetHeight()
    local blocks={}
    local z=self:Config().zone
    if z.enabled then blocks[#blocks+1]={sw/2+z.x,sh/2+z.y,z.width,z.height} end
    local function block(other)
        if other~=frame and other.IsShown and other:IsShown() then
            local ox,oy=other:GetCenter()
            if ox and oy then
                local k=other:GetEffectiveScale()/UIParent:GetEffectiveScale()
                blocks[#blocks+1]={ox*k,oy*k,other:GetWidth()*k,other:GetHeight()*k}
            end
        end
    end
    for other in pairs(notifications) do block(other) end
    for i=1,5 do local card=_G["DamageLifeTargetWindow"..i];if card then block(card) end end
    local function fits(px,py)
        if px-w/2<0 or px+w/2>sw or py-h/2<0 or py+h/2>sh then return false end
        for _,b in ipairs(blocks) do
            if math.abs(px-b[1])<(w+b[3])/2+8 and math.abs(py-b[2])<(h+b[4])/2+8 then return false end
        end
        return true
    end
    if fits(x,y) then return end
    local xs,ys={x,w/2,sw-w/2},{y,h/2,sh-h/2}
    for _,b in ipairs(blocks) do
        xs[#xs+1]=b[1]-(b[3]+w)/2-12;xs[#xs+1]=b[1]+(b[3]+w)/2+12
        ys[#ys+1]=b[2]-(b[4]+h)/2-12;ys[#ys+1]=b[2]+(b[4]+h)/2+12
    end
    local best,distance
    for _,px in ipairs(xs) do for _,py in ipairs(ys) do
        local d=(px-x)^2+(py-y)^2
        if (not distance or d<distance) and fits(px,py) then best,distance={px,py},d end
    end end
    if not best then return false end
    frame.dlSafeAnchor={frame:GetPoint(1)}
    frame:ClearAllPoints();frame:SetPoint("CENTER",UIParent,"BOTTOMLEFT",best[1]/scale,best[2]/scale)
end
function C:EditZone()
    if InCombatLockdown() then DEFAULT_CHAT_FRAME:AddMessage("DamageLife: область редактируется вне боя."); return end
    local z=self:Config().zone
    if not self.zoneFrame then
        local f=CreateFrame("Frame",nil,UIParent);self.zoneFrame=f
        f:SetFrameStrata("DIALOG");f:SetMovable(true);f:SetClampedToScreen(true);f:EnableMouse(true);f:RegisterForDrag("LeftButton")
        f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=2})
        f:SetBackdropColor(.1,.2,.2,.25);f:SetBackdropBorderColor(1,.5,.1,1)
        local t=f:CreateFontString(nil,"OVERLAY","GameFontNormal");t:SetPoint("CENTER");t:SetText("Свободная область боя\nПеретащите за середину\nРазмер — в /dlcombat\nПКМ — сохранить и скрыть")
        f:SetScript("OnDragStart",function(s) if not InCombatLockdown() then s:StartMoving() end end)
        f:SetScript("OnDragStop",function(s) s:StopMovingOrSizing();local x,y=s:GetCenter();z.x=x-UIParent:GetWidth()/2;z.y=y-UIParent:GetHeight()/2 end)
        f:SetScript("OnMouseUp",function(s,b) if b=="RightButton" then s:GetScript("OnDragStop")(s);s:Hide() end end)
    end
    self.zoneFrame:SetSize(z.width,z.height);self.zoneFrame:ClearAllPoints();self.zoneFrame:SetPoint("CENTER",UIParent,"CENTER",z.x,z.y);self.zoneFrame:Show()
end
local function label(parent,text,x,y)
    local t=parent:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");t:SetPoint("TOPLEFT",x,y);t:SetFont(font,12,"");t:SetText(text);return t
end
function C:Open()
    if self.window then self.window:Show();return end
    local f=CreateFrame("Frame","DamageLifeCombatReviewSettings",UIParent);self.window=f
    f:SetSize(650,600);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG");f:SetClampedToScreen(true)
    f:EnableMouse(true);f:SetMovable(true);f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(s) s:StartMoving() end);f:SetScript("OnDragStop",function(s) s:StopMovingOrSizing() end)
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    f:SetBackdropColor(.055,.06,.075,.98);f:SetBackdropBorderColor(1,.45,.08,1)
    label(f,"DAMAGELIFE / Бой и читаемость",18,-15):SetTextColor(1,.55,.15)
    local close=CreateFrame("Button",nil,f,"UIPanelCloseButton");close:SetPoint("TOPRIGHT")
    local function button(text,x,y,action)
        local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate");b:SetSize(195,26);b:SetPoint("TOPLEFT",x,y);b:SetText(text);b:SetScript("OnClick",action)
        if DamageLifeTheme and DamageLifeTheme.StyleButton then DamageLifeTheme:StyleButton(b) end
    end
    local function check(text,x,y,get,set)
        local b=CreateFrame("CheckButton",nil,f,"UICheckButtonTemplate");b:SetSize(24,24);b:SetPoint("TOPLEFT",x,y)
        label(b,text,28,-5);b:SetScript("OnShow",function(s) s:SetChecked(get()) end)
        b:SetChecked(get());b:SetScript("OnClick",function(s) set(s:GetChecked() and true or false) end)
    end
    local function slider(text,x,y,min,max,get,set)
        local s=CreateFrame("Slider",nil,f);s:SetPoint("TOPLEFT",x,y);s:SetSize(285,15);s:SetOrientation("HORIZONTAL");s:SetMinMaxValues(min,max);s:SetValueStep(1)
        s:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
        s:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"});s:SetBackdropColor(.22,.22,.24,1)
        local t=label(s,"",0,17)
        s:SetScript("OnValueChanged",function(_,v) v=math.floor(v+.5);t:SetText(text..": "..v);set(v) end)
        s:SetScript("OnShow",function() s:SetValue(get()) end);s:SetValue(get())
    end
    button("Назначить: давление",18,-49,function() self:Assign(1) end)
    button("Назначить: контроль",224,-49,function() self:Assign(2) end)
    button("Очистить обе цели",430,-49,function() self.slots={} end)
    check("Две выбранные цели (вместо автоматических карточек)",18,-84,function() return self:Config().manual end,function(v) self:Config().manual=v;DamageLifeTargetWindowManager:Refresh() end)
    label(f,"Цели назначаются из текущей цели. Горячие клавиши — в стандартных настройках игры.",18,-115)
    check("Не перекрывать область боя",18,-142,function() return self:Config().zone.enabled end,function(v) self:Config().zone.enabled=v end)
    button("Переместить область",430,-140,function() self:EditZone() end)
    label(f,"Если снаружи нет места, всплывающее сообщение не показывается.",20,-172)
    slider("Ширина области",20,-202,200,900,function() return self:Config().zone.width end,function(v) self:Config().zone.width=v;if self.zoneFrame then self.zoneFrame:SetWidth(v) end end)
    slider("Высота области",340,-202,100,500,function() return self:Config().zone.height end,function(v) self:Config().zone.height=v;if self.zoneFrame then self.zoneFrame:SetHeight(v) end end)
    check("Показывать своих целителей",18,-233,function() return DamageLifeWorldIndicators.Config().showFriendly~=false end,function(v) DamageLifeWorldIndicators.Config().showFriendly=v end)
    check("Показывать чужих целителей",338,-233,function() return DamageLifeWorldIndicators.Config().showEnemy~=false end,function(v) DamageLifeWorldIndicators.Config().showEnemy=v end)
    slider("Свой плюс (зелёный, С)",20,-289,16,80,function() return DamageLifeWorldIndicators.Config().friendlySize end,function(v) DamageLifeWorldIndicators.Config().friendlySize=v end)
    slider("Чужой плюс (оранжевый, В)",340,-289,16,80,function() return DamageLifeWorldIndicators.Config().enemySize end,function(v) DamageLifeWorldIndicators.Config().enemySize=v end)
    check("Записывать причины советов (до 200)",18,-319,function() return self:Config().diagnostics end,function(v) self:Config().diagnostics=v;self.lastRecord=nil end)
    local scroll=CreateFrame("ScrollFrame","DamageLifeCombatReviewScroll",f,"UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",18,-357);scroll:SetSize(586,183)
    local edit=CreateFrame("EditBox",nil,scroll);self.logBox=edit;edit:SetMultiLine(true);edit:SetAutoFocus(false);edit:SetWidth(578);edit:SetHeight(3000);edit:SetFont(font,12,"")
    edit:SetScript("OnEscapePressed",function(s) s:ClearFocus() end);scroll:SetScrollChild(edit)
    local shareHint = label(f, "Скопируйте общую сводку без имён игроков.", 225, -557)
    shareHint:SetWidth(385)
    shareHint:SetJustifyH("LEFT")
    local function showJournal()
        edit:ClearFocus()
        edit:SetText(self:Journal())
        scroll:SetVerticalScroll(0)
        shareHint:SetText("Скопируйте общую сводку без имён игроков.")
    end
    button("Обновить журнал",430,-318,showJournal)
    button("Сводка для DLMessenger",18,-549,function()
        local summary = self:ShareSummary()
        edit:ClearFocus()
        edit:SetText(summary or "В журнале пока нет записей. Включите запись советов.")
        scroll:SetVerticalScroll(0)
        if summary then
            edit:SetFocus()
            edit:HighlightText()
            shareHint:SetText("Нажмите Ctrl+C, затем Ctrl+V в DLMessenger.")
        else
            shareHint:SetText("Включите запись советов, чтобы собрать сводку.")
        end
    end)
    showJournal()
    f:SetScript("OnShow",showJournal)
    f:SetScript("OnHide",function() edit:ClearFocus() end)
end
SLASH_DAMAGELIFECOMBATREVIEW1="/dlcombat"
SlashCmdList.DAMAGELIFECOMBATREVIEW=function() C:Open() end
BINDING_NAME_DAMAGELIFE_PRESSURE="Назначить цель давления"
BINDING_NAME_DAMAGELIFE_CONTROL="Назначить цель контроля"
local driver=CreateFrame("Frame")
driver:RegisterEvent("PLAYER_ENTERING_WORLD");driver:RegisterEvent("PLAYER_REGEN_DISABLED")
driver:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_ENTERING_WORLD" then C.slots={};C.lastRecord=nil
    elseif C.zoneFrame then C.zoneFrame:StopMovingOrSizing();C.zoneFrame:Hide() end
end)
