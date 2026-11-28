

DamageLifeCompletion = DamageLifeCompletion or {}

local C = DamageLifeCompletion
C.VERSION = "0.3.66"
C.SCHEMA = 3

local function ensureDB()
    if not DamageLifeDB then return false end
    DamageLifeDB.completion = DamageLifeDB.completion or {}
    DamageLifeDB.completion.schema = C.SCHEMA
    DamageLifeDB.completion.specDetection = DamageLifeDB.completion.specDetection ~= false
    DamageLifeDB.completion.targetEvaluation = DamageLifeDB.completion.targetEvaluation ~= false
    DamageLifeDB.completion.voiceNotifications = DamageLifeDB.completion.voiceNotifications ~= false
    DamageLifeDB.completion.switchVoice = DamageLifeDB.completion.switchVoice ~= false
    return true
end

function C:Repair()
    if not ensureDB() then return false end
    if type(DamageLifeDB.targetWindowPositions) ~= "table" then DamageLifeDB.targetWindowPositions = {} end
    DamageLifeDB.targetWindowCount = math.max(1, math.min(5, math.floor(tonumber(DamageLifeDB.targetWindowCount) or 1)))
    if type(DamageLifeDB.specializationDatabase) ~= "table" then DamageLifeDB.specializationDatabase = {} end
    return true
end

function C:IsReady()
    return ensureDB() and DamageLifeSpecDatabase and type(DamageLifeSpecDatabase.specs) == "table"
end

function C:GetSpecCount()
    if not DamageLifeSpecDatabase or type(DamageLifeSpecDatabase.specs) ~= "table" then return 0 end
    return #DamageLifeSpecDatabase.specs
end

C:Repair()

function C:BeginLayout()
    if self.layout then return true end
    if InCombatLockdown and InCombatLockdown() then return false,"Расстановка доступна вне боя." end
    local a=DamageLifeDB.combatAdvisor or {}
    self.layout={target=DamageLifeDB.targetWindowLocked, switch=DamageLifeDB.switchOverlayLocked, widget=DamageLifeDB.widgetLocked,
        cast=a.cast and a.cast.locked, crit=a.crit and a.crit.locked}
    DamageLifeTargetWindowManager:SetLayout(false)
    DamageLifeTW_SetSwitchLayout(false)
    DamageLifeTargetWindowManager:ShowPreview()
    DamageLife:SetWidgetLocked(false)
    DamageLifeTW.SetEventPreview(true)
    if DamageLifeCombatAdvisor then
        DamageLifeCombatAdvisor:SetLocked("cast",false); DamageLifeCombatAdvisor:SetLocked("crit",false)
        DamageLifeCombatAdvisor:SetLayoutPreview(true)
    end
    if DamageLifeBGTimers then DamageLifeBGTimers:SetLayoutPreview(true) end
    return true
end

function C:EndLayout()
    local saved=self.layout
    if not saved then return end
    self.layout=nil
    if DamageLifeBattlegroundRoster then DamageLifeBattlegroundRoster:EndPreview() end
    DamageLifeTargetWindowManager:HidePreview()
    DamageLifeTargetWindowManager:SetLayout(saved.target==true)
    DamageLifeTW_SetSwitchLayout(saved.switch~=false)
    DamageLifeSwitchOverlay:Hide()
    DamageLife:FinishWidgetLayout(saved.widget)
    DamageLifeDB.switchOverlayLocked=saved.switch
    DamageLifeTW.SetEventPreview(false)
    if DamageLifeCombatAdvisor then
        DamageLifeCombatAdvisor:SetLayoutPreview(false)
        DamageLifeCombatAdvisor:SetLocked("cast",saved.cast~=false); DamageLifeCombatAdvisor:SetLocked("crit",saved.crit~=false)
    end
    if DamageLifeBGTimers then DamageLifeBGTimers:SetLayoutPreview(false) end
end

