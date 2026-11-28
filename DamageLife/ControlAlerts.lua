





DamageLifeControlAlerts = DamageLifeControlAlerts or {}
local Alerts = DamageLifeControlAlerts

local definitions = {
    { key="SAP", setting="controlSapEnabled", class="ROGUE", label="Sap", labelRu="Ошеломление", labels={deDE="Kopfnuss",frFR="Assommer",esES="Porrazo"}, iconSpellId=6770, defaultMessage="Меня контролируют: {spell}!", spellIds={6770,2070,11297,51724} },
    { key="HAMMER_OF_JUSTICE", setting="controlHammerOfJusticeEnabled", class="PALADIN", label="Hammer of Justice", labelRu="Молот правосудия", labels={deDE="Hammer der Gerechtigkeit",frFR="Marteau de la justice",esES="Martillo de Justicia"}, iconSpellId=853, defaultMessage="Меня контролируют: {spell}!", spellIds={853,5588,5589,10308} },
    { key="CYCLONE", setting="controlCycloneEnabled", class="DRUID", label="Cyclone", labelRu="Смерч", labels={deDE="Wirbelsturm",frFR="Cyclone",esES="Ciclón"}, iconSpellId=33786, defaultMessage="Меня контролируют: {spell}!", spellIds={33786} },
    { key="FEAR", setting="controlFearEnabled", class="WARLOCK", label="Fear", labelRu="Страх", labels={deDE="Furcht",frFR="Peur",esES="Miedo"}, iconSpellId=5782, defaultMessage="Меня контролируют: {spell}!", spellIds={5782,6213,6215} },
    { key="PSYCHIC_SCREAM", setting="controlPsychicScreamEnabled", class="PRIEST", label="Psychic Scream", labelRu="Ментальный крик", labels={deDE="Psychischer Schrei",frFR="Cri psychique",esES="Alarido psíquico"}, iconSpellId=8122, defaultMessage="Меня контролируют: {spell}!", spellIds={8122,8124,10888,10890} },
    { key="COUNTERSPELL_SILENCE", setting="controlCounterspellSilenceEnabled", class="MAGE", label="Counterspell Silence", labelRu="Немота от антимагии", labels={deDE="Gegenzauber: Stille",frFR="Contresort : silence",esES="Contrahechizo: silencio"}, iconSpellId=18469, defaultMessage="Меня контролируют: {spell}!", spellIds={18469} },
    { key="SILENCE", setting="controlSilenceEnabled", class="PRIEST", label="Silence", labelRu="Безмолвие", labels={deDE="Stille",frFR="Silence",esES="Silencio"}, iconSpellId=15487, defaultMessage="Меня контролируют: {spell}!", spellIds={15487} },
    { key="STRANGULATE", setting="controlStrangulateEnabled", class="DEATHKNIGHT", label="Strangulate", labelRu="Удушение", labels={deDE="Strangulieren",frFR="Strangulation",esES="Estrangular"}, iconSpellId=47476, defaultMessage="Меня контролируют: {spell}!", spellIds={47476} },
    { key="PSYCHIC_HORROR", setting="controlPsychicHorrorEnabled", class="PRIEST", label="Psychic Horror", labelRu="Глубинный ужас", labels={deDE="Psychischer Schrecken",frFR="Horreur psychique",esES="Horror psíquico"}, iconSpellId=64044, defaultMessage="Меня контролируют: {spell}!", spellIds={64044} },
    { key="REPENTANCE", setting="controlRepentanceEnabled", class="PALADIN", label="Repentance", labelRu="Покаяние", labels={deDE="Buße",frFR="Repentir",esES="Arrepentimiento"}, iconSpellId=20066, defaultMessage="Меня контролируют: {spell}!", spellIds={20066} },
    { key="SEDUCTION", setting="controlSeductionEnabled", class="WARLOCK", label="Seduction", labelRu="Соблазн", labels={deDE="Verführung",frFR="Séduction",esES="Seducción"}, iconSpellId=6358, defaultMessage="Меня контролируют: {spell}!", spellIds={6358} },
    { key="SPELL_LOCK", setting="controlSpellLockEnabled", class="WARLOCK", label="Spell Lock", labelRu="Запрет чар", labels={deDE="Zaubersperre",frFR="Verrou magique",esES="Bloqueo de hechizo"}, iconSpellId=19647, defaultMessage="Меня контролируют: {spell}!", spellIds={19244,19647,24259} },
    { key="POLYMORPH", setting="controlPolymorphEnabled", class="MAGE", label="Polymorph", labelRu="Превращение", labels={deDE="Verwandlung",frFR="Métamorphose",esES="Polimorfia"}, iconSpellId=118, defaultMessage="Меня контролируют: {spell}!", spellIds={118,12824,12825,12826,28271,28272,61305,61721,61780} },
    { key="HEX", setting="controlHexEnabled", class="SHAMAN", label="Hex", labelRu="Сглаз", labels={deDE="Verhexen",frFR="Maléfice",esES="Maleficio"}, iconSpellId=51514, defaultMessage="Меня контролируют: {spell}!", spellIds={51514} },
    { key="BLIND", setting="controlBlindEnabled", class="ROGUE", label="Blind", labelRu="Ослепление", labels={deDE="Blenden",frFR="Cécité",esES="Ceguera"}, iconSpellId=2094, defaultMessage="Меня контролируют: {spell}!", spellIds={2094} },
}

