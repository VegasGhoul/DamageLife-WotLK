DamageLifeAbilitySounds = DamageLifeAbilitySounds or {}
local Sounds = DamageLifeAbilitySounds




local runtime = { cooldowns = {}, queue = {}, playingUntil = 0 }

local ROOT = "Interface/AddOns/DamageLife/Sounds/Custom/"
local VOICE_ROOT = "Interface/AddOns/DamageLife/Sounds/VoicePacks/"
local GONG_ROOT = "Interface/AddOns/DamageLife/Sounds/Gongs/"

local VOICE_PACK_FILES = {
    CRITICAL = "CRITICAL.ogg",
    SWITCH = "SWITCH.ogg",
    EXECUTE = "EXECUTE.ogg",
    VULNERABLE = "VULNERABLE.ogg",
    LAST_DEFENSE = "LAST_DEFENSE.ogg",
    DEFENSE_REGAINED = "DEFENSE_REGAINED.ogg",
    BURST = "BURST.ogg",
    CONTROL = "CONTROL.ogg",
}

local voiceEvents = {
    CRITICAL = "CRITICAL.ogg",
    BURST = "BURST.ogg",
    EXECUTE = "EXECUTE.ogg",
    CONTROL = "CONTROL.ogg",
    SWITCH = "SWITCH.ogg",
    SWITCH_EXECUTE = "SWITCH_EXECUTE.ogg",
    SWITCH_VULNERABLE = "SWITCH_VULNERABLE.ogg",
    SWITCH_NO_DEFENSE = "SWITCH_NO_DEFENSE.ogg",
    VULNERABLE = "VULNERABLE.ogg",
    LAST_DEFENSE = "LAST_DEFENSE.ogg",
    DEFENSE_REGAINED = "DEFENSE_REGAINED.ogg",
    LOW_HP = "LOW_HP.ogg",
    KILL = "KILL.ogg",
    INTERRUPT = "INTERRUPT.ogg",
    DISPEL = "DISPEL.ogg",
}

local profiles = { MALE = "Male/" }
local profileLabels = { MALE = "Мужской" }

local priority = {
    SWITCH_EXECUTE = 100,
    SWITCH_VULNERABLE = 95,
    SWITCH_NO_DEFENSE = 94,
    SWITCH = 90,
    EXECUTE = 85,
    LAST_DEFENSE = 80,
    DEFENSE_REGAINED = 78,
    VULNERABLE = 75,
    BURST = 70,
    CONTROL = 60,
    LOW_HP = 50,
    KILL = 45,
    CRITICAL = 20,
    DISPEL = 65,
    INTERRUPT = 64,
}

local cooldowns = {
    SWITCH_EXECUTE=1.0, SWITCH_VULNERABLE=1.0, SWITCH_NO_DEFENSE=1.0,
    SWITCH=1.0, EXECUTE=0.6, LAST_DEFENSE=1.2, VULNERABLE=1.2,
    BURST=1.0, CONTROL=1.0, LOW_HP=2.0, KILL=1.0, CRITICAL=1.5,
}

local function db()
    DamageLifeDB = DamageLifeDB or {}
    DamageLifeDB.voiceNotifications = DamageLifeDB.voiceNotifications or {}
    local v = DamageLifeDB.voiceNotifications
    if v.enabled == nil then v.enabled = DamageLifeDB.voiceEnabled ~= false end
    DamageLifeDB.voiceEnabled = v.enabled ~= false
    if v.switch == nil then v.switch = true end


    local canonicalMode = DamageLifeDB.notificationSoundMode
    if canonicalMode ~= "VOICE" and canonicalMode ~= "GONG" then canonicalMode = v.notificationMode end
    if canonicalMode ~= "VOICE" and canonicalMode ~= "GONG" then canonicalMode = "VOICE" end
    v.notificationMode = canonicalMode
    DamageLifeDB.notificationSoundMode = canonicalMode
    v.profile = "MALE"
    if v.volume == nil then v.volume = 1.0 end

    v.cooldowns, v.queue, v.playingUntil = nil, nil, nil
    return v
end

local function cleanFileName(fileName)
    fileName = tostring(fileName or "")
    fileName = string.match(fileName, "([^\\/]+)$") or ""
    local ext = string.match(string.lower(fileName), "%.([%w]+)$")
    if ext ~= "ogg" and ext ~= "mp3" and ext ~= "wav" then return "" end
    return fileName
