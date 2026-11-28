

function DamageLifeSetShown(frame, shown)
    if not frame then return end
    if shown then
        frame:Show()
    else
        frame:Hide()
    end
end

function DamageLifeSetAbilityText(fontString, textValue, maxWidth)
    if not fontString then return end
    fontString:SetWidth(maxWidth or 135)
    fontString:SetWordWrap(false)
    fontString:SetJustifyH("LEFT")
    fontString:SetText(textValue or "")
end

local ADDON = "DamageLife"
DamageLife = DamageLife or {}
DamageLifeTW = DamageLifeTW or {}



DamageLifeDB = DamageLifeDB or {}
local LS = DamageLife
local frame = CreateFrame("Frame")

DamageLife_defaultPhrases = {
    "Давлю на {target} с помощью {spell}!",
    "Обрушиваю бурст на {target}: {spell}!",
    "Ломаю защиту {target}: {spell}!",
    "Прерываю {target}: {spell}!",
    "Держу {target} под контролем!",
    "Добиваю {target}: {spell}!",
    "Критический удар по {target}: {spell}!",
    "{target} не выдерживает давления!",
}

DamageLife_defaultStreakNames = {
    "FIRST BLOOD!", "DOUBLE KILL!", "TRIPLE KILL!", "KILLING SPREE!",
    "RAMPAGE!", "DOMINATING!", "UNSTOPPABLE!", "GODLIKE!",
    "WICKED SICK!", "MONSTER KILL!", "KILL x11!", "KILL x12!",
    "KILL x13!", "KILL x14!", "IMMORTAL!",
}

DamageLife_defaults = {
    enabled = true, debug = false,
    lowPercent = 5, safePercent = 50, rescueWindow = 12,
    countMode = "STRICT", contributionPercent = 60,
    includeSelf = false, includePets = false, pvpOnly = false,
    allowWorld = true, allowBattlegrounds = true, allowArenas = true,
    allowDungeons = true, allowRaids = true,
    streakWindow = 20, resetStreakOnDeath = true, resetStreakOutOfCombat = false,
    emoteEnabled = true, localChatEnabled = false, screenEnabled = true,
    combatSoundEnabled = { CRITICAL = true, BURST = true, EXECUTE = true, CONTROL = true },
    targetNotifications = { enabled = true, vulnerable = true, lastDefense = true, defenseRegained = true, execute = true, priority = true, lowHP = false, chat = false, sound = true, executePercent = 20, cooldown = 2, attention = true, attentionSeconds = 3.0 },
    voiceNotifications = { enabled = true, profile = "MALE", switch = true, volume = 1.0, combatVoice = true, shortSounds = false, notificationMode = "VOICE", events = {} },
    notificationSoundMode = "VOICE",
    groupEmotesOnly = true, emoteCooldown = 3, targetCooldown = 10,
    widgetScale = 0.6, widgetLocked = true, widgetPoint = "TOP", widgetRelativePoint = "TOP", widgetX = 0, widgetY = -276,
    widgetR = 1, widgetG = 0.65, widgetB = 0.08, widgetDesignVersion = 3,
    targetWindowIconMode = true,
    selectedClassTab = "PRIEST", selectedAbilityTabs = {}, selectedControlTab = "SAP", language = "ruRU", fontKey = "FRITZ",
    controlAlertsEnabled = true, controlSapEnabled = true, controlHammerOfJusticeEnabled = true,
    controlCycloneEnabled = true, controlFearEnabled = true, controlPsychicScreamEnabled = true,
    controlCounterspellSilenceEnabled = true, controlSilenceEnabled = true, controlStrangulateEnabled = true,
    controlPsychicHorrorEnabled = true, controlRepentanceEnabled = true, controlSeductionEnabled = true,
    controlSpellLockEnabled = true, controlPolymorphEnabled = true, controlHexEnabled = true, controlBlindEnabled = true, controlAlertChannel = "SAY",
    controlAlerts = { enabled = true, channel = "SAY", effects = {
        SAP = true, HAMMER_OF_JUSTICE = true, CYCLONE = true, FEAR = true,
        PSYCHIC_SCREAM = true, COUNTERSPELL_SILENCE = true, SILENCE = true, STRANGULATE = true,
        PSYCHIC_HORROR = true, REPENTANCE = true, SEDUCTION = true, SPELL_LOCK = true,
        POLYMORPH = true, HEX = true, BLIND = true,
    }, channels = {}, interrupt = {
        enabled = true, message = "Я сбил {spell} с помощью {interrupt}!", say = true, group = false,
    } },
    priestBuffsEnabled = true, paladinBuffsEnabled = true,
    druidBuffsEnabled = true, shamanBuffsEnabled = true,
    warriorDpsEnabled = true, paladinDpsEnabled = true, hunterDpsEnabled = true, rogueDpsEnabled = true,
    priestDpsEnabled = true, shamanDpsEnabled = true, mageDpsEnabled = true, warlockDpsEnabled = true,
    druidDpsEnabled = true, deathKnightDpsEnabled = true,
    painSuppressionEnabled = true, guardianSpiritEnabled = true,
    powerInfusionEnabled = true, fearWardEnabled = true, levitateEnabled = true, hymnOfHopeEnabled = true, divineHymnEnabled = true,
    priestBuffChatEnabled = true,
    priestBuffWhisperEnabled = true,
    priestBuffPhrases = {}, priestBuffPhraseEnabled = {},
    layOnHandsEnabled = true, beaconOfLightEnabled = true, handOfProtectionEnabled = true,
    divineInterventionEnabled = true, handOfFreedomEnabled = true, handOfSacrificeEnabled = true,
    paladinBuffChatEnabled = true, paladinBuffWhisperEnabled = true,
    paladinBuffPhrases = {}, paladinBuffPhraseEnabled = {},
    innervateEnabled = true, tranquilityEnabled = true, rebirthEnabled = true,
    druidBuffChatEnabled = true, druidBuffWhisperEnabled = true,
    earthShieldEnabled = true, bloodlustEnabled = true, manaTideEnabled = true,
    shamanBuffChatEnabled = true, shamanBuffWhisperEnabled = true,
    abilitySettings = {},
    specializationDatabase = {},
    customClassAbilities = {}, classAbilityCatalog = {},
    voiceRescueEnabled = true, voiceHymnOfHopeEnabled = true,
    voiceDivineHymnEnabled = true, voiceAllyDeathEnabled = true,
    bgSaveCount = 0, bgSessionId = "",
    phrases = {}, phraseEnabled = {}, streakNames = {},
    stats = { totalDamageEvents = 0, abilityCasts = 0, criticalHits = 0, kills = 0, categoryEvents = { CRITICAL = 0, BURST = 0, EXECUTE = 0, CONTROL = 0 }, byTarget = {}, bySpell = {} }, totalSaves = 0, bestStreak = 0,
    combatCategories = { critical = true, burst = true, execute = true, control = true },
    targetAnalysisEnabled = true, targetWindowCount = 1, targetWindowScale = 0.90, targetWindowLocked = false,
    targetWindowPoint = "CENTER", targetWindowRelativePoint = "CENTER", targetWindowX = 0, targetWindowY = -120,
    targetWindowPositions = {},
    switchOverlayPoint = "TOP", switchOverlayRelativePoint = "TOP", switchOverlayX = 0, switchOverlayY = -185,
}

DamageLife_defensiveSpells = {
    [33206] = "PRIEST", [47788] = "PRIEST",
    [6940] = "PALADIN", [1022] = "PALADIN", [5599] = "PALADIN", [10278] = "PALADIN",
    [22812] = "DRUID", [61336] = "DRUID",
    [974] = "SHAMAN", [32593] = "SHAMAN", [32594] = "SHAMAN", [49284] = "SHAMAN", [49283] = "SHAMAN",
}



DamageLife_absorbSpells = {
    [17] = true, [592] = true, [600] = true, [3747] = true, [6065] = true, [6066] = true,
    [10898] = true, [10899] = true, [10900] = true, [10901] = true, [25217] = true,
    [25218] = true, [48065] = true, [48066] = true,
    [47753] = true,
}
DamageLife_defensiveSpellSettings = { [33206] = "painSuppressionEnabled", [47788] = "guardianSpiritEnabled" }
DamageLife_priestTrackedSpells = {
    [33206] = "painSuppressionEnabled",
    [10060] = "powerInfusionEnabled",
    [47788] = "guardianSpiritEnabled",
    [6346] = "fearWardEnabled",
}
DamageLife_paladinTrackedSpells = {
    [633] = "layOnHandsEnabled", [2800] = "layOnHandsEnabled", [10310] = "layOnHandsEnabled", [27154] = "layOnHandsEnabled", [48788] = "layOnHandsEnabled",
    [53563] = "beaconOfLightEnabled",
    [1022] = "handOfProtectionEnabled", [5599] = "handOfProtectionEnabled", [10278] = "handOfProtectionEnabled",
    [19752] = "divineInterventionEnabled", [1044] = "handOfFreedomEnabled", [6940] = "handOfSacrificeEnabled",
}
DamageLife_druidTrackedSpells = {
    [29166] = "innervateEnabled",
    [740] = "tranquilityEnabled", [8918] = "tranquilityEnabled", [9862] = "tranquilityEnabled", [9863] = "tranquilityEnabled",
    [26983] = "tranquilityEnabled", [48446] = "tranquilityEnabled", [48447] = "tranquilityEnabled",
    [20484] = "rebirthEnabled", [20739] = "rebirthEnabled", [20742] = "rebirthEnabled", [20747] = "rebirthEnabled",
    [20748] = "rebirthEnabled", [26994] = "rebirthEnabled", [48477] = "rebirthEnabled",
}
DamageLife_shamanTrackedSpells = {
    [974] = "earthShieldEnabled", [32593] = "earthShieldEnabled", [32594] = "earthShieldEnabled", [49283] = "earthShieldEnabled", [49284] = "earthShieldEnabled",
    [2825] = "bloodlustEnabled", [32182] = "bloodlustEnabled",
    [16190] = "manaTideEnabled",
}
DamageLife_defensiveSpellSettings[6940] = "handOfSacrificeEnabled"
DamageLife_defensiveSpellSettings[1022], DamageLife_defensiveSpellSettings[5599], DamageLife_defensiveSpellSettings[10278] = "handOfProtectionEnabled", "handOfProtectionEnabled", "handOfProtectionEnabled"
DamageLife_defensiveSpellSettings[974], DamageLife_defensiveSpellSettings[32593], DamageLife_defensiveSpellSettings[32594] = "earthShieldEnabled", "earthShieldEnabled", "earthShieldEnabled"
DamageLife_defensiveSpellSettings[49283], DamageLife_defensiveSpellSettings[49284] = "earthShieldEnabled", "earthShieldEnabled"
DamageLife_classSetting = { PRIEST = "priestBuffsEnabled", PALADIN = "paladinBuffsEnabled", DRUID = "druidBuffsEnabled", SHAMAN = "shamanBuffsEnabled" }
local dlState = {
    tracked = {},
    unitsByGUID = {},
    ownAuras = {},
    lastTargetAnnouncement = {},
    playerGUID = nil,
    streak = 0,
    lastSaveAt = 0,
    lastEmoteAt = 0,
    lastPhraseIndex = nil,
    recentDpsKills = {},
    recentDpsTargetDamage = {},
    lastDpsKillAt = 0,
    recentAbilityAnnouncements = {},
    lastAbilityPhraseIndex = {},
    elapsedSinceScan = 0,
    inCombat = false,
    currentInstanceType = "none",
    lastEnteredInstanceType = "none",
    recentAllyDeaths = {},
}
local sessionStats = { saves = 0, attempts = 0, failures = 0, healing = 0, prevented = 0 }
local combatStats = { saves = 0, attempts = 0, failures = 0 }
local battlegroundStats = { saves = 0, attempts = 0, failures = 0 }

local function battlegroundSessionId()
    if dlState.currentInstanceType ~= "pvp" and dlState.currentInstanceType ~= "arena" then return "" end
    local zone = GetRealZoneText and GetRealZoneText() or "Battleground"
    local runtime = GetBattlefieldInstanceRunTime and GetBattlefieldInstanceRunTime() or 0
    if (tonumber(runtime) or 0) <= 0 and DamageLifeDB and DamageLifeDB.bgSessionId and DamageLifeDB.bgSessionId ~= "" then
        return DamageLifeDB.bgSessionId
    end
    local started = (time and time() or 0) - math.floor((tonumber(runtime) or 0) / 1000)
    return tostring(zone) .. ":" .. tostring(math.floor(started / 30))
end

local function refreshBattlegroundCounter()
    local identity = battlegroundSessionId()
    if identity == "" then
        DamageLifeDB.bgSessionId, DamageLifeDB.bgSaveCount = "", 0
        return
    end
    if DamageLifeDB.bgSessionId ~= identity then
        DamageLifeDB.bgSessionId, DamageLifeDB.bgSaveCount = identity, 0
        battlegroundStats = { saves = 0, attempts = 0, failures = 0 }
    end
end
DamageLife_defaultPriestBuffPhrases = {
    "защищает {target} с помощью {spell}!",
    "дарует {target} защиту: {spell}!",
    "призывает {spell}, чтобы уберечь {target}!",
    "не позволяет {target} погибнуть — {spell}!",
    "окружает {target} божественной защитой: {spell}!",
    "встаёт между смертью и {target}, применяя {spell}!",
}
DamageLife_defaultPaladinBuffPhrases = {
    "защищает {target} с помощью {spell}!",
    "озаряет {target} силой {spell}!",
    "призывает Свет и применяет {spell} к {target}!",
    "не оставляет {target} без защиты — {spell}!",
    "дарует {target} благословение: {spell}!",
    "направляет священную силу на {target}: {spell}!",
}

DamageLife_defaultNatureBuffPhrases = {
    "поддерживает {target} с помощью {spell}!",
    "дарует {target} силу природы: {spell}!",
    "призывает {spell}, чтобы помочь {target}!",
    "укрепляет {target}, применяя {spell}!",
    "окружает {target} природной энергией: {spell}!",
    "направляет {spell} на {target}!",
}
DamageLife_defaultGroupBuffPhrases = {
    "призывает {spell} для всей группы!",
    "наполняет союзников силой: {spell}!",
    "ведёт группу в бой с помощью {spell}!",
    "пробуждает боевой дух союзников: {spell}!",
    "обрушивает на поле боя мощь {spell}!",
    "дарует группе неудержимую силу: {spell}!",
}

DamageLife_defaultHymnPhrases = {
    "{spell}! Поддерживаю всю группу!",
    "Держитесь! Начинаю {spell}!",
    "Соберитесь вместе — применяю {spell}!",
    "Не сдавайтесь! Сейчас прозвучит {spell}!",
    "Помогаю всей группе с помощью {spell}!",
    "Всем приготовиться — {spell}!",
}

DamageLife_defaultTranquilityPhrases = {
    "{spell}! Исцеляю всю группу!",
    "Соберитесь рядом — начинаю {spell}!",
    "Призываю силы природы: {spell}!",
    "Держитесь! Сейчас применяю {spell}!",
    "Помогаю всей группе с помощью {spell}!",
    "Всем приготовиться — {spell}!",
}

DamageLife_defaultRebirthPhrases = {
    "возвращает {target} к жизни с помощью {spell}!",
    "призывает {target} обратно в бой — {spell}!",
    "не отпускает {target} в мир духов: {spell}!",
    "дарует {target} новое дыхание жизни — {spell}!",
    "возрождает {target} силой природы: {spell}!",
    "поднимает {target} на ноги с помощью {spell}!",
}

DamageLife_defaultLevitatePhrases = {
    "На вас наложена {spell}.",
    "Вы получили {spell} — осторожнее с высотой!",
    "Дарую вам лёгкость: {spell}.",
    "Теперь вы парите — на вас действует {spell}.",
    "Используйте {spell}, чтобы безопасно спуститься.",
    "Над землёй вас удерживает {spell}.",
}

DamageLifeAbilityDefinitions = {
    { key = "PRIEST_PAIN", class = "PRIEST", label = "Подавление боли", setting = "painSuppressionEnabled", spellId = 33206, spellIds = { 33206 }, icon = "Interface\\Icons\\Spell_Holy_PainSupression", DamageLife_defaults = DamageLife_defaultPriestBuffPhrases, legacy = "PRIEST" },
    { key = "PRIEST_POWER", class = "PRIEST", label = "Придание сил", setting = "powerInfusionEnabled", spellId = 10060, spellIds = { 10060 }, icon = "Interface\\Icons\\Spell_Holy_PowerInfusion", DamageLife_defaults = DamageLife_defaultPriestBuffPhrases, legacy = "PRIEST" },
    { key = "PRIEST_GUARDIAN", class = "PRIEST", label = "Оберегающий дух", setting = "guardianSpiritEnabled", spellId = 47788, spellIds = { 47788 }, icon = "Interface\\Icons\\Spell_Holy_GuardianSpirit", DamageLife_defaults = DamageLife_defaultPriestBuffPhrases, legacy = "PRIEST" },
    { key = "PRIEST_FEAR_WARD", class = "PRIEST", label = "Защита от страха", setting = "fearWardEnabled", spellId = 6346, spellIds = { 6346 }, icon = "Interface\\Icons\\Spell_Holy_Excorcism", DamageLife_defaults = DamageLife_defaultPriestBuffPhrases, legacy = "PRIEST" },
    { key = "PRIEST_LEVITATE", class = "PRIEST", label = "Левитация", setting = "levitateEnabled", spellId = 1706, spellIds = { 1706 }, icon = "Interface\\Icons\\Spell_Holy_LayOnHands", DamageLife_defaults = DamageLife_defaultLevitatePhrases, whisperOnly = true },
    { key = "PRIEST_HOPE", class = "PRIEST", label = "Гимн надежды", setting = "hymnOfHopeEnabled", spellId = 64901, spellIds = { 64901 }, icon = "Interface\\Icons\\Spell_Holy_SymbolOfHope", DamageLife_defaults = DamageLife_defaultHymnPhrases, groupWide = true, announcementChannel = "YELL" },
    { key = "PRIEST_DIVINE", class = "PRIEST", label = "Божественный гимн", setting = "divineHymnEnabled", spellId = 64843, spellIds = { 64843 }, icon = "Interface\\Icons\\Spell_Holy_DivineHymn", DamageLife_defaults = DamageLife_defaultHymnPhrases, groupWide = true, announcementChannel = "YELL" },
    { key = "PALADIN_HANDS", class = "PALADIN", label = "Возложение рук", setting = "layOnHandsEnabled", spellId = 48788, spellIds = { 633, 2800, 10310, 27154, 48788 }, icon = "Interface\\Icons\\Spell_Holy_LayOnHands", DamageLife_defaults = DamageLife_defaultPaladinBuffPhrases, legacy = "PALADIN" },
    { key = "PALADIN_BEACON", class = "PALADIN", label = "Частица Света", setting = "beaconOfLightEnabled", spellId = 53563, spellIds = { 53563 }, icon = "Interface\\Icons\\Ability_Paladin_BeaconofLight", DamageLife_defaults = DamageLife_defaultPaladinBuffPhrases, legacy = "PALADIN" },
    { key = "PALADIN_PROTECTION", class = "PALADIN", label = "Длань защиты", setting = "handOfProtectionEnabled", spellId = 10278, spellIds = { 1022, 5599, 10278 }, icon = "Interface\\Icons\\Spell_Holy_SealOfProtection", DamageLife_defaults = DamageLife_defaultPaladinBuffPhrases, legacy = "PALADIN" },
    { key = "PALADIN_INTERVENTION", class = "PALADIN", label = "Божественное вмешательство", setting = "divineInterventionEnabled", spellId = 19752, spellIds = { 19752 }, icon = "Interface\\Icons\\Spell_Nature_TimeStop", DamageLife_defaults = DamageLife_defaultPaladinBuffPhrases, legacy = "PALADIN" },
    { key = "PALADIN_FREEDOM", class = "PALADIN", label = "Длань свободы", setting = "handOfFreedomEnabled", spellId = 1044, spellIds = { 1044 }, icon = "Interface\\Icons\\Spell_Holy_SealOfValor", DamageLife_defaults = DamageLife_defaultPaladinBuffPhrases, legacy = "PALADIN" },
    { key = "PALADIN_SACRIFICE", class = "PALADIN", label = "Длань жертвенности", setting = "handOfSacrificeEnabled", spellId = 6940, spellIds = { 6940 }, icon = "Interface\\Icons\\Spell_Holy_SealOfSacrifice", DamageLife_defaults = DamageLife_defaultPaladinBuffPhrases, legacy = "PALADIN" },
    { key = "DRUID_INNERVATE", class = "DRUID", label = "Озарение", setting = "innervateEnabled", spellId = 29166, spellIds = { 29166 }, icon = "Interface\\Icons\\Spell_Nature_Lightning", DamageLife_defaults = DamageLife_defaultNatureBuffPhrases, legacy = "DRUID" },
    { key = "DRUID_TRANQUILITY", class = "DRUID", label = "Спокойствие", setting = "tranquilityEnabled", spellId = 48447, spellIds = { 740, 8918, 9862, 9863, 26983, 48446, 48447 }, icon = "Interface\\Icons\\Spell_Nature_Tranquility", DamageLife_defaults = DamageLife_defaultTranquilityPhrases, legacy = "DRUID", groupWide = true, announcementChannel = "YELL" },
    { key = "DRUID_REBIRTH", class = "DRUID", label = "Возрождение", setting = "rebirthEnabled", spellId = 48477, spellIds = { 20484, 20739, 20742, 20747, 20748, 26994, 48477 }, icon = "Interface\\Icons\\Spell_Nature_Reincarnation", DamageLife_defaults = DamageLife_defaultRebirthPhrases, legacy = "DRUID", announceOnCast = true },
    { key = "SHAMAN_EARTH", class = "SHAMAN", label = "Щит земли", setting = "earthShieldEnabled", spellId = 49284, spellIds = { 974, 32593, 32594, 49283, 49284 }, icon = "Interface\\Icons\\Spell_Nature_SkinofEarth", DamageLife_defaults = DamageLife_defaultNatureBuffPhrases, legacy = "SHAMAN" },
    { key = "SHAMAN_BLOODLUST", class = "SHAMAN", label = "Жажда крови / Героизм", setting = "bloodlustEnabled", spellId = 2825, spellIds = { 2825, 32182 }, icon = "Interface\\Icons\\Spell_Nature_BloodLust", DamageLife_defaults = DamageLife_defaultGroupBuffPhrases, legacy = "SHAMAN", groupWide = true, announcementChannel = "YELL" },
    { key = "SHAMAN_MANA_TIDE", class = "SHAMAN", label = "Тотем прилива маны", setting = "manaTideEnabled", spellId = 16190, spellIds = { 16190 }, icon = "Interface\\Icons\\Spell_Frost_SummonWaterElemental", DamageLife_defaults = DamageLife_defaultGroupBuffPhrases, legacy = "SHAMAN", groupWide = true, announcementChannel = "YELL" },
}
DamageLife_abilityBySpellId = {}
for _, definition in ipairs(DamageLifeAbilityDefinitions) do for _, spellId in ipairs(definition.spellIds) do DamageLife_abilityBySpellId[spellId] = definition end end