local bySpellId = {}
for _, definition in ipairs(definitions) do
    for _, spellId in ipairs(definition.spellIds) do bySpellId[spellId] = definition end
end



local interruptDefinitions = {
    { key="KICK", label="Kick", labelRu="Пинок", labels={deDE="Tritt",frFR="Coup de pied",esES="Patada"}, iconSpellId=1766, spellIds={1766} },
    { key="PUMMEL", label="Pummel", labelRu="Зуботычина", labels={deDE="Zuschlagen",frFR="Volée de coups",esES="Zurrar"}, iconSpellId=6552, spellIds={6552,26090} },
    { key="SHIELD_BASH", label="Shield Bash", labelRu="Удар щитом", labels={deDE="Schildhieb",frFR="Coup de bouclier",esES="Azote de escudo"}, iconSpellId=72, spellIds={72,1671,1672,29704} },
    { key="COUNTERSPELL", label="Counterspell", labelRu="Антимагия", labels={deDE="Gegenzauber",frFR="Contresort",esES="Contrahechizo"}, iconSpellId=2139, spellIds={2139} },
    { key="WIND_SHEAR", label="Wind Shear", labelRu="Пронизывающий ветер", labels={deDE="Windstoß",frFR="Cisaille de vent",esES="Corte de viento"}, iconSpellId=57994, spellIds={57994} },
    { key="MIND_FREEZE", label="Mind Freeze", labelRu="Заморозка разума", labels={deDE="Gedankenfrost",frFR="Gel de l’esprit",esES="Helada mental"}, iconSpellId=47528, spellIds={47528} },
    { key="SPELL_LOCK", label="Spell Lock", labelRu="Запрет чар", labels={deDE="Zaubersperre",frFR="Verrou magique",esES="Bloqueo de hechizo"}, iconSpellId=19647, spellIds={19244,19647} },
    { key="FERAL_CHARGE", label="Feral Charge - Bear", labelRu="Звериная атака — медведь", labels={deDE="Wilde Attacke – Bär",frFR="Charge farouche — ours",esES="Carga feral: oso"}, iconSpellId=16979, spellIds={16979} },
    { key="DEATH_GRIP", label="Death Grip", labelRu="Хватка смерти", labels={deDE="Todesgriff",frFR="Poigne de la mort",esES="Atracción letal"}, iconSpellId=49560, spellIds={49560} },
    { key="NETHER_SHOCK", label="Nether Shock", labelRu="Удар Пустоты", labels={deDE="Netherstoß",frFR="Horion du Néant",esES="Choque abisal"}, iconSpellId=53589, spellIds={53589} },
}
local interruptBySpellId = {}
for _, definition in ipairs(interruptDefinitions) do
    for _, spellId in ipairs(definition.spellIds) do interruptBySpellId[spellId] = definition end
end

function Alerts:GetDefinitions() return definitions end
function Alerts:GetInterruptDefinitions() return interruptDefinitions end
function Alerts:GetLabel(definition, language)
    if type(definition) ~= "table" then return "" end
    language = language or DamageLifeDB and DamageLifeDB.language or "ruRU"
    if language == "ruRU" then return definition.labelRu or definition.label end
    return definition.labels and definition.labels[language] or definition.label
