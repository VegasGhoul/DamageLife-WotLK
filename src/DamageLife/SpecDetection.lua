



DamageLifeSpecDetector = DamageLifeSpecDetector or {}
local SD = DamageLifeSpecDetector

local CLASS_TABS = {
    PRIEST={"DISCIPLINE","HOLY","SHADOW"}, PALADIN={"HOLY","PROTECTION","RETRIBUTION"},
    DRUID={"BALANCE","FERAL","RESTORATION"}, SHAMAN={"ELEMENTAL","ENHANCEMENT","RESTORATION"},
    WARRIOR={"ARMS","FURY","PROTECTION"}, HUNTER={"BEAST_MASTERY","MARKSMANSHIP","SURVIVAL"},
    ROGUE={"ASSASSINATION","COMBAT","SUBTLETY"}, MAGE={"ARCANE","FIRE","FROST"},
    WARLOCK={"AFFLICTION","DEMONOLOGY","DESTRUCTION"}, DEATHKNIGHT={"BLOOD","FROST","UNHOLY"},
}

local function lower(s) return type(s)=="string" and string.lower(s) or "" end

function SD:GetClassSpecs(classToken)
    if not classToken then return nil end
    return CLASS_TABS[classToken]
end

function SD:ReadInspect(classToken)
    if not classToken or not GetTalentTabInfo or not GetTalentInfo then return nil end
    local db = DamageLife_GetSpecializationDatabase and DamageLife_GetSpecializationDatabase()
    if not db or not db[classToken] then return nil end

    local treePoints, selected = {0,0,0}, {}
    local group = 1
    if GetActiveTalentGroup then
        local ok, g = pcall(GetActiveTalentGroup, true)
        if ok and (g == 1 or g == 2) then group = g end
    end

    for tab=1,3 do
        local ok, _, _, points = pcall(GetTalentTabInfo, tab, true, false, group)
        if ok then treePoints[tab] = tonumber(points) or 0 end
        local num = 0
        if GetNumTalents then
            local okNum, n = pcall(GetNumTalents, tab, true)
            if okNum then num = tonumber(n) or 0 end
        end
        for index=1,num do
            local okTalent, name, _, _, _, rank = pcall(GetTalentInfo, tab, index, true, false, group)
            if okTalent and name and (tonumber(rank) or 0) > 0 then selected[lower(name)] = true end
        end
    end

    local specs = CLASS_TABS[classToken]
    if not specs then return nil end
    local result = {}
    for tab=1,3 do
        local key = specs[tab]
        local data = db[classToken][key]
        if data and data.enabled ~= false then
            local score, hits = 0, 0
            for _, marker in ipairs(data.signatures or {}) do
                if type(marker)=="string" and selected[lower(marker)] then
                    score = score + 6; hits = hits + 1
                end
            end
            local pts = treePoints[tab] or 0
            local other = 0
            for i=1,3 do if i~=tab and (treePoints[i] or 0)>other then other=treePoints[i] end end
            score = score + pts * 0.25
            if pts >= other + 8 then score = score + 8 end
            if pts >= 30 then score = score + 4 end
            result[key] = {score=score,hits=hits,points=pts,tab=tab}
        end
    end

    local best, second = nil, nil
    for key, v in pairs(result) do
        if not best or v.score > best.score then second=best; best={key=key,score=v.score,hits=v.hits,points=v.points,tab=v.tab}
        elseif not second or v.score > second.score then second={key=key,score=v.score,hits=v.hits,points=v.points,tab=v.tab} end
    end
    if not best then return nil end
    local lead = best.score - (second and second.score or 0)
    if (best.hits >= 2 and lead >= 3) or (best.points >= 30 and lead >= 5) or (best.points >= 35 and lead >= 3) then
        return best.key, {confidence=best.hits>=2 and "HIGH" or "MEDIUM", score=best.score, hits=best.hits, points=best.points, lead=lead}
    end
    return nil
end

function SD:DetectFromEvidence(classToken, observed, auras)
    if not classToken then return nil end
    local db = DamageLife_GetSpecializationDatabase and DamageLife_GetSpecializationDatabase()
    local specs = db and db[classToken]
    if not specs then return nil end
    local best, second = nil, nil
    for key,data in pairs(specs) do
        if data.enabled ~= false then
            local score,hits=0,0
            for _,id in ipairs(data.signatures or {}) do
                if type(id)=="number" and observed and observed[id] then score=score+3; hits=hits+1
                elseif type(id)=="number" and auras and auras[id] then score=score+1; hits=hits+1 end
            end
            if hits>0 then
                if not best or score>best.score then second=best; best={key=key,score=score,hits=hits}
                elseif not second or score>second.score then second={key=key,score=score,hits=hits} end
            end
        end
    end
    if best and best.hits>=2 and best.score-(second and second.score or 0)>=2 then return best.key, "OBSERVED" end
    return nil
end

