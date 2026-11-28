


DamageLifeCombatAdvisor = DamageLifeCombatAdvisor or {}
local Advisor = DamageLifeCombatAdvisor

local CAST_SOUND = "Interface\\AddOns\\DamageLife\\Sounds\\Gongs\\CAST.ogg"
local UPDATE_INTERVAL = 0.25

local defaults = {
    cast = { soundInterval = 1.5, quiet = false, enabled = true, locked = true, size = 26, bold = true, color = {1, 0.20, 0.12, 1} },
    crit = { enabled = true, locked = true, size = 20, bold = true, color = {1, 0.82, 0.05, 1} },
}

local important = {
    PRIEST = { HEALER={ [48063]=1,[48071]=1,[48113]=1,[64843]=1 }, DISCIPLINE={ [48063]=1,[48113]=1,[47540]=1 }, HOLY={ [48063]=1,[48113]=1,[64843]=1 }, SHADOW={ [48158]=1,[48045]=1 } },
    PALADIN = { HEALER={ [48782]=1,[48785]=1 }, HOLY={ [48782]=1,[48785]=1 }, RETRIBUTION={ [48806]=1 } },
    SHAMAN = { ANY={ [51514]=1 }, HEALER={ [49273]=1,[49276]=1,[55459]=1 }, RESTORATION={ [49273]=1,[49276]=1,[55459]=1 }, ELEMENTAL={ [60043]=1,[49238]=1,[51505]=1 } },
    DRUID = { ANY={ [33786]=1 }, HEALER={ [48378]=1,[48443]=1,[48441]=1 }, RESTORATION={ [48378]=1,[48443]=1,[48441]=1 }, BALANCE={ [48467]=1,[48461]=1 } },
    MAGE = { ANY={ [118]=1,[12826]=1 }, FROST={ [42842]=1,[42846]=1 }, FIRE={ [42833]=1,[42891]=1 }, ARCANE={ [42846]=1,[42897]=1 } },
    WARLOCK = { ANY={ [6215]=1 }, AFFLICTION={ [47843]=1,[47813]=1 }, DEMONOLOGY={ [47843]=1 }, DESTRUCTION={ [47847]=1,[47843]=1 } },
    HUNTER = { MARKSMANSHIP={ [49050]=1 }, SURVIVAL={ [49052]=1 }, BEAST_MASTERY={ [49048]=1 } },
    WARRIOR = { ARMS={ [47486]=1 }, FURY={ [47488]=1 }, PROTECTION={ [47498]=1 } },
    DEATHKNIGHT = { BLOOD={ [49998]=1 }, FROST={ [51411]=1 }, UNHOLY={ [49930]=1 } },
    ROGUE = { ANY={ [2094]=1 } },
}

local spellModel = {
    PRIEST={school=6,name="Взрыв разума"}, MAGE={school=3,name="Огненный шар"}, WARLOCK={school=6,name="Испепеление"},
    SHAMAN={school=4,name="Лавовый выброс"}, DRUID={school=4,name="Звездный огонь"}, PALADIN={school=2,name="Молот гнева"},
    DEATHKNIGHT={physical=true,name="Удар смерти"}, WARRIOR={physical=true,name="Мощный удар"}, ROGUE={physical=true,name="Отравленный клинок"},
    HUNTER={ranged=true,name="Прицельный выстрел"},
}






local critAbilities = {
 PRIEST_SHADOW={{48127,6},{48158,6}}, PRIEST_DISCIPLINE={{48123,2},{48127,6}}, PRIEST_HOLY={{48123,2},{48127,6}},
 MAGE_FROST={{42842,5},{42914,5}}, MAGE_FIRE={{42833,3},{42891,3}}, MAGE_ARCANE={{42897,7},{44781,7}},
 WARLOCK_AFFLICTION={{47809,6},{59164,6}}, WARLOCK_DEMONOLOGY={{47809,6},{47825,3}}, WARLOCK_DESTRUCTION={{59172,3},{47838,3},{47811,3}},
 SHAMAN_ELEMENTAL={{60043,3},{49238,4}}, SHAMAN_ENHANCEMENT={{17364,"physical"},{60103,"physical"},{49238,4}}, SHAMAN_RESTORATION={{49238,4},{49271,4}},
 DRUID_BALANCE={{48465,7},{48461,4}}, DRUID_FERAL={{48572,"physical"},{48566,"physical"},{48577,"physical"}}, DRUID_RESTORATION={{48465,7},{48461,4}},
 PALADIN_RETRIBUTION={{53385,"physical"},{35395,"physical"},{48806,2}}, PALADIN_PROTECTION={{53595,"physical"},{48827,2}}, PALADIN_HOLY={{48825,2},{48806,2}},
 DEATHKNIGHT_BLOOD={{49998,"physical"},{55262,"physical"}}, DEATHKNIGHT_FROST={{55268,"physical"},{51411,5}}, DEATHKNIGHT_UNHOLY={{55271,"physical"},{49895,6}},
 WARRIOR_ARMS={{47486,"physical"},{47475,"physical"}}, WARRIOR_FURY={{23881,"physical"},{1680,"physical"}}, WARRIOR_PROTECTION={{47488,"physical"},{57823,"physical"}},
 ROGUE_ASSASSINATION={{48666,"physical"},{57993,"physical"}}, ROGUE_COMBAT={{48638,"physical"},{48668,"physical"}}, ROGUE_SUBTLETY={{48691,"physical"},{48657,"physical"}},
 HUNTER_BEAST_MASTERY={{49052,"ranged"},{49045,"ranged"},{61006,"ranged"}}, HUNTER_MARKSMANSHIP={{53209,"ranged"},{49050,"ranged"},{61006,"ranged"}}, HUNTER_SURVIVAL={{60053,"ranged"},{49052,"ranged"},{61006,"ranged"}},
}



local playerClass
local elapsed = 0
local castPreviewUntil = 0
local critPreviewUntil = 0
local activeCastGUID = nil
local activeCastSpellId = nil
local activeCast = nil
local castSequence = 0
local nextCastSoundAt = 0
local initialized = false





local enemyPvpStats = {}
local targetCritObservations = {}
local inspectTooltip
local RESILIENCE_PER_CRIT_PERCENT = 94.3
local RESILIENCE_CRIT_DAMAGE_MULTIPLIER = 2.2
local RESILIENCE_PVP_DAMAGE_MULTIPLIER = 2.0
local ENEMY_STAT_CACHE_TTL = 45


local enemyCacheCleanupElapsed = 0
local targetIsValid
local cleanupEnemyCaches

local function now()
    return GetTime and GetTime() or 0
