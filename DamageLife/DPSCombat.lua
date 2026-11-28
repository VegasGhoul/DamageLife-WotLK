



local R = DamageLifeDPSRuntime
if not R then
    return
end

local ADDON = R.ADDON or "DamageLife"
local LS = R.LS or DamageLife
local dpsDefinitionBySpellId = {}
local dpsDefinitionByName = {}
local dpsDefinitionReady = false
local recentDpsAnnouncements = {}
local recentDpsCategoryAnnouncements = {}
local recentDpsCategorySounds = {}
local recentDpsDamage = {}
local recentDamageSpells = {}

local dpsCategoryByKey = {
    WARRIOR_MORTAL_STRIKE = "CRITICAL", WARRIOR_BLADESTORM = "BURST", WARRIOR_EXECUTE = "EXECUTE", WARRIOR_RECKLESSNESS = "BURST",
    WARRIOR_OVERPOWER = "CRITICAL", WARRIOR_HEROIC_STRIKE = "CRITICAL", WARRIOR_WHIRLWIND = "CRITICAL", WARRIOR_HAMSTRING = "CONTROL",
    WARRIOR_CHARGE = "CONTROL", WARRIOR_INTERCEPT = "CONTROL", WARRIOR_PUMMEL = "CONTROL", WARRIOR_SHOCKWAVE = "CONTROL",
    WARRIOR_CONCUSSION_BLOW = "CONTROL", WARRIOR_SPELL_REFLECTION = "CONTROL",
    PALADIN_DIVINE_STORM = "CRITICAL", PALADIN_CRUSADER_STRIKE = "CRITICAL", PALADIN_HAMMER_WRATH = "EXECUTE", PALADIN_AVENGING_WRATH = "BURST",
    PALADIN_JUDGEMENT = "CRITICAL", PALADIN_CONSECRATION = "CRITICAL", PALADIN_EXORCISM = "CRITICAL", PALADIN_HAMMER_JUSTICE = "CONTROL",
    PALADIN_REPENTANCE = "CONTROL", PALADIN_DIVINE_SACRIFICE = "BURST", PALADIN_HAND_FREEDOM = "CONTROL", PALADIN_SEAL_COMMAND = "CRITICAL",
    HUNTER_CHIMERA_SHOT = "CRITICAL", HUNTER_AIMED_SHOT = "CRITICAL", HUNTER_KILL_SHOT = "EXECUTE", HUNTER_RAPID_FIRE = "BURST",
    HUNTER_STEADY_SHOT = "CRITICAL", HUNTER_ARCANE_SHOT = "CRITICAL", HUNTER_SERPENT_STING = "CRITICAL", HUNTER_EXPLOSIVE_SHOT = "CRITICAL",
    HUNTER_SILENCING_SHOT = "CONTROL", HUNTER_WING_CLIP = "CONTROL", HUNTER_FREEZING_TRAP = "CONTROL", HUNTER_BESTIAL_WRATH = "BURST", HUNTER_DISENGAGE = "CONTROL",
    ROGUE_EVISCERATE = "EXECUTE", ROGUE_KILLING_SPREE = "BURST", ROGUE_SHADOW_DANCE = "BURST", ROGUE_ADRENALINE_RUSH = "BURST",
    ROGUE_MUTILATE = "CRITICAL", ROGUE_SINISTER_STRIKE = "CRITICAL", ROGUE_HAMMER_SHIV = "CONTROL", ROGUE_KICK = "CONTROL",
    ROGUE_KIDNEY_SHOT = "CONTROL", ROGUE_GOUGE = "CONTROL", ROGUE_CHEAP_SHOT = "CONTROL", ROGUE_BLIND = "CONTROL", ROGUE_VANISH = "BURST",
    PRIEST_MIND_BLAST = "CRITICAL", PRIEST_SHADOW_WORD_DEATH = "EXECUTE", PRIEST_VAMPIRIC_TOUCH = "CRITICAL", PRIEST_MIND_FLAY = "CRITICAL",
    PRIEST_DEVOURING_PLAGUE = "CRITICAL", PRIEST_SW_PAIN = "CRITICAL", PRIEST_HOLY_FIRE = "CRITICAL", PRIEST_SILENCE = "CONTROL",
    PRIEST_PSYCHIC_SCREAM = "CONTROL", PRIEST_DISPERSION = "BURST",
    SHAMAN_LAVA_BURST = "CRITICAL", SHAMAN_STORMSTRIKE = "CRITICAL", SHAMAN_EARTH_SHOCK = "CONTROL", SHAMAN_BLOODLUST = "BURST",
    SHAMAN_FLAME_SHOCK = "CRITICAL", SHAMAN_FROST_SHOCK = "CONTROL", SHAMAN_CHAIN_LIGHTNING = "CRITICAL", SHAMAN_LIGHTNING_BOLT = "CRITICAL",
    SHAMAN_WINDFURY = "CRITICAL", SHAMAN_WIND_SHEAR = "CONTROL", SHAMAN_HEX = "CONTROL", SHAMAN_EARTHBIND = "CONTROL", SHAMAN_PURGE = "CONTROL",
    MAGE_FROSTBOLT = "CRITICAL", MAGE_ARCANE_BLAST = "CRITICAL", MAGE_DEEP_FREEZE = "CONTROL", MAGE_ICY_VEINS = "BURST",
    MAGE_FIREBALL = "CRITICAL", MAGE_FROSTFIRE_BOLT = "CRITICAL", MAGE_ICE_LANCE = "CRITICAL", MAGE_FIRE_BLAST = "CRITICAL",
    MAGE_PYROBLAST = "BURST", MAGE_LIVING_BOMB = "CRITICAL", MAGE_COUNTERSPELL = "CONTROL", MAGE_FROST_NOVA = "CONTROL",
    MAGE_POLYMORPH = "CONTROL", MAGE_BLINK = "BURST",
    WARLOCK_CHAOS_BOLT = "CRITICAL", WARLOCK_CONFLAGRATE = "CRITICAL", WARLOCK_SHADOW_BOLT = "CRITICAL", WARLOCK_DEATH_COIL = "CONTROL",
    WARLOCK_UNSTABLE_AFFLICTION = "CRITICAL", WARLOCK_CORRUPTION = "CRITICAL", WARLOCK_IMMOLATE = "CRITICAL", WARLOCK_INCINERATE = "CRITICAL",
    WARLOCK_HAUNT = "BURST", WARLOCK_FEAR = "CONTROL", WARLOCK_SHADOWFURY = "CONTROL", WARLOCK_SHADOWFLAME = "CRITICAL", WARLOCK_SOUL_FIRE = "EXECUTE",
    DRUID_STARFALL = "BURST", DRUID_WRATH = "CRITICAL", DRUID_FERAL_CHARGE = "CONTROL", DRUID_BERSERK = "BURST",
    DRUID_MOONFIRE = "CRITICAL", DRUID_STARFIRE = "CRITICAL", DRUID_INSECT_SWARM = "CRITICAL", DRUID_FERAL_RIP = "EXECUTE",
    DRUID_MAIM = "CONTROL", DRUID_SHRED = "CRITICAL", DRUID_FERAL_CHARGE_CAT = "CONTROL", DRUID_CYCLONE = "CONTROL", DRUID_BASH = "CONTROL",
    DEATHKNIGHT_FROST_STRIKE = "CRITICAL", DEATHKNIGHT_HOWLING_BLAST = "CRITICAL", DEATHKNIGHT_DEATH_STRIKE = "CRITICAL", DEATHKNIGHT_DANCING_RUNE_WEAPON = "BURST",
    DEATHKNIGHT_OBLITERATE = "CRITICAL", DEATHKNIGHT_DEATH_COIL = "CRITICAL", DEATHKNIGHT_ICY_TOUCH = "CRITICAL", DEATHKNIGHT_PLAGUE_STRIKE = "CRITICAL",
    DEATHKNIGHT_DEATH_AND_DECAY = "BURST", DEATHKNIGHT_STRANGULATE = "CONTROL", DEATHKNIGHT_MIND_FREEZE = "CONTROL", DEATHKNIGHT_DEATH_GRIP = "CONTROL",
    DEATHKNIGHT_CHAINS_ICE = "CONTROL", DEATHKNIGHT_ARMY_DEAD = "BURST",
}

