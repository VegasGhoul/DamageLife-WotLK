
DamageLifeProject={}
local P=DamageLifeProject
local themes={Fire={1,.48,.12},Graphite={.65,.70,.78},Alliance={.18,.52,1},Horde={.9,.18,.14}}
local presets={
 {name="Минимализм",text="Одна карточка цели; список противников скрыт; часы и точки сохранены.",count=1,roster=false,team=false},
 {name="Рейд-лидер",text="Три карточки; список противников и совместные функции включены.",count=3,roster=true,team=true},
 {name="Целитель",text="Две карточки; внешние метки целителей, карта и список противников включены.",count=2,roster=true,team=true},
 {name="Фокус урона",text="Пять карточек; список противников и общий фокус доступны.",count=5,roster=true,team=false},
}
local names={"DamageLifeSaveWidget","DamageLifeTargetWindow1","DamageLifeTargetWindow2","DamageLifeTargetWindow3","DamageLifeTargetWindow4","DamageLifeTargetWindow5","DamageLifeSwitchOverlay","DamageLifeTargetEventOverlay","DamageLifeCastAlert","DamageLifeCritAdvisor","DamageLifeTacticalStatus","DamageLifeBGTimerMover","DamageLifeBGVictoryClock","DamageLifeEnemyRoster"}
local attached,undo={},{}
local guard=false
local function cfg()
    DamageLifeDB=DamageLifeDB or {}; DamageLifeDB.project=DamageLifeDB.project or {}
    local c=DamageLifeDB.project; c.layout=c.layout or {}; c.theme=c.theme or "Fire"
    if c.library then DamageLifeDB.projectLibrary=DamageLifeDB.projectLibrary or c.library;c.library=nil end
    DamageLifeDB.projectLibrary=DamageLifeDB.projectLibrary or {}
    c.sound=c.sound or "Calm"; c.volume=tonumber(c.volume) or 50
    return c
end
local function copy(t) if type(t)~="table" then return t end; local n={}; for k,v in pairs(t) do n[k]=copy(v) end; return n end
local function locked() return InCombatLockdown and InCombatLockdown() end
local function position(f)
    local scale=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
    return {x=f:GetLeft()*scale,y=f:GetTop()*scale-UIParent:GetHeight(),scale=f:GetScale()}
end
local function apply(f,p)
    if guard or f.dlSafeAnchor or type(p)~="table" or locked() or type(p.x)~="number" or type(p.y)~="number" or p.x~=p.x or p.y~=p.y then return end
    local scaleValue=tonumber(p.scale) or 1
    if scaleValue~=scaleValue or math.abs(p.x)>100000 or math.abs(p.y)>100000 then return end
    p.scale=math.max(.3,math.min(2.7,scaleValue))
    if f:GetLeft() and f:GetTop() then local old=position(f);if math.abs(old.x-p.x)<.1 and math.abs(old.y-p.y)<.1 and math.abs(old.scale-(p.scale or 1))<.001 then return end end
    guard=true
    f:SetScale(p.scale)
    local scale=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
    f:ClearAllPoints(); f:SetPoint("TOPLEFT",UIParent,"TOPLEFT",p.x/scale,p.y/scale)
    guard=false