end

local function ensureSettings()
    DamageLifeDB = DamageLifeDB or {}
    local db = DamageLifeDB.combatAdvisor
    if type(db) ~= "table" then db = {}; DamageLifeDB.combatAdvisor = db end
    for section, defaultsSection in pairs(defaults) do
        db[section] = db[section] or {}
        for key, value in pairs(defaultsSection) do
            if db[section][key] == nil then
                if type(value) == "table" then db[section][key] = {value[1],value[2],value[3],value[4]} else db[section][key] = value end
            end
        end
    end
    return db
end


local function ensureInspectTooltip()
    if inspectTooltip then return inspectTooltip end
    if not CreateFrame then return nil end
    inspectTooltip = CreateFrame("GameTooltip", "DamageLifeInspectStatsTooltip", UIParent, "GameTooltipTemplate")
    inspectTooltip:SetOwner(UIParent, "ANCHOR_NONE")
    inspectTooltip:Hide()
    return inspectTooltip
end

local function firstNumber(text)
    if type(text) ~= "string" then return nil end


    local n = string.match(text, "([%d]+)")
    if not n then return nil end
    return tonumber(n)
end

local function scanResilienceFromInspect(unit, guid)
    if not unit or not guid or not UnitExists(unit) or not UnitIsPlayer(unit) then return nil end
    local tip = ensureInspectTooltip()
    if not tip then return nil end
    local total, foundLines = 0, 0
    for slot = 1, 19 do
        tip:ClearLines()
        local shown = false
        if tip.SetInventoryItem then
            local ok, result = pcall(tip.SetInventoryItem, tip, unit, slot)
            shown = ok and result and (tip:NumLines() or 0) > 0
        end
        if shown then
            local lines = tip:NumLines() or 0
            for i = 1, lines do
                local left = _G["DamageLifeInspectStatsTooltipTextLeft"..i]
                local right = _G["DamageLifeInspectStatsTooltipTextRight"..i]
                local leftText = left and left:GetText() or nil
                local rightText = right and right:GetText() or nil
                local amount = 0
                if type(leftText) == "string" then
                    local lower = string.lower(leftText)
                    if string.find(lower, "resilience", 1, true) or string.find(lower, "устойчив", 1, true) then
                        amount = firstNumber(leftText) or 0
                    end
                end
                if type(rightText) == "string" then
                    local lower = string.lower(rightText)
                    if string.find(lower, "resilience", 1, true) or string.find(lower, "устойчив", 1, true) then
                        amount = firstNumber(rightText) or amount
                    end
                end
                if amount > 0 and amount < 10000 then
                    total = total + amount
                    foundLines = foundLines + 1
                end
            end
        end
    end
    tip:ClearLines(); tip:Hide()
    if foundLines <= 0 then return nil end
    return total, foundLines
end

local function storeEnemyStudy(guid, unit)
    if not guid or not unit or not UnitExists(unit) or not UnitIsPlayer(unit) then return end
    local record = enemyPvpStats[guid] or {}
    record.guid = guid
    record.name = UnitName(unit)
    local _, classToken = UnitClass(unit)
    record.classToken = classToken
    record.level = tonumber(UnitLevel(unit)) or 0
    record.hp = UnitHealth(unit) or 0
    record.maxHp = UnitHealthMax(unit) or 0
    record.armor = nil
    if UnitArmor then
        local ok, base, effective = pcall(UnitArmor, unit)
        if ok then record.armor = tonumber(effective) or tonumber(base) end
    end
    record.gear = record.gear or {}
    record.gearLinks = 0
    for slot = 1, 19 do
        local link
        if GetInventoryItemLink then
            local ok, value = pcall(GetInventoryItemLink, unit, slot)
            if ok then link = value end
        end
        if link then
            record.gearLinks = record.gearLinks + 1
            record.gear[slot] = link
        else
            record.gear[slot] = nil
        end
    end
    record.studyTime = now()
    record.time = now()
    enemyPvpStats[guid] = record
end

function Advisor:OnInspectReady(guid, unit)
    if not guid or not unit then return end
    local targetGUID = UnitGUID and UnitGUID("target") or nil
    if targetGUID ~= guid then return end
    local instanceType = "none"
    if GetInstanceInfo then
        local ok, _, kind = pcall(GetInstanceInfo)
        if ok then instanceType = kind or "none" end
    end




    if instanceType == "pvp" or instanceType == "arena" then return end



    storeEnemyStudy(guid, unit)
end

local function colorString(c)
    return string.format("|cff%02x%02x%02x", math.floor((c[1] or 1)*255), math.floor((c[2] or 1)*255), math.floor((c[3] or 1)*255))
end

local function fontPath()
    if DamageLifeTheme and DamageLifeTheme.GetFontPath then
        local ok, path = pcall(DamageLifeTheme.GetFontPath, DamageLifeTheme)
        if ok and path then return path end
    end
    return "Fonts\\FRIZQT__.TTF"
end

local function applyText(fontString, section)
    local s = ensureSettings()[section]
    fontString:SetFont(fontPath(), tonumber(s.size) or 20, s.bold and "OUTLINE" or "")
    fontString:SetTextColor(s.color[1], s.color[2], s.color[3], s.color[4] or 1)
end

local function createOverlay(name, section, height, y)
    local frame = CreateFrame("Frame", name, UIParent)
    frame:SetSize(720, height); frame:SetPoint("CENTER", UIParent, "CENTER", 0, y)
    frame:SetFrameStrata("TOOLTIP"); frame:SetClampedToScreen(true); frame:EnableMouse(false); frame:SetMovable(true); frame:Hide()
    local text = frame:CreateFontString(nil, "OVERLAY")
    text:SetPoint("CENTER", 0, 0); text:SetWidth(700); text:SetJustifyH("CENTER"); text:SetWordWrap(true)
    frame.text = text
    frame:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" and not ensureSettings()[section].locked then self:StartMoving() end
    end)
    frame:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" and not ensureSettings()[section].locked then
            self:StopMovingOrSizing()
            local x, y1 = self:GetCenter(); local x2, y2 = UIParent:GetCenter()
            if x and y1 and x2 and y2 then
                local db = ensureSettings()[section]; db.x = x-x2; db.y = y1-y2
            end
        end
    end)
    return frame
end

local castOverlay = createOverlay("DamageLifeCastAlert", "cast", 120, 115)
local critOverlay = createOverlay("DamageLifeCritAdvisor", "crit", 190, -100)