function C:GetDiagnostics()
    local lines={"DamageLife "..tostring(GetAddOnMetadata("DamageLife","Version"))}
    local s=DamageLifeTargetEvaluator and DamageLifeTargetEvaluator.switchState or {}
    lines[#lines+1]="SWITCH: "..(s.reason or "Ожидание боевой цели")
    lines[#lines+1]="Текущая: "..tostring(s.currentScore or "—").."; кандидат: "..tostring(s.bestScore or "—").."; разница: "..tostring(s.delta or 0).."; требуется: "..tostring(s.margin or 20)
    local guid=UnitGUID("target")
    if guid then
        local _,class=UnitClass("target")
        local spec=DamageLifeTW.targetWindowDetectSpec("target",guid,class)
        local role=DamageLifeTW.targetWindowRoleData(class,spec)
        local defs=DamageLifeTW.targetWindowGetPriorityLists(class,role)
        DamageLifeTW.targetWindowRefreshAuraCache("target",guid,false)
        local counts={READY=0,ACTIVE=0,CD=0,UNKNOWN=0}
        for _,id in ipairs(defs) do local _,_,state=DamageLifeTW.targetWindowGetDefensiveState("target",guid,id); counts[state]=(counts[state] or 0)+1 end
        lines[#lines+1]="Цель: "..tostring(UnitName("target")).."; специализация: "..tostring(spec or "UNKNOWN")
        lines[#lines+1]="Защиты: активны "..counts.ACTIVE.."; КД "..counts.CD.."; готовы "..counts.READY.."; неизвестны "..counts.UNKNOWN
    else lines[#lines+1]="Цель не выбрана. Неизвестные защиты не считаются готовыми." end
    if DamageLifeAbilitySounds then
        lines[#lines+1]="Звук: "..DamageLifeAbilitySounds:GetNotificationMode().."; голос "..(DamageLifeAbilitySounds:IsVoiceEnabled() and "вкл." or "выкл.")
        lines[#lines+1]=DamageLifeAbilitySounds:GetQueueStatus()
    end
    if DamageLifeBGTimers then lines[#lines+1]=DamageLifeBGTimers:GetDiagnostics() end
    return table.concat(lines,"\n")
end

local layoutEvents=CreateFrame("Frame")
layoutEvents:RegisterEvent("PLAYER_REGEN_DISABLED")
layoutEvents:RegisterEvent("PLAYER_ENTERING_WORLD")
layoutEvents:RegisterEvent("PLAYER_LOGOUT")
layoutEvents:SetScript("OnEvent",function() C:EndLayout(); if DamageLifeLayoutToolbar then DamageLifeLayoutToolbar:Hide() end end)



C.errors={}
function C:RecordError(message)
    if type(message)~="string" then return end
    local file,line=message:match("DamageLife[/\\]([%w_/.\\]+%.lua):(%d+)")
    if not file then return end
    local kind="Ошибка Lua"
    if message:find("nil value",1,true) then kind="Обращение к nil"
    elseif message:find("arithmetic",1,true) then kind="Ошибка вычисления"
    elseif message:find("stack overflow",1,true) then kind="Переполнение стека"
    elseif message:find("bad argument",1,true) then kind="Неверный аргумент" end
    local entry=file..":"..line.." — "..kind
    if self.errors[#self.errors]==entry then return end
    if #self.errors>=10 then table.remove(self.errors,1) end
    self.errors[#self.errors+1]=entry
end
function C:GetBugReport()
    local db=DamageLifeDB or {}
    local checker=DamageLifeUpdateChecker
    local lines={"DamageLife — технический отчёт", "Версия: "..tostring(GetAddOnMetadata("DamageLife","Version")),
        "Сборка: "..tostring(GetAddOnMetadata("DamageLife","X-DamageLife-Build") or "не указана")}
    local _,instance=IsInInstance()
    local allowed={none=true,pvp=true,arena=true,party=true,raid=true}
    lines[#lines+1]="Тип локации: "..(allowed[instance] and instance or "unknown")
    local function flag(label,value) lines[#lines+1]=label..": "..(value and "вкл." or "выкл.") end
    flag("Аддон",db.enabled~=false);flag("Окна целей",db.targetAnalysisEnabled~=false)
    flag("БГ",not db.bgTimers or db.bgTimers.enabled~=false)
    local cast=db.combatAdvisor and db.combatAdvisor.cast or {}
    flag("Предупреждения каста",cast.enabled~=false);flag("Тихий режим",cast.quiet==true)
    lines[#lines+1]="Интервал: "..tostring(DamageLifeCombatAdvisor and DamageLifeCombatAdvisor:GetCastSoundInterval() or 1.5)
    if DamageLifeAbilitySounds then
        lines[#lines+1]="Режим звука: "..DamageLifeAbilitySounds:GetNotificationMode()
        flag("Голос",DamageLifeAbilitySounds:IsVoiceEnabled())
        for _,key in ipairs({"CRITICAL","BURST","EXECUTE","CONTROL"}) do flag("Звук "..key,not db.combatSoundEnabled or db.combatSoundEnabled[key]~=false) end
    end
    if checker and checker.lastCheck then
        local check=checker.lastCheck
        lines[#lines+1]="Проверка версий: ответов "..tostring(check.checkedPlayers or 0)..", старее "..tostring(check.older or 0)..", новее "..tostring(check.newer or 0)
    end
    lines[#lines+1]="Ошибки после загрузки диагностики (макс. 10):"
    if #self.errors==0 then lines[#lines+1]="Не зарегистрированы." end
    for _,entry in ipairs(self.errors) do lines[#lines+1]=entry end
    lines[#lines+1]="Переписка, имена и GUID не включены. Отчёт отправляется пользователем вручную."
    return table.concat(lines,"\n")
end
if geterrorhandler and seterrorhandler then
    local previous=geterrorhandler()
    seterrorhandler(function(message)
        pcall(C.RecordError,C,message)
        if previous then return previous(message) end
    end)
end


function C:RecoverWindows()
    if InCombatLockdown and InCombatLockdown() then return false end
    if DamageLifeDB.project then DamageLifeDB.project.layout={} end
    if DamageLifeDB.bgRoster then DamageLifeDB.bgRoster.x=430;DamageLifeDB.bgRoster.y=60 end
    if DamageLifeBattlegroundRoster then DamageLifeBattlegroundRoster:Refresh() end
    if DamageLifeCombatAdvisor then
        DamageLifeCombatAdvisor:ResetPosition("cast");DamageLifeCombatAdvisor:ResetPosition("crit")
        DamageLifeCombatAdvisor:ResetTacticalPosition()
    end
    if DamageLifeTargetWindowManager then DamageLifeTargetWindowManager:ResetPositions() end
    if DamageLifeTW and DamageLifeTW.ResetEventPosition then DamageLifeTW.ResetEventPosition() end
    if DamageLife and DamageLife.ResetWidgetPosition then DamageLife:ResetWidgetPosition() end
    if DamageLifeBGTimers and DamageLifeBGTimers.ResetPosition then DamageLifeBGTimers:ResetPosition() end
    DamageLifeDB.switchOverlayPoint,DamageLifeDB.switchOverlayRelativePoint="TOP","TOP"
    DamageLifeDB.switchOverlayX,DamageLifeDB.switchOverlayY=0,-185
    local f=_G.DamageLifeSwitchOverlay
    if f then f:ClearAllPoints();f:SetPoint("TOP",UIParent,"TOP",0,-185) end
end
SLASH_DAMAGELIFERECOVER1="/dlrecover"
SlashCmdList.DAMAGELIFERECOVER=function() C:RecoverWindows() end
