
DamageLifeAutoProfiles={}
local A=DamageLifeAutoProfiles
local currentKey,elapsed,ready=nil,0,false
function A:Config()
    DamageLifeDB=DamageLifeDB or {}; DamageLifeDB.autoProfiles=DamageLifeDB.autoProfiles or {}
    local root=DamageLifeDB.autoProfiles; root.characters=root.characters or {}
    local key=UnitGUID("player") or "pending"
    root.characters[key]=root.characters[key] or {enabled=false,rules={}}
    return root.characters[key]
end
function A:Context()
    local kind=select(2,IsInInstance())
    local context=kind=="arena" and "ARENA" or kind=="pvp" and "BG" or "WORLD"
    local _,class=UnitClass("player")
    local group=GetActiveTalentGroup and GetActiveTalentGroup() or 1
    local best,points=0,0
    if GetTalentTabInfo then for i=1,3 do local _,_,p=GetTalentTabInfo(i,false,false,group); if type(p)=="number" and p>points then points=p; best=i end end end
    return context,(class or "UNKNOWN")..":"..group..":"..best
end
function A:SetRule(context,slot,specialized)
    if context~="ARENA" and context~="BG" and context~="WORLD" then return false,"Неизвестный режим." end
    local n=tonumber(slot)
    if not n or n%1~=0 or n<0 or n>DamageLifeProfiles:GetSlotCount() then return false,"Номер слота: 0–5; 0 снимает правило." end
    if n>0 and not (DamageLifeDB.profiles and DamageLifeDB.profiles[n]) then return false,"Сначала сохраните профиль в этот слот." end
    local _,spec=self:Context(); local key=context..":"..(specialized and spec or "*")
    self:Config().rules[key]=n>0 and n or nil; currentKey=nil
    return true,"Правило сохранено. "..(n>0 and "Слот "..n or "Для этого режима правило снято.")
end
function A:DescribeRules()
    local rows={}; local labels={ARENA="Арена",BG="БГ",WORLD="Мир / подземелья"}
    for key,slot in pairs(self:Config().rules) do
        local context,scope=key:match("^([^:]+):(.+)$")
        local description=labels[context] or context
        if scope~="*" then
            local _,group,tab=scope:match("^([^:]+):(%d+):(%d+)$")
            local name=tab and tonumber(tab)>0 and GetTalentTabInfo and GetTalentTabInfo(tonumber(tab),false,false,tonumber(group))
            description=description.." ("..(name or "без специализации")..", набор "..tostring(group or "неизвестно")..")"
        end
        rows[#rows+1]=description.." → слот "..slot
    end
    table.sort(rows); return #rows>0 and table.concat(rows,"\n") or "Правила ещё не заданы."
end
function A:Refresh()
    if DamageLifeAbilitySounds then DamageLifeAbilitySounds:ClearVoiceQueue() end
    if DamageLife then DamageLife:RefreshWidget() end
    if DamageLifeTargetWindowManager then DamageLifeTargetWindowManager:SetLayout(); DamageLifeTargetWindowManager:Refresh() end
    if DamageLifeCombatAdvisor then DamageLifeCombatAdvisor:Refresh(true) end
    if DamageLifeBGTimers then DamageLifeBGTimers:RefreshProfile() end
    if DamageLifeWorldIndicators then DamageLifeWorldIndicators:Refresh() end
    if DamageLifeBattlegroundRoster then DamageLifeBattlegroundRoster:Refresh() end
    if DamageLifeKeyPress then DamageLifeKeyPress:Refresh() end
    if DamageLifeProject then DamageLifeProject:Theme((DamageLifeDB.project or {}).theme or "Fire") end
    if DamageLifeTheme then DamageLifeTheme:SetFont(DamageLifeDB.fontKey or "FRITZ") end
    if DamageLife_LoadCustomClassAbilities then DamageLife_LoadCustomClassAbilities() end
    if DamageLife_RefreshCombatDefinitions then DamageLife_RefreshCombatDefinitions() end
end
function A:Apply(code)
    if InCombatLockdown() then return false,"Переключение после боя." end
    local backup=DamageLifeProfiles:Export()


    local catalog=DamageLifeDB.customClassAbilities
    local ok,result,message=pcall(DamageLifeProfiles.Import,DamageLifeProfiles,code)
    if not ok or not result then
        DamageLifeProfiles:Import(backup)
        return false,ok and message or "Повреждённый профиль. Текущие настройки восстановлены."
    end
    DamageLifeDB.customClassAbilities=catalog
    local refreshed=pcall(self.Refresh,self)
    if not refreshed then
        DamageLifeProfiles:Import(backup)
        DamageLifeDB.customClassAbilities=catalog
        pcall(self.Refresh,self)
        return false,"Не удалось применить оформление. Исходные настройки восстановлены."
    end
    return true
end
function A:SetEnabled(value)
    if InCombatLockdown() then return false,"Измените автопрофили после боя." end
    local c=self:Config()
    if value and not c.enabled then c.fallback=DamageLifeProfiles:Export() end
    if not value and c.enabled and c.fallback then
        local ok,message=self:Apply(c.fallback); if not ok then return false,message end
    end
    c.enabled=value and true or false; currentKey=nil; self:Tick(); return true
end
function A:Tick()
    if not ready or InCombatLockdown() then return end
    local c=self:Config(); if not c.enabled then return end
    local context,spec=self:Context()
    local slot=c.rules[context..":"..spec] or c.rules[context..":*"]
    local profile=slot and DamageLifeDB.profiles and DamageLifeDB.profiles[slot]
    local key=context..":"..spec..":"..tostring(slot or "fallback")
    if key==currentKey then return end
    local code=profile and profile.code or c.fallback
    if not code then return end
    local ok,message=self:Apply(code)
    currentKey=key
    if ok and profile then DamageLifeDB.activeProfileSlot=slot end
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cffff8a24DamageLife:|r "..(ok and (profile and "Автопрофиль: "..profile.name or "Восстановлены исходные настройки") or tostring(message))) end
end
local f=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","ACTIVE_TALENT_GROUP_CHANGED","CHARACTER_POINTS_CHANGED","PLAYER_TALENT_UPDATE","PLAYER_REGEN_ENABLED"}) do f:RegisterEvent(event) end
f:SetScript("OnEvent",function(_,event)if event=="PLAYER_LOGIN" then ready=true end; A:Tick()end)
f:SetScript("OnUpdate",function(_,dt)elapsed=elapsed+dt; if elapsed>=2 then elapsed=0; A:Tick() end end)