local function restorePosition(frame, section)
    if DamageLifeCombatReview then DamageLifeCombatReview:RestorePosition(frame) end
    local db = ensureSettings()[section]
    frame:ClearAllPoints(); frame:SetPoint("CENTER", UIParent, "CENTER", db.x or 0, db.y or (section=="cast" and 115 or -100))
end

local function classFromGUID(guid)
    if not guid then return nil end
    if GetPlayerInfoByGUID then
        local ok, _, token = pcall(GetPlayerInfoByGUID, guid)
        if ok and token and token ~= "" then return token end
    end
    local units = {"target", "focus", "mouseover"}
    for i=1,40 do units[#units+1] = "nameplate"..i end
    for i=1,4 do units[#units+1] = "party"..i end
    for i=1,#units do
        local unit = units[i]
        if UnitExists(unit) and UnitGUID(unit) == guid then local _, token = UnitClass(unit); return token end
    end
end

local function unitForGUID(guid)
    if not guid then return nil end
    local units = {"target", "focus", "mouseover"}
    for i=1,40 do units[#units+1] = "nameplate"..i end
    for i=1,4 do units[#units+1] = "party"..i end
    for i=1,#units do if UnitExists(units[i]) and UnitGUID(units[i]) == guid then return units[i] end end
end

local function specForGUID(guid, classToken, unit)
    if DamageLifeDPSRuntime and DamageLifeDPSRuntime.GetTargetSpec then
        local spec, cachedClass = DamageLifeDPSRuntime.GetTargetSpec(guid)
        if spec and (not cachedClass or cachedClass == classToken) then return spec end
    end
    if unit and targetWindowDetectSpec then
        local ok, spec = pcall(targetWindowDetectSpec, unit, guid, classToken)
        if ok and spec then return spec end
    end
end

local function roleForSpec(classToken, spec)
    if DamageLifeSpecDatabase and DamageLifeSpecDatabase.byId and classToken and spec then
        local entry = DamageLifeSpecDatabase.byId[classToken.."_"..spec]
        if entry and entry.role then return entry.role end
    end
    if classToken == "PALADIN" and spec == "HOLY" then return "HEALER" end
    if spec == "HOLY" or spec == "DISCIPLINE" or spec == "RESTORATION" then return "HEALER" end
    return "DAMAGER"
end

local function isImportant(classToken, spec, spellId)
    local classData = important[classToken]
    if not classData or not spellId then return false end




    if spec and classData[spec] and classData[spec][spellId] then return true end
    if classData.ANY and classData.ANY[spellId] then return true end
    if roleForSpec(classToken, spec) == "HEALER" and classData.HEALER and classData.HEALER[spellId] then return true end
    for key, spells in pairs(classData) do
        if key ~= "ANY" and type(spells) == "table" and spells[spellId] then return true end
    end
    return false
end



local importantByName = {}
for class,groups in pairs(important) do
    importantByName[class]={}
    for _,spells in pairs(groups) do
        for id in pairs(spells) do
            local name=GetSpellInfo(id)
            if name then importantByName[class][name]=id end
        end
    end
end
local function readTargetCast(unit)
    unit=unit or "target"
    local name,rank,text,texture,startTime,endTime,trade,castID,blocked
    if UnitCastingInfo then
        name,rank,text,texture,startTime,endTime,trade,castID,blocked=UnitCastingInfo(unit)
        if name then return {name=name,startTime=startTime,endTime=endTime,castID=castID,blocked=blocked} end
    end
    if UnitChannelInfo then
        name,rank,text,texture,startTime,endTime,trade,blocked=UnitChannelInfo(unit)
        if name then return {name=name,startTime=startTime,endTime=endTime,blocked=blocked,channel=true} end
    end
end

local function playCastSound(context)




    if DamageLifeAbilitySounds and DamageLifeAbilitySounds.PlayNotification then
        local ok, result = pcall(DamageLifeAbilitySounds.PlayNotification, DamageLifeAbilitySounds, "CONTROL", false, context)
        if ok then return result and true or false end
    end
    if not PlaySoundFile then return false end
    local ok, result = pcall(PlaySoundFile, CAST_SOUND, "Master")
    if ok and result ~= false then return true end
    ok, result = pcall(PlaySoundFile, CAST_SOUND, "SFX")
    return ok and result ~= false
end

local function showCastAlert(sourceName, classToken, spellName, spec, guid, spellId, unit)
    unit=unit or "target"
    local db = ensureSettings().cast
    if not db.enabled then return end
    if not DamageLifeDB or DamageLifeDB.enabled==false then return end
    local t = now()
    local observed=readTargetCast(unit)
    if observed and observed.name~=spellName then return end
    if observed and observed.blocked and observed.blocked~=0 then return end
    if activeCast and activeCastGUID==guid and activeCast.name==spellName then
        if not observed or ((observed.castID and observed.castID==activeCast.castID) or (not observed.castID and observed.startTime==activeCast.startTime)) then return end
    end
    castSequence=castSequence+1
    activeCast=observed or {name=spellName}
    activeCast.unit=unit
    activeCast.token=castSequence
    activeCast.seenAt=t
    nextCastSoundAt=t+Advisor:GetCastSoundInterval()
    local message = colorString(db.color)..(unit=="focus" and "ФОКУС: ВАЖНЫЙ КАСТ" or "ЦЕЛЬ: ВАЖНЫЙ КАСТ").."|r\n"..tostring(sourceName or "Враг")..": "..tostring(spellName or "важная способность")
    activeCastGUID = guid
    activeCastSpellId = tonumber(spellId) or nil
    applyText(castOverlay.text, "cast")
    activeCast.message=message
    castOverlay.text:SetText(message)
    if DamageLifeCombatReview and DamageLifeCombatReview:Place(castOverlay)==false then castOverlay:Hide();return end
    castOverlay:Show()
    castPreviewUntil = 0
    local own=Advisor:InterruptStatus(unit)
    if own.state=="READY" and not own.alternative then playCastSound({guid=guid,kind="CAST",castToken=activeCast.token}) end
end

targetIsValid = function()
    local attack=UnitCanAttack("player", "target")
    return UnitExists("target") and UnitIsPlayer("target") and attack and attack~=0
end

local function getEnemyPvpStats()
    if not targetIsValid or not targetIsValid() then return nil end
    local guid = UnitGUID and UnitGUID("target") or nil
    if not guid then return nil end
    local record = enemyPvpStats[guid]
    if type(record) ~= "table" then return nil end
    return record
end




local function recordTargetCritObservation(event)
    if type(event) ~= "table" then return end
    if not targetIsValid or not targetIsValid() then return end
    local playerGUID = UnitGUID and UnitGUID("player") or nil
    local targetGUID = UnitGUID and UnitGUID("target") or nil
    if not playerGUID or not targetGUID then return end
    if event.sourceGUID ~= playerGUID or event.destGUID ~= targetGUID then return end

    local eventType = event.type
    if eventType ~= "SWING_DAMAGE" and eventType ~= "SPELL_DAMAGE" and eventType ~= "RANGE_DAMAGE" then return end

    local record = targetCritObservations[targetGUID]
    if type(record) ~= "table" then
        record = { total = 0, crits = 0, time = now() }
        targetCritObservations[targetGUID] = record
    end
    record.total = (tonumber(record.total) or 0) + 1
    if event.critical then record.crits = (tonumber(record.crits) or 0) + 1 end
    record.time = now()


    if record.total > 200 then
        record.total = math.floor(record.total * 0.75)
        record.crits = math.min(record.total, math.floor((tonumber(record.crits) or 0) * 0.75))
    end
end

local function getPlayerCrit(mode)
    if mode == "physical" then
        if GetCritChance then return tonumber(GetCritChance()) or 0 end
    elseif mode == "ranged" then
        if GetRangedCritChance then return tonumber(GetRangedCritChance()) or 0 end
    else
        if GetSpellCritChance then return tonumber(GetSpellCritChance(tonumber(mode) or 3)) or 0 end
    end
    return 0
end

local function findActiveProc()
    local ids = { [10060]="Power Infusion", [16166]="Elemental Mastery", [12042]="Arcane Power", [11129]="Combustion", [12472]="Icy Veins", [31884]="Avenging Wrath", [2825]="Bloodlust", [32182]="Heroism", [26297]="Berserking", [60302]="Greatness", [60303]="Greatness", [60304]="Greatness", [60305]="Greatness", [60064]="Mirror of Truth", [59620]="Nevermelting Ice Crystal", [54758]="Hyperspeed Accelerators" }
    for i=1,40 do
        local name, _, _, _, _, _, _, _, _, spellId = UnitAura("player", i, "HELPFUL")
        if not name then break end
        if spellId and ids[spellId] then return ids[spellId] end
    end
end

local function playerSpec()
    if DamageLifeTW and DamageLifeTW.targetWindowReadPlayerSpec then
        local ok, spec = pcall(DamageLifeTW.targetWindowReadPlayerSpec)
        if ok and spec then return string.upper(tostring(spec)) end
    end
    return nil
end


local learnedBooks
function Advisor:InvalidateAbilities() learnedBooks=nil end
function Advisor:Learned(id, pet)
    if not learnedBooks then
        learnedBooks={spell={},pet={}}
        if GetSpellName then
            for _,book in ipairs({"spell","pet"}) do
                local limit=book=="pet" and 100 or 1024
                for index=1,limit do
                    local name=GetSpellName(index,book)
                    if not name then break end
                    learnedBooks[book][name]=index
                end
            end
        end
    end
    local name=GetSpellInfo(id)
    local book=pet and "pet" or "spell"
    local slot=name and learnedBooks[book][name]
    if slot then return name,slot,book end
    return nil
end

local function getCritCandidates()
    local spec=playerSpec()
    local list=critAbilities[(playerClass or "").."_"..(spec or "")] or {}
    local result={}
    for _,item in ipairs(list) do
        local name=Advisor:Learned(item[1])
        if name then result[#result+1]={name=name,spellId=item[1],crit=getPlayerCrit(item[2]),mode=item[2]} end
    end
    return result,spec
end
Advisor.GetCritCandidates=getCritCandidates
Advisor.observedCrits={}
function Advisor:RecordCrit(event)
    if event.sourceGUID~=UnitGUID("player") or event.destGUID~=UnitGUID("target") or not event.critical
        or (event.type~="SPELL_DAMAGE" and event.type~="RANGE_DAMAGE") then return end
    local amount=tonumber(event.amount)
    if not amount or amount<=0 then return end
    local guid=event.destGUID
    if self.critGUID~=guid then self.observedCrits={};self.critGUID=guid end
    local key=event.spellName or GetSpellInfo(event.spellId)
    if not key then return end
    local entry=self.observedCrits[key]
    if not entry or now()-(entry.started or entry.time)>30 then entry={count=0,low=amount,high=amount,started=now()};self.observedCrits[key]=entry end
    entry.count=math.min(99,entry.count+1);entry.low=math.min(entry.low,amount);entry.high=math.max(entry.high,amount);entry.time=now()
end

local function updateCrit()
    local db = ensureSettings().crit
    if now() < critPreviewUntil then return end
    if not db.enabled or DamageLifeDB.enabled==false or UnitIsDeadOrGhost("player") or not targetIsValid() then critOverlay:Hide(); return end
    local candidates, spec = getCritCandidates()
    if #candidates == 0 then critOverlay:Hide(); return end
    local targetName = UnitName("target") or "Цель"
    local text = colorString(db.color).."КРИТ ПО ЦЕЛИ: "..targetName.."|r"
    if spec then text = text.." ["..(DamageLifeCombatReview and DamageLifeCombatReview:SpecName(spec) or "специализация").."]" end
    for index=1,math.min(4,#candidates) do
        local item = candidates[index]
        text = text..string.format("\n%d) %s", index, item.name)
        text = text..string.format("\n   Базовый шанс крита: %.2f%%", item.crit)
        local sample=Advisor.critGUID==UnitGUID("target") and Advisor.observedCrits[item.name]
        if sample and sample.count>=3 and now()-(sample.started or sample.time)<=30 then
            text=text..string.format("\n   Наблюдаемые криты: %.0f–%.0f (%d); не прогноз",sample.low,sample.high,sample.count)
        else text=text.."\n   Урон: нет данных — недостаточно наблюдений" end
    end
    local proc = findActiveProc()
    if proc then text = text.."\nПРОК: "..proc end
    applyText(critOverlay.text, "crit"); critOverlay.text:SetText(text); if DamageLifeCombatReview and DamageLifeCombatReview:Place(critOverlay)==false then critOverlay:Hide();return end;critOverlay:Show()
end


function Advisor:Refresh(forceLayout)
    ensureSettings()
    if UnitClass then local _, token = UnitClass("player"); playerClass = token end
    applyText(castOverlay.text, "cast"); applyText(critOverlay.text, "crit")
    if not initialized or forceLayout then
        restorePosition(castOverlay, "cast"); restorePosition(critOverlay, "crit")
        castOverlay:EnableMouse(not ensureSettings().cast.locked)
        critOverlay:EnableMouse(not ensureSettings().crit.locked)
        initialized = true
    end
end

function Advisor:GetCastSoundInterval()
    local value=tonumber(ensureSettings().cast.soundInterval)
    if value~=1.5 and value~=2 and value~=3 then value=1.5 end
    return value
end
function Advisor:SetCastSoundInterval(value)
    if value~=1.5 and value~=2 and value~=3 then return false end
    ensureSettings().cast.soundInterval=value
    nextCastSoundAt=now()+value
    return true
end
function Advisor:SetCastQuiet(value)
    ensureSettings().cast.quiet=value and true or false
    nextCastSoundAt=now()+self:GetCastSoundInterval()
end

function Advisor:SetEnabled(section, enabled)
    ensureSettings()[section].enabled = enabled and true or false
    if not enabled then if section == "cast" then castOverlay:Hide() else critOverlay:Hide() end end
end

function Advisor:SetLocked(section, locked)
    ensureSettings()[section].locked = locked and true or false
    local frame = section == "cast" and castOverlay or critOverlay



    frame:EnableMouse(not ensureSettings()[section].locked)
end

function Advisor:SetSize(section, size)
    ensureSettings()[section].size = math.max(12, math.min(48, tonumber(size) or 20))
    applyText(section == "cast" and castOverlay.text or critOverlay.text, section)
end

function Advisor:SetBold(section, bold)
    ensureSettings()[section].bold = bold and true or false
    applyText(section == "cast" and castOverlay.text or critOverlay.text, section)
end

function Advisor:SetColor(section, r, g, b, a)
    local c = ensureSettings()[section].color
    c[1], c[2], c[3], c[4] = r or 1, g or 1, b or 1, a or 1
    applyText(section == "cast" and castOverlay.text or critOverlay.text, section)
end

function Advisor:Preview(section, silent)
    local db = ensureSettings()[section]
    if section == "cast" then
        applyText(castOverlay.text, "cast")
        castOverlay.text:SetText(colorString(db.color).."!!! СБЕЙТЕ КАСТ !!!|r\nTest (PRIEST — HOLY)\nВеликое исцеление")
        restorePosition(castOverlay, "cast"); castOverlay:EnableMouse(not db.locked); castOverlay:Show(); castPreviewUntil = now() + 4; if not silent then playCastSound() end
    else
        applyText(critOverlay.text, "crit")
        critOverlay.text:SetText(colorString(db.color).."КРИТ ПО ЦЕЛИ: 42.50%|r\n1) Испепеление\n   Шанс крита: 42.50%\n   Урон: нет данных — демонстрация\n2) Огненный шар\n   Шанс крита: 42.50%\n   Урон: нет данных — демонстрация\n3) Поджигание\n   Шанс крита: 42.50%\n   Урон: нет данных — демонстрация")
        restorePosition(critOverlay, "crit"); critOverlay:EnableMouse(not db.locked); critOverlay:Show(); critPreviewUntil = now() + 4
    end
end

function Advisor:SetLayoutPreview(enabled)
    self.layoutPreview=enabled
    if enabled then self:Preview("cast",true); self:Preview("crit",true)
    else castPreviewUntil,critPreviewUntil=0,0; castOverlay:StopMovingOrSizing(); critOverlay:StopMovingOrSizing(); castOverlay:Hide(); critOverlay:Hide() end
end

function Advisor:TestSound()
    return playCastSound()
end

function Advisor:ResetPosition(section)
    local frame = section == "cast" and castOverlay or critOverlay
    local db = ensureSettings()[section]
    db.x, db.y = 0, section == "cast" and 115 or -100
    frame:ClearAllPoints(); frame:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
end

function Advisor:ResetRuntime()
    self.observedCrits={};self.critGUID=nil;self:InvalidateAbilities()
    wipe(enemyPvpStats)
    wipe(targetCritObservations)
    activeCastGUID, activeCastSpellId = nil, nil
    activeCast=nil; nextCastSoundAt=0
    castPreviewUntil, critPreviewUntil = 0, 0
    enemyCacheCleanupElapsed = 0
    castOverlay:Hide(); critOverlay:Hide()
end

SLASH_DAMAGELIFECASTTEST1 = "/dlcasttest"
SlashCmdList["DAMAGELIFECASTTEST"] = function() Advisor:Preview("cast") end
SLASH_DAMAGELIFECRITTEST1 = "/dlcrittest"
SlashCmdList["DAMAGELIFECRITTEST"] = function() Advisor:Preview("crit") end
SLASH_DAMAGELIFECASTSOUND1 = "/dlcastsound"
SlashCmdList["DAMAGELIFECASTSOUND"] = function()
    local result = Advisor:TestSound()
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(result and "|cff00ff00DamageLife: CAST.ogg запущен.|r" or "|cffff3333DamageLife: CAST.ogg не удалось запустить.|r") end
end

local function hideCastAlert(expectedGUID, expectedSpellId)
    if expectedGUID and activeCastGUID and expectedGUID ~= activeCastGUID then return end
    if expectedSpellId and activeCastSpellId and tonumber(expectedSpellId) ~= tonumber(activeCastSpellId) then return end
    activeCastGUID = nil
    activeCastSpellId = nil
    activeCast=nil; nextCastSoundAt=0
    castOverlay:Hide()
end

local function activeCastStillRunning()
    if not activeCastGUID or not activeCast then return false end
    local unit=activeCast.unit or "target"
    local cfg=Advisor:TacticalSettings()
    if not DamageLifeDB or DamageLifeDB.enabled==false or not ensureSettings().cast.enabled
        or UnitIsDeadOrGhost("player") or not UnitExists(unit) or UnitGUID(unit)~=activeCastGUID
        or not UnitCanAttack("player",unit) or (unit=="focus" and cfg.focus~=true) or (unit=="target" and cfg.target==false) then
        hideCastAlert();return false
    end
    local observed=readTargetCast(unit)
    if not observed or (observed.blocked and observed.blocked~=0) or observed.name~=activeCast.name
        or (observed.castID and activeCast.castID and observed.castID~=activeCast.castID)
        or (observed.endTime and observed.endTime<=now()*1000) then hideCastAlert();return false end
    activeCast.endTime=observed.endTime;activeCast.startTime=observed.startTime
    local own=Advisor:InterruptStatus(unit)
    castOverlay.text:SetText(activeCast.message.."\n"..Advisor:StatusText(own)..(Advisor.secondaryCast or ""))
    castOverlay:SetHeight(math.max(120,castOverlay.text:GetStringHeight()+16))
    if DamageLifeCombatReview and DamageLifeCombatReview:Place(castOverlay)==false then castOverlay:Hide() else castOverlay:Show() end
    return true
end
function Advisor:IsCastAlertActive(guid,token,repeatCast)
    if repeatCast and (ensureSettings().cast.quiet or DamageLifeDB.notificationDetail=="IMPORTANT") then return false end
    if not (activeCast and activeCastGUID==guid and activeCast.token==token and castPreviewUntil==0 and not self.layoutPreview and activeCastStillRunning()) then return false end
    local own=self:InterruptStatus(activeCast.unit)
    return own.state=="READY" and not own.alternative
end
local function processTargetUnitCast()
    if castPreviewUntil>now() or Advisor.layoutPreview then return end
    if not DamageLifeDB or DamageLifeDB.enabled==false or UnitIsDeadOrGhost("player") then hideCastAlert();return end
    local cfg=Advisor:TacticalSettings()
    local candidates={}
    for _,unit in ipairs({"target","focus"}) do
        if ((unit=="target" and cfg.target~=false) or (unit=="focus" and cfg.focus==true)) and UnitExists(unit)
            and UnitIsPlayer(unit) and UnitCanAttack("player",unit) and not UnitIsDeadOrGhost(unit) then
            local observed=readTargetCast(unit)
            local class=select(2,UnitClass(unit))
            local id=observed and importantByName[class] and importantByName[class][observed.name]
            if id and (not observed.blocked or observed.blocked==0) and (not observed.endTime or observed.endTime>now()*1000) then
                local guid=UnitGUID(unit);local spec=specForGUID(guid,class,unit)
                if not candidates[1] or candidates[1].guid~=guid then
                    candidates[#candidates+1]={unit=unit,guid=guid,class=class,spec=spec,id=id,cast=observed,priority=(roleForSpec(class,spec)=="HEALER" or (important[class] and important[class].HEALER and important[class].HEALER[id])) and 2 or 1}
                end
            end
        end
    end
    table.sort(candidates,function(a,b)
        if a.priority~=b.priority then return a.priority>b.priority end
        if a.guid==activeCastGUID then return true end
        if b.guid==activeCastGUID then return false end
        return a.unit=="target"
    end)
    local best=candidates[1]
    Advisor.secondaryCast=candidates[2] and ("\nТакже "..(candidates[2].unit=="focus" and "фокус: " or "цель: ")..candidates[2].cast.name) or ""
    if not best then hideCastAlert();return end
    showCastAlert(UnitName(best.unit),best.class,best.cast.name,best.spec,best.guid,best.id,best.unit)
    activeCastStillRunning()
end
local function onCombatEvent(event)
    if not event then return end
    if event.type=="SPELL_INTERRUPT" then hideCastAlert(event.destGUID,event.extraSpellId)
    elseif event.type=="UNIT_DIED" then hideCastAlert(event.destGUID)
    elseif event.type=="SPELL_CAST_START" then processTargetUnitCast() end
end

if DamageLifeCombatEngine then DamageLifeCombatEngine:RegisterSubscriber("CombatAdvisor", function(event)
    recordTargetCritObservation(event)
    Advisor:RecordCrit(event)
    onCombatEvent(event)
end, 45) end

cleanupEnemyCaches = function()
    local current = now()
    local kept = 0
    for guid, record in pairs(enemyPvpStats) do
        if not record or current - (record.time or record.studyTime or current) > 300 then
            enemyPvpStats[guid] = nil
        else
            kept = kept + 1
        end
    end
    for guid, record in pairs(targetCritObservations) do
        if not record or current - (record.time or current) > 180 then
            targetCritObservations[guid] = nil
        end
    end

    if kept > 60 then
        local oldestGuid, oldestTime
        for guid, record in pairs(enemyPvpStats) do
            local t = record and (record.time or record.studyTime) or 0
            if not oldestTime or t < oldestTime then oldestGuid, oldestTime = guid, t end
        end
        if oldestGuid then enemyPvpStats[oldestGuid] = nil end
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("INSPECT_READY")
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
eventFrame:RegisterEvent("UNIT_AURA")
eventFrame:RegisterEvent("UNIT_SPELLCAST_START")
eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
eventFrame:RegisterEvent("UNIT_SPELLCAST_STOP")
eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_UPDATE")
eventFrame:RegisterEvent("UNIT_SPELLCAST_DELAYED")
eventFrame:RegisterEvent("UNIT_SPELLCAST_INTERRUPTIBLE")
eventFrame:RegisterEvent("UNIT_SPELLCAST_NOT_INTERRUPTIBLE")
eventFrame:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
eventFrame:RegisterEvent("UNIT_SPELLCAST_FAILED")
for _,event in ipairs({"PLAYER_FOCUS_CHANGED","SPELLS_CHANGED","PLAYER_TALENT_UPDATE","ACTIVE_TALENT_GROUP_CHANGED","UPDATE_SHAPESHIFT_FORM","UNIT_PET","PLAYER_DEAD","PLAYER_ALIVE","PLAYER_UNGHOST","DISPLAY_SIZE_CHANGED"}) do eventFrame:RegisterEvent(event) end
eventFrame:SetScript("OnEvent",function(self,event,unit,spellName,rank,castID)
    if event=="UNIT_AURA" and unit~="player" and unit~="target" and unit~="focus" then return end
    if event=="UNIT_PET" and unit~="player" then return end
    if event=="INSPECT_READY" then Advisor:OnInspectReady(unit,"target");return end
    if event=="PLAYER_ENTERING_WORLD" then Advisor:ResetRuntime();Advisor:RestoreTactical() end
    if event=="SPELLS_CHANGED" or event=="PLAYER_TALENT_UPDATE" or event=="ACTIVE_TALENT_GROUP_CHANGED" or event=="UPDATE_SHAPESHIFT_FORM" or event=="UNIT_PET" then
        Advisor:InvalidateAbilities();Advisor.observedCrits={}
    end
    if event=="PLAYER_TARGET_CHANGED" then Advisor.observedCrits={};Advisor.critGUID=nil end
    if event=="PLAYER_DEAD" then Advisor:ResetRuntime() end
    if event=="UNIT_SPELLCAST_INTERRUPTED" or event=="UNIT_SPELLCAST_FAILED" or event=="UNIT_SPELLCAST_STOP" or event=="UNIT_SPELLCAST_CHANNEL_STOP" then
        if activeCast and activeCast.unit==unit and (not castID or not activeCast.castID or castID==activeCast.castID) then
            local observed=readTargetCast(unit)
            if event~="UNIT_SPELLCAST_STOP" or not (observed and observed.channel) then hideCastAlert(UnitGUID(unit));return end
        end
    end
    if event:find("UNIT_SPELLCAST",1,true) and unit~="target" and unit~="focus" then return end
    Advisor:Refresh();processTargetUnitCast();updateCrit()
end)
eventFrame:SetScript("OnUpdate", function(self, dt)
    local delta = dt or 0
    elapsed = elapsed + delta
    enemyCacheCleanupElapsed = enemyCacheCleanupElapsed + delta
    if elapsed < UPDATE_INTERVAL then return end
    elapsed = 0
    local current = now()
    if Advisor.UpdateTactical then Advisor:UpdateTactical() end
    if enemyCacheCleanupElapsed >= 30 then
        enemyCacheCleanupElapsed = 0
        cleanupEnemyCaches()
    end
    if Advisor.layoutPreview then return end
    if castOverlay:IsShown() and castPreviewUntil > 0 and current >= castPreviewUntil then castOverlay:Hide(); castPreviewUntil = 0; castOverlay:EnableMouse(not ensureSettings().cast.locked) end
    processTargetUnitCast()
    if activeCastGUID and castPreviewUntil==0 and activeCastStillRunning() and current>=nextCastSoundAt and not ensureSettings().cast.quiet and DamageLifeDB.notificationDetail~="IMPORTANT" then
        nextCastSoundAt=current+Advisor:GetCastSoundInterval()
        if Advisor:IsCastAlertActive(activeCastGUID,activeCast.token,true) then playCastSound({guid=activeCastGUID,kind="CAST",castToken=activeCast.token,repeatCast=true}) end
    end
    if critOverlay:IsShown() and critPreviewUntil > 0 and current >= critPreviewUntil then critOverlay:Hide(); critPreviewUntil = 0; critOverlay:EnableMouse(not ensureSettings().crit.locked) end
    if not DamageLifeDB or DamageLifeDB.enabled == false then return end
    local okRefresh, refreshError = pcall(Advisor.Refresh, Advisor)
    local okCrit, critError = pcall(updateCrit)
    if DamageLifeCompletion then
        if not okRefresh then DamageLifeCompletion:RecordError(refreshError) end
        if not okCrit then DamageLifeCompletion:RecordError(critError) end
    end
    if DamageLifeDB and DamageLifeDB.debug and DEFAULT_CHAT_FRAME then
        if not okRefresh then DEFAULT_CHAT_FRAME:AddMessage("|cffff5555DamageLife Advisor Refresh:|r " .. tostring(refreshError)) end
        if not okCrit then DEFAULT_CHAT_FRAME:AddMessage("|cffff5555DamageLife Crit Advisor:|r " .. tostring(critError)) end
    end
end)


local attackProbes={WARRIOR={47486,23881,47488,47450},ROGUE={48638,48657,48666},DEATHKNIGHT={49998,49930},PALADIN={35395,53595,20271},HUNTER={49052,49045},MAGE={42842,42833,42897},WARLOCK={47809,47838},PRIEST={48127,48123},SHAMAN={17364,49238},DRUID={48572,48566,48461}}
local interruptProbes={WARRIOR={6552,72},ROGUE={1766},DEATHKNIGHT={47528},SHAMAN={57994},MAGE={2139},DRUID={16979},WARLOCK={19647}}
local stopProbes={PALADIN={10308,48827},PRIEST={15487},HUNTER={34490,19577},WARLOCK={47847},DRUID={8983,49802},WARRIOR={12809,46968},ROGUE={8643},DEATHKNIGHT={47476}}
function Advisor:TacticalSettings()
    DamageLifeDB.tactical=DamageLifeDB.tactical or {}
    return DamageLifeDB.tactical
end
function Advisor:AbilityState(id,unit,pet)
    local name,index,book=self:Learned(id,pet)
    if not name then return nil end
    local range=IsSpellInRange and IsSpellInRange(index,book,unit)
    local start,duration,enabled
    if GetSpellCooldown then start,duration,enabled=GetSpellCooldown(index,book) end
    local usable,noPower
    if IsUsableSpell then usable,noPower=IsUsableSpell(name) end
    if pet and (not UnitExists("pet") or UnitIsDeadOrGhost("pet")) then return nil end
    local left=start and duration and math.max(0,start+duration-now())
    local state="UNKNOWN"
    if range==0 then state="RANGE"
    elseif left and left>0 then state="CD"
    elseif not pet and noPower then state="RESOURCE"
    elseif not pet and (usable==false or usable==0) then state="UNUSABLE"
    elseif range==1 and left==0 and enabled==1 and not pet and (usable==true or usable==1) then state="READY" end
    return {name=name,id=id,state=state,remaining=left,range=range,pet=pet}
end
function Advisor:InterruptStatus(unit)
    local class=select(2,UnitClass("player"))
    local best
    local priority={READY=6,CD=5,RESOURCE=4,RANGE=3,UNUSABLE=2,UNKNOWN=1}
    for _,id in ipairs(interruptProbes[class] or {}) do
        local entry=self:AbilityState(id,unit,class=="WARLOCK")
        if entry and (not best or priority[entry.state]>priority[best.state]) then best=entry end
    end
    if best then return best end
    for _,id in ipairs(stopProbes[class] or {}) do
        local entry=self:AbilityState(id,unit,false)
        if entry then entry.alternative=true;return entry end
    end
    return {state="UNKNOWN",name="Прерывание не найдено"}
end
function Advisor:StatusText(entry)
    local status={READY="готово по API",RANGE="вне дистанции",RESOURCE="не хватает ресурса",UNUSABLE="недоступно в текущем состоянии",UNKNOWN="нет данных — доступность неизвестна"}
    local text=entry.state=="CD" and string.format("КД: %.1f с",entry.remaining or 0) or status[entry.state]
    if entry.alternative then text="Контроль/немота: "..text.."; срабатывание не гарантировано" end
    return (entry.name or "Прерывание")..": "..text
end
function Advisor:AttackRange(unit)
    local class=select(2,UnitClass("player"))
    local custom=tonumber(self:TacticalSettings().rangeSpell)
    local spec=playerSpec()
    local candidates=critAbilities[(class or "").."_"..(spec or "")] or {}
    local list=custom and {custom} or {}
    if not custom then
        for _,item in ipairs(candidates) do list[#list+1]=item[1] end
        if #list==0 then list=attackProbes[class] or {} end
    end
    for _,id in ipairs(list) do
        local name,index,book=self:Learned(id)
        if name then
            local value=IsSpellInRange and IsSpellInRange(index,book,unit)
            if value==1 then return true,name end
            if value==0 then return false,name end
            return nil,name
        end
    end
    return nil

end
local breakableIDs={118,12826,28272,28271,61305,61721,61780,5782,6215,5484,17928,6358,20066,51514,6770,51724,2094,1776,19503,19386,49012,3355,14309,14308,2637,18658}

local defenseKinds={[642]="ALL",[45438]="ALL",[1022]="PHYSICAL",[5599]="PHYSICAL",[10278]="PHYSICAL",[23920]="REFLECT",[59725]="REFLECT"}
local breakableNames,defenseNames={},{}
for _,id in ipairs(breakableIDs) do local name=GetSpellInfo(id);if name then breakableNames[name]=true end end
for id,kind in pairs(defenseKinds) do local name=GetSpellInfo(id);if name then defenseNames[name]=kind end end
function Advisor:TargetSafety(unit)
    local labels={ALL="Иммунитет к физическому и магическому урону",PHYSICAL="Иммунитет к физическому урону",MAGIC="Иммунитет к магическому урону",REFLECT="Отражение заклинаний"}
    local result={};local cc
    for _,filter in ipairs({"HARMFUL","HELPFUL"}) do
        for i=1,40 do
            local name,_,_,_,_,_,_,_,_,legacyID,spellID=UnitAura(unit,i,filter)
            local id=type(spellID)=="number" and spellID or type(legacyID)=="number" and legacyID or nil
            if not name then break end
            if filter=="HARMFUL" and breakableNames[name] then cc=name end
            local kind=filter=="HELPFUL" and (defenseKinds[id] or defenseNames[name])
            if kind then result[kind]=labels[kind] end
        end
    end
    return cc,result
end
local magicDamageIDs={[53595]=true,[55268]=true,[57993]=true,[60053]=true,[49045]=true,[60103]=true}
function Advisor:DamageFamily()
    local candidates=self.GetCritCandidates();local physical,magic=false,false
    for _,entry in ipairs(candidates) do
        if not magicDamageIDs[entry.spellId] and (entry.mode=="physical" or entry.mode=="ranged") then physical=true else magic=true end
    end
    return physical,magic
end
function Advisor:SafetyText(unit)
    local cc,kinds=self:TargetSafety(unit)
    if self:TacticalSettings().targetSafety==false then kinds={} end
    local guid=UnitGUID(unit); if self.safetyGUID~=guid then self.safetyGUID=guid;self.safetySeen={} end
    self.safetySeen=self.safetySeen or {}
    for kind in pairs(self.safetySeen) do if not kinds[kind] then self.safetySeen[kind]=nil end end
    local lines={};if cc then lines[#lines+1]="|cffffcc33Контроль — осторожно: "..cc.."|r" end
    local physical,magic=self:DamageFamily()
    for _,kind in ipairs({"ALL","PHYSICAL","MAGIC","REFLECT"}) do
        if kinds[kind] and (kind=="ALL" or ((kind=="MAGIC" or kind=="REFLECT") and magic) or (kind=="PHYSICAL" and physical) or (not physical and not magic)) then
            if not self.safetySeen[kind] then self.safetySeen[kind]=now() end
            if now()-self.safetySeen[kind]<3 then lines[#lines+1]="|cffff7c30"..kinds[kind].."|r" end
        end
    end
    return table.concat(lines,"\n"),cc
end
local tacticalFrame=CreateFrame("Frame","DamageLifeTacticalStatus",UIParent)
tacticalFrame:SetSize(540,76);tacticalFrame:SetPoint("CENTER",UIParent,"CENTER",0,-240)
tacticalFrame:SetFrameStrata("HIGH");tacticalFrame:SetClampedToScreen(true);tacticalFrame:SetMovable(true);tacticalFrame:RegisterForDrag("LeftButton")
tacticalFrame.text=tacticalFrame:CreateFontString(nil,"OVERLAY","GameFontNormal")
tacticalFrame.text:SetAllPoints();tacticalFrame.text:SetJustifyH("LEFT")
tacticalFrame:SetScript("OnDragStart",function(self) if Advisor.layoutPreview or Advisor:TacticalSettings().locked==false then self:StartMoving() end end)
tacticalFrame:SetScript("OnDragStop",function(self)
    self:StopMovingOrSizing();local x,y=self:GetCenter();local cx,cy=UIParent:GetCenter()
    if x and cx then local cfg=Advisor:TacticalSettings();cfg.x=x-cx;cfg.y=y-cy end
end)
tacticalFrame:Hide()
function Advisor:UpdateTactical()
    local cfg=self:TacticalSettings()
    if self.layoutPreview then
        local sample="Дистанция и защиты текущей цели / образец"
        tacticalFrame:EnableMouse(true)
        if tacticalFrame.lastText~=sample then tacticalFrame.text:SetFont(fontPath(),16,"OUTLINE");tacticalFrame.text:SetText(sample);tacticalFrame.lastText=sample end
        tacticalFrame:Show();return
    end
    tacticalFrame:EnableMouse(cfg.locked==false)
    if not DamageLifeDB.enabled or cfg.enabled==false or UnitIsDeadOrGhost("player") or (DamageLifeCombatReview and not DamageLifeCombatReview:CanAdvise()) or not targetIsValid() then tacticalFrame:Hide();self.safetyGUID=nil;self.safetySeen={};return end
    local inside,name=self:AttackRange("target")
    local text=inside==true and "В дистанции" or inside==false and "Вне дистанции" or "Дистанция: нет данных"
    text=text..(name and " — "..name or " — способность не определена")
    local safety=self:SafetyText("target")
    if DamageLifeCombatReview then
        local pressure=DamageLifeCombatReview:PressureText()
        if pressure~="" then safety=pressure end
    end
    if safety~="" then text=text.."\n"..safety end
    local path=fontPath();if tacticalFrame.font~=path then tacticalFrame.text:SetFont(path,16,"OUTLINE");tacticalFrame.font=path end
    if tacticalFrame.lastText~=text then tacticalFrame.text:SetText(text);tacticalFrame.lastText=text end
    if DamageLifeCombatReview and DamageLifeCombatReview:Place(tacticalFrame)==false then tacticalFrame:Hide();return end
    tacticalFrame:Show()
end
function Advisor:RestoreTactical()
    if DamageLifeCombatReview then DamageLifeCombatReview:RestorePosition(tacticalFrame) end
    local cfg=self:TacticalSettings()
    tacticalFrame:ClearAllPoints();tacticalFrame:SetPoint("CENTER",UIParent,"CENTER",tonumber(cfg.x) or 0,tonumber(cfg.y) or -240)
end
function Advisor:ResetTacticalPosition()
    local cfg=self:TacticalSettings();cfg.x,cfg.y=0,-240;self:RestoreTactical()
end

Advisor:Refresh()
Advisor:RestoreTactical()