end

local outgoingDefaults = {
    SAP = {"Ошеломляю {target}: {spell}!", "Оглушаю {target}: {spell}!"},
    HAMMER_OF_JUSTICE = {"Оглушаю {target}: {spell}!", "Молотом правосудия останавливаю {target}!"},
    CYCLONE = {"Поднимаю {target} вихрем: {spell}!", "Закручиваю {target} в циклон!"},
    FEAR = {"Навожу страх на {target}: {spell}!", "Заставляю {target} бежать от страха!"},
    PSYCHIC_SCREAM = {"Разгоняю врагов криком: {spell}!", "Пугаю {target}: {spell}!"},
    COUNTERSPELL_SILENCE = {"Накладываю немоту на {target}: {spell}!", "Закрываю магию {target}: {spell}!"},
    SILENCE = {"Замолкает {target}: {spell}!", "Лишаю {target} возможности говорить: {spell}!"},
    STRANGULATE = {"Удушаю {target}: {spell}!", "Прерываю {target} удушением!"},
    PSYCHIC_HORROR = {"Останавливаю {target} ужасом: {spell}!", "Дезориентирую {target}: {spell}!"},
    REPENTANCE = {"Усыпляю бдительность {target}: {spell}!", "Останавливаю {target} покаянием!"},
    SEDUCTION = {"Очаровываю {target}: {spell}!", "Подчиняю {target} очарованием!"},
    SPELL_LOCK = {"Запрещаю {target} использовать магию: {spell}!", "Закрываю заклинания {target}: {spell}!"},
    POLYMORPH = {"Превращаю {target}: {spell}!", "Превращаю {target} в овцу!"},
    HEX = {"Сглазил {target}: {spell}!", "Превращаю {target} проклятием: {spell}!"},
    BLIND = {"Ослепляю {target}: {spell}!", "Лишаю {target} зрения: {spell}!"},
}

local function getOutgoingDefaults(definition)
    local list = outgoingDefaults[definition and definition.key]
    if list then return list end
    return {"Контролирую {target}: {spell}!"}
end

local function ensureMode(settings, mode, defaultMessage)
    if type(settings[mode]) ~= "table" then settings[mode] = {} end
    local cfg = settings[mode]
    if cfg.enabled == nil then cfg.enabled = true end
    if type(cfg.effects) ~= "table" then cfg.effects = {} end
    if type(cfg.messages) ~= "table" then cfg.messages = {} end
    if type(cfg.channels) ~= "table" then cfg.channels = {} end
    if type(cfg.phrases) ~= "table" then cfg.phrases = {} end
    if type(cfg.phraseEnabled) ~= "table" then cfg.phraseEnabled = {} end
    if cfg.say == nil then cfg.say = true end
    if cfg.emote == nil then cfg.emote = false end
    if cfg.group == nil then cfg.group = false end
    if cfg.cooldown == nil then cfg.cooldown = 2 end
    for _, definition in ipairs(definitions) do
        if cfg.effects[definition.key] == nil then
            if mode == "incoming" and settings.effects and settings.effects[definition.key] ~= nil then
                cfg.effects[definition.key] = settings.effects[definition.key] ~= false
            else
                cfg.effects[definition.key] = true
            end
        end
        local fallback = defaultMessage or definition.defaultMessage or "Контролирую {target}: {spell}!"
        if mode == "outgoing" then fallback = getOutgoingDefaults(definition)[1] end
        if type(cfg.messages[definition.key]) ~= "string" or cfg.messages[definition.key] == "" then
            if mode == "incoming" and settings.messages and settings.messages[definition.key] then
                cfg.messages[definition.key] = settings.messages[definition.key]
            else
                cfg.messages[definition.key] = fallback
            end
        end
        if type(cfg.phrases[definition.key]) ~= "table" then cfg.phrases[definition.key] = {} end
        if type(cfg.phraseEnabled[definition.key]) ~= "table" then cfg.phraseEnabled[definition.key] = {} end
        if cfg.phrases[definition.key][1] == nil then cfg.phrases[definition.key][1] = cfg.messages[definition.key] end
        if cfg.phraseEnabled[definition.key][1] == nil then cfg.phraseEnabled[definition.key][1] = true end
        for i=2,6 do
            if cfg.phrases[definition.key][i] == nil then cfg.phrases[definition.key][i] = "" end
            if cfg.phraseEnabled[definition.key][i] == nil then cfg.phraseEnabled[definition.key][i] = true end
        end
        if type(cfg.channels[definition.key]) ~= "table" then cfg.channels[definition.key] = {} end
        local ch=cfg.channels[definition.key]
        if ch.say == nil then ch.say = cfg.say end
        if ch.emote == nil then ch.emote = cfg.emote end
        if ch.group == nil then ch.group = cfg.group end
    end
    return cfg