local function chat(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99DamageLife:|r " .. message)
end

local function debugChat(message)
    if DamageLifeDB and DamageLifeDB.debug then chat("|cffaaaaaa[проверка]|r " .. message) end
end

local function truncateUtf8Characters(text, maximum)
    text = text or ""
    local position, count, bytes = 1, 0, #text
    while position <= bytes and count < maximum do
        local first = string.byte(text, position)
        local length = first < 128 and 1 or (first < 224 and 2 or (first < 240 and 3 or 4))
        if position + length - 1 > bytes then break end
        position, count = position + length, count + 1
    end
    return string.sub(text, 1, position - 1)
end

local function deepDefaults()
    if not DamageLifeDB then DamageLifeDB = {} end
    if DamageLifeDB.voiceNotifications == nil and DamageLifeDB.voiceEnabled ~= nil then
        DamageLifeDB.voiceNotifications = { enabled = DamageLifeDB.voiceEnabled ~= false }
    end
    local function copyDefault(value)
        if type(value) ~= "table" then return value end
        local result = {}
        for k, v in pairs(value) do result[k] = copyDefault(v) end
        return result
    end
    local previousWidgetDesign = DamageLifeDB.widgetDesignVersion or 0
    for key, value in pairs(DamageLife_defaults) do if DamageLifeDB[key] == nil then DamageLifeDB[key] = copyDefault(value) end end
    if previousWidgetDesign < 2 then
        DamageLifeDB.widgetR, DamageLifeDB.widgetG, DamageLifeDB.widgetB = 1, 0.65, 0.08
    end
    if previousWidgetDesign < 3 then
        DamageLifeDB.widgetPoint, DamageLifeDB.widgetRelativePoint = "TOP", "TOP"
        DamageLifeDB.widgetX, DamageLifeDB.widgetY, DamageLifeDB.widgetScale = 0, -276, 0.6
        DamageLifeDB.widgetDesignVersion = 3
    end

    DamageLifeDB.includeSelf, DamageLifeDB.includePets, DamageLifeDB.pvpOnly = false, false, false

    for _, key in ipairs({ "criticalAlertEnabled", "criticalAlertSound", "crisisTrackerEnabled", "crisisTrackerLocked",
        "crisisTrackerScale", "crisisTrackerPoint", "crisisTrackerRelativePoint", "crisisTrackerX", "crisisTrackerY",
        "crisisTrackerMaxRows" }) do
        DamageLifeDB[key] = nil
    end

    DamageLifeDB.resetStreakOnDeath, DamageLifeDB.resetStreakOutOfCombat = true, false
    DamageLifeDB.targetWindowCount = math.max(1, math.min(5, math.floor(tonumber(DamageLifeDB.targetWindowCount) or 1)))
    DamageLifeDB.targetWindowScale = math.max(0.6, math.min(1.5, tonumber(DamageLifeDB.targetWindowScale) or 0.9))
    DamageLifeDB.switchOverlayFontSize = math.max(12, math.min(36, tonumber(DamageLifeDB.switchOverlayFontSize) or 18))
    if DamageLifeDB.switchOverlayLocked == nil then DamageLifeDB.switchOverlayLocked = true end
    if type(DamageLifeDB.targetWindowPositions) ~= "table" then DamageLifeDB.targetWindowPositions = {} end
    if not DamageLifeDB.switchOverlayPoint then DamageLifeDB.switchOverlayPoint = "TOP" end
    if not DamageLifeDB.switchOverlayRelativePoint then DamageLifeDB.switchOverlayRelativePoint = "TOP" end
    if tonumber(DamageLifeDB.switchOverlayX) == nil then DamageLifeDB.switchOverlayX = 0 end
    if tonumber(DamageLifeDB.switchOverlayY) == nil then DamageLifeDB.switchOverlayY = -185 end
    if type(DamageLifeDB.targetNotifications) ~= "table" then DamageLifeDB.targetNotifications = {} end
    local tn = DamageLifeDB.targetNotifications
    if tn.enabled == nil then tn.enabled = true end
    if tn.vulnerable == nil then tn.vulnerable = true end
    if tn.lastDefense == nil then tn.lastDefense = true end
    if tn.defenseRegained == nil then tn.defenseRegained = true end
    if tn.execute == nil then tn.execute = true end
    if tn.priority == nil then tn.priority = true end
    if tn.lowHP == nil then tn.lowHP = false end
    if tn.chat == nil then tn.chat = false end
    if tn.sound == nil then tn.sound = true end
    if tn.attention == nil then tn.attention = true end
    if tonumber(tn.attentionSeconds) == nil then tn.attentionSeconds = 3.0 end
    DamageLifeDB.voiceNotifications = DamageLifeDB.voiceNotifications or { enabled = true, profile = "MALE", switch = true, volume = 1.0, notificationMode = "VOICE" }
    DamageLifeDB.voiceNotifications.profile = "MALE"
    if DamageLifeDB.voiceNotifications.enabled == nil then DamageLifeDB.voiceNotifications.enabled = true end
    if DamageLifeDB.voiceNotifications.switch == nil then DamageLifeDB.voiceNotifications.switch = true end
    if tonumber(DamageLifeDB.voiceNotifications.volume) == nil then DamageLifeDB.voiceNotifications.volume = 1.0 end
    DamageLifeDB.voiceNotifications.combatVoice = DamageLifeDB.voiceNotifications.combatVoice ~= false
    DamageLifeDB.voiceNotifications.shortSounds = DamageLifeDB.voiceNotifications.shortSounds == true
    if DamageLifeDB.voiceNotifications.enabled == nil then
        DamageLifeDB.voiceNotifications.enabled = DamageLifeDB.voiceEnabled ~= false
    end
    DamageLifeDB.voiceEnabled = DamageLifeDB.voiceNotifications.enabled == true
    DamageLifeDB.voiceNotifications.events = DamageLifeDB.voiceNotifications.events or {}
    tn.executePercent = math.max(5, math.min(50, tonumber(tn.executePercent) or 20))
    tn.cooldown = math.max(0.5, math.min(10, tonumber(tn.cooldown) or 2))


    DamageLifeDB.countMode = "STRICT"
    DamageLifeDB.stats = DamageLifeDB.stats or {}
    DamageLifeDB.stats.totalDamageEvents = tonumber(DamageLifeDB.stats.totalDamageEvents) or 0
    DamageLifeDB.stats.abilityCasts = tonumber(DamageLifeDB.stats.abilityCasts) or 0
    DamageLifeDB.stats.criticalHits = tonumber(DamageLifeDB.stats.criticalHits) or 0
    DamageLifeDB.stats.kills = tonumber(DamageLifeDB.stats.kills) or 0
    DamageLifeDB.stats.categoryEvents = DamageLifeDB.stats.categoryEvents or {}
    DamageLifeDB.stats.categoryBySpell = DamageLifeDB.stats.categoryBySpell or {}
    DamageLifeDB.stats.categoryByTarget = DamageLifeDB.stats.categoryByTarget or {}
    for _, category in ipairs({ "CRITICAL", "BURST", "EXECUTE", "CONTROL" }) do
        DamageLifeDB.stats.categoryEvents[category] = tonumber(DamageLifeDB.stats.categoryEvents[category]) or 0
        DamageLifeDB.stats.categoryBySpell[category] = DamageLifeDB.stats.categoryBySpell[category] or {}
        DamageLifeDB.stats.categoryByTarget[category] = DamageLifeDB.stats.categoryByTarget[category] or {}
    end
    DamageLifeDB.combatCategories = DamageLifeDB.combatCategories or {}
    for _, category in ipairs({ "critical", "burst", "execute", "control" }) do if DamageLifeDB.combatCategories[category] == nil then DamageLifeDB.combatCategories[category] = true end end
    DamageLifeDB.stats.byTarget = DamageLifeDB.stats.byTarget or {}
    DamageLifeDB.stats.bySpell = DamageLifeDB.stats.bySpell or {}
    local s = DamageLifeDB.stats
    s.totalSaves = s.totalSaves or DamageLifeDB.totalSaves or 0
    s.bestStreak = s.bestStreak or DamageLifeDB.bestStreak or 0
    s.attempts = s.attempts or 0; s.failures = s.failures or 0
    s.lethalPreventions = s.lethalPreventions or 0
    s.effectiveHealing = s.effectiveHealing or 0; s.prevented = s.prevented or 0
    s.byTarget = s.byTarget or {}; s.bySpell = s.bySpell or {}; s.byClass = s.byClass or {}
    s.buffCasts = s.buffCasts or 0; s.buffBySpell = s.buffBySpell or {}; s.buffByTarget = s.buffByTarget or {}


    local legacyEmotes = {
        ["вырывает {target} из лап смерти!"] = true,
        ["спасает {target} от верной смерти!"] = true,
        ["дарует {target} второй шанс!"] = true,
        ["возвращает {target} в бой!"] = true,
        ["удерживает {target} среди живых!"] = true,
        ["становится ангелом-хранителем для {target}!"] = true,
        ["совершает чудо — {target} остаётся в живых!"] = true,
        ["говорит смерти «не сегодня!» — {target} продолжает бой!"] = true,
    }
    local function isLegacyDpsPhrase(value)
        if legacyEmotes[value] then return true end
        local v = string.lower(tostring(value or ""))
        return v:find("лап смерти", 1, true) ~= nil or v:find("верной смерти", 1, true) ~= nil
            or v:find("второй шанс", 1, true) ~= nil or v:find("среди живых", 1, true) ~= nil
            or v:find("ангелом%-хранителем") ~= nil or v:find("не сегодня", 1, true) ~= nil
    end
    for i = 1, #DamageLife_defaultPhrases do
        if isLegacyDpsPhrase(DamageLifeDB.phrases[i]) then DamageLifeDB.phrases[i] = DamageLife_defaultPhrases[i] end
        if DamageLifeDB.phrases[i] == nil then DamageLifeDB.phrases[i] = DamageLife_defaultPhrases[i] end
        DamageLifeDB.phrases[i] = truncateUtf8Characters(DamageLifeDB.phrases[i], 100)
        if DamageLifeDB.phraseEnabled[i] == nil then DamageLifeDB.phraseEnabled[i] = true end
    end
    local oldSeries = { ["LIFE SAVED!"]=true, ["DOUBLE SAVE!"]=true, ["TRIPLE SAVE!"]=true, ["SAVING SPREE!"]=true, ["GUARDIAN ANGEL!"]=true, ["DIVINE RESCUE!"]=true, ["IMMORTAL SAVIOR!"]=true }
    for i = 1, #DamageLife_defaultStreakNames do
        if DamageLifeDB.streakNames[i] == nil or oldSeries[DamageLifeDB.streakNames[i]] then DamageLifeDB.streakNames[i] = DamageLife_defaultStreakNames[i] end
    end
    for i = 1, #DamageLife_defaultPriestBuffPhrases do
        if DamageLifeDB.priestBuffPhrases[i] == nil then DamageLifeDB.priestBuffPhrases[i] = DamageLife_defaultPriestBuffPhrases[i] end
        if i > 1 and DamageLifeDB.priestBuffPhraseEnabled[i] == nil then DamageLifeDB.priestBuffPhraseEnabled[i] = true end
    end
    for i = 1, #DamageLife_defaultPaladinBuffPhrases do
        if DamageLifeDB.paladinBuffPhrases[i] == nil then DamageLifeDB.paladinBuffPhrases[i] = DamageLife_defaultPaladinBuffPhrases[i] end
        if i > 1 and DamageLifeDB.paladinBuffPhraseEnabled[i] == nil then DamageLifeDB.paladinBuffPhraseEnabled[i] = true end
    end
    DamageLifeDB.abilitySettings = DamageLifeDB.abilitySettings or {}
    for _, definition in ipairs(DamageLifeAbilityDefinitions) do
        local config = DamageLifeDB.abilitySettings[definition.key]
        if not config then config = {}; DamageLifeDB.abilitySettings[definition.key] = config end
        local oldEmote, oldWhisper, oldPhrases, oldPhraseEnabled
        if definition.legacy == "PRIEST" then
            oldEmote, oldWhisper = DamageLifeDB.priestBuffChatEnabled, DamageLifeDB.priestBuffWhisperEnabled
            oldPhrases, oldPhraseEnabled = DamageLifeDB.priestBuffPhrases, DamageLifeDB.priestBuffPhraseEnabled
        elseif definition.legacy == "PALADIN" then
            oldEmote, oldWhisper = DamageLifeDB.paladinBuffChatEnabled, DamageLifeDB.paladinBuffWhisperEnabled
            oldPhrases, oldPhraseEnabled = DamageLifeDB.paladinBuffPhrases, DamageLifeDB.paladinBuffPhraseEnabled
        elseif definition.legacy == "DRUID" then
            oldEmote, oldWhisper = DamageLifeDB.druidBuffChatEnabled, DamageLifeDB.druidBuffWhisperEnabled
        elseif definition.legacy == "SHAMAN" then
            oldEmote, oldWhisper = DamageLifeDB.shamanBuffChatEnabled, DamageLifeDB.shamanBuffWhisperEnabled
        end
        if definition.whisperOnly then
            config.emote = false
            if config.whisper == nil then config.whisper = true end
        else
            if config.emote == nil then config.emote = oldEmote ~= false end
            if config.whisper == nil then config.whisper = not definition.groupWide and oldWhisper ~= false or false end
        end
        config.phrases = config.phrases or {}
        config.phraseEnabled = config.phraseEnabled or {}


        if definition.key == "PRIEST_LEVITATE" and (config.messageDefaultsVersion or 0) < 1 then
            for i = 1, 6 do
                config.phrases[i] = definition.DamageLife_defaults[i]
                if i > 1 then config.phraseEnabled[i] = true end
            end
            config.messageDefaultsVersion = 1
        end
        for i = 1, 6 do
            if config.phrases[i] == nil then config.phrases[i] = oldPhrases and oldPhrases[i] or definition.DamageLife_defaults[i] end
            config.phrases[i] = truncateUtf8Characters(config.phrases[i], 70)
            if i > 1 and config.phraseEnabled[i] == nil then
                if oldPhraseEnabled and oldPhraseEnabled[i] ~= nil then config.phraseEnabled[i] = oldPhraseEnabled[i] and true or false
                else config.phraseEnabled[i] = true end
            end
        end
    end
    DamageLifeDB.totalSaves, DamageLifeDB.bestStreak = s.totalSaves, s.bestStreak
end

local function instanceAllowed()


    if dlState.currentInstanceType == "pvp" then return DamageLifeDB.allowBattlegrounds end
    if dlState.currentInstanceType == "arena" then return DamageLifeDB.allowArenas end
    if dlState.currentInstanceType == "party" then return DamageLifeDB.allowDungeons end
    if dlState.currentInstanceType == "raid" then return DamageLifeDB.allowRaids end
    return DamageLifeDB.allowWorld
end

local healingRangeSpells = {
    PRIEST = { 48071, 48070, 2061 },
    PALADIN = { 48782, 48781, 635 },
    DRUID = { 48378, 48377, 5185 },
    SHAMAN = { 49273, 49272, 331 },
}
local function unitInHealingRange(unit)
    if UnitIsUnit(unit, "player") then return true end


    if UnitInRange then
        local groupResult = UnitInRange(unit)
        if groupResult then return true end
    end
    local _, classToken = UnitClass("player")
    local spellIds = healingRangeSpells[classToken]
    if spellIds and IsSpellInRange then
        for _, spellId in ipairs(spellIds) do
            local known = not IsSpellKnown or IsSpellKnown(spellId)
            local spellName = known and GetSpellInfo(spellId)
            if spellName then
                local result = IsSpellInRange(spellName, unit)
                if result ~= nil then return result == 1 end
            end
        end
    end


    if CheckInteractDistance and CheckInteractDistance(unit, 4) then return true end
    return false
end

local function unitAllowed(unit)
    if not instanceAllowed() then return false end
    if not UnitIsFriend("player", unit) or not UnitCanAssist("player", unit) then return false end
    if not unitInHealingRange(unit) then return false end
    if UnitIsUnit(unit, "player") and not DamageLifeDB.includeSelf then return false end
    if string.find(unit, "pet") and not DamageLifeDB.includePets then return false end
    if DamageLifeDB.pvpOnly and dlState.currentInstanceType ~= "pvp" and dlState.currentInstanceType ~= "arena" and not UnitIsPVP(unit) then return false end
    return true
end

local function rebuildUnitMap()
    wipe(dlState.unitsByGUID)
    local function add(unit)
        if UnitExists(unit) and UnitIsFriend("player", unit) and UnitCanAssist("player", unit) then
            local guid = UnitGUID(unit); if guid then dlState.unitsByGUID[guid] = unit end
        end
    end
    add("player"); if DamageLifeDB.includePets then add("pet") end
    if GetNumRaidMembers() > 0 then
        for i = 1, GetNumRaidMembers() do add("raid" .. i); if DamageLifeDB.includePets then add("raidpet" .. i) end end
    else
        for i = 1, GetNumPartyMembers() do add("party" .. i); if DamageLifeDB.includePets then add("partypet" .. i) end end
    end
    for guid, state in pairs(dlState.tracked) do
        if not dlState.unitsByGUID[guid] then state.active, state.pending, state.crisisVisible = false, false, false end
    end
end

local function healthData(unit)
    if not unit or not UnitExists(unit) or UnitIsDeadOrGhost(unit) then return end
    local maximum = UnitHealthMax(unit)
    if not maximum or maximum <= 0 then return end
    local current = UnitHealth(unit)
    return current, maximum, current / maximum
end

local function decayPressure(state, now)
    now = now or GetTime()
    local elapsed = now - (state.lastPressureDecay or now)
    if elapsed > 0 then
        local decay = math.exp(-elapsed / 3)
        state.recentOwnHealing = (state.recentOwnHealing or 0) * decay
        state.recentAbsorb = (state.recentAbsorb or 0) * decay
        state.recentDamage = (state.recentDamage or 0) * decay
        state.lastPressureDecay = now
    end
end

local function statIncrement(bucket, key, amount)
    bucket[key] = (bucket[key] or 0) + (amount or 1)
end

local function refreshStatsUI()
    if DamageLifeSettings_RefreshStats then DamageLifeSettings_RefreshStats() end
end

local function recordAttempt()
    statIncrement(DamageLifeDB.stats, "attempts"); statIncrement(sessionStats, "attempts"); statIncrement(combatStats, "attempts")
    if dlState.currentInstanceType == "pvp" or dlState.currentInstanceType == "arena" then statIncrement(battlegroundStats, "attempts") end
    if OraculStatisticsEngine then OraculStatisticsEngine:RecordRescueAttempt() end
    refreshStatsUI()
end

local function recordFailure(state)
    statIncrement(DamageLifeDB.stats, "failures"); statIncrement(sessionStats, "failures"); statIncrement(combatStats, "failures")
    if dlState.currentInstanceType == "pvp" or dlState.currentInstanceType == "arena" then statIncrement(battlegroundStats, "failures") end
    if OraculStatisticsEngine then OraculStatisticsEngine:RecordRescueFailure(state) end
    debugChat("спасти " .. (state.name or UNKNOWN) .. " не удалось")
    refreshStatsUI()
end

local function beginCrisis(guid, unit, current, maximum)
    if not unitAllowed(unit) then return end
    local state = dlState.tracked[guid]
    if state and (state.active or not state.armed) then return end
    state = state or {}; dlState.tracked[guid] = state
    local className, classToken = UnitClass(unit)
    state.active, state.armed, state.pending, state.crisisVisible, state.crisisResolvedAt = true, false, false, true, nil
    state.startedAt, state.startHealth, state.maxHealth = GetTime(), current, maximum
    state.ownHealing, state.totalHealing, state.prevented, state.lethalPrevented = 0, 0, 0, false
    state.recentOwnHealing, state.recentAbsorb, state.recentDamage, state.lastPressureDecay = 0, 0, 0, GetTime()
    state.name, state.unit, state.guid = UnitName(unit) or UNKNOWN, unit, guid
    state.className, state.classToken = className or UNKNOWN, classToken or "UNKNOWN"
    state.lastOwnSpell, state.lastOwnHealAt, state.lastHealerGUID, state.defensiveSpell = nil, 0, nil, nil
    state.lastOwnContributionAt = 0
    if dlState.ownAuras[guid] then
        for spellId, spellName in pairs(dlState.ownAuras[guid]) do
            local setting = DamageLife_defensiveSpellSettings[spellId]
            if DamageLife_defensiveSpells[spellId] and (not setting or DamageLifeDB[setting]) then state.defensiveSpell, state.lastOwnSpell = spellName, spellName; break end
        end
    end
    state.reportedReject = false
    recordAttempt()
    debugChat("окно спасения открыто: " .. state.name .. " — " .. math.floor(current / maximum * 100 + 0.5) .. "%")
end

local widget = CreateFrame("Frame", "DamageLifeSaveWidget", UIParent)
widget:SetSize(420, 500); widget:SetFrameStrata("HIGH"); widget:EnableMouse(true); widget:SetMovable(true); widget:SetClampedToScreen(true)
widget:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 8, edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
widget:SetBackdropColor(0.005, 0.012, 0.022, 0.10); widget:SetBackdropBorderColor(0.85, 0.64, 0.18, 0); widget:Hide()
widget.inner = widget:CreateTexture(nil, "BACKGROUND"); widget.inner:SetTexture("Interface\\Buttons\\WHITE8X8")
widget.inner:SetPoint("TOPLEFT", 6, -6); widget.inner:SetPoint("BOTTOMRIGHT", -6, 6); widget.inner:SetVertexColor(0.015, 0.07, 0.045, 0.42)
widget.topAccent = widget:CreateTexture(nil, "BORDER"); widget.topAccent:SetTexture("Interface\\Buttons\\WHITE8X8")
widget.topAccent:SetPoint("TOPLEFT", 10, -5); widget.topAccent:SetPoint("TOPRIGHT", -10, -5); widget.topAccent:SetHeight(2); widget.topAccent:SetVertexColor(1, 0.78, 0.18, 0.95)
widget.bottomAccent = widget:CreateTexture(nil, "BORDER"); widget.bottomAccent:SetTexture("Interface\\Buttons\\WHITE8X8")
widget.bottomAccent:SetPoint("BOTTOMLEFT", 10, 5); widget.bottomAccent:SetPoint("BOTTOMRIGHT", -10, 5); widget.bottomAccent:SetHeight(2); widget.bottomAccent:SetVertexColor(0.55, 0.38, 0.08, 0.9)

widget.portraitFrame = CreateFrame("Frame", nil, widget); widget.portraitFrame:SetSize(86, 86); widget.portraitFrame:SetPoint("LEFT", 12, 0)
widget.portraitFrame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 11, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
widget.portraitFrame:SetBackdropColor(0.01, 0.015, 0.012, 1); widget.portraitFrame:SetBackdropBorderColor(1, 0.75, 0.18, 1)
widget.icon = widget.portraitFrame:CreateTexture(nil, "ARTWORK"); widget.icon:SetPoint("TOPLEFT", 7, -7); widget.icon:SetPoint("BOTTOMRIGHT", -7, 7)
widget.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

widget.badge = CreateFrame("Frame", nil, widget); widget.badge:SetSize(32, 32); widget.badge:SetPoint("BOTTOMRIGHT", widget.portraitFrame, "BOTTOMRIGHT", 5, -2)
widget.badge:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 8, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
widget.badge:SetBackdropColor(0.03, 0.08, 0.18, 1); widget.badge:SetBackdropBorderColor(1, 0.75, 0.18, 1)
widget.badgeIcon = widget.badge:CreateTexture(nil, "ARTWORK"); widget.badgeIcon:SetPoint("TOPLEFT", 5, -5); widget.badgeIcon:SetPoint("BOTTOMRIGHT", -5, 5)
widget.badgeIcon:SetTexture("Interface\\Icons\\Spell_Holy_PowerWordShield")

widget.title = widget:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"); widget.title:SetPoint("TOPLEFT", 115, -17); widget.title:SetWidth(245); widget.title:SetJustifyH("LEFT")
widget.name = widget:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge"); widget.name:SetPoint("TOPLEFT", 115, -45); widget.name:SetWidth(245); widget.name:SetJustifyH("LEFT")
widget.subtitle = widget:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); widget.subtitle:SetPoint("TOPLEFT", 115, -74); widget.subtitle:SetWidth(245); widget.subtitle:SetJustifyH("LEFT")

widget.pulse = CreateFrame("Frame", nil, widget); widget.pulse:SetSize(112, 30); widget.pulse:SetPoint("RIGHT", -82, 2)
widget.pulseGlow = widget.pulse:CreateTexture(nil, "BORDER"); widget.pulseGlow:SetTexture("Interface\\Buttons\\WHITE8X8"); widget.pulseGlow:SetBlendMode("ADD")
widget.pulseGlow:SetPoint("LEFT", 0, 0); widget.pulseGlow:SetPoint("RIGHT", 0, 0); widget.pulseGlow:SetHeight(8); widget.pulseGlow:SetAlpha(0.14)
widget.pulseCore = widget.pulse:CreateTexture(nil, "ARTWORK"); widget.pulseCore:SetTexture("Interface\\Buttons\\WHITE8X8"); widget.pulseCore:SetBlendMode("ADD")
widget.pulseCore:SetPoint("LEFT", 0, 0); widget.pulseCore:SetPoint("RIGHT", 0, 0); widget.pulseCore:SetHeight(2)
widget.pulseSpark = widget.pulse:CreateTexture(nil, "OVERLAY"); widget.pulseSpark:SetTexture("Interface\\Cooldown\\star4"); widget.pulseSpark:SetBlendMode("ADD")
widget.pulseSpark:SetSize(24, 24); widget.pulseSpark:SetPoint("CENTER", widget.pulse, "LEFT", 22, 0)
widget.pulseDots = {}
for i, point in ipairs({ 18, 48, 82 }) do
    local dot = widget.pulse:CreateTexture(nil, "OVERLAY"); dot:SetTexture("Interface\\Cooldown\\star4"); dot:SetBlendMode("ADD")
    dot:SetSize(i == 2 and 12 or 8, i == 2 and 12 or 8); dot:SetPoint("CENTER", widget.pulse, "LEFT", point, 0); dot:SetAlpha(i == 2 and 0.55 or 0.3)
    widget.pulseDots[i] = dot
end

widget.healGlow = widget:CreateTexture(nil, "ARTWORK"); widget.healGlow:SetTexture("Interface\\Cooldown\\star4"); widget.healGlow:SetBlendMode("ADD")
widget.healGlow:SetSize(82, 82); widget.healGlow:SetPoint("RIGHT", -17, 2); widget.healGlow:SetVertexColor(0.65, 1, 0.05, 0.8)
widget.healFrame = CreateFrame("Frame", nil, widget); widget.healFrame:SetSize(54, 54); widget.healFrame:SetPoint("RIGHT", -31, 2)
widget.healFrame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 9, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
widget.healFrame:SetBackdropColor(0.08, 0.20, 0.01, 0.95); widget.healFrame:SetBackdropBorderColor(0.72, 1, 0.08, 1)
widget.healIcon = widget.healFrame:CreateTexture(nil, "ARTWORK"); widget.healIcon:SetPoint("TOPLEFT", 6, -6); widget.healIcon:SetPoint("BOTTOMRIGHT", -6, 6)
widget.healIcon:SetTexture("Interface\\Buttons\\WHITE8X8"); widget.healIcon:SetVertexColor(0.04, 0.10, 0.01, 0.85)
widget.healCrossH = widget.healFrame:CreateTexture(nil, "OVERLAY"); widget.healCrossH:SetTexture("Interface\\Buttons\\WHITE8X8"); widget.healCrossH:SetBlendMode("ADD")
widget.healCrossH:SetSize(32, 11); widget.healCrossH:SetPoint("CENTER")
widget.healCrossV = widget.healFrame:CreateTexture(nil, "OVERLAY"); widget.healCrossV:SetTexture("Interface\\Buttons\\WHITE8X8"); widget.healCrossV:SetBlendMode("ADD")
widget.healCrossV:SetSize(11, 32); widget.healCrossV:SetPoint("CENTER")

widget.close = CreateFrame("Button", nil, widget); widget.close:SetSize(24, 24); widget.close:SetPoint("TOPRIGHT", -5, -5)
widget.close:SetFontString(widget.close:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")); widget.close:GetFontString():SetAllPoints(); widget.close:SetText("X")
widget.close:SetScript("OnClick", function() widget.expires = nil; widget.editMode = false; widget:Hide() end)
widget.close:SetScript("OnEnter", function(self) self:GetFontString():SetTextColor(1, 1, 1) end)
widget.close:SetScript("OnLeave", function(self) self:GetFontString():SetTextColor(1, 0.75, 0.18) end)

widget.bar = CreateFrame("StatusBar", nil, widget); widget.bar:SetPoint("BOTTOMLEFT", 112, 10); widget.bar:SetPoint("BOTTOMRIGHT", -21, 10); widget.bar:SetHeight(4)
widget.bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar"); widget.bar:SetStatusBarColor(0.2, 1, 0.45); widget.bar:SetMinMaxValues(0, 1)
widget.barBg = widget.bar:CreateTexture(nil, "BACKGROUND"); widget.barBg:SetTexture("Interface\\Buttons\\WHITE8X8"); widget.barBg:SetAllPoints(); widget.barBg:SetVertexColor(0.08, 0.12, 0.04, 0.9)


widget.inner:ClearAllPoints(); widget.inner:SetSize(370, 470); widget.inner:SetPoint("CENTER", 0, -2); widget.inner:SetVertexColor(0.005, 0.018, 0.035, 0.06)
widget.topAccent:ClearAllPoints(); widget.topAccent:SetSize(72, 2); widget.topAccent:SetPoint("TOPLEFT", 32, -111)
widget.bottomAccent:ClearAllPoints(); widget.bottomAccent:SetSize(72, 2); widget.bottomAccent:SetPoint("TOPRIGHT", -32, -111)

widget.title:ClearAllPoints(); widget.title:SetPoint("TOP", 0, -35); widget.title:SetWidth(390); widget.title:SetHeight(76); widget.title:SetWordWrap(true); widget.title:SetJustifyV("TOP"); widget.title:SetJustifyH("CENTER")
widget.title:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf", 32, "OUTLINE")
widget.subtitle:ClearAllPoints(); widget.subtitle:SetPoint("TOP", 0, -115); widget.subtitle:SetHeight(30); widget.subtitle:SetWidth(250); widget.subtitle:SetJustifyH("CENTER")
widget.subtitle:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf", 18, "OUTLINE")

widget.portraitFrame:ClearAllPoints(); widget.portraitFrame:SetSize(178, 178); widget.portraitFrame:SetPoint("TOP", 0, -156)
widget.portraitFrame:SetBackdropBorderColor(1, 0.72, 0.12, 1)
widget.badge:Hide(); widget.pulse:Hide()

widget.name:ClearAllPoints(); widget.name:SetPoint("TOP", 0, -350); widget.name:SetWidth(290); widget.name:SetJustifyH("CENTER")
widget.name:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf", 25, "OUTLINE")
widget.bar:ClearAllPoints(); widget.bar:SetPoint("TOP", 0, -396); widget.bar:SetSize(286, 3)
widget.close:ClearAllPoints(); widget.close:SetPoint("TOPRIGHT", -8, -8)
widget.close:Hide()

widget.healFrame:ClearAllPoints(); widget.healFrame:SetSize(42, 42); widget.healFrame:SetPoint("TOP", 0, -411)
widget.healGlow:ClearAllPoints(); widget.healGlow:SetSize(100, 100); widget.healGlow:SetPoint("CENTER", widget.healFrame, "CENTER", 0, 0)

widget.stageGlow = widget:CreateTexture(nil, "BACKGROUND"); widget.stageGlow:SetTexture("Interface\\Cooldown\\star4"); widget.stageGlow:SetBlendMode("ADD")
widget.stageGlow:SetSize(420, 420); widget.stageGlow:SetPoint("CENTER", widget.portraitFrame, "CENTER", 0, 0); widget.stageGlow:SetVertexColor(0.02, 0.20, 0.55, 0.20)
widget.portraitGlow = widget:CreateTexture(nil, "BORDER"); widget.portraitGlow:SetTexture("Interface\\Cooldown\\star4"); widget.portraitGlow:SetBlendMode("ADD")
widget.portraitGlow:SetSize(260, 260); widget.portraitGlow:SetPoint("CENTER", widget.portraitFrame, "CENTER", 0, 0); widget.portraitGlow:SetVertexColor(1, 0.55, 0.04, 0.68)
widget.portraitHalo = widget:CreateTexture(nil, "OVERLAY"); widget.portraitHalo:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight"); widget.portraitHalo:SetBlendMode("ADD")
widget.portraitHalo:SetSize(210, 210); widget.portraitHalo:SetPoint("CENTER", widget.portraitFrame, "CENTER", 0, 0); widget.portraitHalo:SetVertexColor(1, 0.70, 0.10, 0.95)
widget.portraitRing = widget.portraitFrame:CreateTexture(nil, "OVERLAY"); widget.portraitRing:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight"); widget.portraitRing:SetBlendMode("ADD")
widget.portraitRing:SetSize(202, 202); widget.portraitRing:SetPoint("CENTER", widget.portraitFrame, "CENTER", 0, 0); widget.portraitRing:SetVertexColor(1, 0.74, 0.12, 1)

widget.emblemLeft = widget:CreateTexture(nil, "ARTWORK"); widget.emblemLeft:SetTexture("Interface\\Buttons\\WHITE8X8"); widget.emblemLeft:SetBlendMode("ADD")
widget.emblemLeft:SetSize(72, 2); widget.emblemLeft:SetPoint("RIGHT", widget.subtitle, "LEFT", -10, 0)
widget.emblemRight = widget:CreateTexture(nil, "ARTWORK"); widget.emblemRight:SetTexture("Interface\\Buttons\\WHITE8X8"); widget.emblemRight:SetBlendMode("ADD")
widget.emblemRight:SetSize(72, 2); widget.emblemRight:SetPoint("LEFT", widget.subtitle, "RIGHT", 10, 0)

widget.wingRays = {}
local wingRayLayout = {
    { "LEFT",  -12,  28, 88, 3 }, { "LEFT",  -20,  13, 120, 2 }, { "LEFT",  -18,  -4, 135, 3 },
    { "LEFT",  -12, -22, 105, 2 }, { "LEFT",   -7, -39, 72, 2 },
    { "RIGHT",  12,  28, 88, 3 }, { "RIGHT",  20,  13, 120, 2 }, { "RIGHT",  18,  -4, 135, 3 },
    { "RIGHT",  12, -22, 105, 2 }, { "RIGHT",   7, -39, 72, 2 },
}
for i, ray in ipairs(wingRayLayout) do
    local texture = widget:CreateTexture(nil, "BORDER"); texture:SetTexture("Interface\\Buttons\\WHITE8X8"); texture:SetBlendMode("ADD")
    texture:SetSize(ray[4], ray[5])
    if ray[1] == "LEFT" then
        texture:SetPoint("RIGHT", widget.portraitFrame, "LEFT", ray[2], ray[3])
    else
        texture:SetPoint("LEFT", widget.portraitFrame, "RIGHT", ray[2], ray[3])
    end
    texture:SetVertexColor(1, 0.55, 0.04, 0.42)
    widget.wingRays[i] = texture
end

widget.namePlate = widget:CreateTexture(nil, "BORDER"); widget.namePlate:SetTexture("Interface\\Buttons\\WHITE8X8")
widget.namePlate:SetSize(310, 62); widget.namePlate:SetPoint("CENTER", widget.name, "CENTER", 0, 0); widget.namePlate:SetVertexColor(0.01, 0.04, 0.09, 0.92)
widget.nameTop = widget:CreateTexture(nil, "ARTWORK"); widget.nameTop:SetTexture("Interface\\Buttons\\WHITE8X8"); widget.nameTop:SetSize(300, 2); widget.nameTop:SetPoint("TOP", widget.namePlate, "TOP", 0, 0)
widget.nameBottom = widget:CreateTexture(nil, "ARTWORK"); widget.nameBottom:SetTexture("Interface\\Buttons\\WHITE8X8"); widget.nameBottom:SetSize(300, 2); widget.nameBottom:SetPoint("BOTTOM", widget.namePlate, "BOTTOM", 0, 0)
widget.nameLeft = widget:CreateTexture(nil, "ARTWORK"); widget.nameLeft:SetTexture("Interface\\Buttons\\WHITE8X8"); widget.nameLeft:SetSize(2, 54); widget.nameLeft:SetPoint("LEFT", widget.namePlate, "LEFT", 0, 0)
widget.nameRight = widget:CreateTexture(nil, "ARTWORK"); widget.nameRight:SetTexture("Interface\\Buttons\\WHITE8X8"); widget.nameRight:SetSize(2, 54); widget.nameRight:SetPoint("RIGHT", widget.namePlate, "RIGHT", 0, 0)

widget.particles = {}
local particleLayout = {
    { -165, -165, 10 }, { -145, -215, 7 }, { -158, -275, 12 }, { -115, -315, 8 },
    { 160, -175, 9 }, { 142, -225, 12 }, { 164, -285, 7 }, { 112, -320, 10 },
    { -92, -140, 6 }, { 88, -142, 7 }, { -78, -325, 9 }, { 82, -330, 6 },
}
for i, particle in ipairs(particleLayout) do
    local texture = widget:CreateTexture(nil, "OVERLAY"); texture:SetTexture("Interface\\Cooldown\\star4"); texture:SetBlendMode("ADD")
    texture:SetSize(particle[3], particle[3]); texture:SetPoint("TOP", particle[1], particle[2]); texture:SetVertexColor(1, 0.62, 0.08, 0.8)
    widget.particles[i] = texture
end
widget.bottomFlare = widget:CreateTexture(nil, "OVERLAY"); widget.bottomFlare:SetTexture("Interface\\Cooldown\\star4"); widget.bottomFlare:SetBlendMode("ADD")
widget.bottomFlare:SetSize(88, 88); widget.bottomFlare:SetPoint("CENTER", widget.healFrame, "CENTER", 0, 0); widget.bottomFlare:SetVertexColor(1, 0.55, 0.04, 0.75)



widget:SetSize(512, 512)
widget:SetBackdrop(nil)
widget.inner:Hide(); widget.topAccent:Hide(); widget.bottomAccent:Hide()
widget.badge:Hide(); widget.pulse:Hide(); widget.healFrame:Hide(); widget.healGlow:Hide(); widget.close:Hide(); widget.bar:Hide()
widget.stageGlow:Hide(); widget.portraitGlow:Hide(); widget.portraitHalo:Hide(); widget.portraitRing:Hide(); widget.bottomFlare:Hide()
widget.emblemLeft:Hide(); widget.emblemRight:Hide(); widget.namePlate:Hide(); widget.nameTop:Hide(); widget.nameBottom:Hide(); widget.nameLeft:Hide(); widget.nameRight:Hide()
for _, ray in ipairs(widget.wingRays) do ray:Hide() end
for _, particle in ipairs(widget.particles) do particle:Hide() end

widget.rewardGlow = widget:CreateTexture(nil, "BACKGROUND")
widget.rewardGlow:SetTexture("Interface\\AddOns\\DamageLife\\Textures\\SaveRewardGlow.tga")
widget.rewardGlow:SetBlendMode("ADD"); widget.rewardGlow:SetSize(375, 375); widget.rewardGlow:SetPoint("TOP", 0, -19); widget.rewardGlow:SetAlpha(0.24)

widget.portraitFrame:ClearAllPoints(); widget.portraitFrame:SetSize(130, 130); widget.portraitFrame:SetPoint("TOP", 0, -137)
widget.portraitFrame:SetBackdropColor(0, 0, 0, 0); widget.portraitFrame:SetBackdropBorderColor(0, 0, 0, 0)
widget.icon:ClearAllPoints(); widget.icon:SetPoint("TOPLEFT", 7, -7); widget.icon:SetPoint("BOTTOMRIGHT", -7, 7); widget.icon:Hide()
widget.characterModel = CreateFrame("PlayerModel", nil, widget.portraitFrame)
widget.characterModel:SetPoint("TOPLEFT", 5, -5); widget.characterModel:SetPoint("BOTTOMRIGHT", -5, 5)
widget.characterModel:SetFrameLevel(widget.portraitFrame:GetFrameLevel() + 1); widget.characterModel:Hide()
widget.characterModel:SetScript("OnShow", function(self) if self.SetCamera then self:SetCamera(0) end end)



widget.portraitSlices = {}
do
    local sliceCount, radius = 24, 56
    local sliceHeight = radius * 2 / sliceCount
    for i = 1, sliceCount do
        local yMid = -radius + (i - 0.5) * sliceHeight
        local halfWidth = math.sqrt(math.max(0, radius * radius - yMid * yMid))
        local texture = widget.portraitFrame:CreateTexture(nil, "ARTWORK")
        texture:SetSize(halfWidth * 2 + 1, sliceHeight + 1)
        texture:SetPoint("TOP", widget.portraitFrame, "CENTER", 0, radius - (i - 1) * sliceHeight)
        texture.portraitLeft = 0.5 - (halfWidth / radius) * 0.42
        texture.portraitRight = 0.5 + (halfWidth / radius) * 0.42
        texture.portraitTop = 0.08 + ((i - 1) / sliceCount) * 0.84
        texture.portraitBottom = 0.08 + (i / sliceCount) * 0.84
        texture:Hide()
        widget.portraitSlices[i] = texture
    end
end

widget.portraitDisc = widget.portraitFrame:CreateTexture(nil, "BACKGROUND")
widget.portraitDisc:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
widget.portraitDisc:SetSize(124, 124); widget.portraitDisc:SetPoint("CENTER")
widget.portraitDisc:SetVertexColor(0.01, 0.025, 0.05, 0.96)
widget.faceIconFrame = CreateFrame("Frame", nil, widget.portraitFrame)
widget.faceIconFrame:SetSize(122, 122); widget.faceIconFrame:SetPoint("CENTER")
widget.faceIconFrame:SetFrameLevel(widget.portraitFrame:GetFrameLevel() + 1)
widget.faceIconFrame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 9, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
widget.faceIconFrame:SetBackdropColor(0.005, 0.01, 0.02, 1); widget.faceIconFrame:SetBackdropBorderColor(1, 0.67, 0.08, 1)
widget.faceIcon = widget.faceIconFrame:CreateTexture(nil, "ARTWORK")
widget.faceIcon:SetPoint("TOPLEFT", 5, -5); widget.faceIcon:SetPoint("BOTTOMRIGHT", -5, 5)
widget.faceIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

widget.artLayer = CreateFrame("Frame", nil, widget); widget.artLayer:SetAllPoints(widget); widget.artLayer:SetFrameLevel(widget.portraitFrame:GetFrameLevel() + 3)


widget.rewardFront = widget.artLayer:CreateTexture(nil, "ARTWORK"); widget.rewardFront:SetSize(330, 330); widget.rewardFront:SetPoint("TOP", 0, -66)
widget.rewardFront:SetTexture("Interface\\AddOns\\DamageLife\\Textures\\SaveRewardFront.tga")

widget.title:Hide(); widget.subtitle:Hide(); widget.name:Hide()
widget.textLayer = CreateFrame("Frame", nil, widget); widget.textLayer:SetAllPoints(widget); widget.textLayer:SetFrameLevel(widget.artLayer:GetFrameLevel() + 1)
widget.title = widget.textLayer:CreateFontString(nil, "OVERLAY"); widget.title:SetPoint("TOP", 0, -22); widget.title:SetWidth(470); widget.title:SetJustifyH("CENTER")
widget.title:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf", 32, "OUTLINE"); widget.title:SetShadowColor(0, 0, 0, 1); widget.title:SetShadowOffset(2, -2)
widget.subtitle = widget.textLayer:CreateFontString(nil, "OVERLAY"); widget.subtitle:SetPoint("TOP", 0, -70); widget.subtitle:SetWidth(390); widget.subtitle:SetJustifyH("CENTER")
widget.subtitle:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf", 18, "OUTLINE"); widget.subtitle:SetShadowColor(0, 0, 0, 1); widget.subtitle:SetShadowOffset(1, -1)
widget.name = widget.textLayer:CreateFontString(nil, "OVERLAY"); widget.name:SetPoint("TOP", 0, -267); widget.name:SetWidth(215); widget.name:SetJustifyH("CENTER")



widget.categoryIconFrame = CreateFrame("Frame", nil, widget)
widget.categoryIconFrame:SetSize(58, 58)
widget.categoryIconFrame:SetPoint("TOP", widget, "TOP", 0, -78)
widget.categoryIconFrame:SetFrameLevel(widget.textLayer:GetFrameLevel() + 10)
widget.categoryIcon = widget.categoryIconFrame:CreateTexture(nil, "OVERLAY")
widget.categoryIcon:SetPoint("TOPLEFT", 3, -3)
widget.categoryIcon:SetPoint("BOTTOMRIGHT", -3, 3)
widget.categoryIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
widget.categoryIcon:Hide()
widget.categoryIconFrame:Hide()
widget.name:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf", 27, "OUTLINE"); widget.name:SetShadowColor(0, 0, 0, 1); widget.name:SetShadowOffset(2, -2)
widget:RegisterForDrag("LeftButton")
widget:SetScript("OnDragStart", function(self) if not DamageLifeDB.widgetLocked then self:StartMoving() end end)
widget:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relativePoint, x, y = self:GetPoint()
    DamageLifeDB.widgetPoint, DamageLifeDB.widgetRelativePoint = point or "CENTER", relativePoint or "CENTER"
    DamageLifeDB.widgetX, DamageLifeDB.widgetY = x or 0, y or 0
end)
widget:SetScript("OnUpdate", function(self)
    if not self.expires then return end
    local remaining = self.expires - GetTime()
    self.bar:SetValue(math.max(0, remaining / math.max(1, self.duration or 4)))
    local now = GetTime(); local age = now - (self.animationStart or now)
    local intro = math.min(1, math.max(0, age / 0.35)); local outro = remaining < 0.65 and math.max(0, remaining / 0.65) or 1
    self:SetAlpha(intro * outro)
    self.portraitFrame:SetScale(0.88 + intro * 0.12); self.healFrame:SetScale(0.84 + intro * 0.16)
    local breathe = (math.sin(now * 3.2) + 1) * 0.5
    self.healGlow:SetSize(88 + breathe * 16, 88 + breathe * 16); self.healGlow:SetAlpha(0.55 + breathe * 0.35)
    self.portraitGlow:SetSize(250 + breathe * 20, 250 + breathe * 20); self.portraitGlow:SetAlpha(0.45 + breathe * 0.32)
    self.stageGlow:SetAlpha(0.12 + breathe * 0.08); self.bottomFlare:SetAlpha(0.45 + breathe * 0.38)
    for i, ray in ipairs(self.wingRays) do ray:SetAlpha(0.24 + breathe * 0.22 + (i % 2) * 0.05) end
    for i, particle in ipairs(self.particles) do particle:SetAlpha(0.18 + 0.72 * math.abs(math.sin(now * (1.6 + i * 0.07) + i))) end
    self.rewardGlow:SetAlpha(0.14 + breathe * 0.16)
    self.rewardGlow:SetSize(176 + breathe * 8, 176 + breathe * 8)
    if remaining <= 0 then self.expires = nil; self:Hide() end
end)