DamageLifeTargetEvaluator = DamageLifeTargetEvaluator or {}
local TE = DamageLifeTargetEvaluator

function TE:Evaluate(ctx)
    ctx=ctx or {}
    local pct=tonumber(ctx.hpPercent) or 100
    local role=ctx.role or "DAMAGER"
    local ready=tonumber(ctx.defReady) or 0
    local active=tonumber(ctx.defActive) or 0
    local unknown=tonumber(ctx.defUnknown) or 0
    local burstReady=tonumber(ctx.burstReady) or 0
    local burstActive=tonumber(ctx.burstActive) or 0
    local execute=ctx.executeActive and true or false
    local healing=ctx.healingThreat and true or false
    local score=0
    local reasons={}

    if pct<=20 then score=score+55; reasons[#reasons+1]="HP ≤20%"
    elseif pct<=25 then score=score+48; reasons[#reasons+1]="HP ≤25%"
    elseif pct<=35 then score=score+36; reasons[#reasons+1]="низкий HP"
    elseif pct<=50 then score=score+20 end

    if role=="HEALER" then score=score+30; reasons[#reasons+1]="хилер" end
    if healing then score=score+12; reasons[#reasons+1]="высокая healing-threat" end
    if unknown==0 and ctx.defKnown and ready==0 and active==0 then score=score+24; reasons[#reasons+1]="наблюдаемые защиты на КД"
    elseif unknown==0 and ctx.defKnown and ready<=1 and active==0 then score=score+12; reasons[#reasons+1]="мало доступных защит" end
    if active>0 then score=score-20; reasons[#reasons+1]="защита активна" end
    if burstActive>0 then score=score+6; reasons[#reasons+1]="у цели активный burst" end
    if burstReady>0 then score=score+3 end
    if execute then score=score+28; reasons[#reasons+1]="EXECUTE WINDOW" end

    local spec=ctx.spec
    if spec=="RESTORATION" and role=="HEALER" then score=score+5 end
    if spec=="DISCIPLINE" then score=score+4 end
    if spec=="FROST" and burstActive>0 then score=score+5 end
    if spec=="FERAL" and burstActive>0 then score=score+5 end

    local reason=table.concat(reasons, ", ")
    return score, reason
end

function TE:ShouldSwitch(currentScore, candidateScore)
    local delta=(tonumber(candidateScore) or 0)-(tonumber(currentScore) or 0)
    return delta>=18, delta
end

function TE:ResetSwitch()
    self.switchState = { reason = "Нет боевой цели" }
end



function TE:ResolveSwitch(scored, currentGUID, now, cfg)
    cfg = cfg or {}
    local margin = math.max(5, math.min(50, tonumber(cfg.margin) or 20))
    local hold = math.max(0.4, math.min(1.5, tonumber(cfg.confirm) or 0.5))
    local lock = math.max(1, math.min(6, tonumber(cfg.lock) or 2))
    local s = self.switchState or {}; self.switchState = s
    local current, best, previous
    for _, e in ipairs(scored or {}) do
        if e.guid == currentGUID then current = e
        elseif e.reachable~=false and not e.immune and (not best or e.score > best.score) then best = e end
        if e.guid == s.guid and e.guid~=currentGUID and e.reachable~=false and not e.immune then previous = e end
    end
    if s.currentGUID ~= currentGUID then
        s.guid, s.pending, s.since, s.lockUntil = nil, nil, nil, 0
        previous = nil
    end
    s.currentGUID, s.margin = currentGUID, margin
    s.currentScore, s.bestScore = current and current.score, best and best.score
    s.delta = current and best and best.score-current.score or 0
    if current and previous and previous.score-current.score>=margin-5 and s.delta<margin then
        s.pending=nil;s.reason="Рекомендация удержана: малое изменение оценки";return previous
    end
    if not current or not best or s.delta < margin then
        s.guid, s.pending, s.since = nil, nil, nil
        s.reason = not current and "Нет данных текущей цели" or not best and "Нет кандидатов" or "Недостаточное преимущество"
        return nil
    end
    if previous and previous.score-current.score < margin then previous = nil; s.guid = nil end
    if previous and best.guid == previous.guid then s.reason = "Рекомендация подтверждена"; s.pending = nil; return previous end

    local emergency = (current.immune or (current.active or 0) > 0) and (best.active or 0) == 0 and s.delta >= margin+15
    if previous and not emergency and (now < (s.lockUntil or 0) or best.score-previous.score < margin) then
        s.pending, s.since = nil, nil; s.reason = "Пауза / преимущество перед рекомендацией мало"
        return previous
    end
    if s.pending ~= best.guid then s.pending, s.since = best.guid, now end
    if not emergency and now-(s.since or now) < hold then s.reason = "Подтверждение преимущества"; return previous end
    s.guid, s.pending, s.lockUntil = best.guid, nil, now+lock
    s.reason = emergency and "Активная защита текущей цели" or "Преимущество подтверждено"
    return best
end