local dpsCategoryInfo = {
    CRITICAL = { label = "Критический удар", texture = "Interface\\AddOns\\DamageLife\\Textures\\CombatCritical.tga", color = {1, 0.12, 0.08}, sound = "CRITICAL" },
    BURST = { label = "Бурст", texture = "Interface\\AddOns\\DamageLife\\Textures\\CombatBurst.tga", color = {1, 0.48, 0.08}, sound = "BURST" },
    EXECUTE = { label = "Добивание", texture = "Interface\\AddOns\\DamageLife\\Textures\\CombatExecute.tga", color = {1, 0.78, 0.08}, sound = "EXECUTE" },
    CONTROL = { label = "Контроль", texture = "Interface\\AddOns\\DamageLife\\Textures\\CombatControl.tga", color = {0.35, 0.65, 1}, sound = "CONTROL" },
}

local function getPlayerGUID()
    return R.GetPlayerGUID()
end

local function getUnitsByGUID()
    return R.GetUnitsByGUID()
end

local function chat(message)
    return R.Chat(message)
end

local function setupWidget()
    return R.SetupWidget()
end

local function getWidget()
    if R.GetWidget then return R.GetWidget() end
    return nil
end

local function showWidget(text, state)
    return R.ShowWidget(text, state)
end

local function randomEmote(targetName, spellName)
    return R.RandomEmote(targetName, spellName)