end

local function ensureSettings()
    if not DamageLifeDB then return false end
    if type(DamageLifeDB.controlAlerts) ~= "table" then DamageLifeDB.controlAlerts = {} end
    local settings = DamageLifeDB.controlAlerts
    local migrateFlat = not settings._flatMigrated
    if settings.enabled == nil then settings.enabled = DamageLifeDB.controlAlertsEnabled ~= false end
    if type(settings.effects) ~= "table" then settings.effects = {} end
    if type(settings.messages) ~= "table" then settings.messages = {} end
    if type(settings.channels) ~= "table" then settings.channels = {} end
    for _, definition in ipairs(definitions) do
        if migrateFlat and DamageLifeDB[definition.setting] ~= nil then
            settings.effects[definition.key] = DamageLifeDB[definition.setting] ~= false
        elseif settings.effects[definition.key] == nil then
            settings.effects[definition.key] = DamageLifeDB[definition.setting] ~= false
        end
        DamageLifeDB[definition.setting] = settings.effects[definition.key]
        if type(settings.messages[definition.key]) ~= "string" or settings.messages[definition.key] == "" then
            settings.messages[definition.key] = definition.defaultMessage
        end
        if type(settings.channels[definition.key]) ~= "table" then settings.channels[definition.key] = { say=true, group=false, emote=false } end
        if settings.channels[definition.key].say == nil then settings.channels[definition.key].say = true end
        if settings.channels[definition.key].group == nil then settings.channels[definition.key].group = false end
        if settings.channels[definition.key].emote == nil then settings.channels[definition.key].emote = false end
    end




    local incoming = ensureMode(settings, "incoming", "Меня контролируют: {spell}!")
    local outgoing = ensureMode(settings, "outgoing", "Контролирую {target}: {spell}!")
    if incoming.enabled == nil then incoming.enabled = settings.enabled end


    if migrateFlat then
        for _, definition in ipairs(definitions) do
            incoming.effects[definition.key] = settings.effects[definition.key] ~= false
            incoming.messages[definition.key] = settings.messages[definition.key] or definition.defaultMessage
            incoming.phrases[definition.key][1] = incoming.messages[definition.key]
            incoming.channels[definition.key].say = settings.channels[definition.key].say ~= false
            incoming.channels[definition.key].group = settings.channels[definition.key].group == true
            if settings.channels[definition.key].emote ~= nil then incoming.channels[definition.key].emote = settings.channels[definition.key].emote == true end
        end
    end


    for _, definition in ipairs(definitions) do
        local key = definition.key
        local incomingMessage = tostring(incoming.messages[key] or "")
        if incomingMessage == "На мне {spell}!" or incomingMessage == "На мне: {spell}!" or incomingMessage == "На мне " .. tostring(definition.labelRu or definition.label) .. "!"
            or incomingMessage == "Мне контролируют {spell}!" or incomingMessage == "Мне контролируют " .. tostring(definition.labelRu or definition.label) .. "!" then
            incoming.messages[key] = "Меня контролируют: {spell}!"
        end
        incoming.phrases[key] = incoming.phrases[key] or {}
        for i = 1, 6 do
            local phrase = incoming.phrases[key][i]
            local phraseText = tostring(phrase or "")
            if phraseText == "На мне {spell}!" or phraseText == "На мне: {spell}!" or phraseText == "На мне " .. tostring(definition.labelRu or definition.label) .. "!"
                or phraseText == "Мне контролируют {spell}!" or phraseText == "Мне контролируют " .. tostring(definition.labelRu or definition.label) .. "!" then
                incoming.phrases[key][i] = "Меня контролируют: {spell}!"
            end
        end
        if incoming.phrases[key][1] == nil or incoming.phrases[key][1] == "" then incoming.phrases[key][1] = incoming.messages[key] end
        local outDefaults = getOutgoingDefaults(definition)
        local genericOutgoing = outgoing.messages[key] == "Контролирую {target}: {spell}!"
            or outgoing.messages[key] == "Контролирую {target} с помощью {spell}!"
            or outgoing.messages[key] == nil or outgoing.messages[key] == ""
        if genericOutgoing then outgoing.messages[key] = outDefaults[1] end
        outgoing.phrases[key] = outgoing.phrases[key] or {}
        for i = 1, 6 do
            local phrase = outgoing.phrases[key][i]
            if phrase == "Контролирую {target}: {spell}!" or phrase == "Контролирую {target} с помощью {spell}!" or phrase == nil or phrase == "" then
                if outDefaults[i] then outgoing.phrases[key][i] = outDefaults[i]
                elseif i == 1 then outgoing.phrases[key][i] = outgoing.messages[key] end
            end
        end
    end

    if type(settings.interrupt) ~= "table" then settings.interrupt = {} end
    if settings.interrupt.enabled == nil then settings.interrupt.enabled = true end
    if type(settings.interrupt.message) ~= "string" or settings.interrupt.message == "" or settings.interrupt.message == "Мне сбили {spell} с помощью {interrupt}!" then settings.interrupt.message = "Я сбил {spell} с помощью {interrupt}!" end
    if settings.interrupt.say == nil then settings.interrupt.say = false end
    if settings.interrupt.group == nil then settings.interrupt.group = false end
    if type(settings.interrupt.effects) ~= "table" then settings.interrupt.effects = {} end
    for _, definition in ipairs(interruptDefinitions) do if settings.interrupt.effects[definition.key] == nil then settings.interrupt.effects[definition.key] = true end end
    if type(settings.dispel) ~= "table" then settings.dispel = {} end
    if settings.dispel.enabled == nil then settings.dispel.enabled = true end
    if type(settings.dispel.message) ~= "string" or settings.dispel.message == "" then settings.dispel.message = "{source} снял с меня {spell}!" end
    settings.channel = settings.channel or DamageLifeDB.controlAlertChannel or "SAY"
    settings._flatMigrated = true
    DamageLifeDB.controlAlertsEnabled = settings.enabled
    DamageLifeDB.controlAlertChannel = settings.channel
    return true