end

local function now()
    return GetTime and GetTime() or 0
end

function Sounds:GetVoiceProfile()
    db().profile = "MALE"
    return "MALE"
end

function Sounds:SetVoiceProfile(profile)

    db().profile = "MALE"
end

function Sounds:GetVoiceProfileLabel()
    return "Мужской"
end

function Sounds:SetVoiceEnabled(enabled)
    db().enabled = enabled and true or false
    DamageLifeDB.voiceEnabled = enabled and true or false
    if not enabled then
        runtime.queue = {}
        runtime.playingUntil = 0
    end
end

function Sounds:IsVoiceEnabled()
    return db().enabled ~= false
end



function Sounds:IsCombatVoiceEnabled()
    local v = db()
    if v.combat == nil then v.combat = true end
    return self:IsVoiceEnabled() and v.combat ~= false
end

function Sounds:SetCombatVoiceEnabled(enabled)
    db().combat = enabled and true or false
    if not enabled then
        runtime.queue = {}
        runtime.playingUntil = 0
    end
end

function Sounds:SetSwitchVoiceEnabled(enabled)
    db().switch = enabled and true or false
    DamageLifeDB.switchVoiceEnabled = enabled and true or false
end

function Sounds:GetNotificationMode()
    local v = db()
    local mode = DamageLifeDB.notificationSoundMode or v.notificationMode
    if mode ~= "VOICE" and mode ~= "GONG" then mode = "VOICE" end
    v.notificationMode = mode
    DamageLifeDB.notificationSoundMode = mode
    return mode
end

function Sounds:SetNotificationMode(mode)
    mode = tostring(mode or ""):upper()
    if mode ~= "VOICE" and mode ~= "GONG" then mode = "GONG" end
    db().notificationMode = mode
    DamageLifeDB.notificationSoundMode = mode
    if mode == "GONG" then
        runtime.queue = {}
        runtime.playingUntil = 0
    end
end

function Sounds:PlayNotification(event, force, context)
    if not force and DamageLifeProfiles and not DamageLifeProfiles:AllowsSound(event) then return false end
    if DamageLifeProfiles and not DamageLifeProfiles:AllowsNotification(event) and not force then return false end
    event = tostring(event or "")
    if self:GetNotificationMode() == "VOICE" then
        if not force and not self:IsVoiceEnabled() then return false end

        return self:PlayVoice(event, force, context)
    end
    if self.PlayGong then
        return self:PlayGong(event, force)
    end
    return false
end

function Sounds:GetVoicePath(event)
    event = tostring(event or "")
    self:GetVoiceProfile()
    local file = VOICE_PACK_FILES[event]


    if not file and string.sub(event, 1, 7) == "SWITCH_" then
        file = VOICE_PACK_FILES.SWITCH
    end
    if not file then return nil end
    return "Interface\\AddOns\\DamageLife\\Sounds\\VoicePacks\\Male\\" .. file
end

local function eventEnabled(event)
    if DamageLifeProfiles and not DamageLifeProfiles:AllowsNotification(event) then return false end
    local map = {
        CRITICAL="voiceRescueEnabled", BURST="voiceHymnOfHopeEnabled",
        EXECUTE="voiceDivineHymnEnabled", CONTROL="voiceAllyDeathEnabled",
        SWITCH="switchVoiceEnabled", SWITCH_EXECUTE="switchVoiceEnabled",
        SWITCH_VULNERABLE="switchVoiceEnabled", SWITCH_NO_DEFENSE="switchVoiceEnabled",
        VULNERABLE="voiceVulnerableEnabled", LAST_DEFENSE="voiceLastDefenseEnabled",
        DEFENSE_REGAINED="voiceDefenseRegainedEnabled", LOW_HP="voiceLowHPEnabled",
        KILL="voiceKillEnabled",
    }

    if event == "CRITICAL" or event == "BURST" or event == "EXECUTE" or event == "CONTROL" then
        if DamageLifeDB.combatSoundEnabled and DamageLifeDB.combatSoundEnabled[event] == false then return false end
    end
    local key = map[event]
    if not key then return true end
    return DamageLifeDB[key] ~= false