end

local function canPublicEmote()
    return R.CanPublicEmote()
end

local function canWhisperTarget(name, guid, flags)
    return R.CanWhisperTarget(name, guid, flags)
end

local function targetWindowObserveSpell(guid, spellId, spellName, eventType)
    return R.TargetWindowObserveSpell(guid, spellId, spellName, eventType)
end

local function getTargetDefensiveNames()
    return R.GetTargetDefensiveNames()
end

local function getTargetDefenseHistory()
    return R.GetTargetDefenseHistory()
end

local function getDefaultPhrases()
    return R.GetDefaultPhrases()
end

local function getLastEmoteAt()
    return R.GetLastEmoteAt()
end

local function setLastEmoteAt(v)
    R.SetLastEmoteAt(v)
end

local function getStreak()
    return R.GetStreak()
end

local function setStreak(v)
    R.SetStreak(v)
end

local function getLastDpsKillAt()
    return R.GetLastDpsKillAt()
end

local function setLastDpsKillAt(v)
    R.SetLastDpsKillAt(v)
end

local function dpsTargetAllowed(destGUID, destFlags)
    if not destGUID or destGUID == getPlayerGUID() then return false end
    if bit and bit.band and destFlags then
        if bit.band(destFlags, COMBATLOG_OBJECT_TYPE_PLAYER) ~= 0 then return true end
        if COMBATLOG_OBJECT_TYPE_NPC and bit.band(destFlags, COMBATLOG_OBJECT_TYPE_NPC) ~= 0 then return true end
        if DamageLifeDB.includePets then return true end
        return false
    end
    return true
end

local function rebuildDpsDefinitions(force)
    if dpsDefinitionReady and not force then return end
    wipe(dpsDefinitionBySpellId)
    wipe(dpsDefinitionByName)
    for _, definition in ipairs(DamageLifeClassAbilityDefinitions or {}) do
        definition.category = dpsCategoryByKey[definition.key] or definition.category or "CRITICAL"
        for _, spellId in ipairs(definition.spellIds or {}) do
            dpsDefinitionBySpellId[spellId] = definition
            local name=GetSpellInfo(spellId)
            if name then dpsDefinitionByName[name]=definition end
        end
        if definition.spellId then
            dpsDefinitionBySpellId[definition.spellId] = definition
            local name=GetSpellInfo(definition.spellId)
            if name then dpsDefinitionByName[name]=definition end
        end
    end
    dpsDefinitionReady = true
end

function DamageLife_RefreshCombatDefinitions() rebuildDpsDefinitions(true) end

local function ensureDpsRuntimeConfig(definition)
    DamageLifeDB.abilitySettings = DamageLifeDB.abilitySettings or {}
    local config = DamageLifeDB.abilitySettings[definition.key]
    if type(config) ~= "table" then config = {}; DamageLifeDB.abilitySettings[definition.key] = config end
    config.phrases = type(config.phrases) == "table" and config.phrases or {}
    config.phraseEnabled = type(config.phraseEnabled) == "table" and config.phraseEnabled or {}
    if config.emote == nil then config.emote = DamageLifeDB.emoteEnabled ~= false end
    if config.whisper == nil then config.whisper = false end
    local defaults = definition.defaults or getDefaultPhrases()
    for i, phrase in ipairs(defaults) do
        if config.phrases[i] == nil or config.phrases[i] == "" then config.phrases[i] = phrase end
        if i > 1 and config.phraseEnabled[i] == nil then config.phraseEnabled[i] = true end
    end
    return config
end

