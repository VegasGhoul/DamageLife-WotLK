
DamageLifeReleaseGuide={}
local G=DamageLifeReleaseGuide
local timer=CreateFrame("Frame")
local font="Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf"
local function say(text) DEFAULT_CHAT_FRAME:AddMessage("DamageLife: "..text) end
local function memory()
    if not UpdateAddOnMemoryUsage or not GetAddOnMemoryUsage then return nil end
    UpdateAddOnMemoryUsage()
    return GetAddOnMemoryUsage("DamageLife")
end
function G:StartMeasure()
    if self.sample then say("Замер уже идёт. /dlmeasure stop — завершить.");return end
    self.sample={at=GetTime(),sum=0,count=0,min=math.huge,max=0,memory=memory(),zone=GetZoneText and GetZoneText() or "неизвестно"}
    local elapsed=0
    timer:SetScript("OnUpdate",function(_,delta)
        elapsed=elapsed+delta;if elapsed<1 then return end;elapsed=0
        local s=G.sample;if not s then return end
        local fps=GetFramerate and GetFramerate()
        if type(fps)=="number" and fps>0 and fps<10000 then
            s.sum=s.sum+fps;s.count=s.count+1;s.min=math.min(s.min,fps);s.max=math.max(s.max,fps)
        end
        if GetTime()-s.at>=1800 then G:StopMeasure() end
    end)
    say("Замер начат: FPS раз в секунду, память в начале и конце. /dlmeasure stop после БГ.")
end
function G:StopMeasure()
    local s=self.sample;if not s then say("Нет активного замера. /dlmeasure start — начать.");return end
    self.sample=nil;timer:SetScript("OnUpdate",nil)
    local finish=memory()
    local lines={"DamageLife "..tostring(GetAddOnMetadata("DamageLife","Version")),
        "Замер: "..s.zone.."; секунд: "..math.floor(GetTime()-s.at).."; отсчётов FPS: "..s.count}
    if s.count>0 then lines[#lines+1]=string.format("FPS: среднее %.1f; минимум %.1f; максимум %.1f",s.sum/s.count,s.min,s.max)
    else lines[#lines+1]="Недостаточно отсчётов FPS." end
    if s.memory and finish then lines[#lines+1]=string.format("Память DamageLife: начало %.0f КБ; конец %.0f КБ; изменение %+.0f КБ",s.memory,finish,finish-s.memory) end
    lines[#lines+1]="FPS относится ко всей игре. Это не сравнение с отключённым аддоном; рост памяти сам по себе не доказывает утечку. CPU не измерялся."
    DamageLifeDB.releaseMeasurement=table.concat(lines,"\n")
    say("Замер завершён. /dlmeasure report — открыть результат. Автоматической отправки нет.")
end
function G:Report()
    if not self.report then
        local f=CreateFrame("Frame","DamageLifeReleaseReport",UIParent);self.report=f
        f:SetSize(620,320);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG");f:EnableMouse(true)
        f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
        f:SetBackdropColor(.05,.05,.06,1);f:SetBackdropBorderColor(1,.45,.08,1)
        local close=CreateFrame("Button",nil,f,"UIPanelCloseButton");close:SetPoint("TOPRIGHT")
        local box=CreateFrame("EditBox",nil,f);self.reportBox=box;box:SetMultiLine(true);box:SetAutoFocus(false)
        box:SetFont(font,13,"");box:SetSize(570,260);box:SetPoint("TOPLEFT",20,-35)
        box:SetScript("OnEscapePressed",function() f:Hide() end)
        f:SetScript("OnHide",function() box:ClearFocus() end)
    end
    self.reportBox:SetText((DamageLifeDB.releaseMeasurement or "Замер ещё не выполнен: /dlmeasure start, затем /dlmeasure stop.").."\n\nCtrl+A, Ctrl+C — скопировать результат.")
    self.report:Show()
end
function G:Open()
    if InCombatLockdown() then say("Памятка доступна вне боя: /dlstart.");return end
    DamageLifeDB.releaseGuideSeen=true
    if self.window then self.window:Show();return end
    local f=CreateFrame("Frame","DamageLifeReleaseGuideWindow",UIParent);self.window=f
    f:SetSize(620,440);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG");f:EnableMouse(true);f:SetClampedToScreen(true)
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    f:SetBackdropColor(.05,.05,.06,.98);f:SetBackdropBorderColor(1,.45,.08,1)
    local function text(value,y,size)
        local t=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");t:SetFont(font,size or 13,"");t:SetPoint("TOPLEFT",20,y);t:SetWidth(580);t:SetJustifyH("LEFT");t:SetWordWrap(true);t:SetText(value);return t
    end
    text("DAMAGELIFE / Быстрый старт",-20,19):SetTextColor(1,.55,.15)
    text("1. Расположите окна под свой интерфейс. Предпросмотр показывает примеры; для завершения нажмите «Закрепить окна».",-65)
    text("2. В бою: плюс отмечает целителя; цвет различает стороны. Яркая защита действует сейчас; ~ означает расчёт, а не гарантию готовности.",-123)
    text("3. Если информации много, откройте настройки боя и проекта. Сначала оставьте только то, что помогает лично вам.",-191)
    local function button(label,x,y,action)
        local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate");b:SetPoint("TOPLEFT",x,y);b:SetSize(185,28);b:SetText(label);b:SetScript("OnClick",action)
        if DamageLifeTheme then DamageLifeTheme:StyleButton(b) end
    end
    button("Расставить окна",20,-255,function() local wasOpen=DamageLifeCompletion.layout;local ok,msg=DamageLifeCompletion:BeginLayout();if not ok then say(msg) elseif not wasOpen then G.ownsLayout=true end end)
    button("Закрепить окна",217,-255,function() DamageLifeCompletion:EndLayout();G.ownsLayout=nil end)
    button("Настройки боя",414,-255,function() DamageLifeCombatReview:Open();f:Hide() end)
    button("Проект и наборы",20,-297,function() DamageLifeProject:Show();f:Hide() end)
    button("Начать замер",217,-297,function() G:StartMeasure() end)
    button("Завершить замер",414,-297,function() G:StopMeasure();G:Report() end)
    text("Памятка: /dlstart. Результат замера: /dlmeasure report.",-350)
    f:SetScript("OnHide",function() if G.ownsLayout then DamageLifeCompletion:EndLayout();G.ownsLayout=nil end end)
    local close=CreateFrame("Button",nil,f,"UIPanelCloseButton");close:SetPoint("TOPRIGHT")
end
SLASH_DAMAGELIFESTART1="/dlstart"
SlashCmdList.DAMAGELIFESTART=function() G:Open() end
SLASH_DAMAGELIFEMEASURE1="/dlmeasure"
SlashCmdList.DAMAGELIFEMEASURE=function(msg)
    if msg=="start" then G:StartMeasure() elseif msg=="stop" then G:StopMeasure() elseif msg=="report" then G:Report()
    else say("/dlmeasure start — начать, stop — закончить, report — результат. Максимум 30 минут.") end
end
local events=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PLAYER_REGEN_ENABLED"}) do events:RegisterEvent(event) end
events:SetScript("OnEvent",function()
    if not DamageLifeDB or DamageLifeDB.enabled==false or DamageLifeDB.releaseGuideSeen then return end
    if InCombatLockdown() or IsInInstance() then return end
    DamageLifeDB.releaseGuideSeen=true;G:Open()
end)