end

function Alerts:GetMode(mode)
    ensureSettings()
    mode = mode == "outgoing" and "outgoing" or "incoming"
    return DamageLifeDB and DamageLifeDB.controlAlerts and DamageLifeDB.controlAlerts[mode]
end

function Alerts:SetModeEnabled(mode, enabled)
    local cfg=self:GetMode(mode); if cfg then cfg.enabled=enabled and true or false end
end
function Alerts:IsModeEnabled(mode)
    local cfg=self:GetMode(mode); return cfg and cfg.enabled ~= false or false
end
function Alerts:SetModeEffectEnabled(mode, definition, enabled)
    local cfg=self:GetMode(mode); if type(definition) == "string" then for _,d in ipairs(definitions) do if d.key==definition then definition=d break end end end
    if cfg and type(definition)=="table" then cfg.effects[definition.key]=enabled and true or false end
end
function Alerts:IsModeEffectEnabled(mode, definition)
    local cfg=self:GetMode(mode); return cfg and type(definition)=="table" and cfg.effects[definition.key] ~= false or false
end
function Alerts:GetModeChannels(mode, definition)
    local cfg=self:GetMode(mode); if not cfg then return true,false,false end
    local ch=cfg.channels[definition.key] or {}; return ch.say ~= false, ch.group == true, ch.emote == true
end
function Alerts:SetModeChannelEnabled(mode, definition, channel, enabled)
    local cfg=self:GetMode(mode); if cfg and type(definition)=="table" and (channel=="say" or channel=="group" or channel=="emote") then
        cfg.channels[definition.key]=cfg.channels[definition.key] or {}; cfg.channels[definition.key][channel]=enabled and true or false
    end
end
function Alerts:GetModePhrases(mode, definition)
    local cfg=self:GetMode(mode); if not cfg or type(definition)~="table" then return {},{} end
    return cfg.phrases[definition.key] or {}, cfg.phraseEnabled[definition.key] or {}