end
function P:Checkpoint()
    if locked() then return end
    local snapshot=copy(cfg().layout)
    for name,f in pairs(attached) do if f:IsShown() and f:GetLeft() then snapshot[name]=position(f) end end
    undo[#undo+1]={layout=snapshot,panel=DamageLifeDB.bgTimers and DamageLifeDB.bgTimers.panelScale,clock=DamageLifeDB.bgTimers and DamageLifeDB.bgTimers.clockScale,roster=DamageLifeDB.bgRoster and DamageLifeDB.bgRoster.scale}; if #undo>20 then table.remove(undo,1) end
end
function P:Undo()
    if locked() or #undo==0 then return end
    local old=table.remove(undo);cfg().layout=old.layout
    if DamageLifeBGTimers then
        if old.panel then DamageLifeBGTimers:SetPanelScale(old.panel) end
        if old.clock then DamageLifeBGTimers:SetClockScale(old.clock) end
    end
    if old.roster and DamageLifeDB.bgRoster then DamageLifeDB.bgRoster.scale=old.roster end
    for name,p in pairs(cfg().layout) do if attached[name] then apply(attached[name],p) end end
end
function P:Discover()
    for _,name in ipairs(names) do
        local f=_G[name]
        if f and not attached[name] then
            attached[name]=f
            if f.HookScript then
                f:HookScript("OnShow",function() if not locked() then apply(f,cfg().layout[name]) end end)
                f:HookScript("OnDragStart",function() if DamageLifeCompletion.layout then P:Checkpoint() end end)
                f:HookScript("OnDragStop",function(self)
                    if DamageLifeCompletion.layout and not locked() and self:GetLeft() then cfg().layout[name]=position(self); apply(self,cfg().layout[name]) end
                end)
            end
            if hooksecurefunc then
                hooksecurefunc(f,"SetPoint",function() if not guard and not (MouseIsOver and MouseIsOver(f)) then apply(f,cfg().layout[name]) end end)
            end
        end
    end
end
function P:StoreLayout(frame)
    if locked() or not frame or not frame:GetLeft() then return end
    local name=frame:GetName();if name then cfg().layout[name]=position(frame) end
end
function P:Align()
    if locked() then return end
    self:Checkpoint(); local x
    for _,f in pairs(attached) do if f:IsShown() and f:GetLeft() then local p=position(f); x=math.min(x or p.x,p.x) end end
    if not x then return end
    for name,f in pairs(attached) do if f:IsShown() and f:GetLeft() then local p=position(f); p.x=x; cfg().layout[name]=p; apply(f,p) end end
end
function P:Scale(name,delta)
    local f=attached[name]; if not f or locked() or not f:IsShown() or not f:GetLeft() or not f:GetTop() then return end
    self:Checkpoint(); local p=position(f);local before=p.scale;p.scale=math.max(.5,math.min(1.5,p.scale+delta))
    if name=="DamageLifeBGTimerMover" and DamageLifeBGTimers then
        DamageLifeBGTimers:SetPanelScale(p.scale)
        local clock=cfg().layout.DamageLifeBGVictoryClock
        if clock then clock.scale=clock.scale*p.scale/before end
    elseif name=="DamageLifeBGVictoryClock" and DamageLifeBGTimers then
        DamageLifeBGTimers:SetClockScale(p.scale/DamageLifeBGTimers:GetPanelScale());p.scale=f:GetScale()
    elseif name=="DamageLifeEnemyRoster" and DamageLifeDB.bgRoster then DamageLifeDB.bgRoster.scale=p.scale end
    cfg().layout[name]=p; apply(f,p)
end
function P:Theme(key)
    local color=themes[key]; if not color then return end
    cfg().theme=key
    if DamageLifeTheme then
        DamageLifeTheme.colors.gold={color[1],color[2],color[3],1}
        DamageLifeTheme.colors.goldSoft={color[1]*.7,color[2]*.7,color[3]*.7,1}
        if DamageLifeTheme.RefreshAccents then DamageLifeTheme:RefreshAccents() end
    end
    for _,f in pairs(attached) do if f.SetBackdropBorderColor then f:SetBackdropBorderColor(color[1],color[2],color[3],.85) end end
end
function P:ApplyPreset(i)
    if locked() then return false end
    local p=presets[i]; if not p then return false end
    self.presetBackup={code=self:Export(),team=copy(DamageLifeDB.teamplay)}
    DamageLifeDB.targetWindowCount=p.count
    DamageLifeDB.bgRoster=DamageLifeDB.bgRoster or {}; DamageLifeDB.bgRoster.enabled=p.roster
    DamageLifeDB.teamplay=DamageLifeDB.teamplay or {}; DamageLifeDB.teamplay.enabled=p.team
    DamageLifeDB.worldIndicators=DamageLifeDB.worldIndicators or {}; DamageLifeDB.worldIndicators.healers=true; DamageLifeDB.worldIndicators.map=true
    DamageLifeAutoProfiles:Refresh(); return true
end
function P:Export()
    cfg()
    local ok,code=pcall(DamageLifeProfiles.Export,DamageLifeProfiles)
    if not ok then error(code) end; return code
end
function P:Import(code)
    cfg();local library=DamageLifeDB.projectLibrary
    local ok,msg=DamageLifeAutoProfiles:Apply(code)
    DamageLifeDB.projectLibrary=library; return ok,msg
end
local function cleanText(value,limit)
    local text=tostring(value or ""):gsub("[\r\n|]"," ")
    if #text>limit then text=text:sub(1,limit);text=text:gsub("[\194-\244][\128-\191]*$","") end
    return text
end
function P:SaveLibrary(title,author,role,description,code,version)
    cfg();local library=DamageLifeDB.projectLibrary
    version=version or GetAddOnMetadata("DamageLife","Version")
    if type(version)~="string" or #version>40 or not version:match("^%d+%.%d+%.%d+") then return false,"Некорректная версия набора" end
    code=code or self:Export();local bytes=#code
    for _,item in ipairs(library) do bytes=bytes+#item.code end
    if #library>=30 or bytes>1000000 then return false,"Библиотека заполнена (30 наборов или 1 МБ). Удалите ненужный набор." end
    if #code>200000 or code:sub(1,4)~="DL3|" then return false,"Нужен код DL3 до 200 КБ" end
    library[#library+1]={title=cleanText(title or "Мой набор",100),author=cleanText(author,80),role=cleanText(role or "Любая",60),description=cleanText(description,500),version=version,code=code}
    return true
end
function P:LibraryCode(item)
    return table.concat({"DLSET1",item.title,item.author,item.role,item.version,item.description or "",item.code},"\n")
end
function P:ReadLibraryCode(code)
    if type(code)~="string" or #code>202000 then return false,"Слишком большой набор" end
    local title,author,role,version,description,profile=code:match("^DLSET1\n([^\n]*)\n([^\n]*)\n([^\n]*)\n([^\n]*)\n([^\n]*)\n(DL3|[^\n]+)$")
    if not profile then return false,"Нужен полный код набора DLSET1" end
    return self:SaveLibrary(title,author,role,description,profile,version)
end
function P:UndoPreset()
    if locked() or not self.presetBackup then return end
    local old=self.presetBackup;local ok=self:Import(old.code)
    if ok then DamageLifeDB.teamplay=copy(old.team);self.presetBackup=nil end
end
function P:GongPath()
    local c=cfg(); if c.sound=="Original" then return end
    if c.sound~="Calm" and c.sound~="Battle" and c.sound~="Minimal" and c.sound~="Custom" then return end
    local volume=c.volume<=25 and 25 or c.volume<=50 and 50 or 100
    return "Interface\\AddOns\\DamageLife\\Sounds\\Project\\"..c.sound..volume..".wav"
end
local function button(parent,text,x,y,w,action)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate"); b:SetPoint("TOPLEFT",x,y); b:SetSize(w,26); b:SetText(text); b:SetScript("OnClick",action); return b
end
function P:Show()
    if locked() then return end
    if self.window then self.window:Show(); return end
    local f=CreateFrame("Frame","DamageLifeProjectWindow",UIParent); self.window=f
    f:SetSize(660,600); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:EnableMouse(true)
    f:SetClampedToScreen(true);f:SetMovable(true);f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) self:StartMoving() end);f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1}); f:SetBackdropColor(.06,.07,.08,.98)
    local title=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("TOPLEFT",16,-16); title:SetText("DAMAGE LIFE · настройки проекта")
    button(f,"Закрыть",545,-10,100,function() DamageLifeCompletion:EndLayout(); f:Hide() end)
    local status=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); status:SetPoint("TOPLEFT",16,-105); status:SetWidth(620); status:SetHeight(44); status:SetJustifyH("LEFT"); status:SetWordWrap(true)
    local chosen=1
    button(f,"Редактор окон",16,-55,155,function()
        local ok,msg=DamageLifeCompletion:BeginLayout(); if not ok then status:SetText(msg); return end
        if DamageLifeBattlegroundRoster then DamageLifeBattlegroundRoster:Preview() end
        P:Discover(); status:SetText("Перетаскивайте окна. Привязка слева. Настройки сохраняются автоматически.")
    end)
    button(f,"Выровнять слева",180,-55,155,function() P:Align() end)
    button(f,"Отменить движение",344,-55,155,function() P:Undo() end)
    button(f,"Готово",508,-55,130,function() DamageLifeCompletion:EndLayout() end)
    local labels={"Счётчик спасений","Карточка цели 1","Карточка цели 2","Карточка цели 3","Карточка цели 4","Карточка цели 5","Смена цели","События цели","Важный каст","Подсказка крита","Дистанция и защиты цели","Точки и прогноз БГ","Часы БГ","Список противников"}
    button(f,"Выбрать окно",16,-150,175,function() chosen=chosen%#names+1; status:SetText(labels[chosen]) end)
    button(f,"Масштаб −",200,-150,130,function() P:Scale(names[chosen],-.05) end)
    button(f,"Масштаб +",340,-150,130,function() P:Scale(names[chosen],.05) end)
    for i,key in ipairs({"Fire","Graphite","Alliance","Horde"}) do local k=key; button(f,({"Огонь","Графит","Альянс","Орда"})[i],16+(i-1)*158,-190,150,function() P:Theme(k) end) end
    local preset=1
    button(f,"Выбрать набор",16,-235,175,function() preset=preset%#presets+1; status:SetText(presets[preset].name..": "..presets[preset].text) end)
    button(f,"Предпросмотр",200,-235,130,function() status:SetText(presets[preset].name..": "..presets[preset].text); P:PreviewPreset(preset) end)
    button(f,"Применить набор",340,-235,150,function() if P:ApplyPreset(preset) then status:SetText("Применён набор: "..presets[preset].name) end end)
    button(f,"Отменить набор",500,-235,140,function() P:UndoPreset() end)
    local edit=CreateFrame("EditBox",nil,f,"InputBoxTemplate"); edit:SetMultiLine(true); edit:SetAutoFocus(false); edit:SetSize(610,105); edit:SetPoint("TOPLEFT",24,-320); edit:SetFontObject(GameFontHighlightSmall); edit:SetMaxLetters(200000)
    button(f,"Код настроек",16,-280,150,function() edit:SetText(P:Export()); edit:HighlightText(); edit:SetFocus() end)
    button(f,"Импорт кода",174,-280,145,function() local ok,msg=P:Import(edit:GetText()); status:SetText(ok and "Настройки импортированы" or tostring(msg)) end)
    button(f,"Сохранить в библиотеку",328,-280,210,function() P:LibraryWindow() end)
    local lib=0
    button(f,"Набор библиотеки",16,-442,190,function() local list=DamageLifeDB.projectLibrary; if #list==0 then status:SetText("Библиотека пуста"); return end; lib=lib%#list+1; local p=list[lib]; edit:SetText(p.code); status:SetText(p.title.." · "..p.author.." · "..p.role.." · "..p.version) end)
    for i,key in ipairs({"Calm","Battle","Minimal","Original","Custom"}) do local k=key; button(f,({"Спокойный","Боевой","Минимальный","Исходный","Свой"})[i],16+(i-1)*126,-487,118,function() cfg().sound=k; DamageLifeAbilitySounds:PreviewGong("CONTROL") end) end
    button(f,"Громкость",16,-530,180,function() cfg().volume=cfg().volume==25 and 50 or cfg().volume==50 and 100 or 25; status:SetText("Громкость новых сигналов: "..cfg().volume.."%"); DamageLifeAbilitySounds:PreviewGong("CONTROL") end)
    local safety=button(f,"",215,-530,280,function()
        local c=DamageLifeCombatAdvisor:TacticalSettings();c.targetSafety=c.targetSafety==false
        status:SetText(c.targetSafety and "Краткие сигналы иммунитета и отражения включены" or "Сигналы иммунитета и отражения выключены")
    end)
    safety:SetText("Иммунитет / отражение: вкл./выкл.")
    button(f,"Уменьшить анимации: вкл./выкл.",215,-568,310,function() cfg().reduceMotion=not cfg().reduceMotion;status:SetText(cfg().reduceMotion and "Декоративные переходы и вспышки кнопок отключены" or "Декоративные анимации включены") end)
    status:SetText("/dlproject — редактор, темы, наборы и библиотека. Для переноса используйте код настроек.")
end
local driver=CreateFrame("Frame"); local elapsed=0
driver:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt; if elapsed<1 then return end; elapsed=0
    if locked() then return end
    P:Discover()
    for name,p in pairs(cfg().layout) do local f=attached[name]; if f and f:IsShown() and not (DamageLifeCompletion and DamageLifeCompletion.layout) then apply(f,p) end end
end)
driver:RegisterEvent("PLAYER_LOGIN")
driver:SetScript("OnEvent",function()
    P:Discover();P:Theme(cfg().theme)
end)
SLASH_DAMAGELIFEPROJECT1="/dlproject"; SlashCmdList.DAMAGELIFEPROJECT=function() P:Show() end