local function setWidgetAccent(red, green, blue)
    red, green, blue = red or 0.2, green or 1, blue or 0.45
    widget.bar:SetStatusBarColor(red, green, blue)
    widget.healGlow:SetVertexColor(red, green, blue, 0.8)
    widget.healFrame:SetBackdropBorderColor(red, green, blue, 1)
    widget.healCrossH:SetVertexColor(red, green, blue, 1); widget.healCrossV:SetVertexColor(red, green, blue, 1)
    widget.pulseGlow:SetVertexColor(red, green, blue, 0.5); widget.pulseCore:SetVertexColor(red, green, blue, 0.95); widget.pulseSpark:SetVertexColor(red, green, blue, 1)
    for _, dot in ipairs(widget.pulseDots) do dot:SetVertexColor(red, green, blue, 0.8) end
    widget.emblemLeft:SetVertexColor(red, green, blue, 0.75); widget.emblemRight:SetVertexColor(red, green, blue, 0.75)
    widget.topAccent:SetVertexColor(red, green, blue, 0.85); widget.bottomAccent:SetVertexColor(red, green, blue, 0.85)
    widget.nameTop:SetVertexColor(red, green, blue, 1); widget.nameBottom:SetVertexColor(red, green, blue, 1)
    widget.nameLeft:SetVertexColor(red, green, blue, 0.8); widget.nameRight:SetVertexColor(red, green, blue, 0.8)
    widget.portraitGlow:SetVertexColor(red, green, blue, 0.68); widget.portraitRing:SetVertexColor(red, green, blue, 1)
    widget.bottomFlare:SetVertexColor(red, green, blue, 0.75)
    for _, ray in ipairs(widget.wingRays) do ray:SetVertexColor(red, green, blue, 0.42) end
end

local function setupWidget()

    widget:SetBackdrop(nil)
    widget:SetSize(360, 280)
    widget.rewardFront:Hide(); widget.inner:Hide(); widget.portraitDisc:Hide()
    widget.title:ClearAllPoints(); widget.title:SetPoint("TOP", 0, -12); widget.title:SetWidth(350)
    widget.title:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf", 25, "OUTLINE")
    widget.categoryIconFrame:ClearAllPoints(); widget.categoryIconFrame:SetPoint("TOP", 0, -68); widget.categoryIconFrame:SetSize(92, 92)
    widget.rewardGlow:ClearAllPoints(); widget.rewardGlow:SetPoint("CENTER", widget.categoryIconFrame, "CENTER", 0, 0); widget.rewardGlow:SetSize(180, 180)
    widget.subtitle:ClearAllPoints(); widget.subtitle:SetPoint("TOP", 0, -174); widget.subtitle:SetWidth(340)
    widget.name:ClearAllPoints(); widget.name:SetPoint("TOP", 0, -216); widget.name:SetWidth(340)
    widget.name:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf", 23, "OUTLINE")
    widget:ClearAllPoints(); widget:SetPoint(DamageLifeDB.widgetPoint or "CENTER", UIParent, DamageLifeDB.widgetRelativePoint or "CENTER", DamageLifeDB.widgetX, DamageLifeDB.widgetY)
    widget:SetScale(DamageLifeDB.widgetScale or 1)
    setWidgetAccent(DamageLifeDB.widgetR or 0.2, DamageLifeDB.widgetG or 1, DamageLifeDB.widgetB or 0.45)
    widget:EnableMouse(not DamageLifeDB.widgetLocked)
    return widget
end




local TARGET_WINDOW_MAX = 5
local targetWindows = {}
local targetWindowElapsed = 0
local targetWindowCandidateElapsed = 0
local targetWindowExtraElapsed = 0
local targetWindowRuntimeCleanupElapsed = 0
local targetWindowPreview = false
local targetWindowLastCurrentGUID = nil
local targetWindowUnitByGUID = {}



local targetAuraCache = {}
local targetSpecEvidenceNext = {}
local targetWindowAssignmentCache = {}



local targetSwitchFocus = {
    guid = nil,
    name = nil,
    classToken = nil,
    score = 0,
    expiresAt = 0,
    lastShownAt = 0,
}
local SWITCH_FOCUS_LOCK_SECONDS = 12
local SWITCH_FOCUS_REPLACE_MARGIN = 20



local targetWindowScratch = {
    candidates = {},
    candidateSeen = {},
    scored = {},
    byGUID = {},
    used = {},
    seenPinned = {},
    inspectUnits = {},
}



function DamageLifeTargetWindowInvalidateAbilityCache()
    wipe(targetWindowAssignmentCache)
end
local TARGET_AURA_CACHE_TTL = 0.25
local TARGET_SPEC_EVIDENCE_TTL = 1.50
local TARGET_WINDOW_CANDIDATE_INTERVAL = 0.50
local TARGET_WINDOW_EXTRA_INTERVAL = 0.75




local TARGET_RUNTIME_CLEANUP_INTERVAL = 10.0
local TARGET_AURA_CACHE_MAX_AGE = 15.0
local TARGET_OBSERVED_SPELL_MAX_AGE = 120.0
local TARGET_DEFENSE_HISTORY_MAX_AGE = 300.0
local TARGET_INSPECTED_SPEC_MAX_AGE = 86400.0

local targetWindowClassIcons = {
    WARRIOR="Interface\\Icons\\Ability_Warrior_SavageBlow", PALADIN="Interface\\Icons\\Spell_Holy_HolyBolt",
    HUNTER="Interface\\Icons\\Ability_Hunter_BeastSoothe", ROGUE="Interface\\Icons\\Ability_Rogue_SinisterCalling",
    PRIEST="Interface\\Icons\\Spell_Holy_PowerWordShield", DEATHKNIGHT="Interface\\Icons\\Spell_DeathKnight_DeathCoil",
    SHAMAN="Interface\\Icons\\Spell_Nature_Lightning", MAGE="Interface\\Icons\\Spell_Frost_FrostBolt02",
    WARLOCK="Interface\\Icons\\Spell_Shadow_ShadowBolt", DRUID="Interface\\Icons\\Ability_Druid_Maul"
}
local TARGET_AURA_ACTIVE_COLOR = {1,0.80,0.22}
local TARGET_AURA_READY_COLOR = {0.30,0.90,0.35}
local TARGET_AURA_DOWN_COLOR = {0.55,0.55,0.55}
local TARGET_AURA_CD_COLOR = {0.92,0.58,0.30}
local TARGET_BURST_ACTIVE_COLOR = {1,0.20,0.08}
local TARGET_BURST_READY_COLOR = {0.30,0.90,0.35}
local TARGET_BURST_DOWN_COLOR = {0.55,0.55,0.55}
local TARGET_BURST_CD_COLOR = {1,0.58,0.08}

local targetSpecData
local targetDefenseHistory = {}
local targetObservedSpells = {}
local targetObservedSpellNames = {}




local targetInspectedSpecs = {}
local targetInspectQueue = {}
local targetInspectQueued = {}
local targetInspectLastRequest = 0
local targetInspectPending = {}
local targetInspectPollElapsed = 0
local TARGET_INSPECT_POLL_INTERVAL = 0.35
local TARGET_INSPECT_INTERVAL = 1.25
local TARGET_INSPECT_MIN_POINTS = 5

local targetSpecByTalentTab = {
    PRIEST = { [1] = "DISCIPLINE", [2] = "HOLY", [3] = "SHADOW" },
    PALADIN = { [1] = "HOLY", [2] = "PROTECTION", [3] = "RETRIBUTION" },
    DRUID = { [1] = "BALANCE", [2] = "FERAL", [3] = "RESTORATION" },
    SHAMAN = { [1] = "ELEMENTAL", [2] = "ENHANCEMENT", [3] = "RESTORATION" },
    WARRIOR = { [1] = "ARMS", [2] = "FURY", [3] = "PROTECTION" },
    HUNTER = { [1] = "BEAST_MASTERY", [2] = "MARKSMANSHIP", [3] = "SURVIVAL" },
    ROGUE = { [1] = "ASSASSINATION", [2] = "COMBAT", [3] = "SUBTLETY" },
    MAGE = { [1] = "ARCANE", [2] = "FIRE", [3] = "FROST" },
    WARLOCK = { [1] = "AFFLICTION", [2] = "DEMONOLOGY", [3] = "DESTRUCTION" },
    DEATHKNIGHT = { [1] = "BLOOD", [2] = "FROST", [3] = "UNHOLY" },
}

local ensureSpecializationDatabase

function DamageLifeTW.targetWindowStoreInspectedSpec(guid, classToken, spec, source)
    if not guid or not classToken or not spec then return end
    if targetSpecData[classToken] and targetSpecData[classToken][spec] then
        targetInspectedSpecs[guid] = { classToken = classToken, spec = spec, time = GetTime(), source=source or "INSPECT" }
    end
end

function DamageLifeTW.targetWindowSpecEvidence(guid)
    local e=targetInspectedSpecs[guid]
    if not e then return "Специализация пока не определена", "UNKNOWN" end
    if e.source=="OBSERVED" then return "Специализация предположительная: замечены характерные способности", "OBSERVED" end
    return "Специализация подтверждена данными талантов", "CONFIRMED"
end
function DamageLifeTW.targetWindowScoreTalentSpec(classToken, treePoints, selectedByLower)
    local db = ensureSpecializationDatabase()
    local classDb = db[classToken]
    local tabs = targetSpecByTalentTab[classToken]
    if not classDb or not tabs then return nil end

    local best, second = nil, nil
    for tabIndex = 1, 3 do
        local specKey = tabs[tabIndex]
        local data = classDb[specKey]
        if data and data.enabled ~= false then
            local points = tonumber(treePoints[tabIndex]) or 0
            local other = 0
            for i = 1, 3 do
                if i ~= tabIndex then other = math.max(other, tonumber(treePoints[i]) or 0) end
            end
            local hits = 0
            local score = points * 1.0
            for _, marker in ipairs(data.talentNames or data.signatures or {}) do
                if type(marker) == "string" and selectedByLower[string.lower(marker)] then
                    hits = hits + 1
                    score = score + 18
                end
            end


            if points >= 30 then score = score + 12 end
            if points >= other + 8 then score = score + 16 end
            if points >= 40 then score = score + 8 end
            local item = { key = specKey, score = score, hits = hits, points = points, other = other }
            if not best or item.score > best.score then
                second = best; best = item
            elseif not second or item.score > second.score then
                second = item
            end
        end
    end
    if not best then return nil end
    local lead = best.score - (second and second.score or 0)


    return best, second, lead
end

function DamageLifeTW.targetWindowGetInspectGroup(isInspect)
    local group = 1
    if GetActiveTalentGroup then
        local ok, active = pcall(GetActiveTalentGroup, isInspect and true or false, false)
        if ok and (active == 1 or active == 2) then group = active end
    end
    return group
end

function DamageLifeTW.targetWindowGetNumTalentsCompat(tab, isInspect)
    if not GetNumTalents then return 0 end



    local ok, count = pcall(GetNumTalents, tab, isInspect and true or false)
    count = ok and tonumber(count) or 0
    if count <= 0 then
        ok, count = pcall(GetNumTalents, tab)
        count = ok and tonumber(count) or 0
    end
    return count
end

function DamageLifeTW.targetWindowReadTalentSpec(isInspect, classToken, guid)
    if not GetTalentTabInfo or not GetTalentInfo or not GetNumTalents then return nil end
    local tabs = targetSpecByTalentTab[classToken]
    if not tabs then return nil end

    local inspectFlag = isInspect and true or false
    local group = DamageLifeTW.targetWindowGetInspectGroup(inspectFlag)
    local treePoints = {0,0,0}
    local rankPoints = {0,0,0}
    local selectedByLower = {}

    for tab=1,3 do
        local points = nil
        local ok, _, _, p = pcall(GetTalentTabInfo, tab, inspectFlag, false, group)
        if ok then points = tonumber(p) end
        if not points or points < 0 then
            ok, _, _, p = pcall(GetTalentTabInfo, tab, inspectFlag)
            if ok then points = tonumber(p) end
        end
        treePoints[tab] = points or 0

        local count = DamageLifeTW.targetWindowGetNumTalentsCompat(tab, inspectFlag)
        for index=1,count do
            local okTalent, name, _, _, _, rank = pcall(GetTalentInfo, tab, index, inspectFlag, false, group)
            if not okTalent or rank == nil then
                okTalent, name, _, _, _, rank = pcall(GetTalentInfo, tab, index, inspectFlag)
            end
            local r = okTalent and (tonumber(rank) or 0) or 0
            if r > 0 then
                rankPoints[tab] = rankPoints[tab] + r
                if type(name) == 'string' then selectedByLower[string.lower(name)] = true end
            end
        end


        if treePoints[tab] <= 0 and rankPoints[tab] > 0 then
            treePoints[tab] = rankPoints[tab]
        end
    end

    local best, second, lead = DamageLifeTW.targetWindowScoreTalentSpec(classToken, treePoints, selectedByLower)
    if not best then return nil end




    if isInspect then
        if (best.points >= 30 and lead >= 8)
            or (best.points >= 35 and lead >= 5)
            or (best.hits >= 2 and lead >= 6) then
            DamageLifeTW.targetWindowStoreInspectedSpec(guid, classToken, best.key)
            return best.key
        end
        return nil
    end

    if (best.points >= 30 and lead >= 8)
        or (best.points >= 35 and lead >= 5)
        or (best.hits >= 2 and lead >= 6) then
        targetPlayerSpecCache = best.key
        targetPlayerSpecCacheTime = GetTime()
        return best.key
    end
    return nil
end

function DamageLifeTW.targetWindowMapInspectSpecID(classToken, specID)
    specID = tonumber(specID)
    if not specID then return nil end



    local map = {
        DEATHKNIGHT = { [250]="BLOOD", [251]="FROST", [252]="UNHOLY" },
        DRUID = { [102]="BALANCE", [103]="FERAL", [105]="RESTORATION" },
        HUNTER = { [253]="BEAST_MASTERY", [254]="MARKSMANSHIP", [255]="SURVIVAL" },
        MAGE = { [62]="ARCANE", [63]="FIRE", [64]="FROST" },
        PALADIN = { [65]="HOLY", [66]="PROTECTION", [70]="RETRIBUTION" },
        PRIEST = { [256]="DISCIPLINE", [257]="HOLY", [258]="SHADOW" },
        ROGUE = { [259]="ASSASSINATION", [260]="COMBAT", [261]="SUBTLETY" },
        SHAMAN = { [262]="ELEMENTAL", [263]="ENHANCEMENT", [264]="RESTORATION" },
        WARLOCK = { [265]="AFFLICTION", [266]="DEMONOLOGY", [267]="DESTRUCTION" },
        WARRIOR = { [71]="ARMS", [72]="FURY", [73]="PROTECTION" },
    }
    return map[classToken] and map[classToken][specID] or nil
end

function DamageLifeTW.targetWindowReadInspectSpec(guid, classToken, unit)
    if not guid or not classToken then return nil end
    if unit and GetInspectSpecialization then
        local ok, specID = pcall(GetInspectSpecialization, unit)
        local mapped = ok and DamageLifeTW.targetWindowMapInspectSpecID(classToken, specID) or nil
        if mapped then
            DamageLifeTW.targetWindowStoreInspectedSpec(guid, classToken, mapped)
            return mapped
        end
    end
    return DamageLifeTW.targetWindowReadTalentSpec(true, classToken, guid)
end