local function chooseDpsPhrase(definition, config)
    local choices = {}
    for i, phrase in ipairs(config.phrases or {}) do
        if phrase ~= "" and (config.phraseEnabled[i] ~= false) then choices[#choices + 1] = i end
    end
    if #choices == 0 then return (definition.defaults or getDefaultPhrases())[1] end
    local previous = config.lastPhraseIndex
    local pick = choices[math.random(#choices)]
    if #choices > 1 and pick == previous then
        for _, index in ipairs(choices) do if index ~= previous then pick = index; break end end
    end
    config.lastPhraseIndex = pick
    return config.phrases[pick]
end

local function categoryEnabled(category)
    local settings = DamageLifeDB.combatCategories or {}
    local key = type(category) == "string" and string.lower(category) or ""
    return settings[key] ~= false
end

local function categoryTrigger(definition, event)
    if not definition or not event then return false end
    local category = definition.category or "CRITICAL"
    if category == "EXECUTE" then
        local damage=event.type=="SPELL_DAMAGE" or event.type=="SPELL_PERIODIC_DAMAGE" or event.type=="RANGE_DAMAGE"
        if not damage then return false end
        if event.overkill and event.overkill>0 then return true end
        local unit=DamageLifeTW and DamageLifeTW.targetWindowFindUnitByGUID(event.destGUID)
        local maximum=unit and UnitHealthMax(unit) or 0
        return maximum>0 and UnitHealth(unit)/maximum<=0.20
    end
    if category == "BURST" then return event.type == "SPELL_CAST_SUCCESS" end
    if category == "CONTROL" then return event.type == "SPELL_AURA_APPLIED" or event.type == "SPELL_AURA_APPLIED_DOSE" end
    return event.critical == true
end

local function dpsCastTargetAllowed(definition, event)
    if definition and definition.category == "BURST" and event and event.type == "SPELL_CAST_SUCCESS" then
        return true
    end
    return dpsTargetAllowed(event and event.destGUID, event and event.destFlags)
end

local function playCombatCategorySound(category, isTest)
    if not DamageLifeAbilitySounds then return false end
    if not isTest then
        local soundSettings = DamageLifeDB.combatSoundEnabled or {}
        if soundSettings[string.upper(category)] == false then return false end
    end

    local now = GetTime()
    local cooldown = isTest and 0 or 0.35
    if not isTest and recentDpsCategorySounds[category]
        and now - recentDpsCategorySounds[category] < cooldown then
        return false
    end
    recentDpsCategorySounds[category] = now


    if DamageLifeAbilitySounds.PlayNotification then
        return DamageLifeAbilitySounds:PlayNotification(category, isTest)
    end
    if DamageLifeAbilitySounds.PlayGong then
        return DamageLifeAbilitySounds:PlayGong(category, isTest)
    end
    return false
end

local function announceDpsCategory(definition, event, category, isTest)
    local assignmentFlag = category == "BURST" and "useInBurst" or category == "CONTROL" and "useInControl" or category == "EXECUTE" and "useInPriority" or nil
    if assignmentFlag and not isTest and DamageLifeAbilityAssignmentAllowed and not DamageLifeAbilityAssignmentAllowed(definition.spellId, assignmentFlag) then return false end
    if not categoryEnabled(category) then return false end
    local info = dpsCategoryInfo[category]
    if not info then return false end
    local now = GetTime()
    playCombatCategorySound(category, isTest)
    local targetKey = event.destGUID or event.destName or "UNKNOWN"
    local key = category .. ":" .. tostring(targetKey)
    if not isTest and recentDpsCategoryAnnouncements[key] and now - recentDpsCategoryAnnouncements[key] < 1.5 then return false end
    recentDpsCategoryAnnouncements[key] = now
    local config = ensureDpsRuntimeConfig(definition)
    local targetName = event.destName or (event.destGUID == getPlayerGUID() and UnitName("player")) or UnitName("target") or "цель"
    local spellName = GetSpellLink(event.spellId) or event.spellName or definition.label or UNKNOWN
    local phrase = chooseDpsPhrase(definition, config)
    phrase = string.gsub(phrase, "{target}", targetName)
    phrase = string.gsub(phrase, "{spell}", spellName)
    local stats = DamageLifeDB.stats
    stats.categoryEvents = stats.categoryEvents or { CRITICAL = 0, BURST = 0, EXECUTE = 0, CONTROL = 0 }
    stats.categoryEvents[category] = (tonumber(stats.categoryEvents[category]) or 0) + 1
    stats.categoryBySpell = stats.categoryBySpell or {}
    stats.categoryByTarget = stats.categoryByTarget or {}
    local spellKey = definition.label or event.spellName or tostring(event.spellId)
    stats.categoryBySpell[category] = stats.categoryBySpell[category] or {}
    stats.categoryBySpell[category][spellKey] = (stats.categoryBySpell[category][spellKey] or 0) + 1
    stats.categoryByTarget[category] = stats.categoryByTarget[category] or {}
    stats.categoryByTarget[category][targetName] = (stats.categoryByTarget[category][targetName] or 0) + 1
    if not isTest and DamageLifeProfiles and not DamageLifeProfiles:AllowsNotification(category) then return false end
    if DamageLifeDB.localChatEnabled then chat("|cff" .. (category == "CONTROL" and "66aaff" or category == "EXECUTE" and "ffcc33" or category == "BURST" and "ff7a22" or "ff3322") .. info.label .. ":|r " .. phrase) end
    if DamageLifeDB.screenEnabled then
        local displayWidget = setupWidget(); if not displayWidget then return false end; displayWidget.editMode = false; displayWidget.mode = "dps"
        displayWidget.title:SetText("|cff" .. (category == "CONTROL" and "66aaff" or category == "EXECUTE" and "ffcc33" or category == "BURST" and "ff7a22" or "ff3322") .. info.label .. "|r")
        displayWidget.name:SetText("|cffffd67a" .. targetName .. "|r")
        displayWidget.subtitle:SetText("|cffd8d2c4" .. (definition.label or spellName) .. "|r")
        displayWidget.categoryIcon:SetTexture(info.texture)
        displayWidget.categoryIcon:SetVertexColor(1, 1, 1, 1)
        displayWidget.categoryIconFrame:Show()
        displayWidget.categoryIcon:Show()
        R.SetRewardPortrait(event.destGUID and getUnitsByGUID()[event.destGUID] or "target")
        displayWidget.duration = 2.5; displayWidget.animationStart = now; displayWidget.expires = now + displayWidget.duration; displayWidget.bar:SetValue(1); displayWidget:SetAlpha(1); displayWidget:Show()
    end
    if not isTest and event.type ~= "SPELL_PERIODIC_DAMAGE" and config.emote and DamageLifeDB.emoteEnabled ~= false and canPublicEmote() and now - getLastEmoteAt() >= (DamageLifeDB.emoteCooldown or 3) then
        SendChatMessage(phrase, "EMOTE"); setLastEmoteAt(now)
    end
    if not isTest and config.whisper and event.destName and canWhisperTarget(event.destName, event.destGUID, event.destFlags) then
        SendChatMessage(phrase, "WHISPER", nil, event.destName)
    end
    return true
end

local function announceDpsAbility(definition, event, isTest)
    if not definition or not DamageLifeDB.enabled then return end
    local config = ensureDpsRuntimeConfig(definition)
    if DamageLifeDB[definition.setting] == false then return end
    local now = GetTime()
    local targetKey = event.destGUID or "UNKNOWN"
    local recentKey = definition.key .. ":" .. targetKey
    if not isTest and recentDpsAnnouncements[recentKey] and now - recentDpsAnnouncements[recentKey] < 1.5 then return end
    recentDpsAnnouncements[recentKey] = now
    local spellLink = GetSpellLink(event.spellId) or event.spellName or definition.label or UNKNOWN
    local targetName = event.destName or UnitName("target") or "цель"
    local phrase = chooseDpsPhrase(definition, config)
    phrase = string.gsub(phrase, "{target}", targetName)
    phrase = string.gsub(phrase, "{spell}", spellLink)
    local stats = DamageLifeDB.stats
    stats.abilityCasts = (tonumber(stats.abilityCasts) or 0) + 1
    stats.bySpell = stats.bySpell or {}; stats.byTarget = stats.byTarget or {}
    local spellLabel = definition.label or event.spellName or tostring(event.spellId)
    stats.bySpell[spellLabel] = (stats.bySpell[spellLabel] or 0) + 1
    local targetStatsKey = targetName
    stats.byTarget[targetStatsKey] = (stats.byTarget[targetStatsKey] or 0) + 1
    if not isTest and DamageLifeProfiles and not DamageLifeProfiles:AllowsNotification(definition.category or "CRITICAL") then return false end
    if DamageLifeDB.localChatEnabled then chat(phrase .. (isTest and " |cffaaaaaa(тест)|r" or "")) end
    if DamageLifeDB.screenEnabled then
        local displayWidget = setupWidget(); if not displayWidget then return false end; displayWidget.editMode = false; displayWidget.mode = "dps"
        local category = definition.category or "CRITICAL"
        local info = dpsCategoryInfo[category]
        local hex = category == "CONTROL" and "66aaff" or category == "EXECUTE" and "ffcc33" or category == "BURST" and "ff7a22" or "ff3322"
        displayWidget.title:SetText("|cff" .. hex .. (info and info.label or (isTest and "DAMAGE TEST" or "DAMAGE EVENT")) .. "|r")
        displayWidget.name:SetText("|cffff4d3d" .. targetName .. "|r")
        displayWidget.subtitle:SetText("|cffd8d2c4" .. (definition.label or event.spellName or "Способность") .. "|r")
        if info then
            displayWidget.categoryIcon:SetTexture(info.texture)
            displayWidget.categoryIcon:SetVertexColor(1, 1, 1, 1)
            displayWidget.categoryIconFrame:Show(); displayWidget.categoryIcon:Show()
        else
            displayWidget.categoryIcon:Hide(); displayWidget.categoryIconFrame:Hide()
        end
        R.SetRewardPortrait(event.destGUID and getUnitsByGUID()[event.destGUID] or "target")
        displayWidget.duration = 2.5; displayWidget.animationStart = now; displayWidget.expires = now + displayWidget.duration; displayWidget.bar:SetValue(1); displayWidget:SetAlpha(1); displayWidget:Show()
    end
    if DamageLifeAbilitySounds then DamageLifeAbilitySounds:Play(definition.key, "Class") end
    if not isTest and config.emote and DamageLifeDB.emoteEnabled ~= false and canPublicEmote() and now - getLastEmoteAt() >= (DamageLifeDB.emoteCooldown or 3) then
        SendChatMessage(phrase, "EMOTE")
        setLastEmoteAt(now)
    end
    if not isTest and config.whisper and event.destName and dpsTargetAllowed(event.destGUID, event.destFlags) then
        SendChatMessage(phrase, "WHISPER", nil, event.destName)
    end
end

local function recordDpsDamage(definition, event)
    if not definition or not DamageLifeDB.enabled then return end
    local stats = DamageLifeDB.stats
    stats.totalDamageEvents = (tonumber(stats.totalDamageEvents) or 0) + 1
    stats.bySpell = stats.bySpell or {}; stats.byTarget = stats.byTarget or {}
    local spellLabel = definition.label or event.spellName or tostring(event.spellId)
    local targetName = event.destName or "цель"
    stats.bySpell[spellLabel] = (stats.bySpell[spellLabel] or 0) + 1
    stats.byTarget[targetName] = (stats.byTarget[targetName] or 0) + 1
    if event.critical then stats.criticalHits = (tonumber(stats.criticalHits) or 0) + 1 end
    local now = GetTime()
    local key = definition.key .. ":" .. tostring(event.destGUID or targetName)
    if recentDpsDamage[key] and now - recentDpsDamage[key] < 1 then return end
    recentDpsDamage[key] = now
    if event.destGUID then R.GetRecentDpsTargetDamage()[event.destGUID] = now end
end

local function recordDpsKill(event)
    if not event or not event.destGUID or not DamageLifeDB.enabled then return end
    local now = GetTime()
    local recentKills = R.GetRecentDpsKills()
    if recentKills[event.destGUID] and now - recentKills[event.destGUID] < 3 then return end
    recentKills[event.destGUID] = now
    local streak = getStreak()
    if now - getLastDpsKillAt() > (DamageLifeDB.streakWindow or 20) then streak = 0 end
    streak = streak + 1
    setStreak(streak)
    setLastDpsKillAt(now)
    local stats = DamageLifeDB.stats
    stats.kills = (tonumber(stats.kills) or 0) + 1
    stats.bestStreak = math.max(tonumber(stats.bestStreak) or 0, streak)
    DamageLifeDB.bestStreak = stats.bestStreak
    local tier = math.min(streak, #DamageLifeDB.streakNames)
    local text = DamageLifeDB.streakNames[tier] or ("KILL x" .. streak .. "!")
    if streak > #DamageLifeDB.streakNames then text = "KILL x" .. streak .. "!" end
    local fake = { name = event.destName or "цель", unit = nil, classToken = nil }
    if DamageLifeDB.screenEnabled then showWidget(text, fake) end
    if DamageLifeDB.localChatEnabled then chat(text .. " |cffffffff" .. (event.destName or "цель") .. "|r") end
    if DamageLifeDB.combatSoundEnabled and DamageLifeDB.combatSoundEnabled.EXECUTE ~= false and DamageLifeAbilitySounds then
        if DamageLifeAbilitySounds.PlayNotification then
            DamageLifeAbilitySounds:PlayNotification("KILL")
        elseif DamageLifeAbilitySounds.PlayGong then
            DamageLifeAbilitySounds:PlayGong("KILL")
        end
    end

end

local function onDpsCombatEvent(event, ...)
    if not event or not DamageLifeDB or not DamageLifeDB.enabled then return end
    if not getPlayerGUID() then R.SetPlayerGUID(UnitGUID("player")) end
    if not getPlayerGUID() then return end
    rebuildDpsDefinitions()
    local now = GetTime()
    if math.fmod(math.floor(now), 30) == 0 then
        for guid,stamp in pairs(R.GetRecentDpsKills()) do if now-stamp>120 then R.GetRecentDpsKills()[guid]=nil end end
        for guid, hit in pairs(recentDamageSpells) do if now-hit.time>10 then recentDamageSpells[guid]=nil end end
        for key, stamp in pairs(recentDpsAnnouncements) do if now - stamp > 10 then recentDpsAnnouncements[key] = nil end end
        for key, stamp in pairs(recentDpsCategoryAnnouncements) do if now - stamp > 10 then recentDpsCategoryAnnouncements[key] = nil end end
        for key, stamp in pairs(recentDpsDamage) do if now - stamp > 10 then recentDpsDamage[key] = nil end end
    end
    if event.type=="UNIT_DIED" or event.type=="UNIT_DESTROYED" then

        if event.destGUID then R.GetRecentDpsTargetDamage()[event.destGUID]=nil;recentDamageSpells[event.destGUID]=nil end
        return
    end
    if event.type=="PARTY_KILL" then


        local playerVictim=bit and bit.band and event.destFlags and COMBATLOG_OBJECT_TYPE_PLAYER
            and bit.band(event.destFlags,COMBATLOG_OBJECT_TYPE_PLAYER)~=0
        if playerVictim and event.sourceGUID==getPlayerGUID() and dpsTargetAllowed(event.destGUID,event.destFlags) then recordDpsKill(event) end
        return
    end
    if event.sourceGUID~=getPlayerGUID() then return end
    local damage=event.type=="SPELL_DAMAGE" or event.type=="SPELL_PERIODIC_DAMAGE" or event.type=="RANGE_DAMAGE" or event.type=="SWING_DAMAGE"
    if damage and dpsTargetAllowed(event.destGUID,event.destFlags) then


        local lethal=type(event.overkill)=="number" and event.overkill>0 and (tonumber(event.amount) or 0)>0
        if lethal then
            recordDpsKill(event)


            local ability=(event.type=="SPELL_DAMAGE" or event.type=="RANGE_DAMAGE") and event.spellId and event.spellId~=75 and event.spellId~=6603 and event.spellName
            local hit=recentDamageSpells[event.destGUID]
            if ability and (not hit or not hit.announced or now-hit.announced>3)
                and DamageLifeDB.emoteEnabled and canPublicEmote() and now-getLastEmoteAt()>=(DamageLifeDB.emoteCooldown or 3) then
                local phrase=randomEmote(event.destName or "цель",ability)
                if phrase then SendChatMessage(phrase,"EMOTE");setLastEmoteAt(now);recentDamageSpells[event.destGUID]={time=now,announced=now} end
            end
            return
        end
        R.GetRecentDpsTargetDamage()[event.destGUID]=now
    end
    local definition = (event.spellId and dpsDefinitionBySpellId[event.spellId]) or (event.spellName and dpsDefinitionByName[event.spellName])
    if not definition then return end
    if event.type == "SPELL_CAST_SUCCESS" then
        if dpsCastTargetAllowed(definition, event) then
            announceDpsAbility(definition, event, false)
            local category = definition.category or "CRITICAL"
            if categoryTrigger(definition, event) and category ~= "CRITICAL" then
                announceDpsCategory(definition, event, category, false)
            end
        end
    elseif event.type == "SPELL_DAMAGE" or event.type == "SPELL_PERIODIC_DAMAGE" or event.type == "RANGE_DAMAGE" then
        if dpsTargetAllowed(event.destGUID, event.destFlags) then
            recordDpsDamage(definition, event)
            if categoryTrigger(definition, event) then
                announceDpsCategory(definition, event, definition.category or "CRITICAL", false)
            end
        end
    elseif event.type == "SPELL_AURA_APPLIED" or event.type == "SPELL_AURA_APPLIED_DOSE" then
        if dpsTargetAllowed(event.destGUID, event.destFlags) and categoryTrigger(definition, event) and (definition.category or "CRITICAL") == "CONTROL" then
            announceDpsCategory(definition, event, "CONTROL", false)
        end
    end
end

local runtimeFrame = CreateFrame("Frame")
runtimeFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
runtimeFrame:RegisterEvent("PLAYER_DEAD")
runtimeFrame:SetScript("OnEvent", function()
    wipe(recentDpsAnnouncements)
    wipe(recentDpsCategoryAnnouncements)
    wipe(recentDpsCategorySounds)
    wipe(recentDpsDamage)
    dpsDefinitionReady = false
    rebuildDpsDefinitions(true)
end)

if DamageLifeCombatEngine then
    DamageLifeCombatEngine:RegisterSubscriber("TargetProfileTracker", function(event)
        if not event or not event.spellId or not event.sourceGUID then return end
        if event.type == "SPELL_CAST_SUCCESS" or event.type == "SPELL_AURA_APPLIED" or event.type == "SPELL_AURA_REFRESH" then
            local sourceFlags = event.sourceFlags or 0
            local isPlayer = true
            if bit and bit.band and COMBATLOG_OBJECT_TYPE_PLAYER then
                isPlayer = bit.band(sourceFlags, COMBATLOG_OBJECT_TYPE_PLAYER) ~= 0
            end



            if isPlayer then
                targetWindowObserveSpell(event.sourceGUID, event.spellId, event.spellName, event.type)
            end
        end
    end, 14)

    DamageLifeCombatEngine:RegisterSubscriber("TargetDefenseTracker", function(event)
        if not event or not event.spellId then return end
        local guid = UnitGUID("target")
        if not guid then return end
        local trackedIds = getTargetDefensiveNames()[event.spellId]
        if not trackedIds then return end
        local history = getTargetDefenseHistory()
        if event.type == "SPELL_CAST_SUCCESS" and event.sourceGUID == guid then
            history[guid] = history[guid] or {}; history[guid][event.spellId] = GetTime()
        elseif (event.type == "SPELL_AURA_APPLIED" or event.type == "SPELL_AURA_APPLIED_DOSE") and event.destGUID == guid then
            history[guid] = history[guid] or {}; history[guid][event.spellId] = GetTime()
        end
    end, 15)
end

if DamageLifeCombatEngine then
    DamageLifeCombatEngine:RegisterSubscriber("DPSCombatEngine", onDpsCombatEvent, 20)
end

SLASH_DAMAGELIFE1, SLASH_DAMAGELIFE2 = "/damagelife", "/dl"
SlashCmdList["DAMAGELIFE"] = function(message)
    local command, value = string.match(string.lower(message or ""), "^(%S*)%s*(.-)$")
    if command == "" or command == "config" or command == "options" then
        if DamageLife_OpenConfig then DamageLife_OpenConfig() end
    elseif command == "on" or command == "off" then
        LS:SetEnabled(command == "on"); chat(DamageLifeDB.enabled and "включён" or "выключен")
    elseif command == "memory" or command == "mem" then
        if UpdateAddOnMemoryUsage and GetAddOnMemoryUsage then
            UpdateAddOnMemoryUsage()
            local kb = GetAddOnMemoryUsage(ADDON) or 0
            local mb = kb / 1024
            local cpuText = ""
            if UpdateAddOnCPUUsage and GetAddOnCPUUsage then
                UpdateAddOnCPUUsage()
                local cpu = GetAddOnCPUUsage(ADDON) or 0
                cpuText = string.format(" | CPU: %.2f ms", cpu)
            end
            chat(string.format("Memory: %.2f MB%s", mb, cpuText))
        else
            chat("API памяти недоступен в этой сборке клиента")
        end
    elseif command == "debug" then
        DamageLifeDB.debug = value == "on"; chat("режим проверки " .. (DamageLifeDB.debug and "включён" or "выключен"))
    elseif command == "test" then
        if not DamageLifeDB.enabled then
            chat("выключен — сначала включите DamageLife")
        else
            rebuildDpsDefinitions()
            local definition = (DamageLifeClassAbilityDefinitions or {})[1]
            if definition then
                announceDpsAbility(definition, {
                    spellId = definition.spellId, spellName = definition.label,
                    destGUID = UnitGUID("target"), destName = UnitName("target") or "цель", destFlags = 0
                }, true)
            end
        end
    elseif command == "voicetest" then
        local event = string.upper(string.gsub(value or "CRITICAL", "%s+", "_"))
        if DamageLifeAbilitySounds and DamageLifeAbilitySounds.VoiceDiagnostics then
            DamageLifeAbilitySounds:VoiceDiagnostics(event)
        else
            chat("система голосовых уведомлений недоступна")
        end
    elseif command == "testcategory" then
        rebuildDpsDefinitions()
        local input = type(value) == "string" and string.lower(value) or ""
        local aliases = { critical = "CRITICAL", crit = "CRITICAL", burst = "BURST", execute = "EXECUTE", control = "CONTROL" }
        local wanted = aliases[input]
        if not wanted then chat("категория не найдена: critical, burst, execute, control"); return end
        local definition
        for _, candidate in ipairs(DamageLifeClassAbilityDefinitions or {}) do
            if (candidate.category or "CRITICAL") == wanted then definition = candidate; break end
        end
        if definition then
            announceDpsCategory(definition, {
                spellId = definition.spellId, spellName = definition.label,
                destGUID = UnitGUID("target"), destName = UnitName("target") or "цель", destFlags = 0,
                type = wanted == "CRITICAL" and "SPELL_DAMAGE" or wanted == "BURST" and "SPELL_CAST_SUCCESS" or wanted == "EXECUTE" and "SPELL_DAMAGE" or "SPELL_AURA_APPLIED",
                critical = wanted == "CRITICAL", overkill = wanted == "EXECUTE" and 1 or 0
            }, wanted, true)
            chat("тест категории: " .. wanted .. " — уведомление и звук отправлены")
        else
            chat("категория не найдена: " .. wanted)
        end
    elseif command == "reset" then
        LS:ResetStats(); chat("статистика сброшена")
    elseif command == "status" then
        chat("урона: " .. (DamageLifeDB.stats.totalDamageEvents or 0) .. ", применений: " .. (DamageLifeDB.stats.abilityCasts or 0) .. ", критов: " .. (DamageLifeDB.stats.criticalHits or 0) .. ", рекорд серии: " .. (DamageLifeDB.stats.bestStreak or 0))
    else
        chat("/dl, /dl test, /dl voicetest critical|switch|execute|vulnerable, /dl testcategory critical|burst|execute|control, /dl status, /dl debug on|off, /dl reset")
    end
end