end

function Sounds:QueueVoice(event, context)
    if DamageLifeProfiles and not DamageLifeProfiles:AllowsSound(event) then return false end
    if DamageLifeProfiles and not DamageLifeProfiles:AllowsNotification(event) then return false end
    event = tostring(event or "")
    if not self:IsVoiceEnabled() then return false end
    if event == "SWITCH" or string.sub(event, 1, 7) == "SWITCH_" then
        if db().switch == false then return false end
    end
    if not eventEnabled(event) then return false end

    local t = now()
    local cd = cooldowns[event] or 0.75
    local last = runtime.cooldowns[event]
    if last and t - last < cd then return false end
    runtime.cooldowns[event] = t

    local q = runtime.queue
    local p = priority[event] or 0

    for i = #q, 1, -1 do
        local item = q[i]
        if item.event == event and item.guid == (context and context.guid) then
            if item.kind=="CAST" and context and context.kind=="CAST" and item.castToken~=context.castToken then
                table.remove(q,i)
            else
                return false
            end
        end
    end



    if #q>=6 then
        local lowest=1
        for i=2,#q do if (priority[q[i].event] or 0)<(priority[q[lowest].event] or 0) then lowest=i end end
        if (priority[q[lowest].event] or 0)>p then return false end
        table.remove(q,lowest)
    end

    q[#q + 1] = {event=event, at=t, guid=context and context.guid, kind=context and context.kind, castToken=context and context.castToken,repeatCast=context and context.repeatCast}
    return self:ProcessVoiceQueue()
end

local function playVoiceFile(path)
    if not path or path == "" or not PlaySoundFile then return false end
    local normalized = string.gsub(path, "/", "\\")
    local ok, result = pcall(PlaySoundFile, normalized, "Master")


    if ok and result ~= false then return true end
    ok, result = pcall(PlaySoundFile, normalized)
    if ok and result ~= false then return true end
    return false
end

local voicePump = CreateFrame("Frame")
voicePump:Hide()
local pumpElapsed = 0
voicePump:SetScript("OnUpdate", function(self, elapsed)
    pumpElapsed = pumpElapsed + elapsed
    if pumpElapsed < 0.1 then return end
    pumpElapsed = 0
    if not Sounds:IsVoiceEnabled() or Sounds:GetNotificationMode() ~= "VOICE" then
        runtime.queue = {}
    else
        Sounds:ProcessVoiceQueue()
    end
    if #runtime.queue == 0 then self:Hide() end
end)

function Sounds:ProcessVoiceQueue()
    if not self:IsVoiceEnabled() then return false end
    local t = now()
    local v = runtime
    for i=#v.queue,1,-1 do
        local item=v.queue[i]
        local valid=t-item.at <= 2.5 and (not DamageLifeDB or DamageLifeDB.enabled ~= false)
        if valid and item.kind=="CAST" then
            valid=DamageLifeCombatAdvisor and DamageLifeCombatAdvisor.IsCastAlertActive
                and DamageLifeCombatAdvisor:IsCastAlertActive(item.guid,item.castToken,item.repeatCast)
        end
        if valid and item.guid and DamageLifeTW then
            local unit=DamageLifeTW.targetWindowFindUnitByGUID and DamageLifeTW.targetWindowFindUnitByGUID(item.guid)
            valid=unit and UnitExists(unit) and not UnitIsDeadOrGhost(unit)
            if valid and item.kind=="SWITCH" then
                local focus=DamageLifeTW.targetWindowGetSwitchFocus()
                valid=focus and focus.guid==item.guid and UnitGUID("target")~=item.guid
            end
        end
        if not valid then table.remove(v.queue,i); self.lastQueueResult="Устаревшее уведомление пропущено" end
    end
    if #v.queue > 0 then voicePump:Show() end
    if t < (v.playingUntil or 0) then return true end

    local bestIndex, bestPriority = nil, -1
    for i, item in ipairs(v.queue) do
        local p = priority[item.event] or 0
        if p > bestPriority then
            bestIndex, bestPriority = i, p
        end
    end
    if not bestIndex then return false end

    local event = table.remove(v.queue, bestIndex).event
    if not eventEnabled(event) or ((event == "SWITCH" or string.sub(event, 1, 7) == "SWITCH_") and db().switch == false) then
        return false
    end
    local path = self:GetVoicePath(event)
    if not path then
        return self.PlayGong and self:PlayGong(event) or false
    end

    local ok = playVoiceFile(path)
    if ok then
        local durations = {
            SWITCH=1.05, SWITCH_EXECUTE=1.05, SWITCH_VULNERABLE=1.05,
            SWITCH_NO_DEFENSE=1.05, CRITICAL=0.60, BURST=1.10, EXECUTE=0.85,
            CONTROL=0.90, VULNERABLE=1.00, LAST_DEFENSE=1.30,
            DEFENSE_REGAINED=1.55, LOW_HP=1.00, KILL=0.90,
            INTERRUPT=1.00, DISPEL=1.00,
        }
        v.playingUntil = t + (durations[event] or 1.2)
        return true
    end



    return self.PlayGong and self:PlayGong(event, false) or false
end

function Sounds:PlayVoice(event, force, context)
    if not force and DamageLifeProfiles and not DamageLifeProfiles:AllowsSound(event) then return false end
    if DamageLifeProfiles and not DamageLifeProfiles:AllowsNotification(event) and not force then return false end
    event = tostring(event or "")
    if force then
        runtime.queue = {}
        runtime.playingUntil = now() + 1.6

        local path = self:GetVoicePath(event)
        local ok = playVoiceFile(path)

        if DEFAULT_CHAT_FRAME then
            if ok then
                DEFAULT_CHAT_FRAME:AddMessage("|cff7CFC00DamageLife:|r запрос воспроизведения: " .. self:GetVoiceProfileLabel() .. " / " .. event)
            else
                DEFAULT_CHAT_FRAME:AddMessage("|cffff3333DamageLife:|r голос не воспроизведён: " .. tostring(path or ""))
                DEFAULT_CHAT_FRAME:AddMessage("|cffffcc00DamageLife:|r Проверьте режим «Голос» и громкость Master/SFX.")
            end
        end
        return ok and true or false
    end
    return self:QueueVoice(event, context)
end

function Sounds:GetQueueStatus()
    return "В очереди: " .. #runtime.queue .. "; " .. (self.lastQueueResult or "ожидание / воспроизведение")
end

function Sounds:PreviewVoice(event)
    if event == "SWITCH" and DamageLifeTW_TestSwitchOverlay then DamageLifeTW_TestSwitchOverlay(true) end
    return self:PlayVoice(event, true)
end

function Sounds:GetVoicePriority(event)
    return priority[tostring(event or "")] or 0
end

function Sounds:GetVoiceEvents()
    return voiceEvents
end

function Sounds:VoiceDiagnostics(event)
    event = tostring(event or "CRITICAL")
    if not voiceEvents[event] then event = "CRITICAL" end
    local path = self:GetVoicePath(event)
    local result = playVoiceFile(path)

    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffDamageLife Voice Test|r")
        DEFAULT_CHAT_FRAME:AddMessage("Событие: " .. event)
        DEFAULT_CHAT_FRAME:AddMessage("Путь: " .. tostring(path))
        DEFAULT_CHAT_FRAME:AddMessage("PlaySoundFile: " .. tostring(result))
        DEFAULT_CHAT_FRAME:AddMessage("Профиль: " .. tostring(self:GetVoiceProfileLabel()))
        if not result then
            DEFAULT_CHAT_FRAME:AddMessage("|cffff5555Клиент не принял аудиофайл. Проверьте путь и перезапустите WoW после замены файлов.|r")
        end
    end
    return result and true or false
end

function Sounds:GetVoicePriority(event)
    return priority[tostring(event or "")] or 0
end

function Sounds:GetVoiceEvents()
    return voiceEvents
end



local gongEvents = {
    CRITICAL="CRITICAL.ogg",
    BURST="BURST.ogg",
    EXECUTE="EXECUTE.ogg",
    CONTROL="CONTROL.ogg",
    SWITCH="SWITCH.ogg",
    SWITCH_EXECUTE="SWITCH_EXECUTE.ogg",
    SWITCH_VULNERABLE="SWITCH_VULNERABLE.ogg",
    SWITCH_NO_DEFENSE="SWITCH_NO_DEFENSE.ogg",
    VULNERABLE="VULNERABLE.ogg",
    LAST_DEFENSE="LAST_DEFENSE.ogg",
    DEFENSE_REGAINED="DEFENSE_REGAINED.ogg",
    LOW_HP="LOW_HP.ogg",
    KILL="KILL.ogg",
    INTERRUPT="INTERRUPT.ogg",
    DISPEL="DISPEL.ogg",
    INTERRUPT="INTERRUPT.ogg",
}

local gongCooldowns = {
    CRITICAL=0.35, BURST=0.55, EXECUTE=0.45, CONTROL=0.45,
    SWITCH=0.45, SWITCH_EXECUTE=0.65, SWITCH_VULNERABLE=0.65,
    SWITCH_NO_DEFENSE=0.65, VULNERABLE=0.65, LAST_DEFENSE=0.75,
    DEFENSE_REGAINED=0.75, LOW_HP=1.0, KILL=0.55,
    INTERRUPT=0.45, DISPEL=0.45,
}

local gongLast = {}

function Sounds:GetGongPath(event)
    local file = gongEvents[tostring(event or "")]
    if not file then return nil end
    if DamageLifeProject then local path=DamageLifeProject:GongPath(); if path then return path end end
    return GONG_ROOT .. file
end

function Sounds:IsGongEnabled()
    return not (DamageLifeDB and DamageLifeDB.gongNotifications and DamageLifeDB.gongNotifications.enabled == false)
end

function Sounds:SetGongEnabled(enabled)
    DamageLifeDB.gongNotifications = DamageLifeDB.gongNotifications or {}
    DamageLifeDB.gongNotifications.enabled = enabled and true or false
end

function Sounds:PlayGong(event, force)
    if not force and DamageLifeProfiles and not DamageLifeProfiles:AllowsSound(event) then return false end
    if DamageLifeProfiles and not DamageLifeProfiles:AllowsNotification(event) and not force then return false end
    event = tostring(event or "")
    if not force and not self:IsGongEnabled() then return false end

    local path = self:GetGongPath(event)
    if not path then return false end

    if not force then
        local t = now()
        local cd = gongCooldowns[event] or 0.5
        if gongLast[event] and t - gongLast[event] < cd then return false end
        gongLast[event] = t
    end

    local ok = playVoiceFile(path)
    return ok and true or false
end

function Sounds:PreviewGong(event)
    return self:PlayGong(event, true)
end


local ROOT_CUSTOM = ROOT
local function settings()
    DamageLifeDB.abilitySounds = DamageLifeDB.abilitySounds or { enabled = {}, files = {} }
    DamageLifeDB.abilitySounds.enabled = DamageLifeDB.abilitySounds.enabled or {}
    DamageLifeDB.abilitySounds.files = DamageLifeDB.abilitySounds.files or {}
    return DamageLifeDB.abilitySounds
end
local function fileKey(key, category) return tostring(category or "Class") .. ":" .. tostring(key) end
function Sounds:GetFileName(key, category)
    category = category or "Class"
    local saved = cleanFileName(settings().files[fileKey(key, category)])
    if saved ~= "" then return saved end
    return "sound.ogg"
end
function Sounds:SetFileName(key, category, fileName)
    local cleaned = cleanFileName(fileName)
    if cleaned == "" then return false end
    settings().files[fileKey(key, category)] = cleaned
    return true
end
function Sounds:GetPath(key, category)
    category = category or "Class"
    return ROOT_CUSTOM .. tostring(category) .. "\\" .. tostring(key) .. "\\" .. self:GetFileName(key, category)
end
function Sounds:IsEnabled(key) return settings().enabled[key] == true end
function Sounds:SetEnabled(key, enabled) settings().enabled[key] = enabled and true or false end
function Sounds:Play(key, category, force)
    category = category or "Class"
    if not force and not self:IsEnabled(key) then return false end
    local ok = PlaySoundFile(self:GetPath(key, category), "Master")
    return ok and true or false
end
function Sounds:GetFolderHint(key, category)
    return "Sounds\\Custom\\" .. tostring(category or "Class") .. "\\" .. tostring(key) .. "\\" .. self:GetFileName(key, category)
end

function Sounds:ClearVoiceQueue()
    runtime.queue={}
end