function DamageLifeTW.targetWindowQueueInspect(unit, guid, classToken, priority)
    if not unit or not guid or not classToken or not UnitIsPlayer(unit) then return end
    if not NotifyInspect then return end
    if targetInspectedSpecs[guid] or targetInspectQueued[guid] or targetInspectPending[guid] then return end
    targetInspectQueued[guid] = true
    local item = {unit=unit, guid=guid, classToken=classToken, priority=tonumber(priority) or 50, queuedAt=GetTime(), attempts=0}
    if item.priority <= 0 then
        table.insert(targetInspectQueue, 1, item)
    else
        targetInspectQueue[#targetInspectQueue+1] = item
    end
end

function DamageLifeTW.targetWindowProcessInspectQueue()
    if not NotifyInspect or not UnitIsPlayer then return end
    local now = GetTime()
    if now - targetInspectLastRequest < TARGET_INSPECT_INTERVAL then return end




    local bestIndex, bestItem
    for i,item in ipairs(targetInspectQueue) do
        if not bestItem or (item.priority or 50) < (bestItem.priority or 50) then
            bestIndex, bestItem = i, item
        end
    end
    if not bestItem then return end
    table.remove(targetInspectQueue, bestIndex)
    targetInspectQueued[bestItem.guid] = nil

    if not UnitExists(bestItem.unit) or UnitGUID(bestItem.unit) ~= bestItem.guid then return end

    local isCurrentTarget = UnitIsUnit and UnitIsUnit(bestItem.unit, "target")
    local can = true
    local instanceType = "none"
    if GetInstanceInfo then
        local ok, _, kind = pcall(GetInstanceInfo)
        if ok then instanceType = kind or "none" end
    end




    if (instanceType == "pvp" or instanceType == "arena") and UnitCanAttack and UnitCanAttack("player", bestItem.unit) then
        return
    end
    if CanInspect then
        local ok, result = pcall(CanInspect, bestItem.unit, false)
        can = ok and result and true or false
    end
    if can and CheckInteractDistance and not isCurrentTarget then
        local ok, inRange = pcall(CheckInteractDistance, bestItem.unit, 1)
        if ok and not inRange then can = false end
    end
    if not can then



        if not isCurrentTarget then
            bestItem.attempts = (bestItem.attempts or 0) + 1
            if bestItem.attempts <= 2 then
                bestItem.priority = math.min(20, (bestItem.priority or 50) + 10)
                targetInspectQueued[bestItem.guid] = true
                targetInspectQueue[#targetInspectQueue+1] = bestItem
            end
        end
        return
    end

    targetInspectLastRequest = now
    targetInspectPending[bestItem.guid] = {
        unit = bestItem.unit, classToken = bestItem.classToken, time = now,
        attempts = (bestItem.attempts or 0) + 1, nextRetry = nil,
        nextPoll = now + TARGET_INSPECT_POLL_INTERVAL,
    }
    local ok = pcall(NotifyInspect, bestItem.unit)
    if not ok then
        targetInspectPending[bestItem.guid] = nil
        bestItem.attempts = (bestItem.attempts or 0) + 1
        if bestItem.attempts <= 3 then
            targetInspectQueued[bestItem.guid] = true
            targetInspectQueue[#targetInspectQueue+1] = bestItem
        end
    end
end


function DamageLifeTW.targetWindowPollPendingInspectData()






    local now = GetTime()
    local targetGUID = UnitGUID and UnitGUID("target") or nil
    local changed = false
    for guid, pending in pairs(targetInspectPending) do
        if pending and (not pending.nextPoll or now >= pending.nextPoll) then
            pending.nextPoll = now + TARGET_INSPECT_POLL_INTERVAL
            local unit = pending.unit
            if targetGUID and guid == targetGUID then
                unit = "target"
                pending.unit = unit
            end
            if unit and UnitExists(unit) and UnitGUID(unit) == guid and UnitIsPlayer(unit) then
                local ok, spec = pcall(DamageLifeTW.targetWindowReadInspectSpec, guid, pending.classToken, unit)
                if ok and spec then
                    targetInspectPending[guid] = nil
                    targetInspectQueued[guid] = nil
                    if ClearInspectPlayer then pcall(ClearInspectPlayer) end
                    changed = true
                end
            else
                targetInspectPending[guid] = nil
            end
        end
    end
    if changed then
        targetWindowCandidateElapsed = TARGET_WINDOW_CANDIDATE_INTERVAL
        targetWindowExtraElapsed = TARGET_WINDOW_EXTRA_INTERVAL
        DamageLifeTW.targetWindowUpdate(true)
    end
end

function DamageLifeTW.targetWindowRetryPendingInspects()
    local now = GetTime()
    for guid, pending in pairs(targetInspectPending) do
        if pending and pending.nextRetry and now >= pending.nextRetry then
            if pending.attempts and pending.attempts >= 4 then
                targetInspectPending[guid] = nil
                if ClearInspectPlayer then pcall(ClearInspectPlayer) end
            else
                local unit = pending.unit
                if unit and UnitExists(unit) and UnitGUID(unit) == guid and UnitIsPlayer(unit) then
                    pending.nextRetry = nil
                    targetInspectQueued[guid] = true
                    targetInspectQueue[#targetInspectQueue+1] = {
                        unit=unit, guid=guid, classToken=pending.classToken,
                        priority=UnitIsUnit and UnitIsUnit(unit,"target") and 0 or 10,
                        queuedAt=now, attempts=pending.attempts or 0,
                    }
                else
                    targetInspectPending[guid] = nil
                end
            end
        elseif pending and now - (pending.time or now) > 8 then
            targetInspectPending[guid] = nil
            if ClearInspectPlayer then pcall(ClearInspectPlayer) end
        end
    end
end

local targetDefenseCooldowns = {
    [871] = 300, [12975] = 180, [23920] = 10,
    [498] = 60, [642] = 300, [1022] = 180, [6940] = 120,
    [5277] = 120, [31224] = 90, [1856] = 120,
    [19263] = 90, [45438] = 300, [66] = 180,
    [47585] = 120, [33206] = 180, [47788] = 180,
    [48707] = 60, [47241] = 30, [30823] = 60,
    [22812] = 60, [61336] = 180,
    [48792] = 120, [51052] = 120, [48743] = 120,
}



targetSpecData = {
    PRIEST = {
        SHADOW = { role = "DAMAGER", label = "SHADOW", defensives = {47585}, burst = {34433} },
        DISCIPLINE = { role = "HEALER", label = "DISCIPLINE", defensives = {33206, 47788}, burst = {33206, 10060} },
        HOLY = { role = "HEALER", label = "HOLY", defensives = {47788}, burst = {20216, 31842} },
    },
    PALADIN = {
        HOLY = { role = "HEALER", label = "HOLY", defensives = {498, 642, 1022, 6940}, burst = {20216, 31842, 31884} },
        RETRIBUTION = { role = "DAMAGER", label = "RETRIBUTION", defensives = {498, 1022, 6940}, burst = {31884} },
        PROTECTION = { role = "DAMAGER", label = "PROTECTION", defensives = {498, 642, 1022}, burst = {31884} },
    },
    DRUID = {
        RESTORATION = { role = "HEALER", label = "RESTORATION", defensives = {22812, 61336}, burst = {17116} },
        BALANCE = { role = "RANGED", label = "BALANCE", defensives = {22812, 61336}, burst = {48505, 33831} },
        FERAL = { role = "DAMAGER", label = "FERAL", defensives = {22812, 61336}, burst = {50334} },
    },
    SHAMAN = {
        RESTORATION = { role = "HEALER", label = "RESTORATION", defensives = {30823}, burst = {2825, 16190} },
        ELEMENTAL = { role = "RANGED", label = "ELEMENTAL", defensives = {30823}, burst = {2825, 16166} },
        ENHANCEMENT = { role = "DAMAGER", label = "ENHANCEMENT", defensives = {30823}, burst = {2825, 51533} },
    },
    WARRIOR = {
        ARMS = { role = "DAMAGER", label = "ARMS", defensives = {871, 23920}, burst = {1719, 46924} },
        FURY = { role = "DAMAGER", label = "FURY", defensives = {871, 23920}, burst = {12292, 1719} },
        PROTECTION = { role = "DAMAGER", label = "PROTECTION", defensives = {871, 12975, 23920}, burst = {1719} },
    },
    HUNTER = {
        MARKSMANSHIP = { role = "RANGED", label = "MARKSMANSHIP", defensives = {19263}, burst = {3045, 23989} },
        SURVIVAL = { role = "RANGED", label = "SURVIVAL", defensives = {19263}, burst = {3045, 23989} },
        BEAST_MASTERY = { role = "RANGED", label = "BEAST MASTERY", defensives = {19263}, burst = {19574, 3045} },
    },
    ROGUE = {
        ASSASSINATION = { role = "DAMAGER", label = "ASSASSINATION", defensives = {5277, 31224, 1856}, burst = {13750, 14177} },
        COMBAT = { role = "DAMAGER", label = "COMBAT", defensives = {5277, 31224, 1856}, burst = {13750, 51690} },
        SUBTLETY = { role = "DAMAGER", label = "SUBTLETY", defensives = {5277, 31224, 1856}, burst = {51713, 14183} },
    },
    MAGE = {
        FROST = { role = "RANGED", label = "FROST", defensives = {45438, 66}, burst = {12472, 12043} },
        FIRE = { role = "RANGED", label = "FIRE", defensives = {45438, 66}, burst = {11129, 30482} },
        ARCANE = { role = "RANGED", label = "ARCANE", defensives = {45438, 66}, burst = {12042, 12472} },
    },
    WARLOCK = {
        AFFLICTION = { role = "RANGED", label = "AFFLICTION", defensives = {48707, 47241}, burst = {17962, 47847} },
        DEMONOLOGY = { role = "RANGED", label = "DEMONOLOGY", defensives = {48707, 47241}, burst = {59672, 47193} },
        DESTRUCTION = { role = "RANGED", label = "DESTRUCTION", defensives = {48707, 47241}, burst = {47847, 47843} },
    },
    DEATHKNIGHT = {
        BLOOD = { role = "DAMAGER", label = "BLOOD", defensives = {48792, 51052, 48743}, burst = {49016, 47568} },
        FROST = { role = "DAMAGER", label = "FROST", defensives = {48792, 51052, 48743}, burst = {49016, 47568} },
        UNHOLY = { role = "DAMAGER", label = "UNHOLY", defensives = {48792, 51052, 48743}, burst = {49016, 47568} },
    },
}




local specializationDefaults = {
    WARRIOR = {
        ARMS = { role="DAMAGER", label="ARMS", defensives={871,23920}, burst={1719,46924}, control={5246,72,676}, signatures={7384,12294,47486,5246,46968} },
        FURY = { role="DAMAGER", label="FURY", defensives={871,23920}, burst={1719,12292}, control={5246,72,676}, signatures={23881,12292,46924,5246} },
        PROTECTION = { role="DAMAGER", label="PROTECTION", defensives={871,12975,23920}, burst={1719}, control={12809,46968,5246}, signatures={2565,12809,46968,12975} },
    },
    PALADIN = {
        HOLY = { role="HEALER", label="HOLY", defensives={498,642,1022,6940}, burst={20216,31842}, control={853,20066}, signatures={53563,48785,48825,853} },
        PROTECTION = { role="DAMAGER", label="PROTECTION", defensives={498,642,1022,6940}, burst={31884}, control={853,10308}, signatures={53595,31850,31935,853} },
        RETRIBUTION = { role="DAMAGER", label="RETRIBUTION", defensives={498,1022,6940}, burst={31884}, control={853,20066}, signatures={31884,53385,35395,20066} },
    },
    HUNTER = {
        BEAST_MASTERY = { role="RANGED", label="BEAST MASTERY", defensives={19263}, burst={19574,3045}, control={19577,14311,49012,34490}, signatures={19574,53257,19577,49012} },
        MARKSMANSHIP = { role="RANGED", label="MARKSMANSHIP", defensives={19263}, burst={3045,23989}, control={14311,49012,34490}, signatures={53209,49050,34490,23989} },
        SURVIVAL = { role="RANGED", label="SURVIVAL", defensives={19263}, burst={3045,23989}, control={14311,49012,34490}, signatures={60053,49012,34490,49056} },
    },
    ROGUE = {
        ASSASSINATION = { role="DAMAGER", label="ASSASSINATION", defensives={5277,31224,1856}, burst={13750,14177}, control={2094,8643,1833,1776}, signatures={48666,57992,14177,8643} },
        COMBAT = { role="DAMAGER", label="COMBAT", defensives={5277,31224,1856}, burst={13750,51690}, control={2094,8643,1833,1776}, signatures={51690,13750,48638,8643} },
        SUBTLETY = { role="DAMAGER", label="SUBTLETY", defensives={5277,31224,1856}, burst={51713,14183}, control={2094,8643,1833,1776}, signatures={51713,36554,14183,48668} },
    },
    PRIEST = {
        DISCIPLINE = { role="HEALER", label="DISCIPLINE", defensives={33206,47788}, burst={33206,10060}, control={15487,10894}, signatures={33206,10060,47540,53007} },
        HOLY = { role="HEALER", label="HOLY", defensives={47788}, burst={20216,31842}, control={15487,10894}, signatures={47788,64843,64901,48153} },
        SHADOW = { role="DAMAGER", label="SHADOW", defensives={47585}, burst={34433}, control={64044,15487,10894}, signatures={47585,64044,48158,48156} },
    },
    SHAMAN = {
        ELEMENTAL = { role="RANGED", label="ELEMENTAL", defensives={30823}, burst={2825,16166}, control={51514,57994,47409}, signatures={16166,51490,60043,51514} },
        ENHANCEMENT = { role="DAMAGER", label="ENHANCEMENT", defensives={30823}, burst={2825,51533}, control={51514,57994,47409}, signatures={51533,17364,60103,60103} },
        RESTORATION = { role="HEALER", label="RESTORATION", defensives={30823}, burst={2825,16190}, control={51514,57994,47409}, signatures={16190,61295,974,30823} },
    },
    MAGE = {
        ARCANE = { role="RANGED", label="ARCANE", defensives={45438,66}, burst={12042,12472}, control={2139,12826,44572,42917}, signatures={12042,44425,30451,42897} },
        FIRE = { role="RANGED", label="FIRE", defensives={45438,66}, burst={11129,30482}, control={2139,12826,44572,42917}, signatures={11129,30482,42833,42891} },
        FROST = { role="RANGED", label="FROST", defensives={45438,66}, burst={12472,12043}, control={2139,12826,44572,42917}, signatures={12472,44572,42914,42917} },
    },
    WARLOCK = {
        AFFLICTION = { role="RANGED", label="AFFLICTION", defensives={48707,47241}, burst={59164,47813}, control={6215,47860,47847}, signatures={59164,47813,47825,48181} },
        DEMONOLOGY = { role="RANGED", label="DEMONOLOGY", defensives={48707,47241}, burst={59672,47193}, control={6215,47860,47847}, signatures={59672,47193,47236,19028} },
        DESTRUCTION = { role="RANGED", label="DESTRUCTION", defensives={48707,47241}, burst={47847,47843}, control={6215,47860,47847}, signatures={47847,47843,17962,47815} },
    },
    DRUID = {
        BALANCE = { role="RANGED", label="BALANCE", defensives={22812,61336}, burst={48505,33831}, control={33786,53308,8983}, signatures={48505,48469,48465,33786} },
        FERAL = { role="DAMAGER", label="FERAL", defensives={22812,61336}, burst={50334}, control={33786,8983,53308}, signatures={50334,49800,48572,8983} },
        RESTORATION = { role="HEALER", label="RESTORATION", defensives={22812,61336}, burst={17116}, control={33786,53308,8983}, signatures={17116,48451,53201,18562} },
    },
    DEATHKNIGHT = {
        BLOOD = { role="DAMAGER", label="BLOOD", defensives={48792,51052,48743}, burst={49016,47568}, control={47476,47528,45524,49576}, signatures={49998,55233,49028,48982} },
        FROST = { role="DAMAGER", label="FROST", defensives={48792,51052,48743}, burst={49016,47568}, control={47476,47528,45524,49576}, signatures={55268,51411,49143,49203} },
        UNHOLY = { role="DAMAGER", label="UNHOLY", defensives={48792,51052,48743}, burst={49016,47568}, control={47476,47528,45524,49576}, signatures={55050,49930,51460,46584} },
    },
}

ensureSpecializationDatabase = function()
    DamageLifeDB.specializationDatabase = DamageLifeDB.specializationDatabase or {}

    if DamageLifeTW.specDatabaseCache == DamageLifeDB.specializationDatabase then
        return DamageLifeDB.specializationDatabase
    end
    local hunter=DamageLifeDB.specializationDatabase.HUNTER
    if hunter and hunter.BEASTMASTERY then
        hunter.BEAST_MASTERY=hunter.BEAST_MASTERY or hunter.BEASTMASTERY
        hunter.BEASTMASTERY=nil
    end



    local source = {}
    if DamageLifeSpecDatabase and DamageLifeSpecDatabase.specs then
        for _, entry in ipairs(DamageLifeSpecDatabase.specs) do
            local classKey = entry.class
            local specKey = entry.id and string.match(entry.id, "^[^_]+_(.+)$") or entry.name
            source[classKey] = source[classKey] or {}
            local fallback = specializationDefaults[classKey] and specializationDefaults[classKey][specKey] or {}
            source[classKey][specKey] = {
                role = entry.role or fallback.role or "DAMAGER",
                label = entry.name or specKey,
                defensives = entry.defensive or fallback.defensives or {},
                burst = entry.burst or fallback.burst or {},
                healing = entry.healing or {},
                healingBurst = entry.healingBurst or {},
                healingDefensive = entry.healingDefensive or {},
                control = entry.control or fallback.control or {},
                execute = entry.execute or fallback.execute or {},

                talentNames = entry.talentNames or entry.fingerprint or {},
                signatures = entry.signatureIDs or fallback.signatures or {},
            }
        end
    else
        source = specializationDefaults
    end

    local function mergeNumbers(dst, src)
        local seen = {}
        for _, id in ipairs(dst or {}) do
            id = tonumber(id); if id then seen[id] = true end
        end
        for _, id in ipairs(src or {}) do
            id = tonumber(id)
            if id and not seen[id] then dst[#dst + 1] = id; seen[id] = true end
        end
    end
    local function mergeStrings(dst, src)
        local seen = {}
        for _, value in ipairs(dst or {}) do
            if type(value) == "string" then seen[string.lower(value)] = true end
        end
        for _, value in ipairs(src or {}) do
            if type(value) == "string" and not seen[string.lower(value)] then
                dst[#dst + 1] = value; seen[string.lower(value)] = true
            end
        end
    end

    for classKey, specs in pairs(source) do
        DamageLifeDB.specializationDatabase[classKey] = DamageLifeDB.specializationDatabase[classKey] or {}
        for specKey, base in pairs(specs) do
            local saved = DamageLifeDB.specializationDatabase[classKey][specKey]
            if type(saved) ~= "table" then
                saved = {}
                DamageLifeDB.specializationDatabase[classKey][specKey] = saved
            end



            local enabled = saved.enabled ~= false
            saved.role = base.role or "DAMAGER"
            saved.label = base.label or specKey
            saved.enabled = enabled
            saved.defensives = {}
            saved.burst = {}
            saved.healing = {}
            saved.healingBurst = {}
            saved.healingDefensive = {}
            saved.control = {}
            saved.execute = {}
            saved.signatures = {}
            saved.talentNames = {}
            mergeNumbers(saved.defensives, base.defensives)
            mergeNumbers(saved.burst, base.burst)
            mergeNumbers(saved.healing, base.healing)
            mergeNumbers(saved.healingBurst, base.healingBurst)
            mergeNumbers(saved.healingDefensive, base.healingDefensive)
            mergeNumbers(saved.control, base.control)
            mergeNumbers(saved.execute, base.execute)
            mergeNumbers(saved.signatures, base.signatures)
            mergeStrings(saved.talentNames, base.talentNames)
        end
    end
    DamageLifeTW.specDatabaseCache=DamageLifeDB.specializationDatabase
    return DamageLifeDB.specializationDatabase
end

DamageLifeSpecializationDatabase = ensureSpecializationDatabase()

function DamageLife_GetSpecializationDatabase()
    return ensureSpecializationDatabase()
end

function DamageLife_ResetSpecializationDatabase()



    DamageLifeDB.specializationDatabase = {}
    DamageLifeSpecializationDatabase = ensureSpecializationDatabase()
    return DamageLifeSpecializationDatabase
end

local targetClassDefensives = {
    WARRIOR = {871, 12975, 23920}, PALADIN = {498, 642, 1022, 6940},
    HUNTER = {19263}, ROGUE = {5277, 31224, 1856}, MAGE = {45438, 66},
    PRIEST = {}, WARLOCK = {48707, 47241}, SHAMAN = {30823},
    DRUID = {22812, 61336}, DEATHKNIGHT = {48792, 51052, 48743},
}

local targetClassBursts = {
    WARRIOR = {1719, 46924, 12292},
    PALADIN = {31884, 20216, 31842},
    HUNTER = {19574, 3045, 23989},
    ROGUE = {13750, 51690, 51713},
    PRIEST = {},
    WARLOCK = {59672, 47193, 47847, 47843},
    SHAMAN = {2825, 51533, 16166, 16190},
    DRUID = {50334, 48505, 33831},
    MAGE = {12472, 12042, 11129},
    DEATHKNIGHT = {49016, 47568},
}

local targetBurstCooldowns = {
    [1719]=180, [46924]=90, [12292]=120, [31884]=180, [19574]=60,
    [3045]=300, [23989]=180, [13750]=180, [51690]=120, [51713]=60,
    [12472]=180, [12042]=120, [11129]=120, [59672]=120, [47193]=120,
    [50334]=180, [48505]=90, [33831]=180, [2825]=300, [51533]=180,
    [16166]=180, [16190]=180, [49016]=180, [47568]=180, [17962]=15,
    [47847]=12, [47843]=10, [20216]=120, [31842]=180, [10060]=120,
}





local targetSpellCooldowns = {}
for spellId, cd in pairs(targetBurstCooldowns) do
    targetSpellCooldowns[spellId] = tonumber(cd) or 0
end
for spellId, cd in pairs(targetDefenseCooldowns) do
    targetSpellCooldowns[spellId] = tonumber(cd) or targetSpellCooldowns[spellId] or 0
end




targetSpellCooldowns[47241]=nil
targetSpellCooldowns[47843]=nil
targetSpellCooldowns[11129]=nil
for id,cd in pairs(DamageLifeSpecDatabase and DamageLifeSpecDatabase.cooldowns or {}) do
    targetSpellCooldowns[id]=cd
end
local targetCooldownNames = {}
for id in pairs(targetSpellCooldowns) do
    local name=GetSpellInfo(id)
    if name then targetCooldownNames[name]=id end
end
function DamageLifeTW.targetWindowCooldownID(id)
    if targetSpellCooldowns[id] then return id end
    local name=GetSpellInfo(id)
    return name and targetCooldownNames[name] or id
end
local targetCooldownHistory = {}
local targetCooldownResetAt = {}
function DamageLifeTW.targetWindowRecordCooldown(guid, spellId, timestamp, inferred)
    if not guid or not spellId then return end
    spellId=DamageLifeTW.targetWindowCooldownID(spellId)
    if not targetSpellCooldowns[spellId] then return end
    local now=GetTime()
    timestamp=timestamp or now
    if timestamp~=timestamp or timestamp>now+0.1 or timestamp<0 then return end
    targetCooldownHistory[guid] = targetCooldownHistory[guid] or {}
    if inferred and targetCooldownResetAt[guid] and timestamp<=targetCooldownResetAt[guid] then return end
    local old=targetCooldownHistory[guid][spellId]

    if inferred and old and timestamp <= old.time + targetSpellCooldowns[spellId] then return end
    targetCooldownHistory[guid][spellId]={time=timestamp, inferred=inferred and true or false}
end
function DamageLifeTW.targetWindowGetCooldownRemaining(guid, spellId, now)
    spellId=DamageLifeTW.targetWindowCooldownID(spellId)
    local history=targetCooldownHistory[guid]
    local record=history and history[spellId]
    local cd=targetSpellCooldowns[spellId]
    if not record or not cd then return nil end
    return cd-((now or GetTime())-record.time), record.inferred
end

function DamageLifeTW.targetWindowEvidence(guid,id,state)
    if state=="ACTIVE" then return "Подтверждено: эффект активен.","CONFIRMED" end
    if state=="READY" or state=="CD" then return "Подтверждено API собственной способности.","CONFIRMED" end
    local remaining,inferred=DamageLifeTW.targetWindowGetCooldownRemaining(guid,id)
    if remaining==nil then
        local note=DamageLifeSpecDatabase and DamageLifeSpecDatabase.abilityNotes and DamageLifeSpecDatabase.abilityNotes[id]
        return "нет данных: недостаточно данных для оценки доступности."..(note and (" "..note) or ""),"UNKNOWN"
    end
    local record=targetCooldownHistory[guid] and targetCooldownHistory[guid][DamageLifeTW.targetWindowCooldownID(id)]
    local age=record and math.max(0,math.floor(GetTime()-record.time))
    local source=inferred and "Оценка по замеченному эффекту." or "Замечено применение; КД рассчитан по базе."
    if age then source=source.." Начало отсчёта: "..age.." с назад." end
    if remaining<=0 then source=source.." Расчётное КД истекло; готовность противника не подтверждена." end
    return source.." Таланты, символы и незамеченные сбросы могут изменить время.","ESTIMATE"
end

local targetDefensiveNames, targetDefensiveIcons = {}, {}
local targetBurstNames, targetBurstIcons = {}, {}
local targetHealingNames, targetHealingIcons = {}, {}
local function cacheSpell(spellId, names, icons)
    local name, _, icon = GetSpellInfo(spellId)
    names[spellId] = name or ("Spell " .. spellId)
    icons[spellId] = icon or "Interface\\Icons\\INV_Misc_QuestionMark"
end
for _, ids in pairs(targetClassDefensives) do for _, id in ipairs(ids) do cacheSpell(id, targetDefensiveNames, targetDefensiveIcons) end end
for _, classData in pairs(targetSpecData) do
    for _, specData in pairs(classData) do
        for _, id in ipairs(specData.defensives or {}) do cacheSpell(id, targetDefensiveNames, targetDefensiveIcons) end
        for _, id in ipairs(specData.burst or {}) do cacheSpell(id, targetBurstNames, targetBurstIcons) end
        for _, id in ipairs(specData.healing or {}) do cacheSpell(id, targetHealingNames, targetHealingIcons) end
    end
end
if DamageLifeSpecDatabase and DamageLifeSpecDatabase.healerPackages then
    for _, package in pairs(DamageLifeSpecDatabase.healerPackages) do
        for _, id in ipairs(package.healing or {}) do cacheSpell(id, targetHealingNames, targetHealingIcons) end
    end
end

local classColors = {
    WARRIOR={0.78,0.61,0.43}, PALADIN={0.96,0.55,0.73}, HUNTER={0.67,0.83,0.45},
    ROGUE={1,0.96,0.41}, PRIEST={1,1,1}, SHAMAN={0.14,0.44,1}, MAGE={0.25,0.78,0.92},
    WARLOCK={0.53,0.53,0.93}, DRUID={1,0.49,0.04}, DEATHKNIGHT={0.77,0.12,0.23}
}

function DamageLifeTW.targetWindowDefaultPosition(index)
    local positions = {
        { "CENTER", "CENTER", -420, -120 }, { "CENTER", "CENTER", -210, -120 },
        { "CENTER", "CENTER", 0, -120 }, { "CENTER", "CENTER", 210, -120 },
        { "CENTER", "CENTER", 420, -120 },
    }
    local p = positions[index] or positions[1]
    return p[1], p[2], p[3], p[4]
end

function DamageLifeTW.targetWindowGetPosition(index)
    DamageLifeDB.targetWindowPositions = DamageLifeDB.targetWindowPositions or {}
    local p = DamageLifeDB.targetWindowPositions[index]
    if type(p) ~= "table" then
        local point, relativePoint, x, y = DamageLifeTW.targetWindowDefaultPosition(index)
        p = { point = point, relativePoint = relativePoint, x = x, y = y }
        DamageLifeDB.targetWindowPositions[index] = p
    end
    return p
end

function DamageLifeTW.targetWindowApplyPosition(frame, index)
    if frame.isDragging then return end
    local p = DamageLifeTW.targetWindowGetPosition(index)
    frame:ClearAllPoints()
    frame:SetPoint(p.point or "CENTER", UIParent, p.relativePoint or "CENTER", p.x or 0, p.y or -120)
    frame:SetScale(DamageLifeDB.targetWindowScale or 0.90)
end

function DamageLifeTW.targetWindowSavePosition(frame, index)
    local point, _, relativePoint, x, y = frame:GetPoint(1)
    local left, top = frame:GetLeft(), frame:GetTop()
    if left and top then
        point, relativePoint = "TOPLEFT", "TOPLEFT"
        x = left
        y = top - UIParent:GetHeight() * UIParent:GetEffectiveScale() / frame:GetEffectiveScale()
        frame:ClearAllPoints()
        frame:SetPoint(point, UIParent, relativePoint, x, y)
    end
    DamageLifeDB.targetWindowPositions = DamageLifeDB.targetWindowPositions or {}
    DamageLifeDB.targetWindowPositions[index] = {
        point = point or "CENTER", relativePoint = relativePoint or "CENTER", x = x or 0, y = y or -120
    }
end

function DamageLifeTW.targetWindowFilterAssigned(ids, flag)
    local result = {}
    local seenId, seenName = {}, {}
    for _, spellId in ipairs(ids or {}) do
        spellId = tonumber(spellId)
        if spellId and not seenId[spellId] then
            local spellName = GetSpellInfo(spellId)
            local canonical = spellName and string.lower(spellName) or tostring(spellId)
            seenId[spellId] = true



            if not seenName[canonical] and (not DamageLifeAbilityAssignmentAllowed or DamageLifeAbilityAssignmentAllowed(spellId, flag)) then
                seenName[canonical] = true
                result[#result+1] = spellId
            end
        end
    end
    return result
end





function DamageLifeTW.targetWindowAppendUserAssigned(result, classToken, flag, excludeBurstAssigned)
    local seen = {}
    for _, id in ipairs(result or {}) do seen[tonumber(id)] = true end
    for _, definition in ipairs(DamageLifeClassAbilityDefinitions or {}) do
        if definition.class == classToken and definition.spellId then
            local spellId = tonumber(definition.spellId)
            local allowed = DamageLifeAbilityAssignmentAllowed and DamageLifeAbilityAssignmentAllowed(spellId, flag)
            if allowed and (not excludeBurstAssigned or not (DamageLifeAbilityAssignmentAllowed and DamageLifeAbilityAssignmentAllowed(spellId, "useInBurst"))) then
                if not seen[spellId] then
                    seen[spellId] = true
                    result[#result + 1] = spellId
                end
            end
        end
    end
    return result
end

function DamageLifeTW.targetWindowGetAssignedLists(classToken, roleData)




    if not roleData or not roleData.specKey then
        return {}, {}, {}
    end
    local label = roleData and roleData.label or "UNKNOWN"
    local key = tostring(classToken or "UNKNOWN") .. ":" .. tostring(label)
    local now = GetTime()
    local cached = targetWindowAssignmentCache[key]
    if cached and now - cached.time < 1.0 then return cached.defs, cached.bursts, cached.healing end




    local defs = DamageLifeTW.targetWindowFilterAssigned(roleData and roleData.defensives or {}, "showInTargetWindow")
    local bursts = DamageLifeTW.targetWindowFilterAssigned(roleData and roleData.burst or {}, "showInTargetWindow")






    local healing = {}
    if roleData and roleData.role == "HEALER" then
        local healingIds = {}
        for _, spellId in ipairs(roleData.healing or {}) do
            spellId = tonumber(spellId)
            if spellId then
                healingIds[#healingIds + 1] = spellId
            end
        end



        if #healingIds == 0 and DamageLifeSpecDatabase and DamageLifeSpecDatabase.healerPackages then
            local packageKey = tostring(classToken or "") .. "_" .. tostring(roleData.specKey or "")
            local package = DamageLifeSpecDatabase.healerPackages[packageKey]
            if package and package.healing then
                for _, spellId in ipairs(package.healing) do
                    spellId = tonumber(spellId)
                    if spellId then
                        healingIds[#healingIds + 1] = spellId
                    end
                end
            end
        end

        local assignedHealing = {}
        for _, spellId in ipairs(healingIds) do
            if not DamageLifeAbilityAssignmentAllowed
                or DamageLifeAbilityAssignmentAllowed(spellId, "useInHealing") then
                assignedHealing[#assignedHealing + 1] = spellId
            end
        end
        healing = DamageLifeTW.targetWindowFilterAssigned(assignedHealing, nil)
    end



    local function dedupeVisible(list)
        local out, seenId, seenName = {}, {}, {}
        for _, id in ipairs(list or {}) do
            id = tonumber(id)
            if id and not seenId[id] then
                local name = GetSpellInfo(id) or tostring(id)
                local canonical = string.lower(name)
                if not seenName[canonical] then
                    seenId[id] = true; seenName[canonical] = true; out[#out+1] = id
                end
            end
        end
        return out
    end
    defs = dedupeVisible(defs)
    bursts = dedupeVisible(bursts)
    healing = dedupeVisible(healing)
    targetWindowAssignmentCache[key] = { time = now, defs = defs, bursts = bursts, healing = healing }
    return defs, bursts, healing
end

function DamageLifeTW.targetWindowGetPriorityLists(classToken, roleData)



    if not roleData or not roleData.specKey then
        return {}, {}
    end
    local label = roleData.label or "UNKNOWN"
    local key = "P:" .. tostring(classToken or "UNKNOWN") .. ":" .. tostring(label)
    local now = GetTime()
    local cached = targetWindowAssignmentCache[key]
    if cached and now - cached.time < 1.0 then return cached.defs, cached.bursts end

    local defs = DamageLifeTW.targetWindowFilterAssigned(roleData and roleData.defensives or {}, "useInPriority")
    local bursts = DamageLifeTW.targetWindowFilterAssigned(roleData and roleData.burst or {}, "useInPriority")
    local defSeen, burstSeen = {}, {}
    for _, id in ipairs(defs) do defSeen[tonumber(id)] = true end
    for _, id in ipairs(bursts) do burstSeen[tonumber(id)] = true end
    for _, definition in ipairs(DamageLifeClassAbilityDefinitions or {}) do
        if definition.class == classToken and definition.spellId then
            local spellId = tonumber(definition.spellId)
            local priority = DamageLifeAbilityAssignmentAllowed and DamageLifeAbilityAssignmentAllowed(spellId, "useInPriority")
            local burst = DamageLifeAbilityAssignmentAllowed and DamageLifeAbilityAssignmentAllowed(spellId, "useInBurst")
            local specKnown = roleData and roleData.specKey
            local specAllowed = true
            if specKnown then
                specAllowed = defSeen[spellId] or burstSeen[spellId]
            end
            if priority and specAllowed then
                if burst then
                    if not burstSeen[spellId] then burstSeen[spellId] = true; bursts[#bursts + 1] = spellId end
                elseif not defSeen[spellId] then
                    defSeen[spellId] = true; defs[#defs + 1] = spellId
                end
            end
        end
    end
    local function dedupePriority(list)
        local out, seenId, seenName = {}, {}, {}
        for _, id in ipairs(list or {}) do
            id = tonumber(id)
            if id and not seenId[id] then
                local name = GetSpellInfo(id) or tostring(id)
                local canonical = string.lower(name)
                if not seenName[canonical] then
                    seenId[id] = true; seenName[canonical] = true; out[#out+1] = id
                end
            end
        end
        return out
    end
    defs = dedupePriority(defs)
    bursts = dedupePriority(bursts)
    targetWindowAssignmentCache[key] = { time = now, defs = defs, bursts = bursts }
    return defs, bursts
end


function DamageLifeTW.targetWindowRoleData(classToken, spec)
    local exact = DamageLifeTW.targetWindowGetExactSpecData(classToken, spec)
    if exact then
        exact.specKey = spec
        return exact
    end
    local db = ensureSpecializationDatabase()
    local saved = db[classToken] and db[classToken][spec]
    if saved and saved.enabled ~= false then
        saved.specKey = spec
        return saved
    end
    return {
        role = "UNKNOWN", label = "SPEC UNKNOWN", specKey = nil,
        defensives = {}, burst = {}, healing = {}, healingBurst = {}, healingDefensive = {},
        control = {}, execute = {},
    }
end

function DamageLifeTW.targetWindowObserveSpell(guid, spellId, spellName, eventType)
    if not guid or not spellId then return end
    local now = GetTime()

    if (not eventType or eventType=="SPELL_CAST_SUCCESS") and
        (spellId==11958 or spellId==14185 or spellId==23989) then
        targetCooldownHistory[guid]=nil
        targetCooldownResetAt[guid]=now
    end
    targetObservedSpells[guid] = targetObservedSpells[guid] or {}
    targetObservedSpells[guid][spellId] = now
    if DamageLifeSpecDatabase and DamageLifeSpecDatabase.CanonicalSignatureID then
        local canonical=DamageLifeSpecDatabase:CanonicalSignatureID(spellId,spellName)
        targetObservedSpells[guid][canonical]=now
    end
    targetObservedSpellNames[guid] = targetObservedSpellNames[guid] or {}
    targetObservedSpellNames[guid][spellId] = spellName or GetSpellInfo(spellId) or ("Spell " .. spellId)



    if not eventType or eventType == "SPELL_CAST_SUCCESS" or eventType == "SPELL_AURA_APPLIED" then
        DamageLifeTW.targetWindowRecordCooldown(guid, spellId, now, eventType == "SPELL_AURA_APPLIED")
    end
    if targetDefenseCooldowns and targetDefenseCooldowns[spellId] then
        targetDefenseHistory[guid] = targetDefenseHistory[guid] or {}
        targetDefenseHistory[guid][spellId] = now
    end
end

function DamageLifeTW.targetWindowHasObserved(guid, ids)
    local observed = targetObservedSpells[guid]
    if not observed then return false end
    for _, id in ipairs(ids or {}) do if observed[id] then return true end end
    return false
end

function DamageLifeTW.targetWindowRefreshAuraCache(unit, guid, force)
    if not unit or not guid or not UnitExists(unit) then return nil end
    local now = GetTime()
    local cache = targetAuraCache[guid]
    if not force and cache and (now - cache.time) < TARGET_AURA_CACHE_TTL then
        return cache.ids
    end

    local ids = cache and cache.ids or {}
    local selfIDs=cache and cache.selfIDs or {}
    local expires=cache and cache.expires or {}
    wipe(ids); wipe(selfIDs);wipe(expires)
    for i = 1, 40 do
        local name, _, _, _, _, duration, expiration, caster, _, legacyID, modernID = UnitAura(unit, i, "HELPFUL")
        local spellId=type(modernID)=="number" and modernID or type(legacyID)=="number" and legacyID or nil
        if not name then break end
        if spellId then
            ids[spellId] = true
            local cooldownID=DamageLifeTW.targetWindowCooldownID(spellId)
            ids[cooldownID]=true
            if type(expiration)=="number" and expiration>now then expires[spellId]=expiration;expires[cooldownID]=expiration end
            local casterGUID=caster and UnitGUID(caster)
            if casterGUID and type(duration)=="number" and type(expiration)=="number"
                and duration>0 and duration<600 and expiration>now and expiration<=now+duration+0.1 then
                DamageLifeTW.targetWindowRecordCooldown(casterGUID,cooldownID,expiration-duration,true)
            end
            if DamageLifeSpecDatabase and DamageLifeSpecDatabase.CanonicalSignatureID then
                local canonical=DamageLifeSpecDatabase:CanonicalSignatureID(spellId,name)
                ids[canonical]=true
                if caster and UnitGUID(caster)==guid then selfIDs[spellId]=true; selfIDs[canonical]=true end
            end
        end
    end
    targetAuraCache[guid] = { time = now, ids = ids, selfIDs=selfIDs, expires=expires }
    return ids
end

function DamageLifeTW.targetWindowAuraRemaining(guid,id)
    local cache=targetAuraCache[guid]
    local expiry=cache and cache.expires and (cache.expires[id] or cache.expires[DamageLifeTW.targetWindowCooldownID(id)])
    if expiry then return math.max(0,expiry-GetTime()) end
end
function DamageLifeTW.targetWindowHasAura(guid, spellId)
    local cache = targetAuraCache[guid]
    return cache and cache.ids and cache.ids[DamageLifeTW.targetWindowCooldownID(spellId)] or cache and cache.ids and cache.ids[spellId] or false
end


local targetPlayerSpecCache = nil
local targetPlayerSpecCacheTime = 0
local TARGET_PLAYER_SPEC_CACHE_TTL = 2.0

function DamageLifeTW.targetWindowFindUnitByGUIDForInspect(guid)
    if not guid then return nil end
    local units = targetWindowScratch.inspectUnits
    wipe(units)

    units[#units + 1] = "target"
    units[#units + 1] = "focus"
    units[#units + 1] = "mouseover"
    for i = 1, 4 do units[#units + 1] = "party" .. i end
    for i = 1, 40 do units[#units + 1] = "raid" .. i end
    for i = 1, 40 do units[#units + 1] = "nameplate" .. i end

    for i = 1, #units do
        local unit = units[i]
        if UnitExists(unit) and UnitGUID(unit) == guid then
            return unit
        end
    end
    return nil
end

function DamageLifeTW.targetWindowReadPlayerSpec()
    local _, classToken = UnitClass("player")
    if not classToken then return nil end
    return DamageLifeTW.targetWindowReadTalentSpec(false, classToken, UnitGUID("player"))
end

function DamageLifeTW.targetWindowGetExactSpecData(classToken, spec)
    if not classToken or not spec then return nil end



    local wanted = string.upper(tostring(classToken) .. "_" .. tostring(spec))
    if DamageLifeSpecDatabase and DamageLifeSpecDatabase.byId then
        local entry = DamageLifeSpecDatabase.byId[wanted]
        if entry then
            return {
                role = entry.role or "DAMAGER",
                label = entry.name or spec,
                defensives = entry.defensive or {},
                burst = entry.burst or {},
                healing = entry.healing or {},
                healingBurst = entry.healingBurst or {},
                healingDefensive = entry.healingDefensive or {},
                control = entry.control or {},
                execute = entry.execute or {},
                specKey = spec,
            }
        end
    end
    local db = ensureSpecializationDatabase()
    local saved = db[classToken] and db[classToken][spec]
    if saved and saved.enabled ~= false then
        return {
            role = saved.role or "DAMAGER",
            label = saved.label or spec,
            defensives = saved.defensives or {},
            burst = saved.burst or {},
            healing = saved.healing or {},
            healingBurst = saved.healingBurst or {},
            healingDefensive = saved.healingDefensive or {},
            control = saved.control or {},
            execute = saved.execute or {},
            specKey = spec,
        }
    end
    return nil
end

function DamageLifeTW.targetWindowTryArenaSpec(unit, guid, classToken)
    if not GetArenaOpponentSpec or not GetNumArenaOpponentSpecs then return nil end


    local n = tonumber(GetNumArenaOpponentSpecs()) or 0
    if n <= 0 then return nil end
    for i=1,n do
        local ok, specID = pcall(GetArenaOpponentSpec, i)
        specID = ok and tonumber(specID) or nil
        if specID and DamageLifeSpecDatabase and DamageLifeSpecDatabase.byId then
            for id,entry in pairs(DamageLifeSpecDatabase.byId) do
                if entry and entry.specID and tonumber(entry.specID)==specID and entry.class==classToken then
                    DamageLifeTW.targetWindowStoreInspectedSpec(guid,classToken,string.match(id,'^[^_]+_(.+)$'))
                    return string.match(id,'^[^_]+_(.+)$')
                end
            end
        end
    end
    return nil
end

function DamageLifeTW.targetWindowDetectSpec(unit, guid, classToken)
    if not guid or not classToken then return nil end



    if UnitIsUnit and UnitIsUnit(unit, "player") then
        local ok, spec = pcall(DamageLifeTW.targetWindowReadPlayerSpec)
        if ok then return spec end
        return nil
    end




    local inspected = targetInspectedSpecs[guid]
    if inspected and inspected.classToken == classToken and inspected.spec then
        return inspected.spec
    end

    local arenaSpec = DamageLifeTW.targetWindowTryArenaSpec(unit, guid, classToken)
    if arenaSpec then return arenaSpec end






    if unit and GetInspectSpecialization then
        local ok, specID = pcall(GetInspectSpecialization, unit)
        local mapped = ok and DamageLifeTW.targetWindowMapInspectSpecID(classToken, specID) or nil
        if mapped then
            DamageLifeTW.targetWindowStoreInspectedSpec(guid, classToken, mapped)
            return mapped
        end
    end





    DamageLifeTW.targetWindowQueueInspect(unit, guid, classToken, UnitIsUnit and UnitIsUnit(unit,"target") and 0 or 20)

    local now = GetTime()
    if targetSpecEvidenceNext[guid] and now < targetSpecEvidenceNext[guid] then
        return nil
    end
    targetSpecEvidenceNext[guid] = now + TARGET_SPEC_EVIDENCE_TTL

    local observed = targetObservedSpells[guid] or {}
    DamageLifeTW.targetWindowRefreshAuraCache(unit, guid, false)
    local auras = targetAuraCache[guid] and targetAuraCache[guid].selfIDs or {}




    local db = ensureSpecializationDatabase and ensureSpecializationDatabase()
    local classDb = db and db[classToken]
    if not classDb then return nil end
    local classSignatures = {}
    for specKey, specData in pairs(classDb) do
        if specData.enabled ~= false then
            classSignatures[specKey] = specData.signatures or {}
        end
    end
    if not next(classSignatures) then return nil end

    local scores = {}
    local hits = {}
    local hardHits = {}







    for spec, ids in pairs(classSignatures) do
        local score = 0
        local count = 0
        local hard = 0
        for _, id in ipairs(ids) do
            local seen = observed[id] or auras[id]
            if seen then
                score = score + (observed[id] and 2 or 1)
                count = count + 1

                local owners = 0
                for _, otherIds in pairs(classSignatures) do
                    for _, otherId in ipairs(otherIds) do
                        if tonumber(otherId) == tonumber(id) then
                            owners = owners + 1
                            break
                        end
                    end
                end
                if owners == 1 then
                    hard = hard + (observed[id] and 2 or 1)
                end
            end
        end
        scores[spec] = score
        hits[spec] = count
        hardHits[spec] = hard
    end

    local bestSpec, bestScore, bestHits = nil, 0, 0
    local secondScore = 0

    for spec, score in pairs(scores) do
        if score > bestScore then
            secondScore = bestScore
            bestSpec, bestScore, bestHits = spec, score, hits[spec]
        elseif score > secondScore then
            secondScore = score
        end
    end





    local hard = bestSpec and (hardHits[bestSpec] or 0) or 0
    if bestSpec and hard >= 2 and (bestScore - secondScore) >= 2 then
        DamageLifeTW.targetWindowStoreInspectedSpec(guid, classToken, bestSpec,"OBSERVED")
        return bestSpec
    end
    if bestSpec and bestScore >= 4 and bestHits >= 2 and (bestScore - secondScore) >= 2 then
        DamageLifeTW.targetWindowStoreInspectedSpec(guid, classToken, bestSpec,"OBSERVED")
        return bestSpec
    end

    return nil
end



function DamageLifeTW.targetWindowOwnCooldownState(guid, spellId)
    if not guid or guid~=UnitGUID("player") or not GetSpellCooldown then return end
    if not IsSpellKnown or not IsSpellKnown(spellId) then return end
    local start,duration,enabled=GetSpellCooldown(spellId)
    if enabled~=1 or not start or not duration then return end
    local remaining=start+duration-GetTime()
    if duration>1.5 and remaining>0 then
        return string.format("%dс",math.ceil(remaining)), TARGET_AURA_CD_COLOR, "CD", remaining
    end
    return "ГОТОВО", TARGET_AURA_READY_COLOR, "READY"
end

function DamageLifeTW.targetWindowGetDefensiveState(unit, guid, spellId)
    local now = GetTime()
    local active = DamageLifeTW.targetWindowHasAura(guid, spellId)
    if active then return "АКТ.", TARGET_AURA_ACTIVE_COLOR, "ACTIVE" end
    local text,color,state=DamageLifeTW.targetWindowOwnCooldownState(guid,spellId)
    if text then return text,color,state end
    local remaining = DamageLifeTW.targetWindowGetCooldownRemaining(guid, spellId, now)
    if remaining and remaining > 0 then
        return string.format("~%dс", math.ceil(remaining)), TARGET_AURA_CD_COLOR, "UNKNOWN"
    end
    if remaining == nil then return "—", {0.6,0.6,0.6}, "UNKNOWN" end
    return "~ГОТ.", TARGET_AURA_READY_COLOR, "UNKNOWN"
end

function DamageLifeTW.targetWindowGetBurstState(unit, guid, spellId)
    local now = GetTime()
    local active = DamageLifeTW.targetWindowHasAura(guid, spellId)
    if active then return "АКТ.", TARGET_BURST_ACTIVE_COLOR, "ACTIVE" end
    local text,color,state=DamageLifeTW.targetWindowOwnCooldownState(guid,spellId)
    if text then return text,color,state end
    local remaining = DamageLifeTW.targetWindowGetCooldownRemaining(guid, spellId, now)
    if remaining and remaining > 0 then
        return string.format("~%dс", math.ceil(remaining)), TARGET_BURST_CD_COLOR, "UNKNOWN"
    end
    if remaining == nil then return "—", {0.6,0.6,0.6}, "UNKNOWN" end
    return "~ГОТ.", TARGET_BURST_READY_COLOR, "UNKNOWN"
end

function DamageLifeTW.targetWindowGetHealingState(unit, guid, spellId)
    local now = GetTime()
    local active = DamageLifeTW.targetWindowHasAura(guid, spellId)
    if active then return "АКТ.", TARGET_AURA_ACTIVE_COLOR, "ACTIVE" end
    local text,color,state=DamageLifeTW.targetWindowOwnCooldownState(guid,spellId)
    if text then return text,color,state end
    local remaining = DamageLifeTW.targetWindowGetCooldownRemaining(guid, spellId, now)
    if remaining and remaining > 0 then
        return string.format("~%dс", math.ceil(remaining)), TARGET_AURA_CD_COLOR, "UNKNOWN"
    end
    if remaining == nil then return "—", {0.6,0.6,0.6}, "UNKNOWN" end
    return "~ГОТ.", {0.35,0.95,0.65}, "UNKNOWN"
end

local showWidget
local targetNotificationState = {}
local targetNotificationLast = {}
local targetNotificationExecute = {}
local targetNotificationPriority = {}

local function targetNotificationPlaySound(kind, extra)
    local cfg = DamageLifeDB.targetNotifications or {}
    if cfg.sound == false then return end
    if not DamageLifeAbilitySounds then return end

    local key = ({
        VULNERABLE = "VULNERABLE",
        LAST_DEFENSE = "LAST_DEFENSE",
        DEFENSE_REGAINED = "DEFENSE_REGAINED",
        EXECUTE = "EXECUTE",
        PRIORITY = "SWITCH",
        LOW_HP = "LOW_HP",
        SWITCH = "SWITCH",
    })[kind]

    if not key then return end


    if DamageLifeAbilitySounds.PlayNotification then
        DamageLifeAbilitySounds:PlayNotification(key, false, {guid=extra and extra.guid, kind=key})
    elseif DamageLifeAbilitySounds.PlayGong then
        DamageLifeAbilitySounds:PlayGong(key)
    end
end
local switchOverlay = CreateFrame("Frame", "DamageLifeSwitchOverlay", UIParent)
switchOverlay:SetSize(520, 54)
switchOverlay:SetFrameStrata("TOOLTIP")
switchOverlay:SetClampedToScreen(true)
switchOverlay:SetMovable(true)
switchOverlay:EnableMouse(false)
local switchOverlayText = switchOverlay:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
switchOverlayText:SetPoint("CENTER", 0, 4)
switchOverlayText:SetFont("Fonts\\FRIZQT__.TTF", 18, "OUTLINE")
switchOverlayText:SetWidth(500); switchOverlayText:SetJustifyH("CENTER"); switchOverlayText:SetWordWrap(false)
switchOverlayText:SetShadowOffset(2, -2); switchOverlayText:SetShadowColor(0, 0, 0, 0.95)
local switchOverlayReason = switchOverlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
switchOverlayReason:SetPoint("TOP", switchOverlayText, "BOTTOM", 0, -2)
switchOverlayReason:SetWidth(480); switchOverlayReason:SetJustifyH("CENTER"); switchOverlayReason:SetWordWrap(false)
switchOverlayReason:SetShadowOffset(1, -1); switchOverlayReason:SetShadowColor(0, 0, 0, 0.9)
switchOverlay.expires = 0
local function switchOverlayApplyPosition()
    if DamageLifeCombatReview then DamageLifeCombatReview:RestorePosition(switchOverlay) end
    local size = math.max(12, math.min(36, tonumber(DamageLifeDB.switchOverlayFontSize) or 18))
    local font = "Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf"
    switchOverlayText.lsKeepFont, switchOverlayReason.lsKeepFont = true, true
    switchOverlayText:SetFont(font, size, "OUTLINE")
    switchOverlayReason:SetFont(font, math.max(10, math.floor(size * 0.65)), "OUTLINE")
    local width = math.max(520, math.min(UIParent:GetWidth() - 24, size * 32))
    switchOverlay:SetSize(width, size * 3)
    switchOverlayText:SetWidth(width - 20)
    switchOverlayReason:SetWidth(width - 24)
    switchOverlayText:SetWordWrap(true)
    switchOverlayReason:SetWordWrap(true)
    switchOverlay:ClearAllPoints()
    switchOverlay:SetPoint(DamageLifeDB.switchOverlayPoint or "TOP", UIParent,
        DamageLifeDB.switchOverlayRelativePoint or "TOP", tonumber(DamageLifeDB.switchOverlayX) or 0, tonumber(DamageLifeDB.switchOverlayY) or -185)
end
local function switchOverlaySavePosition()
    local p, _, rp, x, y = switchOverlay:GetPoint(1)
    DamageLifeDB.switchOverlayPoint = p or "TOP"
    DamageLifeDB.switchOverlayRelativePoint = rp or "TOP"
    DamageLifeDB.switchOverlayX = x or 0
    DamageLifeDB.switchOverlayY = y or -185
end
switchOverlayApplyPosition()
switchOverlay:SetScript("OnMouseDown", function(self, button)
    if button == "LeftButton" and DamageLifeDB.switchOverlayLocked == false then self:StartMoving() end
end)
switchOverlay:SetScript("OnMouseUp", function(self, button)
    if button == "LeftButton" then self:StopMovingOrSizing(); switchOverlaySavePosition() end
end)
switchOverlay:SetScript("OnUpdate", function(self)
    if not targetWindowPreview and DamageLifeDB.switchOverlayLocked ~= false and self.expires and self.expires > 0 and GetTime() >= self.expires then self:Hide(); self.expires = 0 end
end)
switchOverlay:Hide()
local function targetSwitchOverlayShow(name, className, reason, forceShow)
    if not forceShow and not DamageLifeDB.screenEnabled then return end
    switchOverlayApplyPosition()
    local who = tostring(name or "цель")
    switchOverlayText:SetText("|cffffd34eСМЕНИТЬ ЦЕЛЬ: " .. who .. "|r")
    switchOverlayReason:SetText(reason and ("|cffddd6c8" .. tostring(reason) .. "|r") or "")
    switchOverlay.expires = GetTime() + 1.2
    if DamageLifeCombatReview and DamageLifeCombatReview:Place(switchOverlay)==false then switchOverlay:Hide();return end
    switchOverlay:EnableMouse(DamageLifeDB.switchOverlayLocked == false)
    switchOverlay:Show()
end

function DamageLifeTW_TestSwitchOverlay(textOnly)
    targetSwitchOverlayShow("Test", "Priest", "Тест уведомления SWITCH", true)
    if not textOnly and DamageLifeAbilitySounds then DamageLifeAbilitySounds:PlayNotification("SWITCH", true) end
end

function DamageLifeTW_SetSwitchLayout(locked, size)
    if locked ~= nil then DamageLifeDB.switchOverlayLocked = locked and true or false end
    if size then DamageLifeDB.switchOverlayFontSize = math.max(12, math.min(36, tonumber(size) or 18)) end
    switchOverlay:StopMovingOrSizing()
    switchOverlayApplyPosition()
    switchOverlay:EnableMouse(DamageLifeDB.switchOverlayLocked == false)
    if DamageLifeDB.switchOverlayLocked == false then DamageLifeTW_TestSwitchOverlay(true)
    elseif not targetWindowPreview then switchOverlay.expires = GetTime() + 3 end
end

local targetEventOverlay = CreateFrame("Frame", "DamageLifeTargetEventOverlay", UIParent)
targetEventOverlay:SetSize(560, 42)
targetEventOverlay:SetFrameStrata("TOOLTIP")
targetEventOverlay:SetClampedToScreen(true)
targetEventOverlay:SetMovable(true)
targetEventOverlay:EnableMouse(false)
targetEventOverlay:SetPoint("TOP",UIParent,"TOP",tonumber(DamageLifeDB.targetEventX) or 0,tonumber(DamageLifeDB.targetEventY) or -230)
targetEventOverlay:SetScript("OnMouseDown",function(self,button) if button=="LeftButton" and self.layout then self:StartMoving() end end)
targetEventOverlay:SetScript("OnMouseUp",function(self)
    self:StopMovingOrSizing()
    local x,y=self:GetCenter()
    if x and y then DamageLifeDB.targetEventX=x-UIParent:GetWidth()/2; DamageLifeDB.targetEventY=y-UIParent:GetHeight() end
end)
local targetEventText = targetEventOverlay:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
targetEventText:SetPoint("CENTER", 0, 0); targetEventText:SetWidth(540); targetEventText:SetJustifyH("CENTER"); targetEventText:SetWordWrap(false)
targetEventText:SetShadowOffset(2, -2); targetEventText:SetShadowColor(0,0,0,0.95)
targetEventOverlay.expires = 0
targetEventOverlay:Hide()
targetEventOverlay:SetScript("OnUpdate", function(self)
    if not self.layout and self.expires > 0 and GetTime() >= self.expires then self:Hide(); self.expires = 0 end
end)
local function targetEventOverlayShow(kind, name, color, detail)
    local title = ({
        VULNERABLE="ЗАЩИТА ЗАКОНЧИЛАСЬ", LAST_DEFENSE="ЗАЩИТА ЗАКОНЧИЛАСЬ",
        DEFENSE_REGAINED="ДЕЙСТВУЕТ ЗАЩИТА", EXECUTE="МАЛО ЗДОРОВЬЯ",
        PRIORITY="ПРИОРИТЕТНАЯ ЦЕЛЬ", LOW_HP="МАЛО ЗДОРОВЬЯ",
    })[kind] or kind
    title = detail or title
    local c = color or {1,0.82,0.08}
    targetEventText:SetText("|cffffd34e" .. tostring(name or "цель") .. " — |r|cff" .. string.format("%02x%02x%02x", math.floor(c[1]*255), math.floor(c[2]*255), math.floor(c[3]*255)) .. title .. "|r")
    if DamageLifeCombatReview and DamageLifeCombatReview:Place(targetEventOverlay)==false then targetEventOverlay:Hide();return end
    targetEventOverlay.expires = GetTime() + 2.5
    targetEventOverlay:Show()
end

function DamageLifeTW.SetEventPreview(enabled)
    targetEventOverlay.layout=enabled
    targetEventOverlay:EnableMouse(enabled)
    if enabled then targetEventOverlayShow("EXECUTE","Пример цели"); targetEventOverlay.expires=0
    else targetEventOverlay:StopMovingOrSizing(); targetEventOverlay:Hide() end
end
function DamageLifeTW.ResetEventPosition()
    DamageLifeDB.targetEventX,DamageLifeDB.targetEventY=0,-230
    targetEventOverlay:ClearAllPoints(); targetEventOverlay:SetPoint("TOP",UIParent,"TOP",0,-230)
end

local function targetWindowSetThreatBadge(frame, score, pct)
    if not frame or not frame.threatBadge then return end
    local text, r, g, b
    if pct > 0 and pct <= 20 then
        text, r, g, b = "МАЛО ЗДОРОВЬЯ", 1, 0.18, 0.08
    elseif score >= 90 then
        text, r, g, b = "ВЫСОКИЙ ПРИОРИТЕТ", 1, 0.82, 0.08
    elseif score >= 75 then
        text, r, g, b = "ОПАСНАЯ ЦЕЛЬ", 1, 0.48, 0.08
    else
        frame.threatBadge:Hide()
        return
    end
    frame.threatBadge:SetText(text)
    frame.threatBadge:SetTextColor(r,g,b,1)
    frame.threatBadge:Show()
end

local function targetWindowAttention(guid, kind)
    local cfg = DamageLifeDB.targetNotifications or {}
    if cfg.attention == false or not guid or not targetWindows then return end
    local frame
    for i = 1, TARGET_WINDOW_MAX do
        local candidate = targetWindows[i]
        if candidate and candidate.unitGUID == guid and candidate:IsShown() then
            frame = candidate
            break
        end
    end
    if not frame then return end
    local now = GetTime()
    frame.attentionUntil = now + math.max(2.0, tonumber(cfg.attentionSeconds) or 3.5)
    frame.attentionKind = kind
    frame.attentionLast = now
    local label, r, g, b = "ВНИМАНИЕ", 1, 0.82, 0.10
    if kind == "SPEC_DETECTED" then label, r, g, b = "СПЕЦИАЛИЗАЦИЯ ОПРЕДЕЛЕНА", 0.25, 0.8, 1
    elseif kind == "EXECUTE" then label, r, g, b = "МАЛО ЗДОРОВЬЯ", 1, 0.12, 0.05
    elseif kind == "VULNERABLE" then label, r, g, b = "ЗАЩИТНЫЙ ЭФФЕКТ ЗАКОНЧИЛСЯ", 1, 0.30, 0.05
    elseif kind == "LAST_DEFENSE" then label, r, g, b = "ЗАЩИТА ЗАКОНЧИЛАСЬ", 1, 0.72, 0.05
    elseif kind == "PRIORITY" then label, r, g, b = "ПРИОРИТЕТНАЯ ЦЕЛЬ", 1, 0.82, 0.08
    elseif kind == "LOW_HP" then label, r, g, b = "МАЛО ЗДОРОВЬЯ", 1, 0.42, 0.05
    elseif kind == "DEFENSE_REGAINED" then label, r, g, b = "ДЕЙСТВУЕТ ЗАЩИТА", 0.30, 0.90, 0.35 end
    if frame.attentionGlow then frame.attentionGlow:Show(); frame.attentionGlow:SetVertexColor(r,g,b,1); frame.attentionGlow:SetAlpha(1) end
    if frame.attentionFlash then frame.attentionFlash:SetVertexColor(r,g,b,1); frame.attentionFlash:SetAlpha(0.18) end
    if frame.attentionBar then frame.attentionBar:SetVertexColor(r,g,b,1); frame.attentionBar:SetAlpha(1) end
    if frame.attentionText then
        frame.attentionText:Show()
        frame.attentionText:SetText(label)
        frame.attentionText:SetTextColor(1,1,1,1)
        frame.attentionText:SetAlpha(1)
    end
end

local function targetNotificationShow(kind, name, extra)
    if UnitIsDeadOrGhost("player") or (DamageLifeCombatReview and not DamageLifeCombatReview:CanAdvise()) then return end
    if DamageLifeProfiles and not DamageLifeProfiles:AllowsNotification(kind) then return end
    local cfg = DamageLifeDB.targetNotifications or {}
    if cfg.enabled == false then return end
    local enabled = ({
        VULNERABLE = cfg.vulnerable,
        LAST_DEFENSE = cfg.lastDefense,
        DEFENSE_REGAINED = cfg.defenseRegained,
        EXECUTE = cfg.execute,
        PRIORITY = cfg.priority,
        LOW_HP = cfg.lowHP,
    })[kind]
    if enabled == false then return end
    local now = GetTime()
    local key = kind .. ":" .. tostring(name or "")
    if targetNotificationLast[key] and now - targetNotificationLast[key] < (tonumber(cfg.cooldown) or 2) then return end
    targetNotificationLast[key] = now

    local title, color
    if kind == "VULNERABLE" then title, color = "ЗАЩИТНЫЙ ЭФФЕКТ ЗАКОНЧИЛСЯ", {1,0.28,0.08}
    elseif kind == "LAST_DEFENSE" then title, color = "АКТИВНАЯ ЗАЩИТА ЗАКОНЧИЛАСЬ", {1,0.72,0.08}
    elseif kind == "DEFENSE_REGAINED" then title, color = "ДЕЙСТВУЕТ ЗАЩИТА", {0.30,0.90,0.35}
    elseif kind == "EXECUTE" then title, color = "МАЛО ЗДОРОВЬЯ", {1,0.18,0.08}
    elseif kind == "PRIORITY" then title, color = "ПРИОРИТЕТНАЯ ЦЕЛЬ", {1,0.82,0.08}
    else title, color = "МАЛО ЗДОРОВЬЯ", {1,0.42,0.08} end

    local detail
    if kind=="DEFENSE_REGAINED" and extra and extra.guid and DamageLifeCombatReview then
        local unit=DamageLifeCombatReview:FindUnit(extra.guid)
        if unit then detail=DamageLifeCombatReview:MainDefense(unit) end
    end


    if DamageLifeDB.screenEnabled and extra and extra.guid==UnitGUID("target") then
        targetEventOverlayShow(kind, name, color, detail)
    end
    if extra and extra.guid then targetWindowAttention(extra.guid, kind) end
    targetNotificationPlaySound(kind, extra)
    if cfg.chat then
        local text = (detail or title) .. " — " .. (name or "цель")
        if extra and extra.reason then text = text .. " • " .. extra.reason end
        chat(text)
    end
end

local function targetNotificationUpdate(guid, name, classToken, ready, active, pct, score, isCurrentTarget, unknown, known)
    if not guid then return end
    local available = ready + active
    local previous = targetNotificationState[guid]


    if previous and known and previous.known then
        if previous.active>0 and active==0 then
            targetNotificationShow("LAST_DEFENSE", name, {guid=guid,classToken=classToken,reason="Последний наблюдаемый защитный эффект закончился; другие КД могут быть неизвестны"})
        elseif previous.active>active then
            targetNotificationShow("VULNERABLE", name, {guid=guid,classToken=classToken,reason="Наблюдаемых защитных эффектов стало меньше"})
        elseif active>previous.active then
            targetNotificationShow("DEFENSE_REGAINED", name, {guid=guid,classToken=classToken,reason="Замечен защитный эффект"})
        end
    end
    if previous and known and previous.known and (unknown or 0)==0 and previous.unknown==0 then
        if previous.available > 0 and available == 0 and previous.active==0 then
            targetNotificationShow("LAST_DEFENSE", name, { guid = guid, classToken = classToken })
        elseif previous.available == 0 and available > 0 and active==0 then
            targetNotificationShow("DEFENSE_REGAINED", name, { guid = guid, classToken = classToken })
        end
    end
    targetNotificationState[guid] = { available = available, active = active, pct = pct, score = score, unknown=unknown or 0, known=known, lowHPNotified=previous and previous.lowHPNotified }

    local executePct = tonumber(DamageLifeDB.targetNotifications and DamageLifeDB.targetNotifications.executePercent) or 20
    if pct > 0 and pct <= executePct and not targetNotificationExecute[guid] then
        targetNotificationExecute[guid] = true
        targetNotificationShow("EXECUTE", name, { guid = guid, classToken = classToken, reason = pct .. "% HP" })
    elseif pct > executePct + 3 then
        targetNotificationExecute[guid] = nil
    end



    if (DamageLifeDB.targetNotifications and DamageLifeDB.targetNotifications.lowHP) and pct > 0 and pct <= 35 and not targetNotificationState[guid].lowHPNotified then
        targetNotificationState[guid].lowHPNotified = true
        targetNotificationShow("LOW_HP", name, { guid = guid, classToken = classToken, reason = pct .. "% HP" })
    elseif pct > 40 then
        targetNotificationState[guid].lowHPNotified = nil
    end
end


function DamageLifeTW.targetWindowUpdateInput(frame)
    local combat=InCombatLockdown() and true or false
    local movable=not combat and not DamageLifeDB.targetWindowLocked
    if frame.inputCombat==combat and frame.inputMovable==movable then return end
    frame.inputCombat,frame.inputMovable=combat,movable
    if combat and frame.isDragging then frame:StopMovingOrSizing();frame.isDragging=nil end
    frame:EnableMouse(movable)
    for _,rows in ipairs({frame.defRows or {},frame.burstRows or {},frame.healRows or {}}) do
        for _,row in ipairs(rows) do row:EnableMouse(not combat) end
    end
end

function DamageLifeTW.targetWindowBuildCard(index)
    local frame = CreateFrame("Frame", "DamageLifeTargetWindow" .. index, UIParent)
    frame:SetSize(460, 174)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)


    frame:SetBackdrop({edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    frame:SetBackdropBorderColor(0.30,0.32,0.35,0.9)
    local bg=frame:CreateTexture(nil,"BACKGROUND")
    bg:SetPoint("TOPLEFT",1,-1);bg:SetPoint("BOTTOMRIGHT",-1,1)
    bg:SetTexture("Interface\\Buttons\\WHITE8X8")
    bg:SetGradientAlpha("VERTICAL",0.07,0.08,0.095,0.96,0.17,0.18,0.20,0.96)
    frame.background=bg
    frame.accent=frame:CreateTexture(nil,"BORDER")
    frame.accent:SetTexture("Interface\\Buttons\\WHITE8X8")
    frame.accent:SetPoint("TOPLEFT",1,-1);frame.accent:SetPoint("TOPRIGHT",-1,-1);frame.accent:SetHeight(2)
    frame.accent:SetVertexColor(1,0.48,0.12,1)



    frame.attentionFlash = frame:CreateTexture(nil, "OVERLAY")
    frame.attentionFlash:SetPoint("TOPLEFT", 5, -5)
    frame.attentionFlash:SetPoint("BOTTOMRIGHT", -5, 5)
    frame.attentionFlash:SetTexture("Interface\\Buttons\\WHITE8X8")
    frame.attentionFlash:SetBlendMode("ADD")
    frame.attentionFlash:SetAlpha(0)
    frame.attentionGlow = frame:CreateTexture(nil, "OVERLAY")
    frame.attentionGlow:SetPoint("TOPLEFT", 1, -1)
    frame.attentionGlow:SetPoint("BOTTOMRIGHT", -1, 1)
    frame.attentionGlow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    frame.attentionGlow:SetBlendMode("ADD")
    frame.attentionGlow:SetVertexColor(1, 0.72, 0.10, 1)
    frame.attentionGlow:SetAlpha(0)
    frame.attentionBar = frame:CreateTexture(nil, "OVERLAY")
    frame.attentionBar:SetPoint("TOPLEFT", 8, -6)
    frame.attentionBar:SetPoint("TOPRIGHT", -8, -6)
    frame.attentionBar:SetHeight(2)
    frame.attentionBar:SetTexture("Interface\\Buttons\\WHITE8X8")
    frame.attentionBar:SetAlpha(0)
    frame.attentionText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.attentionText:SetPoint("BOTTOM", frame, "TOP", 0, 4)
    frame.attentionText:SetWidth(410)
    frame.attentionText:SetJustifyH("CENTER")
    frame.attentionText:SetTextColor(1, 1, 1, 1)
    frame.attentionText:SetShadowOffset(2, -2)
    frame.attentionText:SetShadowColor(0,0,0,1)
    frame.attentionText:SetAlpha(0)
    frame.threatBadge = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.threatBadge:SetPoint("TOPRIGHT", -15, -11)
    frame.threatBadge:SetWidth(125)
    frame.threatBadge:SetJustifyH("RIGHT")
    frame.threatBadge:SetTextColor(1, 0.82, 0.10, 1)
    frame.threatBadge:SetShadowOffset(1, -1)
    frame.threatBadge:Hide()
    frame.attentionUntil = 0
    frame.attentionPhase = 0
    frame.attentionLast = 0

    frame.classIcon = frame:CreateTexture(nil, "ARTWORK")
    frame.classIcon:SetSize(36, 36); frame.classIcon:SetPoint("TOPLEFT", 12, -12)
    frame.roleIcon = frame:CreateTexture(nil, "ARTWORK")
    frame.roleIcon:SetSize(12, 12); frame.roleIcon:SetPoint("TOPLEFT", 58, -29)
    frame.role = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.role:SetPoint("TOPLEFT", 74, -29); frame.role:SetWidth(180); frame.role:SetJustifyH("LEFT")
    frame.name = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.name:SetPoint("TOPLEFT", 58, -10); frame.name:SetWidth(250); frame.name:SetWordWrap(false)
    frame.name:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf",14,"")
    frame.hp = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.hp:SetPoint("TOPRIGHT", -15, -11); frame.hp:SetWidth(80); frame.hp:SetJustifyH("RIGHT")
    frame.spec = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.spec:SetPoint("TOPLEFT", 58, -43); frame.spec:SetWidth(245); frame.spec:SetWordWrap(false)

    frame.bar = CreateFrame("StatusBar", nil, frame)
    frame.bar:SetSize(405, 6); frame.bar:SetPoint("TOPLEFT", 15, -57)
    frame.bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    frame.bar:SetMinMaxValues(0, 100)

    local function makeTitle(text, x, y)
        local t = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        t:SetPoint("TOPLEFT", x, y); t:SetText(text); t:SetTextColor(0.76,0.78,0.81); return t
    end
    frame.defTitle = makeTitle("ЗАЩИТЫ", 15, -69)
    frame.burstTitle = makeTitle("УСИЛЕНИЯ", 215, -69)
    frame.healTitle = makeTitle("ИСЦЕЛЕНИЕ", 16, -1); frame.healTitle:Hide()

    frame.defRows, frame.burstRows, frame.healRows = {}, {}, {}
    local function makeChip()
        local row = CreateFrame("Frame", nil, frame)
        row:SetSize(195, 17); row:EnableMouse(not InCombatLockdown())
        row:SetBackdrop({edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(16, 16); row.icon:SetPoint("LEFT", 0, 0)
        row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.name:SetPoint("LEFT", row.icon, "RIGHT", 3, 0); row.name:SetWidth(125); row.name:SetWordWrap(false)
        row.maxNameWidth = 125
        row.state = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.state:SetPoint("RIGHT", 0, 0); row.state:SetWidth(48); row.state:SetJustifyH("RIGHT")
        row:SetScript("OnEnter", function(self)
            if self.spellId then
                GameTooltip:SetOwner(self, "ANCHOR_TOP")
                local n = GetSpellInfo(self.spellId)
                if n then GameTooltip:SetSpellByID(self.spellId) else GameTooltip:AddLine(self.name:GetText() or "") end
                GameTooltip:AddLine(self.evidenceText or "нет данных: данных нет.", 1, 0.8, 0.3, true)
                GameTooltip:AddLine("Без цифр, светлая иконка — расчётное КД истекло, готовность не подтверждена; — нет наблюдений.", 0.85, 0.85, 0.85, true)
                if frame.specReason then GameTooltip:AddLine(frame.specReason,1,.8,.4,true) end
                GameTooltip:Show()
            end
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        return row
    end
    for i = 1, 10 do
        frame.defRows[i] = makeChip()
        frame.burstRows[i] = makeChip()
        frame.healRows[i] = makeChip()
    end

    frame.summary = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.summary:SetPoint("BOTTOMLEFT", 15, 26); frame.summary:SetWidth(405); frame.summary:SetJustifyH("LEFT")
    frame.status = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.status:SetPoint("BOTTOMLEFT", 15, 12); frame.status:SetWidth(150); frame.status:SetWordWrap(false)
    frame.priority = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.priority:SetPoint("BOTTOMRIGHT", -15, 26); frame.priority:SetWidth(105); frame.priority:SetJustifyH("RIGHT")
    frame.switchText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.switchText:SetPoint("BOTTOM", 0, 12); frame.switchText:SetWidth(200); frame.switchText:SetJustifyH("CENTER"); frame.switchText:SetWordWrap(false)

    frame:SetScript("OnShow", function(self)
        self.fadeElapsed = 0
        self:SetAlpha(0.7)
    end)
    frame:SetScript("OnHide", function(self)
        self.fadeElapsed = nil; self:SetAlpha(1)
        if self.isDragging then
            self:StopMovingOrSizing(); self.isDragging = nil
            DamageLifeTW.targetWindowSavePosition(self, index)
        end
    end)
    frame:SetScript("OnUpdate", function(self, elapsed)
        DamageLifeTW.targetWindowUpdateInput(self)
        if self.fadeElapsed then
            self.fadeElapsed = self.fadeElapsed + elapsed
            self:SetAlpha(0.7 + 0.3 * math.min(self.fadeElapsed / 0.16, 1))
            if self.fadeElapsed >= 0.16 then self.fadeElapsed = nil end
        end
        if not self.attentionUntil or self.attentionUntil <= 0 then return end
        if self.attentionUntil <= GetTime() then
            self.attentionUntil = 0
            self.attentionPhase = 0
            if self.attentionGlow then self.attentionGlow:SetAlpha(0) end
            if self.attentionFlash then self.attentionFlash:SetAlpha(0) end
            if self.attentionBar then self.attentionBar:SetAlpha(0) end
            if self.attentionText then self.attentionText:SetAlpha(0) end
            return
        end
        self.attentionPhase = (self.attentionPhase or 0) + (elapsed or 0) * 7.0
        local pulse = 0.50 + 0.50 * math.abs(math.sin(self.attentionPhase))
        if self.attentionGlow then self.attentionGlow:SetAlpha(0.06 + pulse * 0.10) end
        if self.attentionFlash then self.attentionFlash:SetAlpha(0.01 + pulse * 0.025) end
        if self.attentionBar then self.attentionBar:SetAlpha(0.80 + pulse * 0.20) end
        if self.attentionText then self.attentionText:SetAlpha(0.75 + pulse * 0.25) end
    end)

    frame:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" and not DamageLifeDB.targetWindowLocked then
            self.isDragging = true; self:StartMoving()
        end
    end)
    frame:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" and self.isDragging then
            self:StopMovingOrSizing(); self.isDragging = nil
            DamageLifeTW.targetWindowSavePosition(self, index)
        end
    end)
    frame:SetScript("OnEnter", function(self)
        if targetWindowPreview then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine("DamageLife — Окно цели #" .. index, 1, 0.82, 0.25)
            GameTooltip:AddLine("ЛКМ — перемещение", 0.82, 0.82, 0.82); GameTooltip:Show()
        end
    end)
    frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
    DamageLifeTW.targetWindowApplyPosition(frame, index)
    return frame
end

for i = 1, TARGET_WINDOW_MAX do targetWindows[i] = DamageLifeTW.targetWindowBuildCard(i); targetWindows[i]:Hide() end
local targetWindow = targetWindows[1]
_G.DamageLifeTargetWindow = targetWindow



local targetWindowPinned = {}
local targetWindowPinnedScores = {}

function DamageLifeTW.targetWindowClearCard(frame)
    if not frame then return end
    for _, rows in ipairs({frame.defRows, frame.burstRows, frame.healRows}) do
        for _, row in ipairs(rows) do
            row:Hide()
        end
    end
end

DamageLife.targetWindowShortName = function(name)
    if not name then return "" end
    local short = name
    short = short:gsub("Слово силы: Щит", "Щит")
    short = short:gsub("Слово силы", "Слово силы")
    short = short:gsub("Круг исцеления", "Круг исц.")
    short = short:gsub("Быстрое исцеление", "Быстрое исц.")
    short = short:gsub("Великое исцеление", "Великое исц.")
    short = short:gsub("Восстановление", "Восстановл.")
    short = short:gsub("Обновление", "Обновл.")
    short = short:gsub("Жизнецвет", "Жизнецвет")
    short = short:gsub("Буйный рост", "Буйный рост")
    short = short:gsub("Спокойствие", "Спокойствие")
    short = short:gsub("Цепное исцеление", "Цепное исц.")
    short = short:gsub("Волна исцеления", "Волна исц.")
    short = short:gsub("Великая волна исцеления", "Великая волна")


    local count = 0
    for _ in string.gmatch(short, "[%z\1-\127\194-\244][\128-\191]*") do
        count = count + 1
    end
    if count > 17 then
        local out, n = "", 0
        for ch in string.gmatch(short, "[%z\1-\127\194-\244][\128-\191]*") do
            n = n + 1
            if n > 15 then break end
            out = out .. ch
        end
        short = out .. "…"
    end
    return short
end


function DamageLifeTW.targetWindowSetRow(row, spellId, nameTable, iconTable, stateText, color, guid, state)
    row.spellId=spellId
    row.evidenceText,row.confidence=DamageLifeTW.targetWindowEvidence(guid,spellId,state)
    row.stateKind=state
    local spellName, _, spellIcon = GetSpellInfo(spellId)
    row.icon:SetTexture(iconTable[spellId] or spellIcon or "Interface\\Icons\\INV_Misc_QuestionMark")
    local abilityName = DamageLife.targetWindowShortName(nameTable[spellId] or spellName or ("Spell "..spellId))
    DamageLifeSetAbilityText(row.name, abilityName, row.maxNameWidth or 120)
    row.state:SetText(stateText or "")
    if state=="ACTIVE" then
        local seconds=DamageLifeTW.targetWindowAuraRemaining(guid,spellId)
        if seconds then row.state:SetText(DamageLifeCombatReview and DamageLifeCombatReview:DurationText(seconds) or math.ceil(seconds).."с") end
    elseif row.confidence=="UNKNOWN" then row.state:SetText("—")
    elseif row.confidence=="ESTIMATE" and stateText=="~ГОТ." then row.state:SetText("") end
    row.state:SetFont("Interface\\AddOns\\DamageLife\\Fonts\\Montserrat-Regular.ttf",14,"OUTLINE")
    row.state:SetShadowColor(0,0,0,1);row.state:SetShadowOffset(1,-1)
    if row.confidence=="ESTIMATE" then color={1,0.94,0.78} end
    row.state:SetTextColor(color[1],color[2],color[3],1)
    row.icon:SetAlpha(row.confidence=="UNKNOWN" and 0.78 or 1)
    row.name:SetTextColor(state=="ACTIVE" and 1 or 0.75,state=="ACTIVE" and 0.85 or 0.75,state=="ACTIVE" and 0.35 or 0.75)
    if not row.highlight then
        row.highlight=row:CreateTexture(nil,"BACKGROUND");row.highlight:SetAllPoints(row)
        row.highlight:SetTexture("Interface\\Buttons\\WHITE8X8")
    end
    row.highlight:SetVertexColor(1,0.48,0.12,state=="ACTIVE" and 0.10 or 0)
    row:SetBackdropBorderColor(state=="ACTIVE" and 1 or 0.28,state=="ACTIVE" and 0.48 or 0.30,state=="ACTIVE" and 0.12 or 0.33,state=="ACTIVE" and 0.9 or 0.3)

    row:Show()
end

function DamageLifeTW.targetWindowFindUnitByGUID(guid)
    if not guid then return nil end
    local groupUnit=DamageLifeCombatReview and DamageLifeCombatReview:FindUnit(guid)
    if groupUnit then return groupUnit end
    local cached = targetWindowUnitByGUID[guid]
    if cached and UnitExists(cached) and UnitGUID(cached) == guid then return cached end
    if UnitExists("target") and UnitGUID("target") == guid then return "target" end
    if UnitExists("focus") and UnitGUID("focus") == guid then return "focus" end
    if UnitExists("mouseover") and UnitGUID("mouseover") == guid then return "mouseover" end
    for i=1,5 do
        local unit="arena"..i
        if UnitExists(unit) and UnitGUID(unit)==guid then return unit end
    end
    for i=1,40 do
        local unit="nameplate"..i
        if UnitExists(unit) and UnitGUID(unit)==guid then return unit end
    end
    return nil
end

function DamageLifeTW.targetWindowCurrentTargetUnit()
    if UnitExists("target") and not UnitIsDeadOrGhost("target") then return "target" end
    return nil
end

function DamageLifeTW.targetWindowIsEnemyPlayer(unit)
    if not unit or not UnitExists(unit) then return false end
    if UnitIsDeadOrGhost(unit) then return false end
    if not UnitCanAttack("player", unit) then return false end



    if not UnitIsPlayer(unit) then return false end
    return true
end

function DamageLifeTW.targetWindowUnitCandidates()
    local scratch = targetWindowScratch
    local candidates = scratch.candidates
    local seen = scratch.candidateSeen
    wipe(candidates)
    wipe(seen)

    local unit, guid


    unit = "target"
    if DamageLifeTW.targetWindowIsEnemyPlayer(unit) then
        guid = UnitGUID(unit)
        if guid then
            seen[guid] = true
            candidates[#candidates + 1] = unit
        end
    end

    unit = "focus"
    if DamageLifeTW.targetWindowIsEnemyPlayer(unit) then
        guid = UnitGUID(unit)
        if guid and not seen[guid] then
            seen[guid] = true
            candidates[#candidates + 1] = unit
        end
    end

    unit = "mouseover"
    if DamageLifeTW.targetWindowIsEnemyPlayer(unit) then
        guid = UnitGUID(unit)
        if guid and not seen[guid] then
            seen[guid] = true
            candidates[#candidates + 1] = unit
        end
    end

    local i
    for i = 1, 5 do
        unit = "arena" .. i
        if DamageLifeTW.targetWindowIsEnemyPlayer(unit) then
            guid = UnitGUID(unit)
            if guid and not seen[guid] then
                seen[guid] = true
                candidates[#candidates + 1] = unit
            end
        end
    end

    for i = 1, 40 do
        unit = "nameplate" .. i
        if DamageLifeTW.targetWindowIsEnemyPlayer(unit) then
            guid = UnitGUID(unit)
            if guid and not seen[guid] then
                seen[guid] = true
                candidates[#candidates + 1] = unit
            end
        end
    end

    if DamageLifeCombatReview then
        DamageLifeCombatReview:GroupTargets(function(candidate)
            if DamageLifeTW.targetWindowIsEnemyPlayer(candidate) then
                local id=UnitGUID(candidate)
                if id and not seen[id] and #candidates<12 then seen[id]=true;candidates[#candidates+1]=candidate end
            end
        end)
    end
    return candidates
end

function DamageLifeTW.targetWindowIsValidExtraUnit(unit)
    return DamageLifeTW.targetWindowIsEnemyPlayer(unit)
end

function DamageLifeTW.targetWindowScore(unit,guid,roleData,pct,ready,active,burstReady,burstActive,unknown,known)
    local spec = roleData and roleData.specKey
    local healingThreat = roleData and roleData.role == "HEALER"
    local executeActive = false
    local executeList = roleData and roleData.execute or {}


    if #executeList > 0 and pct <= ((spec == "AFFLICTION") and 25 or 20) then
        executeActive = true
    end
    if DamageLifeTargetEvaluator and DamageLifeTargetEvaluator.Evaluate then
        local score = DamageLifeTargetEvaluator:Evaluate({
            hpPercent=pct, role=roleData and roleData.role or "DAMAGER", spec=spec,
            defReady=ready, defActive=active, defUnknown=unknown or 0, defKnown=known, burstReady=burstReady, burstActive=burstActive,
            executeActive=executeActive, healingThreat=healingThreat
        })
        return score
    end
    local score=0
    if pct<=20 then score=score+55 elseif pct<=30 then score=score+45 elseif pct<=40 then score=score+35 elseif pct<=50 then score=score+25 elseif pct<=70 then score=score+12 end
    if healingThreat then score=score+28 end
    if known and (unknown or 0)==0 and active==0 then if ready==0 then score=score+24 elseif ready<=1 then score=score+12 end end
    if active>0 then score=score-12 end
    if burstActive>0 then score=score+8 elseif burstReady>0 then score=score+4 end
    return score
end
function DamageLifeTW.targetWindowCanUseSwitch()
    if UnitIsDeadOrGhost("player") or (DamageLifeCombatReview and not DamageLifeCombatReview:CanAdvise()) then return false end
    local unit = "target"
    if not UnitExists(unit) or UnitIsDeadOrGhost(unit) then return false end
    if not UnitIsPlayer(unit) then return false end
    if not UnitCanAttack("player", unit) then return false end
    if not UnitAffectingCombat("player") then return false end


    return true
end

function DamageLifeTW.targetWindowSwitchReason(best,scored)
    local reasons={}
    if best.role=="HEALER" then reasons[#reasons+1]="Хилер" end
    if (best.burstActive or 0)>0 then reasons[#reasons+1]="У цели активен бурст" end
    if best.hpPercent and best.hpPercent<=50 then reasons[#reasons+1]=tostring(best.hpPercent).."% HP" end
    for _,candidate in ipairs(scored or {}) do
        if candidate.current and candidate.immune then reasons[#reasons+1]="На текущей цели неуязвимость — временно переключитесь";break
        elseif candidate.current and (candidate.active or 0)>0 then reasons[#reasons+1]="У текущей цели активна защита";break end
    end
    if #reasons==0 then reasons[1]="Выше приоритет по наблюдаемым данным" end
    return table.concat(reasons," / ")
end

function DamageLifeTW.targetWindowResolveSwitchFocus(scored, now)
    if not DamageLifeTargetEvaluator then return nil end
    if not DamageLifeTW.targetWindowCanUseSwitch() then
        DamageLifeTargetEvaluator:ResetSwitch()
        targetSwitchFocus.guid = nil
        switchOverlay:Hide();switchOverlay.expires=0
        return nil
    end
    local best = DamageLifeTargetEvaluator:ResolveSwitch(scored, UnitGUID("target"), now or GetTime(), DamageLifeDB.switchSettings)
    if DamageLifeCombatReview then
        local state=DamageLifeTargetEvaluator.switchState or {}
        DamageLifeCombatReview:Record(best and "Совет" or targetSwitchFocus.guid and "Совет снят" or "Пропуск",state.reason,best and best.name)
    end
    if not best then
        targetSwitchFocus.guid=nil
        if DamageLifeDB.switchOverlayLocked~=false then switchOverlay:Hide();switchOverlay.expires=0 end
        return nil
    end
    local changed = best.guid ~= targetSwitchFocus.guid
    targetSwitchFocus.guid, targetSwitchFocus.name = best.guid, best.name
    targetSwitchFocus.classToken, targetSwitchFocus.score = best.classToken, best.score
    targetSwitchFocus.expiresAt = (now or GetTime()) + 1.5
    local cfg = DamageLifeDB.targetNotifications or {}
    if cfg.enabled ~= false and cfg.priority ~= false then
        local reason=DamageLifeTW.targetWindowSwitchReason(best,scored)
        targetSwitchOverlayShow(best.name, best.classToken, reason)
        if changed then
        targetNotificationPlaySound("SWITCH",{guid=best.guid})
        end
    end
    return best
end

function DamageLifeTW.targetWindowGetSwitchFocus()
    if not DamageLifeTW.targetWindowCanUseSwitch() then return nil end
    if not targetSwitchFocus.guid then return nil end
    if GetTime() >= (targetSwitchFocus.expiresAt or 0) then return nil end
    return targetSwitchFocus
end

function DamageLifeTW.targetWindowGetScoredCandidates()
    local units = DamageLifeTW.targetWindowUnitCandidates()
    local scratch = targetWindowScratch
    local scored = scratch.scored
    wipe(scored)
    local currentGUID = UnitGUID("target")
    wipe(targetWindowUnitByGUID)

    for _, unit in ipairs(units) do
        local guid = UnitGUID(unit)
        local _, classToken = UnitClass(unit)
        if guid and classToken and UnitIsPlayer(unit) and UnitCanAttack("player", unit) and not UnitIsDeadOrGhost(unit) then
            targetWindowUnitByGUID[guid] = unit
            DamageLifeTW.targetWindowQueueInspect(unit, guid, classToken)

            local hp, maxHp = UnitHealth(unit) or 0, UnitHealthMax(unit) or 0
            local pct = maxHp > 0 and math.floor(hp / maxHp * 100 + 0.5) or 100
            local spec = DamageLifeTW.targetWindowDetectSpec(unit, guid, classToken)
            local roleData = DamageLifeTW.targetWindowRoleData(classToken, spec)




            local ready, active, burstReady, burstActive, unknown = 0, 0, 0, 0, 0
            local defs, bursts = DamageLifeTW.targetWindowGetPriorityLists(classToken, roleData)
            DamageLifeTW.targetWindowRefreshAuraCache(unit, guid, false)
            for _, id in ipairs(defs) do
                local _, _, state = DamageLifeTW.targetWindowGetDefensiveState(unit, guid, id)
                if state == "ACTIVE" then
                    if not DamageLifeCombatReview or DamageLifeCombatReview:DefensePriority(id,DamageLifeTW.targetWindowAuraRemaining(guid,id))>0 then active=active+1 end
                elseif state == "READY" then ready=ready+1 elseif state == "UNKNOWN" then unknown=unknown+1 end
            end
            for _, id in ipairs(bursts) do
                local _, _, state = DamageLifeTW.targetWindowGetBurstState(unit, guid, id)
                if state == "ACTIVE" then burstActive=burstActive+1 elseif state == "READY" then burstReady=burstReady+1 end
            end
            local defenseText,_,_,immune
            if DamageLifeCombatReview then defenseText,_,_,immune=DamageLifeCombatReview:MainDefense(unit) end
            local score = DamageLifeTW.targetWindowScore(unit, guid, roleData, pct, ready, active, burstReady, burstActive, unknown, #defs > 0)
            if immune then score=score-120 end
            local unitName = UnitName(unit) or "цель"
            scored[#scored + 1] = {
                unit = unit,
                guid = guid,
                name = unitName,
                classToken = classToken,
                score = score,
                reachable = DamageLifeCombatAdvisor and DamageLifeCombatAdvisor:AttackRange(unit),
                current = (guid == currentGUID), immune=immune, defenseText=defenseText, active=active, unknown=unknown, hpPercent=pct, role=roleData and roleData.role, burstActive=burstActive,
            }
        end
    end
    table.sort(scored, function(a,b)
        if a.score == b.score then return a.guid < b.guid end
        return a.score > b.score
    end)


    DamageLifeTW.targetWindowResolveSwitchFocus(scored, GetTime())
    return scored
end

function DamageLifeTW.targetWindowClearPinnedSlot(index)
    targetWindowPinned[index]=nil
    targetWindowPinnedScores[index]=nil
end

function DamageLifeTW.targetWindowChooseInitialPinned(scored,count)
    local used={}
    local currentGUID=UnitGUID("target")
    if currentGUID then used[currentGUID]=true end
    for i=2,count do
        if not targetWindowPinned[i] then
            for _,entry in ipairs(scored) do
                if not used[entry.guid] then
                    targetWindowPinned[i]=entry.guid
                    targetWindowPinnedScores[i]=entry.score
                    used[entry.guid]=true
                    break
                end
            end
        end
    end
end

function DamageLifeTW.targetWindowRefreshPinned(scored,count)


    local scratch = targetWindowScratch
    local seenPinned=scratch.seenPinned
    wipe(seenPinned)
    for i=2,count do
        local guid=targetWindowPinned[i]
        if guid and seenPinned[guid] then
            DamageLifeTW.targetWindowClearPinnedSlot(i)
        elseif guid then
            seenPinned[guid]=true
        end
    end
    local byGUID=scratch.byGUID
    wipe(byGUID)
    for _,entry in ipairs(scored) do byGUID[entry.guid]=entry end
    local used=scratch.used
    wipe(used)
    local currentGUID=UnitGUID("target")
    if currentGUID then used[currentGUID]=true end
    for i=2,count do
        local guid=targetWindowPinned[i]
        local entry=guid and byGUID[guid]
        if entry then
            targetWindowPinnedScores[i]=entry.score
            used[guid]=true
        elseif guid then
            local unit=DamageLifeTW.targetWindowFindUnitByGUID(guid)
            if not DamageLifeTW.targetWindowIsValidExtraUnit(unit) then
                DamageLifeTW.targetWindowClearPinnedSlot(i)
            end
        end
    end

    for i=2,count do
        if not targetWindowPinned[i] then
            for _,entry in ipairs(scored) do
                if not used[entry.guid] and entry.guid~=currentGUID then
                    targetWindowPinned[i]=entry.guid
                    targetWindowPinnedScores[i]=entry.score
                    used[entry.guid]=true
                    break
                end
            end
        end
    end
end

function DamageLifeTW.targetWindowLayoutRows(frame,defs,bursts,healing,isHealer)



    local function hideUnused(rows, count)
        for i = 1, 10 do
            if i > count then rows[i]:Hide(); rows[i].spellId = nil end
        end
    end
    hideUnused(frame.defRows, #defs)
    hideUnused(frame.burstRows, #bursts)
    hideUnused(frame.healRows, #healing)

    local chipW, chipH = 195, 19
    local sectionTop = -85



    local defRowsNeeded = math.max(1, math.min(10, #defs))
    local burstRowsNeeded = math.max(1, math.min(10, #bursts))
    local mainRows = math.max(defRowsNeeded, burstRowsNeeded)

    local function placeMainRows(rows,count,x)
        for i=1,math.min(10,count) do
            local row=rows[i]
            row:ClearAllPoints(); row.icon:ClearAllPoints(); row.state:ClearAllPoints()
            if DamageLifeDB.targetWindowIconMode~=false then

                row:SetSize(48,38)
                row:SetPoint("TOPLEFT",x+((i-1)%4)*50,sectionTop-math.floor((i-1)/4)*40)
                row.icon:SetSize(32,32); row.icon:SetPoint("TOP",0,0)
                row.name:Hide()
                row.state:SetPoint("CENTER",row.icon,"CENTER",0,0); row.state:SetJustifyH("CENTER")
            else
                row:SetSize(chipW,17); row:SetPoint("TOPLEFT",x,sectionTop-(i-1)*17)
                row.icon:SetSize(16,16); row.icon:SetPoint("LEFT",0,0)
                row.name:Show(); row.name:SetWidth(125)
                row.state:SetPoint("RIGHT",0,0); row.state:SetJustifyH("RIGHT")
            end
            row.state:SetWidth(48)
        end
    end
    placeMainRows(frame.defRows,#defs,15)
    placeMainRows(frame.burstRows,#bursts,215)

    local healRowsNeeded = 0
    local contentDepth = 85 + (DamageLifeDB.targetWindowIconMode~=false and math.ceil(mainRows/4)*40 or mainRows*17)
    if isHealer and #healing > 0 then
        local count=math.min(10,#healing)
        healRowsNeeded=math.ceil(count/8)
        local healTop=-(contentDepth+8)
        frame.healTitle:ClearAllPoints()
        frame.healTitle:SetPoint("TOPLEFT",15,healTop)
        for i=1,count do
            local row=frame.healRows[i]
            row:ClearAllPoints(); row:SetSize(48,40)
            row:SetPoint("TOPLEFT",15+((i-1)%8)*50,healTop-14-math.floor((i-1)/8)*42)
            row.icon:ClearAllPoints(); row.icon:SetSize(32,32); row.icon:SetPoint("TOP",0,0)
            row.name:Hide()
            row.state:ClearAllPoints(); row.state:SetWidth(48); row.state:SetJustifyH("CENTER")
            row.state:SetPoint("CENTER",row.icon,"CENTER",0,0)
            row:EnableMouse(not InCombatLockdown())
        end
        contentDepth=contentDepth+22+healRowsNeeded*42
    end
    local cardHeight=math.max(156,contentDepth+48)

    frame:SetWidth(420)
    frame:SetHeight(cardHeight)
    frame.bar:SetWidth(405)

end

function DamageLifeTW.targetWindowUpdateCard(frame,index,unit,preview)
    if frame.isDragging then return end
    if not frame then return end
    if preview then
        frame.classIcon:Show();frame.roleIcon:Show();frame.spec:Show();frame.defTitle:Show();frame.burstTitle:Show()
        if frame.mainState then frame.mainState:Hide() end
        frame.attentionUntil=0
        frame:SetScale(DamageLifeDB.targetWindowScale or 0.90)
        for _,effect in ipairs({frame.attentionGlow,frame.attentionFlash,frame.attentionBar,frame.attentionText}) do effect:SetAlpha(0) end
        frame:SetSize(420,156)
        frame.unitGUID = nil
        frame.detectedSpec = nil
        frame.classIcon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
        frame.roleIcon:SetTexture("Interface\\Icons\\Spell_Holy_HolyNova")
        frame.role:SetText("ЦЕЛИТЕЛЬ")
        frame.name:SetText(index==1 and "МОЯ ЦЕЛЬ" or ("ЦЕЛЬ #" .. index))
        frame.hp:SetText("100%")
        frame.spec:SetText("SPEC PREVIEW")
        frame.bar:SetValue(100)
        frame.bar:SetStatusBarColor(0.2,0.8,0.35,1)
        DamageLifeTW.targetWindowClearCard(frame)
        local defs={642,498,1044,10278,6940,53601}
        local bursts={31884,31842,54428}
        local heals={48782,48785,48825,53563}
        DamageLifeTW.targetWindowLayoutRows(frame,defs,bursts,heals,true)
        frame.healTitle:Show();frame.burstTitle:SetText("УСИЛЕНИЕ / МАНА")
        frame.classIcon:SetTexture(targetWindowClassIcons.PALADIN)
        frame.spec:SetText("ПАЛАДИН • СВЕТ — пример")
        frame.bar:SetStatusBarColor(0.96,0.55,0.73,1)
        for group,ids in ipairs({defs,bursts,heals}) do
            local rows=({frame.defRows,frame.burstRows,frame.healRows})[group]
            for i,id in ipairs(ids) do
                local state=i==1 and "ACTIVE" or "UNKNOWN"
                DamageLifeTW.targetWindowSetRow(rows[i],id,{}, {},i==1 and "АКТ." or i==2 and "~42с" or "—",i==1 and {1,0.48,0.12} or {0.65,0.67,0.7},nil,state)
                rows[i].evidenceText="Демонстрационные данные. Это не наблюдение за игроком."
            end
        end
        frame.summary:SetText("АКТ. — эффект; ~ — оценка; — нет наблюдений")
        frame.status:SetText("ПРЕДПРОСМОТР")
        frame.priority:SetText("")
        frame.switchText:SetText("")
        frame:Show()
        return
    end

    if not unit or not UnitExists(unit) or UnitIsDeadOrGhost(unit) then
        frame.unitGUID = nil
        if frame.attentionGlow then frame.attentionGlow:Hide() end
        if frame.attentionText then frame.attentionText:Hide() end
        frame:Hide()
        return
    end

    local guid=UnitGUID(unit)
    local previousGUID,previousSpec=frame.unitGUID,frame.detectedSpec
    if previousGUID~=guid then
        frame.attentionUntil=0
        frame:SetScale(DamageLifeDB.targetWindowScale or 0.90)
        for _,effect in ipairs({frame.attentionGlow,frame.attentionFlash,frame.attentionBar,frame.attentionText}) do effect:SetAlpha(0) end
    end
    frame.unitGUID = guid
    local name=UnitName(unit) or "Unknown"
    local _,classToken=UnitClass(unit)
    local hp,maxHp=UnitHealth(unit) or 0,UnitHealthMax(unit) or 0
    local pct=maxHp>0 and math.floor(hp/maxHp*100+0.5) or 0
    local spec=DamageLifeTW.targetWindowDetectSpec(unit,guid,classToken)
    local roleData=DamageLifeTW.targetWindowRoleData(classToken,spec) or {role="UNKNOWN",label="SPEC UNKNOWN",specKey=nil,defensives={},burst={},control={},execute={}}
    frame.detectedSpec=spec
    local role=roleData.role or "DAMAGER"
    local label=roleData.label or spec or "UNKNOWN"

    local roleText,roleIcon
    if role=="HEALER" then
        roleText="ЦЕЛИТЕЛЬ"
        roleIcon="Interface\\Icons\\Spell_Holy_HolyNova"
    elseif role=="RANGED" or role=="RANGE_DAMAGER" then
        roleText="ДАЛЬНИЙ БОЙ"
        roleIcon="Interface\\Icons\\Ability_Mage_FrostBolt"
    elseif role=="UNKNOWN" then
        roleText="РОЛЬ НЕИЗВЕСТНА"
        roleIcon="Interface\\Icons\\INV_Misc_QuestionMark"
    else
        roleText="БЛИЖНИЙ БОЙ"
        roleIcon="Interface\\Icons\\Ability_Warrior_BattleShout"
    end

    frame.roleIcon:SetTexture(roleIcon)
    frame.role:SetText(roleText)
    frame.name:SetText(name)
    frame.hp:SetText(pct.."%")
    frame.priority:SetText("")
    local specReason,specSource=DamageLifeTW.targetWindowSpecEvidence(guid)
    frame.spec:SetText(spec and ((specSource=="OBSERVED" and "~ " or "")..(DamageLifeCombatReview and DamageLifeCombatReview:SpecName(spec) or label)) or "Специализация неизвестна")
    frame.specReason=specReason
    frame.bar:SetMinMaxValues(0,100)
    frame.bar:SetValue(math.max(0,math.min(100,pct)))

    local r,g,b=0.25,0.8,0.35
    if pct<=20 then r,g,b=0.95,0.18,0.12
    elseif pct<=40 then r,g,b=0.95,0.55,0.12
    elseif role=="HEALER" then r,g,b=0.3,0.65,1 end
    frame.bar:SetStatusBarColor(r,g,b,1)

    if RAID_CLASS_COLORS and classToken and RAID_CLASS_COLORS[classToken] then
        local c=RAID_CLASS_COLORS[classToken]
        frame.name:SetTextColor(c.r,c.g,c.b,1)
    else
        frame.name:SetTextColor(1,1,1,1)
    end

    frame.classIcon:SetTexture(targetWindowClassIcons[classToken] or "Interface\\Icons\\INV_Misc_QuestionMark")


    DamageLifeTW.targetWindowRefreshAuraCache(unit, guid, false)

    local defs,bursts,healing=DamageLifeTW.targetWindowGetAssignedLists(classToken, roleData)
    local isHealer = roleData and roleData.role == "HEALER" and roleData.specKey ~= nil
    if not isHealer then healing = {} end

    if isHealer then
        frame.healTitle:Show()
        frame.burstTitle:SetText("УСИЛЕНИЕ / МАНА")
    else
        frame.healTitle:Hide()
        frame.burstTitle:SetText("УСИЛЕНИЯ")
    end

    DamageLifeTW.targetWindowLayoutRows(frame,defs,bursts,healing,isHealer)




    frame.summary:ClearAllPoints()
    frame.summary:SetPoint("BOTTOMLEFT", 15, 29)
    frame.summary:SetWidth(275)
    frame.summary:SetWordWrap(false)
    frame.summary:SetJustifyH("LEFT")

    frame.priority:ClearAllPoints()
    frame.priority:SetPoint("BOTTOMRIGHT", -15, 29)
    frame.priority:SetWidth(105)
    frame.priority:SetWordWrap(false)
    frame.priority:SetJustifyH("RIGHT")

    frame.status:ClearAllPoints()
    frame.status:SetPoint("BOTTOMLEFT", 15, 12)
    frame.status:SetWidth(390)
    frame.status:SetWordWrap(false)
    frame.status:SetJustifyH("LEFT")

    frame.switchText:ClearAllPoints()
    frame.switchText:SetPoint("BOTTOM", 0, 12)
    frame.switchText:SetWidth(230)
    frame.switchText:SetText("")

    local ready,active,unknown,importantActive=0,0,0,0
    for i=1,math.min(10,#defs) do
        local spellId=defs[i]
        local stateText,color,state=DamageLifeTW.targetWindowGetDefensiveState(unit,guid,spellId)
        if state=="READY" then ready=ready+1
        elseif state=="ACTIVE" then active=active+1 elseif state=="UNKNOWN" then unknown=unknown+1 end
        if state=="ACTIVE" and (not DamageLifeCombatReview or DamageLifeCombatReview:DefensePriority(spellId,DamageLifeTW.targetWindowAuraRemaining(guid,spellId))>0) then importantActive=importantActive+1 end
        DamageLifeTW.targetWindowSetRow(frame.defRows[i],spellId,targetDefensiveNames,targetDefensiveIcons,stateText,color,guid,state)
    end

    local burstReady,burstActive=0,0
    for i=1,math.min(10,#bursts) do
        local spellId=bursts[i]
        local stateText,color,state=DamageLifeTW.targetWindowGetBurstState(unit,guid,spellId)
        if state=="READY" then burstReady=burstReady+1
        elseif state=="ACTIVE" then burstActive=burstActive+1 end
        DamageLifeTW.targetWindowSetRow(frame.burstRows[i],spellId,targetBurstNames,targetBurstIcons,stateText,color,guid,state)
    end

    local healReady,healActive=0,0
    for i=1,math.min(10,#healing) do
        local spellId=healing[i]
        local stateText,color,state=DamageLifeTW.targetWindowGetHealingState(unit,guid,spellId)
        if state=="READY" then healReady=healReady+1
        elseif state=="ACTIVE" then healActive=healActive+1 end
        DamageLifeTW.targetWindowSetRow(frame.healRows[i],spellId,targetHealingNames,targetHealingIcons,stateText,color,guid,state)
    end

    local nearest,nearestTime
    for _,group in ipairs({frame.defRows,frame.burstRows,frame.healRows}) do
        for _,row in ipairs(group) do
            if row:IsShown() and row.spellId and row.stateKind~="ACTIVE" then
                local remaining
                if row.stateKind=="CD" then
                    local _,_,_,seconds=DamageLifeTW.targetWindowOwnCooldownState(guid,row.spellId)
                    remaining=seconds
                elseif row.confidence=="ESTIMATE" then
                    remaining=DamageLifeTW.targetWindowGetCooldownRemaining(guid,row.spellId)
                end
                if remaining and remaining>0 and (not nearestTime or remaining<nearestTime) then nearest,nearestTime=row,remaining end
            end
        end
    end
    if nearest then
        nearest.highlight:SetVertexColor(0.2,0.6,1,0.16)
        nearest.state:SetText(">"..nearest.state:GetText())
        nearest.evidenceText=nearest.evidenceText.." Ближайшее восстановление по доступным данным среди показанных способностей."
    end

    local score=DamageLifeTW.targetWindowScore(unit,guid,roleData,pct,ready,active,burstReady,burstActive,unknown,#defs > 0)
    targetWindowSetThreatBadge(frame, score, pct)
    if previousGUID~=guid or previousSpec~=spec then targetNotificationState[guid]=nil end
    targetNotificationUpdate(guid, UnitName(unit) or "цель", classToken, ready, importantActive, pct, score, index == 1, unknown, #defs > 0)
    if isHealer then
        frame.summary:SetText("Защит активно: "..active.." / без наблюдений: "..unknown)
    else
        frame.summary:SetText("Защит активно: "..active.." / без наблюдений: "..unknown)
    end
    frame.priority:SetText("")

    frame.switchText:SetText("")

    if index==1 then
        frame.status:SetText("ТЕКУЩАЯ ЦЕЛЬ")
    else
        frame.status:SetText("ЗАКРЕПЛЁННАЯ ЦЕЛЬ")
    end

    if DamageLifeCombatReview then DamageLifeCombatReview:DecorateCard(frame,unit) end
    frame:Show()
    if spec and (previousGUID~=guid or previousSpec~=spec) and (frame.attentionUntil or 0)<=GetTime() then
        targetWindowAttention(guid,"SPEC_DETECTED")
    end
end

function DamageLifeTW.targetWindowSetCount(count)
    count=math.max(1,math.min(TARGET_WINDOW_MAX,math.floor(tonumber(count) or 1)))
    DamageLifeDB.targetWindowCount=count
    for i=count+1,TARGET_WINDOW_MAX do DamageLifeTW.targetWindowClearPinnedSlot(i); targetWindows[i]:Hide() end
    if count==1 then DamageLifeTW.targetWindowClearPinnedSlot(2) end
    for i=1,count do DamageLifeTW.targetWindowApplyPosition(targetWindows[i],i) end
    if targetWindowPreview then
        for i=1,count do DamageLifeTW.targetWindowUpdateCard(targetWindows[i],i,nil,true) end
    end
end

function DamageLifeTW.targetWindowShowPreview()
    targetWindowPreview=true
    switchOverlayApplyPosition()
    switchOverlayText:SetText("|cffffd34eSWITCH => Priest (Test)|r")
    switchOverlayReason:SetText("|cffddd6c8Предпросмотр • для перемещения снимите закрепление SWITCH|r")
    switchOverlay.expires = 0
    switchOverlay:EnableMouse(DamageLifeDB.switchOverlayLocked == false)
    switchOverlay:Show()
    DamageLifeTW.targetWindowSetCount(DamageLifeDB.targetWindowCount or 1)
    for i=1,(DamageLifeDB.targetWindowCount or 1) do DamageLifeTW.targetWindowUpdateCard(targetWindows[i],i,nil,true) end
end

function DamageLifeTW.targetWindowHidePreview()
    targetWindowPreview=false
    switchOverlay:Hide()
    for i=1,TARGET_WINDOW_MAX do targetWindows[i]:Hide() end
end

function DamageLifeTW.targetWindowResetPositions()
    DamageLifeDB.targetWindowPositions={}
    for i=1,TARGET_WINDOW_MAX do DamageLifeTW.targetWindowApplyPosition(targetWindows[i],i) end
    DamageLifeDB.switchOverlayPoint = "TOP"
    DamageLifeDB.switchOverlayRelativePoint = "TOP"
    DamageLifeDB.switchOverlayX = 0
    DamageLifeDB.switchOverlayY = -185
    switchOverlayApplyPosition()
end

DamageLifeTW.targetWindowUpdate = function(forceCandidateRefresh)
    if targetWindowPreview then
        for i=1,(DamageLifeDB.targetWindowCount or 1) do DamageLifeTW.targetWindowUpdateCard(targetWindows[i],i,nil,true) end
        return
    end
    if not DamageLifeDB or not DamageLifeDB.enabled or DamageLifeDB.targetAnalysisEnabled==false or UnitIsDeadOrGhost("player") or (DamageLifeCombatReview and not DamageLifeCombatReview:CanAdvise()) then
        for i=1,TARGET_WINDOW_MAX do targetWindows[i]:Hide() end
        switchOverlay:Hide(); targetEventOverlay:Hide(); targetSwitchFocus.guid=nil
        if DamageLifeTargetEvaluator then DamageLifeTargetEvaluator:ResetSwitch() end
        if DamageLifeCombatReview then DamageLifeCombatReview:Record("Пауза","Игрок недоступен, матч завершён или анализ выключен") end
        return
    end

    if DamageLifeCombatReview and DamageLifeCombatReview:Config().manual then
        if forceCandidateRefresh or targetWindowCandidateElapsed>=TARGET_WINDOW_CANDIDATE_INTERVAL then
            targetWindowCandidateElapsed=0;DamageLifeTW.targetWindowGetScoredCandidates()
        end
        DamageLifeCombatReview:UpdateManual(targetWindows);return
    end
    local count=DamageLifeDB.targetWindowCount or 1
    local currentUnit=DamageLifeTW.targetWindowCurrentTargetUnit()
    local currentGUID=currentUnit and UnitGUID(currentUnit)


    if count>=1 and currentUnit then
        DamageLifeTW.targetWindowUpdateCard(targetWindows[1],1,currentUnit,false)
    elseif count>=1 then
        targetWindows[1]:Hide()
    end



    if DamageLifeTW.targetWindowCanUseSwitch() or count > 1 then
    if forceCandidateRefresh or targetWindowCandidateElapsed >= TARGET_WINDOW_CANDIDATE_INTERVAL then
        targetWindowCandidateElapsed = 0
        local scored=DamageLifeTW.targetWindowGetScoredCandidates()
        DamageLifeTW.targetWindowChooseInitialPinned(scored,count)
        DamageLifeTW.targetWindowRefreshPinned(scored,count)
    end

    else
        if DamageLifeTargetEvaluator then DamageLifeTargetEvaluator:ResetSwitch() end
        targetSwitchFocus.guid = nil
        switchOverlay:Hide();switchOverlay.expires=0
    end




    if forceCandidateRefresh or targetWindowExtraElapsed >= TARGET_WINDOW_EXTRA_INTERVAL then
        targetWindowExtraElapsed = 0
        for i=2,count do
            local guid=targetWindowPinned[i]
            local unit=DamageLifeTW.targetWindowFindUnitByGUID(guid)
            if unit and DamageLifeTW.targetWindowIsValidExtraUnit(unit) and guid~=currentGUID then
                DamageLifeTW.targetWindowUpdateCard(targetWindows[i],i,unit,false)
            else
                targetWindows[i].unitGUID = nil
                if targetWindows[i].attentionGlow then targetWindows[i].attentionGlow:Hide() end
                if targetWindows[i].attentionText then targetWindows[i].attentionText:Hide() end
                targetWindows[i]:Hide()
                if guid and guid==currentGUID then DamageLifeTW.targetWindowClearPinnedSlot(i) end
            end
        end
    end
    for i=count+1,TARGET_WINDOW_MAX do targetWindows[i]:Hide() end
end

DamageLifeTargetWindowManager = DamageLifeTargetWindowManager or {}
function DamageLifeTargetWindowManager:SetCount(count) DamageLifeTW.targetWindowSetCount(count); DamageLifeTW.targetWindowUpdate() end
function DamageLifeTargetWindowManager:ShowPreview() DamageLifeTW.targetWindowShowPreview() end
function DamageLifeTargetWindowManager:HidePreview() DamageLifeTW.targetWindowHidePreview() end
function DamageLifeTargetWindowManager:ResetPositions() DamageLifeTW.targetWindowResetPositions() end
function DamageLifeTargetWindowManager:Refresh() DamageLifeTW.targetWindowUpdate() end
function DamageLifeTargetWindowManager:IsPreview() return targetWindowPreview end
function DamageLifeTargetWindowManager:SetLayout(locked, scale)
    if locked ~= nil then DamageLifeDB.targetWindowLocked = locked and true or false end
    if scale then DamageLifeDB.targetWindowScale = math.max(0.6, math.min(1.5, tonumber(scale) or 0.9)) end
    for i=1,TARGET_WINDOW_MAX do
        targetWindows[i]:StopMovingOrSizing()
        DamageLifeTW.targetWindowApplyPosition(targetWindows[i], i)
    end
end

function DamageLifeTW.targetWindowCleanupRuntimeCache(force)
    local now = GetTime()



    for guid, cache in pairs(targetAuraCache) do
        if force or not cache or not cache.time or (now - cache.time) > TARGET_AURA_CACHE_MAX_AGE then
            targetAuraCache[guid] = nil
        end
    end



    for guid, spells in pairs(targetObservedSpells) do
        local empty = true
        for spellId, timestamp in pairs(spells) do
            if not timestamp or (now - timestamp) > TARGET_OBSERVED_SPELL_MAX_AGE then
                spells[spellId] = nil
                if targetObservedSpellNames[guid] then targetObservedSpellNames[guid][spellId] = nil end
            else
                empty = false
            end
        end
        if empty then
            targetObservedSpells[guid] = nil
            targetObservedSpellNames[guid] = nil
        end
    end



    for guid, spells in pairs(targetDefenseHistory) do
        local empty = true
        for spellId, timestamp in pairs(spells) do
            if not timestamp or (now - timestamp) > TARGET_DEFENSE_HISTORY_MAX_AGE then
                spells[spellId] = nil
            else
                empty = false
            end
        end
        if empty then targetDefenseHistory[guid] = nil end
    end

    for guid, time in pairs(targetCooldownResetAt) do
        if now-time>600 then targetCooldownResetAt[guid]=nil end
    end
    for guid, spells in pairs(targetCooldownHistory) do
        local empty = true
        for spellId, record in pairs(spells) do
            local timestamp = record and record.time
            local cd = targetSpellCooldowns[spellId] or 0
            if not timestamp or (now - timestamp) > math.max(TARGET_DEFENSE_HISTORY_MAX_AGE, cd + 30) then
                spells[spellId] = nil
            else
                empty = false
            end
        end
        if empty then targetCooldownHistory[guid] = nil end
    end

    for guid, data in pairs(targetInspectedSpecs) do
        if not data or not data.time or (now - data.time) > TARGET_INSPECTED_SPEC_MAX_AGE then
            targetInspectedSpecs[guid] = nil
        end
    end

    for guid, timestamp in pairs(targetSpecEvidenceNext) do
        if not timestamp or timestamp < now - 30 then targetSpecEvidenceNext[guid] = nil end
    end
end

local targetFriendlyInspectElapsed = 5.0
function DamageLifeTW.targetWindowQueueFriendlyInspects()
    if not UnitIsPlayer or not NotifyInspect then return end



    local units = {"focus","mouseover"}
    for i=1,4 do units[#units+1]="party"..i end
    for i=1,40 do units[#units+1]="raid"..i end
    local queued = 0
    for _,unit in ipairs(units) do
        if queued >= 4 then break end
        if UnitExists(unit) and UnitIsPlayer(unit) and not UnitIsUnit(unit,"player") then
            local guid=UnitGUID(unit)
            local _,classToken=UnitClass(unit)
            if guid and classToken and not targetInspectedSpecs[guid] and not targetInspectQueued[guid] and not targetInspectPending[guid] then
                DamageLifeTW.targetWindowQueueInspect(unit,guid,classToken,30)
                queued = queued + 1
            end
        end
    end
end

function DamageLifeTW.targetWindowTick(elapsed)
    elapsed = elapsed or 0
    targetWindowElapsed = targetWindowElapsed + elapsed
    targetWindowCandidateElapsed = targetWindowCandidateElapsed + elapsed
    targetWindowExtraElapsed = targetWindowExtraElapsed + elapsed
    targetWindowRuntimeCleanupElapsed = targetWindowRuntimeCleanupElapsed + elapsed
    targetFriendlyInspectElapsed = targetFriendlyInspectElapsed + elapsed
    if targetFriendlyInspectElapsed >= 5.0 then
        targetFriendlyInspectElapsed = 0
        DamageLifeTW.targetWindowQueueFriendlyInspects()
    end
    if targetWindowRuntimeCleanupElapsed >= TARGET_RUNTIME_CLEANUP_INTERVAL then
        targetWindowRuntimeCleanupElapsed = 0
        DamageLifeTW.targetWindowCleanupRuntimeCache(false)
    end
    if targetWindowElapsed < 0.25 then return end
    targetWindowElapsed = 0
    DamageLifeTW.targetWindowUpdate(false)
end

DamageLifeTW.targetWindowSetCount(DamageLifeDB.targetWindowCount or 1)


local function setRewardPortrait()
    widget.characterModel:Hide(); widget.icon:Hide(); widget.faceIconFrame:Hide()
    widget.portraitDisc:Hide(); widget.rewardFront:Hide()
    for _, texture in ipairs(widget.portraitSlices) do texture:Hide() end
    if widget.mode ~= "dps" then
        widget.categoryIcon:SetTexture("Interface\\AddOns\\DamageLife\\Textures\\CombatCritical.tga")
    end
    widget.categoryIcon:SetVertexColor(1, 1, 1, 1)
    widget.categoryIcon:Show(); widget.categoryIconFrame:Show()
end

showWidget = function(text, state)
    if not DamageLifeDB.screenEnabled then return end
    if DamageLifeCombatReview then DamageLifeCombatReview:RestorePosition(widget) end
    setupWidget(); widget.editMode = false; widget.mode = "save"
    if DamageLifeCombatReview and DamageLifeCombatReview:Place(widget)==false then widget:Hide();return end
    local classToken = state.classToken
    if state.unit and UnitExists(state.unit) then local _, unitClassToken = UnitClass(state.unit); classToken = unitClassToken or classToken end
    widget.title:SetText("|cffffd34e" .. text .. "|r")
    widget.name:SetText("|cffffd67a" .. (state.name or UNKNOWN) .. "|r")
    widget.subtitle:SetText("|cffd8d2c4Боевой успех DamageLife|r")
    setRewardPortrait(state.unit)
    widget.duration = 4; widget.animationStart = GetTime(); widget.expires = GetTime() + widget.duration; widget.bar:SetValue(1); widget:SetAlpha(0); widget:Show()
end

local function randomEmote(targetName, spellName)
    local choices = {}
    for i, phrase in ipairs(DamageLifeDB.phrases) do if DamageLifeDB.phraseEnabled[i] and phrase ~= "" then choices[#choices + 1] = i end end
    if #choices == 0 then return nil end
    local pick = choices[math.random(#choices)]
    if #choices > 1 and pick == dlState.lastPhraseIndex then for _, i in ipairs(choices) do if i ~= dlState.lastPhraseIndex then pick = i; break end end end
    dlState.lastPhraseIndex = pick

    local phrase = string.gsub(DamageLifeDB.phrases[pick], "{target}", function() return targetName or "цель" end)
    return string.gsub(phrase, "{spell}", function() return spellName or "последнего удара" end)
end

local function canPublicEmote()
    if not instanceAllowed() then return false end
    if dlState.currentInstanceType == "none" then return DamageLifeDB.allowWorld ~= false end
    if not DamageLifeDB.groupEmotesOnly then return true end
    return GetNumRaidMembers() > 0 or GetNumPartyMembers() > 0 or dlState.currentInstanceType == "pvp" or dlState.currentInstanceType == "arena"
end

local function canPublicAnnouncement(channel)
    if not instanceAllowed() then return false end
    if channel == "YELL" then return true end
    return canPublicEmote()
end

local function playVoice(key)
    if not DamageLifeAbilitySounds then return false end
    local aliases = {
        RESCUE = "CRITICAL",
        ALLY_DIED = "CONTROL",
    }
    local event = aliases[key] or key

    return DamageLifeAbilitySounds:PlayNotification(event)
end

local function recordSave(state)
    local s = DamageLifeDB.stats
    statIncrement(s, "totalSaves"); statIncrement(sessionStats, "saves"); statIncrement(combatStats, "saves")
    if dlState.currentInstanceType == "pvp" or dlState.currentInstanceType == "arena" then statIncrement(battlegroundStats, "saves") end
    statIncrement(s.byTarget, state.name); statIncrement(s.byClass, state.className)
    if state.lastOwnSpell then statIncrement(s.bySpell, state.lastOwnSpell) end
    statIncrement(s, "effectiveHealing", state.ownHealing); statIncrement(s, "prevented", state.prevented)
    if state.lethalPrevented then statIncrement(s, "lethalPreventions") end
    statIncrement(sessionStats, "healing", state.ownHealing); statIncrement(sessionStats, "prevented", state.prevented)
    DamageLifeDB.totalSaves = s.totalSaves
    if OraculStatisticsEngine then OraculStatisticsEngine:RecordRescue(state) end
end

local function announceSave(state, isTest)
    local now = GetTime()
    local previousTargetAnnouncement = dlState.lastTargetAnnouncement[state.guid]
    local suppressed = not isTest and previousTargetAnnouncement and now - previousTargetAnnouncement < DamageLifeDB.targetCooldown
    if now - dlState.lastSaveAt > DamageLifeDB.streakWindow then dlState.streak = 0 end
    dlState.streak, dlState.lastSaveAt = dlState.streak + 1, now
    if not isTest then
        recordSave(state)
        if dlState.currentInstanceType == "pvp" or dlState.currentInstanceType == "arena" then
            refreshBattlegroundCounter()
            DamageLifeDB.bgSaveCount = (tonumber(DamageLifeDB.bgSaveCount) or 0) + 1
        end
        if dlState.streak > DamageLifeDB.stats.bestStreak then DamageLifeDB.stats.bestStreak = dlState.streak end
        DamageLifeDB.bestStreak = DamageLifeDB.stats.bestStreak
        refreshStatsUI()
    end
    local tier = math.min(dlState.streak, #DamageLifeDB.streakNames)
    local text = DamageLifeDB.streakNames[tier] or ("DAMAGE x" .. dlState.streak .. "!")
    if dlState.streak > #DamageLifeDB.streakNames then text = "DAMAGE x" .. dlState.streak .. "!" end
    if not suppressed then showWidget(text, state) end
    if not suppressed and DamageLifeDB.localChatEnabled then chat(text .. " |cffffffff" .. state.name .. "|r" .. (isTest and " |cffaaaaaa(тест)|r" or " (всего: " .. DamageLifeDB.stats.totalSaves .. ")")) end



    if not isTest and not suppressed then dlState.lastTargetAnnouncement[state.guid] = now end
    state.active, state.pending, state.crisisVisible, state.crisisResolvedAt = false, false, false, now
end

local function qualifies(state, percent)
    local required = math.max(0, state.maxHealth * DamageLifeDB.safePercent / 100 - state.startHealth)
    if percent < DamageLifeDB.safePercent / 100 then return false end


    return state.ownHealing + state.prevented >= required
end

local function updateUnit(unit)
    local guid = UnitGUID(unit); if not guid then return end
    local groupUnit = dlState.unitsByGUID[guid]
    local state = dlState.tracked[guid]
    if not groupUnit then
        if state then state.active, state.pending, state.crisisVisible = false, false, false end
        return
    end
    unit = groupUnit
    if not unitAllowed(unit) then
        if state then
            state.active, state.pending, state.crisisVisible = false, false, false


            state.armed = true
        end
        return
    end
    local current, maximum, percent = healthData(unit)
    if not current then return end


    if state and not state.armed and not state.active and percent >= DamageLifeDB.safePercent / 100 then state.armed = true end
    if state and state.crisisVisible and not state.active and percent >= DamageLifeDB.safePercent / 100 then state.crisisVisible = false end
    if percent <= DamageLifeDB.lowPercent / 100 then
        if not state then dlState.tracked[guid] = { armed = true }; state = dlState.tracked[guid] end
        beginCrisis(guid, unit, current, maximum); state = dlState.tracked[guid]
    end
    if state and state.active then
        local now = GetTime()
        decayPressure(state, now)
        local activelyRescuing = (state.lastOwnContributionAt or 0) > 0 and now - state.lastOwnContributionAt <= 2
        if now - state.startedAt > DamageLifeDB.rescueWindow and not activelyRescuing then
            state.active, state.pending, state.crisisVisible = false, false, false
            state.lastOwnContributionAt = 0
        elseif qualifies(state, percent) then
            announceSave(state)
        elseif percent >= DamageLifeDB.safePercent / 100 and not state.reportedReject then
            state.reportedReject = true
            local required = math.max(0, state.maxHealth * DamageLifeDB.safePercent / 100 - state.startHealth)
            debugChat(state.name .. ": цель достигла порога, но ваш вклад " .. math.floor(state.ownHealing + state.prevented) .. " из необходимых " .. math.floor(required))
        end
    end
end

local function scanGroup()


    for _, unit in pairs(dlState.unitsByGUID) do updateUnit(unit) end
end

local function healEvent(sourceGUID, sourceFlags, destGUID, spellName, amount, overhealing)
    local state = dlState.tracked[destGUID]; if not state or (not state.active and not state.crisisVisible) then return end
    local effective = math.max(0, (amount or 0) - (overhealing or 0))
    if effective > 0 then state.lastHealerGUID = sourceGUID end
    local mine = sourceGUID == dlState.playerGUID
    if not mine and sourceFlags and COMBATLOG_OBJECT_AFFILIATION_MINE then
        mine = bit.band(sourceFlags, COMBATLOG_OBJECT_AFFILIATION_MINE) == COMBATLOG_OBJECT_AFFILIATION_MINE
    end
    if mine then
        local now = GetTime(); decayPressure(state, now)
        state.recentOwnHealing = (state.recentOwnHealing or 0) + effective
        if not state.active then return end
        state.ownHealing = state.ownHealing + effective; state.lastOwnSpell = spellName or UNKNOWN; state.lastOwnHealAt = GetTime()
        state.lastOwnContributionAt = now
        state.lastHealerGUID = dlState.playerGUID
        debugChat(state.name .. ": ваш эффективный хил " .. math.floor(state.ownHealing) .. ", общий хил " .. math.floor(state.totalHealing))
    elseif not state.active then return end
    state.totalHealing = state.totalHealing + effective
end

local function damageAmount(eventType, ...)
    local amount
    if eventType == "SWING_DAMAGE" then amount = select(9, ...)
    elseif eventType == "SPELL_DAMAGE" or eventType == "SPELL_PERIODIC_DAMAGE" or eventType == "RANGE_DAMAGE" then amount = select(12, ...) end
    if amount ~= nil then return tonumber(amount) or 0 end
    return 0
end

local function damageAbsorbed(eventType, ...)
    local absorbed
    if eventType == "SWING_DAMAGE" then absorbed = select(14, ...)
    elseif eventType == "SPELL_DAMAGE" or eventType == "SPELL_PERIODIC_DAMAGE" or eventType == "RANGE_DAMAGE" then absorbed = select(17, ...) end
    if absorbed ~= nil then return tonumber(absorbed) or 0 end
    return 0
end

local function missedAbsorb(eventType, ...)
    local missType, amount
    if eventType == "SWING_MISSED" then
        missType, amount = select(9, ...), select(10, ...)
    elseif eventType == "SPELL_MISSED" or eventType == "SPELL_PERIODIC_MISSED" or eventType == "RANGE_MISSED" then
        missType, amount = select(12, ...), select(13, ...)
    end
    if missType == "ABSORB" then return tonumber(amount) or 0 end
    return 0
end

local function recordOwnAbsorb(state, destGUID, amount)
    if amount <= 0 then return end
    local auras = dlState.ownAuras[destGUID]
    if not auras then return end
    local absorbName, absorbSpellId
    for spellId, spellName in pairs(auras) do
        if DamageLife_absorbSpells[spellId] then absorbName, absorbSpellId = spellName or UNKNOWN, spellId; break end
    end
    if not absorbName then return end
    local unit = dlState.unitsByGUID[destGUID]
    local targetName = (state and state.name) or (unit and UnitExists(unit) and UnitName(unit)) or UNKNOWN
    if OraculStatisticsEngine then OraculStatisticsEngine:RecordAbsorb(amount, targetName, absorbSpellId, absorbName) end
    if not state then return end
    local now = GetTime(); decayPressure(state, now)
    state.recentAbsorb = (state.recentAbsorb or 0) + amount
    if state.active then
        state.prevented = (state.prevented or 0) + amount
        state.lastOwnSpell = absorbName
        state.lastOwnContributionAt = now
        if unit and UnitExists(unit) and amount >= UnitHealth(unit) then state.lethalPrevented = true end
        debugChat(state.name .. ": ваш щит поглотил " .. math.floor(amount) .. ", общий вклад " .. math.floor((state.ownHealing or 0) + state.prevented))
    end
end

local function classBuffAllowed(classToken)
    local key = DamageLife_classSetting[classToken]; return key and DamageLifeDB[key]
end

local function defensiveSpellAllowed(spellId, classToken)
    if not classBuffAllowed(classToken) then return false end
    local setting = DamageLife_defensiveSpellSettings[spellId]
    return not setting or DamageLifeDB[setting]
end

local function chooseAbilityPhrase(definition, config)
    local choices = { 1 }
    for i = 2, 6 do
        if config.phraseEnabled[i] and config.phrases[i] and config.phrases[i] ~= "" then choices[#choices + 1] = i end
    end
    local selected = choices[math.random(#choices)]
    local previous = dlState.lastAbilityPhraseIndex[definition.key]
    if #choices > 1 and selected == previous then
        for _, index in ipairs(choices) do if index ~= previous then selected = index; break end end
    end
    dlState.lastAbilityPhraseIndex[definition.key] = selected
    local phrase = config.phrases[selected] or definition.DamageLife_defaults[1]
    if phrase == "" then phrase = definition.DamageLife_defaults[1] end
    return phrase
end

local function canWhisperTarget(destName, destGUID, destFlags)
    if not destName or destName == "" then return false end
    if destGUID == dlState.playerGUID then return false end




    if dlState.currentInstanceType == "pvp" or dlState.currentInstanceType == "arena" then
        local inParty = UnitInParty and UnitInParty(destName)
        local inRaid = UnitInRaid and UnitInRaid(destName)
        return inParty or inRaid or false
    end


    if destFlags and COMBATLOG_OBJECT_REACTION_FRIENDLY then
        return bit.band(destFlags, COMBATLOG_OBJECT_REACTION_FRIENDLY) == COMBATLOG_OBJECT_REACTION_FRIENDLY
    end
    return false
end

local function announceAbility(definition, spellId, spellName, destGUID, destName, destFlags)
    if not definition then return end
    if not definition.groupWide and (not destGUID or destGUID == dlState.playerGUID) then return end
    local targetKey = definition.groupWide and "GROUP" or destGUID
    local announcementKey = definition.key .. ":" .. tostring(targetKey)
    if dlState.recentAbilityAnnouncements[announcementKey] and GetTime() - dlState.recentAbilityAnnouncements[announcementKey] < 2 then return end
    dlState.recentAbilityAnnouncements[announcementKey] = GetTime()

    if DamageLifeAbilitySounds then DamageLifeAbilitySounds:Play(definition.key, "Class") end

    local config = DamageLifeDB.abilitySettings and DamageLifeDB.abilitySettings[definition.key]
    if not config then return end
    local spellLink = GetSpellLink(spellId) or spellName or UNKNOWN
    local targetName = definition.groupWide and "группа" or (destName or UNKNOWN)
    local stats = DamageLifeDB.stats
    statIncrement(stats, "buffCasts")
    statIncrement(stats.buffBySpell, spellName or UNKNOWN)
    statIncrement(stats.buffByTarget, targetName)
    if OraculStatisticsEngine then OraculStatisticsEngine:RecordAbility(definition, spellId, spellName, targetName) end
    if DamageLifeDB.localChatEnabled and not definition.whisperOnly then chat(spellLink .. " → |cffffffff" .. targetName .. "|r") end

    if not definition.groupWide and config.whisper and destName and destFlags and bit.band(destFlags, COMBATLOG_OBJECT_TYPE_PLAYER) == COMBATLOG_OBJECT_TYPE_PLAYER and canWhisperTarget(destName, destGUID, destFlags) then
        local whisperText
        if definition.whisperOnly then
            whisperText = chooseAbilityPhrase(definition, config)
            whisperText = string.gsub(whisperText, "{target}", targetName)
            whisperText = string.gsub(whisperText, "{spell}", spellLink)
        else
            whisperText = "На вас наложено: " .. spellLink .. "."
        end
        SendChatMessage(whisperText, "WHISPER", nil, destName)
    end
    local announcementChannel = definition.announcementChannel or "EMOTE"
    if not definition.whisperOnly and config.emote and canPublicAnnouncement(announcementChannel) then
        local phrase = chooseAbilityPhrase(definition, config)
        phrase = string.gsub(phrase, "{target}", targetName)
        phrase = string.gsub(phrase, "{spell}", spellLink)
        SendChatMessage(phrase, announcementChannel)
    end
end

local function announceNearbyAllyDeath(destGUID, destFlags)
    if DamageLifeDB.voiceAllyDeathEnabled == false or not destGUID or destGUID == dlState.playerGUID then return end
    if bit.band(destFlags or 0, COMBATLOG_OBJECT_TYPE_PLAYER) ~= COMBATLOG_OBJECT_TYPE_PLAYER then return end
    if bit.band(destFlags or 0, COMBATLOG_OBJECT_REACTION_FRIENDLY) ~= COMBATLOG_OBJECT_REACTION_FRIENDLY then return end
    local unit = dlState.unitsByGUID[destGUID]


    if not unit or not UnitExists(unit) or (UnitIsVisible and not UnitIsVisible(unit)) then return end
    local now = GetTime()
    if dlState.recentAllyDeaths[destGUID] and now - dlState.recentAllyDeaths[destGUID] < 5 then return end
    dlState.recentAllyDeaths[destGUID] = now
    playVoice("ALLY_DIED")
end

local function combatLogEvent(...)
    local eventType, sourceGUID, sourceFlags, destGUID = select(2, ...), select(3, ...), select(5, ...), select(6, ...)
    if eventType == "UNIT_DIED" or eventType == "UNIT_DESTROYED" then
        announceNearbyAllyDeath(destGUID, select(8, ...))
        local state = dlState.tracked[destGUID]
        if state and state.active then recordFailure(state) end
        if state then state.active, state.pending, state.crisisVisible = false, false, false end
        return
    end
    if eventType == "SPELL_HEAL" or eventType == "SPELL_PERIODIC_HEAL" then
        healEvent(sourceGUID, sourceFlags, destGUID, select(10, ...), select(12, ...), select(13, ...)); return
    end
    if (eventType == "SPELL_CAST_SUCCESS" or eventType == "SPELL_RESURRECT") and sourceGUID == dlState.playerGUID then
        local spellId, spellName, destName, destFlags = select(9, ...), select(10, ...), select(7, ...), select(8, ...)
        local definition = DamageLife_abilityBySpellId[spellId]
        if definition and (definition.class == "PALADIN" or definition.groupWide or definition.announceOnCast) and classBuffAllowed(definition.class) and DamageLifeDB[definition.setting] then
            announceAbility(definition, spellId, spellName, destGUID, destName, destFlags)
        end
        return
    end
    if eventType == "SPELL_AURA_APPLIED" or eventType == "SPELL_AURA_REFRESH" then
        if sourceGUID == dlState.playerGUID then
            local spellId, spellName, destName, destFlags = select(9, ...), select(10, ...), select(7, ...), select(8, ...)
            local classToken = DamageLife_defensiveSpells[spellId]
            local definition = DamageLife_abilityBySpellId[spellId]
            local abilityAllowed = definition and classBuffAllowed(definition.class) and DamageLifeDB[definition.setting]
            if definition and not definition.groupWide and destGUID == dlState.playerGUID then return end
            if classToken and defensiveSpellAllowed(spellId, classToken) then
                dlState.ownAuras[destGUID] = dlState.ownAuras[destGUID] or {}; dlState.ownAuras[destGUID][spellId] = spellName
                local state = dlState.tracked[destGUID]; if state and state.active then state.defensiveSpell, state.lastOwnSpell = spellName, spellName end
            end
            if DamageLife_absorbSpells[spellId] then
                dlState.ownAuras[destGUID] = dlState.ownAuras[destGUID] or {}; dlState.ownAuras[destGUID][spellId] = spellName
            end
            if eventType == "SPELL_AURA_APPLIED" and abilityAllowed and not definition.groupWide then
                announceAbility(definition, spellId, spellName, destGUID, destName, destFlags)
            end
        end
        return
    end
    if eventType == "SPELL_AURA_REMOVED" then
        local spellId = select(9, ...)
        if dlState.ownAuras[destGUID] and (sourceGUID == dlState.playerGUID or DamageLife_absorbSpells[spellId]) then dlState.ownAuras[destGUID][spellId] = nil end
        return
    end
    if eventType == "SWING_MISSED" or eventType == "SPELL_MISSED" or eventType == "SPELL_PERIODIC_MISSED" or eventType == "RANGE_MISSED" then
        local absorbed = missedAbsorb(eventType, ...)
        if absorbed > 0 then recordOwnAbsorb(dlState.tracked[destGUID], destGUID, absorbed) end
        return
    end
    if string.find(eventType or "", "_DAMAGE$") then
        local state = dlState.tracked[destGUID]
        if state and state.crisisVisible then
            decayPressure(state, GetTime())
            state.recentDamage = (state.recentDamage or 0) + damageAmount(eventType, ...)
        end
        local absorbed = damageAbsorbed(eventType, ...)
        if absorbed > 0 then recordOwnAbsorb(state, destGUID, absorbed) end
    end
end

function LS:GetRuntimeStats() return sessionStats, combatStats, battlegroundStats, dlState.streak end
function LS:PreviewVoice(key)
    if DamageLifeAbilitySounds and DamageLifeAbilitySounds.PreviewVoice then
        return DamageLifeAbilitySounds:PreviewVoice(key)
    end
    local aliases = { CRITICAL = "CRITICAL", BURST = "BURST", EXECUTE = "EXECUTE", CONTROL = "CONTROL" }
    return playVoice(aliases[key] or key)
end
function LS:GetTracked() return dlState.tracked end
function LS:RefreshWidget() setupWidget() end
function LS:SetWidgetLocked(locked)
    DamageLifeDB.widgetLocked = locked and true or false
    widget:EnableMouse(not DamageLifeDB.widgetLocked)
    if not DamageLifeDB.widgetLocked then
        setupWidget()
        widget.editMode = true
        widget.mode = "preview"
        widget.expires = nil
        setRewardPortrait("player")
        widget.title:SetText("|cffffd34eПЕРЕМЕЩЕНИЕ|r")
        widget.name:SetText("|cffffffffПеретащите значок мышью|r")
        widget.subtitle:SetText("|cffd8d2c4Затем закрепите плашку в новом месте.|r")
        widget.bar:SetValue(1)
        widget:SetAlpha(1); widget.portraitFrame:SetScale(1); widget.healFrame:SetScale(1)
        widget:Show()
    elseif widget.editMode then
        widget.editMode = false
        widget:Hide()
    end
end
function LS:ResetWidgetPosition()
    DamageLifeDB.widgetPoint, DamageLifeDB.widgetRelativePoint = "TOP", "TOP"
    DamageLifeDB.widgetX, DamageLifeDB.widgetY, DamageLifeDB.widgetScale = 0, -276, 0.6
    setupWidget()
end
function LS:FinishWidgetLayout(locked)
    widget:StopMovingOrSizing()
    widget.editMode = false
    widget:EnableMouse(locked == false)
    widget:Hide()
    DamageLifeDB.widgetLocked = locked
end
function LS:PreviewPhrase(index)
    local phrase = DamageLifeDB.phrases[index] or DamageLife_defaultPhrases[1]
    chat(string.gsub(phrase, "{target}", UnitName("player") or "Игрок"))
end
function LS:ResetStats()
    DamageLifeDB.stats = { totalDamageEvents = 0, abilityCasts = 0, criticalHits = 0, kills = 0, categoryEvents = { CRITICAL = 0, BURST = 0, EXECUTE = 0, CONTROL = 0 }, categoryBySpell = {}, categoryByTarget = {}, totalSaves = 0, bestStreak = 0, attempts = 0, failures = 0, lethalPreventions = 0, effectiveHealing = 0, prevented = 0, buffCasts = 0, buffBySpell = {}, buffByTarget = {}, byTarget = {}, bySpell = {}, byClass = {} }
    DamageLifeDB.totalSaves, DamageLifeDB.bestStreak = 0, 0
    sessionStats = { saves = 0, attempts = 0, failures = 0, healing = 0, prevented = 0 }
    combatStats = { saves = 0, attempts = 0, failures = 0 }; battlegroundStats = { saves = 0, attempts = 0, failures = 0 }
    dlState.streak, dlState.lastSaveAt, dlState.lastDpsKillAt, dlState.dpsStreak = 0, 0, 0, 0
        wipe(dlState.recentDpsKills); wipe(dlState.recentDpsTargetDamage)
    wipe(dlState.tracked); wipe(dlState.ownAuras); wipe(dlState.lastTargetAnnouncement); wipe(targetNotificationState); wipe(targetNotificationExecute); wipe(targetNotificationPriority); wipe(targetNotificationLast); wipe(dlState.recentDpsKills); wipe(dlState.recentDpsTargetDamage); dlState.lastDpsKillAt = 0
    if DamageLifeStatisticsEngine then DamageLifeStatisticsEngine:ResetAll() end
    refreshStatsUI()
end
function LS:SetEnabled(enabled)
    DamageLifeDB.enabled = enabled and true or false
    if DamageLifeDB.enabled then
        dlState.playerGUID = UnitGUID("player")
    else
        if DamageLifeStatisticsEngine and DamageLifeStatisticsEngine.DiscardActiveMatch then DamageLifeStatisticsEngine:DiscardActiveMatch() end
        wipe(dlState.tracked); wipe(dlState.ownAuras); wipe(dlState.unitsByGUID)
        dlState.streak, dlState.lastSaveAt, dlState.lastDpsKillAt, dlState.dpsStreak = 0, 0, 0, 0
        wipe(dlState.recentDpsKills); wipe(dlState.recentDpsTargetDamage)
        widget.expires, widget.editMode = nil, false
        widget:Hide()
    end
end

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        if (...) ~= ADDON then return end
        deepDefaults()
        ensureSpecializationDatabase()
        DamageLifeSpecializationDatabase = DamageLifeDB.specializationDatabase
        if DamageLife_LoadCustomClassAbilities then DamageLife_LoadCustomClassAbilities() end
        if DamageLife_RefreshClassAbilityPages then DamageLife_RefreshClassAbilityPages() end
        if DamageLifeTheme and DamageLifeTheme.SetFont then DamageLifeTheme:SetFont(DamageLifeDB.fontKey or "FRITZ") end
        setupWidget(); chat("загружен. /dl — настройки")
    elseif event == "PLAYER_LOGOUT" then

        DamageLifeDB = DamageLifeDB or {}
        DamageLifeDB.customClassAbilities = DamageLifeDB.customClassAbilities or {}
        DamageLifeDB.classAbilityCatalog = DamageLifeDB.classAbilityCatalog or {}
        for classKey, entries in pairs(DamageLifeDB.classAbilityCatalog) do
            if type(entries) == "table" then
                DamageLifeDB.customClassAbilities[classKey] = DamageLifeDB.customClassAbilities[classKey] or {}
                for _, entry in ipairs(entries) do
                    local spellId = tonumber(entry.spellId or entry[3])
                    local key = entry.key or entry[1]
                    local label = entry.label or entry[2]
                    if spellId and key and label then
                        DamageLifeDB.customClassAbilities[classKey][tostring(spellId)] = {
                            key = key, label = label, spellId = spellId, icon = entry.icon or entry[4],
                        }
                    end
                end
            end
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        wipe(targetCooldownHistory); wipe(targetCooldownResetAt); wipe(targetDefenseHistory); wipe(targetAuraCache)
        targetSwitchFocus.guid = nil
        if DamageLifeTargetEvaluator then DamageLifeTargetEvaluator:ResetSwitch() end
        local previousInstanceType = dlState.lastEnteredInstanceType
        dlState.playerGUID = UnitGUID("player")
        targetPlayerSpecCache = nil
        targetPlayerSpecCacheTime = 0
        local _, kind = GetInstanceInfo(); dlState.currentInstanceType = kind or "none"
        if (previousInstanceType == "pvp" or previousInstanceType == "arena") and dlState.currentInstanceType ~= "pvp" and dlState.currentInstanceType ~= "arena" then dlState.streak, dlState.lastSaveAt, dlState.lastDpsKillAt, dlState.dpsStreak = 0, 0, 0, 0 end
        dlState.lastEnteredInstanceType = dlState.currentInstanceType
        wipe(targetInspectQueue); wipe(targetInspectQueued); wipe(targetInspectPending);
        refreshBattlegroundCounter()
        for i=1,TARGET_WINDOW_MAX do DamageLifeTW.targetWindowApplyPosition(targetWindows[i], i) end; DamageLifeTW.targetWindowUpdate()
    elseif event == "INSPECT_READY" or event == "INSPECT_TALENT_READY" then
        local guid = (...)
        if guid then
            local pending = targetInspectPending[guid]
            local unit = (pending and pending.unit) or DamageLifeTW.targetWindowFindUnitByGUIDForInspect(guid)
            if unit and UnitExists(unit) and UnitGUID(unit) == guid then
                local _, classToken = UnitClass(unit)
                if DamageLifeCombatAdvisor and DamageLifeCombatAdvisor.OnInspectReady then
                    pcall(DamageLifeCombatAdvisor.OnInspectReady, DamageLifeCombatAdvisor, guid, unit)
                end
                local ok, spec = pcall(DamageLifeTW.targetWindowReadInspectSpec, guid, classToken, unit)
                if ok and spec then
                    targetInspectPending[guid] = nil
                    targetWindowCandidateElapsed = TARGET_WINDOW_CANDIDATE_INTERVAL
                    targetWindowExtraElapsed = TARGET_WINDOW_EXTRA_INTERVAL
                    if ClearInspectPlayer then pcall(ClearInspectPlayer) end
                    DamageLifeTW.targetWindowUpdate(true)
                else



                    local state = targetInspectPending[guid] or { unit=unit, classToken=classToken, time=GetTime(), attempts=0 }
                    state.unit = unit; state.classToken = classToken
                    state.attempts = (state.attempts or 0) + 1
                    state.nextRetry = GetTime() + 0.35
                    targetInspectPending[guid] = state
                end
            end
        end
    elseif event == "UNIT_AURA" then
        local unit = (...)
        if unit then
            local guid = UnitGUID(unit)
            if guid and (unit == "target" or targetWindowPinned[2] == guid or targetWindowPinned[3] == guid or targetWindowPinned[4] == guid or targetWindowPinned[5] == guid) then
                local cache = targetAuraCache[guid]
                if cache then cache.time = 0 end
            end
        end
    elseif event == "PLAYER_TARGET_CHANGED" then
        local guid = UnitGUID("target")
        if guid then
            local _, classToken = UnitClass("target")
            if classToken and UnitIsPlayer("target") then
                targetInspectPending[guid] = nil
                DamageLifeTW.targetWindowQueueInspect("target", guid, classToken, 0)
            end
        end
        targetWindowCandidateElapsed = TARGET_WINDOW_CANDIDATE_INTERVAL; targetWindowExtraElapsed = TARGET_WINDOW_EXTRA_INTERVAL
        DamageLifeTW.targetWindowUpdate(true)
    elseif event == "CHARACTER_POINTS_CHANGED" or event == "ACTIVE_TALENT_GROUP_CHANGED" or event == "PLAYER_TALENT_UPDATE" then
        targetPlayerSpecCache = nil
        targetPlayerSpecCacheTime = 0
        targetWindowCandidateElapsed = TARGET_WINDOW_CANDIDATE_INTERVAL
        targetWindowExtraElapsed = TARGET_WINDOW_EXTRA_INTERVAL
        DamageLifeTW.targetWindowUpdate(true)
    elseif event == "PLAYER_DEAD" then
        dlState.streak, dlState.lastSaveAt, dlState.lastDpsKillAt, dlState.dpsStreak = 0, 0, 0, 0
        wipe(dlState.recentDpsKills); wipe(dlState.recentDpsTargetDamage)
        for i=1,TARGET_WINDOW_MAX do targetWindows[i]:Hide() end
        wipe(dlState.tracked); wipe(dlState.ownAuras)
        wipe(targetInspectQueue); wipe(targetInspectQueued);
        refreshStatsUI()
    elseif event == "PLAYER_REGEN_DISABLED" then dlState.inCombat = true; combatStats = { saves = 0, attempts = 0, failures = 0 }
    elseif event == "PLAYER_REGEN_ENABLED" then dlState.inCombat = false
    end
end)





DamageLifeDPSRuntime = {
    GetWidget = function() return widget end,
    ADDON = ADDON,
    LS = LS,
    GetPlayerGUID = function() return dlState.playerGUID end,
    SetPlayerGUID = function(v) dlState.playerGUID = v end,
    GetUnitsByGUID = function() return dlState.unitsByGUID end,
    GetRecentDpsKills = function() return dlState.recentDpsKills end,
    GetRecentDpsTargetDamage = function() return dlState.recentDpsTargetDamage end,
    GetDefaultPhrases = function() return DamageLife_defaultPhrases end,
    GetLastEmoteAt = function() return dlState.lastEmoteAt end,
    SetLastEmoteAt = function(v) dlState.lastEmoteAt = v end,
    GetStreak = function() return dlState.dpsStreak or 0 end,
    SetStreak = function(v) dlState.dpsStreak = v end,
    GetLastDpsKillAt = function() return dlState.lastDpsKillAt end,
    SetLastDpsKillAt = function(v) dlState.lastDpsKillAt = v end,
    Chat = chat,
    SetupWidget = setupWidget,
    ShowWidget = showWidget,
    SetRewardPortrait = setRewardPortrait,
    RandomEmote = randomEmote,
    CanPublicEmote = canPublicEmote,
    CanWhisperTarget = canWhisperTarget,
    TargetWindowObserveSpell = DamageLifeTW.targetWindowObserveSpell,
    TargetWindowGetCooldownRemaining = DamageLifeTW.targetWindowGetCooldownRemaining,
    GetTargetDefensiveNames = function() return targetDefensiveNames end,
    GetTargetDefenseHistory = function() return targetDefenseHistory end,
    GetTargetSpec = function(guid)
        local data = guid and targetInspectedSpecs[guid]
        return data and data.spec or nil, data and data.classToken or nil
    end,
}

frame:SetScript("OnUpdate", function(self, elapsed)
    if not DamageLifeDB or not DamageLifeDB.enabled then return end
    DamageLifeTW.targetWindowTick(elapsed)
    targetInspectPollElapsed = targetInspectPollElapsed + (elapsed or 0)
    if targetInspectPollElapsed >= TARGET_INSPECT_POLL_INTERVAL then
        targetInspectPollElapsed = 0
        DamageLifeTW.targetWindowPollPendingInspectData()
    end
    DamageLifeTW.targetWindowRetryPendingInspects()
    DamageLifeTW.targetWindowProcessInspectQueue()
    dlState.elapsedSinceScan = dlState.elapsedSinceScan + (elapsed or 0)
    if dlState.elapsedSinceScan >= 0.50 then
        dlState.elapsedSinceScan = 0
        if (dlState.dpsStreak or 0)>0 and GetTime()-dlState.lastDpsKillAt>DamageLifeDB.streakWindow then dlState.dpsStreak=0 end
        if dlState.streak > 0 and GetTime() - dlState.lastSaveAt > DamageLifeDB.streakWindow then
            dlState.streak = 0
        end
    end
end)

SLASH_DLVOICE1 = "/dlvoice"
SlashCmdList.DLVOICE = function()
    if DamageLifeAbilitySounds and DamageLifeAbilitySounds.VoiceDiagnostics then
        DamageLifeAbilitySounds:VoiceDiagnostics()
    else
        print("DamageLife: голосовой модуль не загружен.")
    end
end

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")
frame:RegisterEvent("PLAYER_FOCUS_CHANGED")
frame:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
frame:RegisterEvent("UNIT_AURA")
frame:RegisterEvent("INSPECT_READY")
frame:RegisterEvent("INSPECT_TALENT_READY")
frame:RegisterEvent("CHARACTER_POINTS_CHANGED")
frame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
frame:RegisterEvent("PLAYER_TALENT_UPDATE")
frame:RegisterEvent("PLAYER_DEAD")
frame:RegisterEvent("PLAYER_REGEN_DISABLED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("PLAYER_LOGOUT")