end
function Alerts:SetModePhrase(mode, definition, index, text)
    local cfg=self:GetMode(mode); if not cfg or type(definition)~="table" then return end
    cfg.phrases[definition.key]=cfg.phrases[definition.key] or {}; cfg.phrases[definition.key][index]=tostring(text or "")
    if index==1 and cfg.phrases[definition.key][index] ~= "" then cfg.messages[definition.key]=cfg.phrases[definition.key][index] end
end
function Alerts:SetModePhraseEnabled(mode, definition, index, enabled)
    local cfg=self:GetMode(mode); if cfg and type(definition)=="table" then cfg.phraseEnabled[definition.key]=cfg.phraseEnabled[definition.key] or {}; cfg.phraseEnabled[definition.key][index]=enabled and true or false end
end
function Alerts:GetModePhrase(mode, definition, index)
    local phrases,enabled=self:GetModePhrases(mode,definition)
    local text = phrases[index]
    if mode == "outgoing" and type(definition) == "table" then
        local defaults = getOutgoingDefaults(definition)
        if text == "Контролирую {target}: {spell}!" or text == "Контролирую {target} с помощью {spell}!" or text == nil or text == "" then
            text = defaults[index] or (index == 1 and defaults[1]) or text
        end
    end
    return text, enabled[index]
end

function Alerts:SetEnabled(enabled)
    if not ensureSettings() then return end
    DamageLifeDB.controlAlerts.enabled = enabled and true or false
    DamageLifeDB.controlAlertsEnabled = DamageLifeDB.controlAlerts.enabled
end

function Alerts:SetEffectEnabled(definition, enabled) self:SetModeEffectEnabled("incoming", definition, enabled) end
function Alerts:IsEffectEnabled(definition) return self:IsModeEffectEnabled("incoming", definition) end
function Alerts:GetMessage(definition) local cfg=self:GetMode("incoming"); return cfg and cfg.messages[definition.key] or "" end
function Alerts:SetMessage(definition, message) self:SetModePhrase("incoming", definition, 1, message) end
function Alerts:GetChannels(definition) return self:GetModeChannels("incoming", definition) end
function Alerts:SetChannelEnabled(definition, channel, enabled) self:SetModeChannelEnabled("incoming", definition, channel, enabled) end

function Alerts:GetInterruptSettings()
    if not ensureSettings() then return nil end
    return DamageLifeDB.controlAlerts.interrupt
end

function Alerts:SetInterruptEnabled(enabled)
    if ensureSettings() then DamageLifeDB.controlAlerts.interrupt.enabled = enabled and true or false end
end

function Alerts:SetInterruptMessage(message)
    if not ensureSettings() then return end
    message = tostring(message or "")
    DamageLifeDB.controlAlerts.interrupt.message = message ~= "" and message or "Я сбил {spell} с помощью {interrupt}!"
end

function Alerts:SetInterruptChannelEnabled(channel, enabled)
    if not ensureSettings() then return end
    if channel == "say" or channel == "group" then
        DamageLifeDB.controlAlerts.interrupt[channel] = enabled and true or false
    end
end

function Alerts:IsInterruptEnabled(definition)
    if type(definition) ~= "table" or not ensureSettings() then return false end
    return DamageLifeDB.controlAlerts.interrupt.effects[definition.key] ~= false
end

function Alerts:SetInterruptEffectEnabled(definition, enabled)
    if type(definition) ~= "table" or not ensureSettings() then return end
    DamageLifeDB.controlAlerts.interrupt.effects[definition.key] = enabled and true or false
end

function Alerts:GetDispelSettings()
    if not ensureSettings() then return nil end
    return DamageLifeDB.controlAlerts.dispel
end

function Alerts:SetDispelEnabled(enabled)
    if ensureSettings() then DamageLifeDB.controlAlerts.dispel.enabled = enabled and true or false end
end

function Alerts:IsEnabled(definition)
    return ensureSettings() and DamageLifeDB.controlAlerts.enabled ~= false
        and self:IsEffectEnabled(definition)
end

function Alerts:IsMasterEnabled()
    return ensureSettings() and DamageLifeDB.controlAlerts.enabled ~= false
end

local playerGUID
local function refreshPlayerGUID()
    playerGUID = UnitGUID and UnitGUID("player") or playerGUID
end

local function sendConfiguredMessage(message, sayEnabled, groupEnabled, emoteEnabled)
    if not message or message == "" then return end
    if sayEnabled then SendChatMessage(message, "SAY") end
    if emoteEnabled then SendChatMessage(message, "EMOTE") end
    if groupEnabled then
        local grouped = (GetNumRaidMembers and GetNumRaidMembers() > 0) or (GetNumPartyMembers and GetNumPartyMembers() > 0)
        if grouped then SendChatMessage(message, "PARTY") end
    end
end

local function choosePhrase(mode, definition, fallback)
    local cfg=Alerts:GetMode(mode); if not cfg then return fallback end
    local list=cfg.phrases[definition.key] or {}; local enabled=cfg.phraseEnabled[definition.key] or {}
    local pool={}
    for i=1,6 do if enabled[i] ~= false and type(list[i])=="string" and list[i] ~= "" then pool[#pool+1]=list[i] end end
    if #pool == 0 then return fallback end
    return pool[math.random(1,#pool)]
end

local function announce(definition, event, mode)
    mode = mode == "outgoing" and "outgoing" or "incoming"
    local fallback = mode == "incoming" and (definition.defaultMessage or "Меня контролируют: {spell}!") or "Контролирую {target}: {spell}!"
    local message = choosePhrase(mode, definition, fallback)
    local spellName = event and event.spellName or GetSpellInfo(definition.iconSpellId) or definition.label
    local targetName = event and event.destName or (UnitName and UnitName("target")) or "цель"
    local sourceName = event and event.sourceName or (UnitName and UnitName("player")) or ""
    message = string.gsub(message, "{spell}", spellName or "")
    message = string.gsub(message, "{target}", targetName or "")
    message = string.gsub(message, "{source}", sourceName or "")
    local sayEnabled, groupEnabled, emoteEnabled = Alerts:GetModeChannels(mode, definition)
    sendConfiguredMessage(message, sayEnabled, groupEnabled, emoteEnabled)
    if DamageLifeAbilitySounds then
        if DamageLifeAbilitySounds.PlayNotification then
            DamageLifeAbilitySounds:PlayNotification("CONTROL")
        else
            DamageLifeAbilitySounds:Play(definition.key, "Control")
        end
    end
end

local lastDispelKey, lastDispelTime = "", 0
local function announceFriendlyDispel(definition, event)
    local config = Alerts:GetDispelSettings()
    if not config or config.enabled == false then return end
    if not event.sourceGUID or event.sourceGUID == playerGUID then return end
    if bit and COMBATLOG_OBJECT_REACTION_FRIENDLY and bit.band(event.sourceFlags or 0, COMBATLOG_OBJECT_REACTION_FRIENDLY) == 0 then return end
    local now = GetTime and GetTime() or 0
    local key = tostring(event.sourceGUID) .. ":" .. tostring(event.extraSpellId or definition.key)
    if key == lastDispelKey and now - lastDispelTime < 0.5 then return end
    lastDispelKey, lastDispelTime = key, now
    local message = config.message or "{source} снял с меня {spell}!"
    message = string.gsub(message, "{source}", event.sourceName or "Союзник")
    message = string.gsub(message, "{spell}", event.extraSpellName or Alerts:GetLabel(definition))
    SendChatMessage(message, "SAY")
end

local lastInterruptKey, lastInterruptTime = "", 0
local function announceInterrupt(event)
    local settings = Alerts:GetInterruptSettings()
    if not settings or settings.enabled == false then return end
    local definition = interruptBySpellId[event.spellId]
    if definition and settings.effects[definition.key] == false then return end
    local now = GetTime and GetTime() or 0
    local key = tostring(event.extraSpellId or event.extraSpellName or "") .. ":" .. tostring(event.sourceGUID or "")
    if key == lastInterruptKey and now - lastInterruptTime < 0.3 then return end
    lastInterruptKey, lastInterruptTime = key, now
    local message = settings.message or "Я сбил {spell} с помощью {interrupt}!"
    message = string.gsub(message, "{spell}", event.extraSpellName or "")
    message = string.gsub(message, "{interrupt}", event.spellName or "")
    message = string.gsub(message, "{source}", event.sourceName or "")
    sendConfiguredMessage(message, settings.say ~= false, settings.group == true)
    if DamageLifeAbilitySounds then
        if DamageLifeAbilitySounds.PlayNotification then
            DamageLifeAbilitySounds:PlayNotification("CONTROL")
        else
            DamageLifeAbilitySounds:Play(definition and definition.key or "INTERRUPT", "Control")
        end
    end
end


function Alerts:Preview(definition)
    if not ensureSettings() then return end
    local message, sayEnabled, groupEnabled, emoteEnabled
    if definition then
        local mode = (self.previewMode == "outgoing") and "outgoing" or "incoming"
        local fallback = mode == "incoming" and (definition.defaultMessage or "Меня контролируют: {spell}!") or "Контролирую {target}: {spell}!"
        message = choosePhrase(mode, definition, fallback)
        local spellName = GetSpellInfo(definition.iconSpellId) or self:GetLabel(definition)
        message = string.gsub(message, "{spell}", spellName or "")
        message = string.gsub(message, "{target}", UnitName("target") or "Цель")
        message = string.gsub(message, "{source}", UnitName("player") or "Игрок")
        sayEnabled, groupEnabled, emoteEnabled = self:GetModeChannels(mode, definition)
    else
        local settings = self:GetInterruptSettings()
        message = settings.message or "Я сбил {spell} с помощью {interrupt}!"
        message = string.gsub(message, "{spell}", GetSpellInfo(48063) or "Великое исцеление")
        message = string.gsub(message, "{interrupt}", GetSpellInfo(1766) or "Пинок")
        message = string.gsub(message, "{source}", UnitName("player") or "Игрок")
        sayEnabled, groupEnabled, emoteEnabled = settings.say ~= false, settings.group == true, false
    end
    sendConfiguredMessage(message, sayEnabled, groupEnabled, emoteEnabled)
end

local activeControls = {}
local function onCombatEvent(event)
    if not event or not playerGUID then refreshPlayerGUID() end
    if not event or not playerGUID then return end
    if event.type == "SPELL_DISPEL" then
        if event.destGUID == playerGUID and event.sourceGUID ~= playerGUID then
            local removed = bySpellId[event.extraSpellId]
            if removed and Alerts:IsMasterEnabled() then announceFriendlyDispel(removed, event) end
        end
        return
    end


    if event.destGUID == playerGUID and event.sourceGUID ~= playerGUID then
        local definition = bySpellId[event.spellId]
        if definition and (event.type == "SPELL_AURA_APPLIED" or event.type == "SPELL_AURA_REFRESH") and Alerts:IsModeEnabled("incoming") and Alerts:IsModeEffectEnabled("incoming", definition) then
            local now=GetTime and GetTime() or 0; local key="INCOMING:"..definition.key
            if not activeControls[key] or now-activeControls[key] >= 2 then activeControls[key]=now; announce(definition,event,"incoming") end
        end
        return
    end


    if event.sourceGUID ~= playerGUID or event.destGUID == playerGUID then return end
    if event.type == "SPELL_INTERRUPT" then
        if Alerts:IsMasterEnabled() then announceInterrupt(event) end
        return
    end
    local definition=bySpellId[event.spellId]; if not definition then return end
    if event.type == "SPELL_AURA_REMOVED" or event.type == "SPELL_AURA_BROKEN" or event.type == "SPELL_AURA_BROKEN_SPELL" then
        activeControls["OUTGOING:"..definition.key]=nil; return
    end
    if event.type ~= "SPELL_AURA_APPLIED" and event.type ~= "SPELL_AURA_REFRESH" then return end
    if not Alerts:IsModeEnabled("outgoing") or not Alerts:IsModeEffectEnabled("outgoing",definition) then return end
    local now=GetTime and GetTime() or 0; local key="OUTGOING:"..definition.key
    local cfg=Alerts:GetMode("outgoing"); local cooldown=(cfg and tonumber(cfg.cooldown)) or 2
    if activeControls[key] and now-activeControls[key] < cooldown then return end
    activeControls[key]=now; announce(definition,event,"outgoing")
end

if DamageLifeCombatEngine then
    DamageLifeCombatEngine:RegisterSubscriber("ControlAlerts", onCombatEvent, 30)
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function(self, event, addon)
    if event == "ADDON_LOADED" and addon ~= "DamageLife" then return end
    if event == "PLAYER_ENTERING_WORLD" then
        for key in pairs(activeControls) do activeControls[key] = nil end
    end
    ensureSettings(); refreshPlayerGUID()
end)

ensureSettings()
