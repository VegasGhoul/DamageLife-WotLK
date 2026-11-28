





DamageLifeProfiles = DamageLifeProfiles or {}
local Profiles = DamageLifeProfiles

local PROFILE_VERSION = "DL3"
local MAX_CODE = 0
local PROFILE_SLOTS = 5


local runtimeOnly = {
    stats = true, totalSaves = true, bestStreak = true,
    bgSaveCount = true, bgSessionId = true,
    activeProfileSlot = true, profiles = true, projectLibrary = true, recoveryToken = true,
    autoProfiles = true, teamplay = true,


    specializationDatabase = true, classAbilityCatalog = true,
}

local function sortedKeys(t)
    local k = {}
    for key in pairs(t or {}) do k[#k+1] = key end
    table.sort(k, function(a,b) return tostring(a) < tostring(b) end)
    return k
end

local function u16(n)
    n = math.max(0, math.floor(n or 0))
    return string.char(math.floor(n/256)%256, n%256)
end

local function r16(s,p)
    local a,b = string.byte(s,p,p+1)
    if not a or not b then return nil,p end
    return a*256+b,p+2
end

local function u32(n)
    n = math.max(0, math.floor(n or 0))
    local a = math.floor(n/16777216)%256
    local b = math.floor(n/65536)%256
    local c = math.floor(n/256)%256
    return string.char(a,b,c,n%256)
end

local function r32(s,p)
    local a,b,c,d = string.byte(s,p,p+3)
    if not d then return nil,p end
    return ((a*256+b)*256+c)*256+d,p+4
end

local function add(out, v) out[#out+1] = v end


local function encodeValue(out, value, default, depth)
    if depth > 12 then return false end
    local tv = type(value)
    if tv == "boolean" then
        if value ~= default then add(out, value and "B1" or "B0"); return true end
    elseif tv == "number" then
        if value ~= default then add(out, "N"..tostring(value)); return true end
    elseif tv == "string" then
        if value ~= default then
            local s = value
            if #s > 1048575 then return false end
            add(out, "S"..u32(#s)..s)
            return true
        end
    elseif tv == "table" then
        local d = type(default) == "table" and default or nil
        local entries = {}
        for _, key in ipairs(sortedKeys(value)) do
            if not runtimeOnly[key] then
                local v = value[key]
                local dv = d and d[key]
                local tmp = {}
                if encodeValue(tmp, v, dv, depth+1) then
                    entries[#entries+1] = {key=tostring(key), data=table.concat(tmp)}
                end
            end
        end
        if d then
            for _, key in ipairs(sortedKeys(d)) do
                if not runtimeOnly[key] and value[key] == nil then
                    entries[#entries+1] = {key=tostring(key), data="X"}
                end
            end
        end
        if #entries == 0 then return false end
        if #entries > 65535 then return false end
        add(out, "T"..u16(#entries))
        for _, e in ipairs(entries) do
            if #e.key > 65535 then return false end
            add(out, u16(#e.key)..e.key..e.data)
        end
        return true
    end
    return false
end



local function lzCompress(s)
    local n = #s
    if n == 0 then return "" end
    local out = {}
    local i = 1
    local hashLast = {}
    local function hash3(pos)
        if pos+2 > n then return nil end
        local a,b,c = string.byte(s,pos,pos+2)
        return (a*257+b)*257+c
    end
    while i <= n do
        local controlPos = #out + 1
        add(out, string.char(0))
        local control = 0
        for bit=0,7 do
            if i > n then break end
            local bestLen, bestDist = 0, 0
            local h = hash3(i)
            local prev = h and hashLast[h]
            if prev then
                local dist = i-prev
                if dist <= 4096 then
                    local maxLen = math.min(19, n-i+1)
                    local len = 0
                    while len < maxLen and string.byte(s,prev+len) == string.byte(s,i+len) do
                        len = len + 1
                    end
                    if len >= 4 then bestLen, bestDist = len, dist end
                end
            end
            if bestLen >= 4 then
                control = control + 2^bit
                local d = bestDist-1
                local l = bestLen-4
                add(out, string.char(math.floor(d/16), (d%16)*16+l))
                for p=i, i+bestLen-1 do
                    local hh=hash3(p)
                    if hh then hashLast[hh]=p end
                end
                i=i+bestLen
            else
                add(out, string.char(string.byte(s,i)))
                local hh=hash3(i)
                if hh then hashLast[hh]=i end
                i=i+1
            end
        end
        out[controlPos] = string.char(control)
    end
    return table.concat(out)
end

local b64chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function base64(s)
    local out = {}
    local i=1
    while i<=#s do
        local a=string.byte(s,i) or 0
        local b=string.byte(s,i+1) or 0
        local c=string.byte(s,i+2) or 0
        local triple=a*65536+b*256+c
        local x1=math.floor(triple/262144)%64
        local x2=math.floor(triple/4096)%64
        local x3=math.floor(triple/64)%64
        local x4=triple%64
        add(out,string.sub(b64chars,x1+1,x1+1))
        add(out,string.sub(b64chars,x2+1,x2+1))
        if i+1<=#s then add(out,string.sub(b64chars,x3+1,x3+1)) else add(out,"=") end
        if i+2<=#s then add(out,string.sub(b64chars,x4+1,x4+1)) else add(out,"=") end
        i=i+3
    end
    return table.concat(out)
end

local function unbase64(s)
    if #s == 0 then return "" end
    if (#s % 4) ~= 0 then return nil end
    local map={}
    for i=1,#b64chars do map[string.sub(b64chars,i,i)]=i-1 end
    local out={}
    local i=1
    while i<=#s do
        local a=map[string.sub(s,i,i)]
        local b=map[string.sub(s,i+1,i+1)]
        local cch=string.sub(s,i+2,i+2)
        local dch=string.sub(s,i+3,i+3)
        if a==nil or b==nil then return nil end
        if (cch=="=") and dch~="=" then return nil end
        if i < #s-3 and (cch=="=" or dch=="=") then return nil end
        local c=map[cch]
        local d=map[dch]
        local triple=a*262144+b*4096+(c or 0)*64+(d or 0)
        add(out,string.char(math.floor(triple/65536)%256,math.floor(triple/256)%256,triple%256))
        i=i+4
    end
    local raw=table.concat(out)
    local pad=0
    if string.sub(s,-1)=="=" then pad=pad+1 end
    if string.sub(s,-2,-2)=="=" then pad=pad+1 end
    if pad>0 then raw=string.sub(raw,1,#raw-pad) end
    return raw
end


local function lzDecompress(s)
    local out={}
    local count=0
    local p=1
    while p<=#s do
        local control=string.byte(s,p); p=p+1
        if not control then return nil end
        for bit=0,7 do
            if p>#s then break end
            if math.floor(control/2^bit)%2==1 then
                local hi,lo=string.byte(s,p,p+1)
                if not lo then return nil end
                p=p+2
                local dist=hi*16+math.floor(lo/16)+1
                local len=lo%16+4
                local start=count-dist+1
                if start<1 then return nil end
                for j=0,len-1 do
                    local v=out[start+j]
                    if not v then return nil end
                    count=count+1; out[count]=v
                end
            else
                local v=string.byte(s,p); p=p+1
                if not v then return nil end
                count=count+1; out[count]=string.char(v)
            end
        end
    end
    return table.concat(out)
end

local function parseValue(s,p)
    local tag=string.sub(s,p,p); p=p+1
    if tag=="B" then
        local v=string.sub(s,p,p)=="1"; return v,p+1
    elseif tag=="N" then
        local e=string.find(s,";",p,true)
        if not e then return nil,p end
        return tonumber(string.sub(s,p,e-1)),e+1
    elseif tag=="S" then
        local len; len,p=r32(s,p); if not len then return nil,p end
        local v=string.sub(s,p,p+len-1); return v,p+len
    elseif tag=="X" then
        return nil,p
    elseif tag=="T" then
        local count; count,p=r16(s,p); if not count then return nil,p end
        local t={}
        for i=1,count do
            local kl; kl,p=r16(s,p); if not kl then return nil,p end
            local key=string.sub(s,p,p+kl-1); p=p+kl
            local v,np=parseValue(s,p); if np==p then return nil,p end
            p=np
            t[key]={value=v,delete=(string.sub(s,p-1,p-1)=="X")}
        end
        return t,p
    end
    return nil,p
end



local function encodeKey(key)
    if type(key)=="number" then return "#"..tostring(key) end
    return "$"..tostring(key)
end

local function decodeKey(key)
    local first=string.sub(key,1,1)
    if first=="#" then return tonumber(string.sub(key,2)) end
    if first=="$" then return string.sub(key,2) end
    return key
end

local function encodeValue2(out,value,default,depth)
    if depth>12 then return false end
    local tv=type(value)
    if tv=="boolean" then
        if value~=default then add(out,value and "B1" or "B0"); return true end
    elseif tv=="number" then
        if value~=default then add(out,"N"..tostring(value)..";"); return true end
    elseif tv=="string" then
        if value~=default then
            if #value>1048575 then return false end
            add(out,"S"..u32(#value)..value); return true
        end
    elseif tv=="table" then
        local d=type(default)=="table" and default or nil
        local entries={}
        for _,key in ipairs(sortedKeys(value)) do
            if not runtimeOnly[key] then
                local tmp={}
                if encodeValue2(tmp,value[key],d and d[key],depth+1) then
                    entries[#entries+1]={key=encodeKey(key),data=table.concat(tmp)}
                end
            end
        end
        if d then
            for _,key in ipairs(sortedKeys(d)) do
                if not runtimeOnly[key] and value[key]==nil then
                    entries[#entries+1]={key=encodeKey(key),data="X"}
                end
            end
        end
        if #entries==0 then return false end
        if #entries>65535 then return false end
        add(out,"T"..u16(#entries))
        for _,e in ipairs(entries) do
            if #e.key>65535 then return false end
            add(out,u16(#e.key)..e.key..e.data)
        end
        return true
    end
    return false
end

local function applyTree(root, tree)
    if type(tree)~="table" then return end
    for key, node in pairs(tree) do
        if type(node)=="table" and node.value~=nil then
            if node.delete then root[key]=nil
            elseif type(node.value)=="table" then
                if type(root[key]) ~= "table" then root[key] = {} end
                applyTree(root[key],node.value)
            else root[key]=node.value end
        end
    end
end

local parseTreeValue
local function parseTree(s,p)
    local tag=string.sub(s,p,p); p=p+1
    if tag~="T" then return nil,p end
    local count; count,p=r16(s,p); if not count then return nil,p end
    local t={}
    for i=1,count do
        local kl; kl,p=r16(s,p); if not kl then return nil,p end
        local key=string.sub(s,p,p+kl-1); p=p+kl
        local v,np
        if string.sub(s,p,p)=="X" then
            v=nil; np=p+1
            t[decodeKey(key)]={value=true,delete=true}
        else
            v,np=parseTreeValue(s,p)
            if np==p then return nil,p end
            t[decodeKey(key)]={value=v,delete=false}
        end
        p=np
    end
    return t,p
end

parseTreeValue = function(s,p)
    local tag=string.sub(s,p,p)
    if tag=="T" then return parseTree(s,p)
    elseif tag=="B" then return string.sub(s,p+1,p+1)=="1",p+2
    elseif tag=="N" then
        local e=string.find(s,";",p+1,true)
        if not e then return nil,p end
        return tonumber(string.sub(s,p+1,e-1)),e+1
    elseif tag=="S" then
        local len; len,p=r32(s,p+1); if not len then return nil,p end
        return string.sub(s,p,p+len-1),p+len
    end
    return nil,p
end

local function deepCopy(t)
    if type(t)~="table" then return t end
    local r={}
    for k,v in pairs(t) do
        if not runtimeOnly[k] then r[k]=deepCopy(v) end
    end
    return r
end

function Profiles:Export()
    local rawParts={}
    if encodeValue2(rawParts,DamageLifeDB or {},DamageLife_defaults or {},0) then
        local raw=table.concat(rawParts)
        local compressed=lzCompress(raw)
        local code=PROFILE_VERSION.."|"..base64(compressed)
        if MAX_CODE == 0 or #code <= MAX_CODE then return code end

        return code
    end

    return PROFILE_VERSION.."|"..base64(lzCompress("T"..u16(0)))
end

function Profiles:Import(text)
    text=tostring(text or ""):gsub("%s+","")
    if string.sub(text,1,#PROFILE_VERSION+1)~=PROFILE_VERSION.."|" then
        return false,"Неверный код профиля DL3."
    end
    local encoded=string.sub(text,#PROFILE_VERSION+2)
    local compressed=unbase64(encoded)
    if not compressed then return false,"Повреждённый код профиля." end
    local raw=lzDecompress(compressed)
    if not raw then return false,"Не удалось распаковать код профиля." end
    local tree,pos=parseTree(raw,1)
    if not tree then return false,"Повреждённые данные профиля." end
    if pos ~= (#raw + 1) then return false,"Профиль содержит лишние или повреждённые данные." end

    local runtime={}
    for k,v in pairs(DamageLifeDB or {}) do if runtimeOnly[k] then runtime[k]=v end end
    local fresh=deepCopy(DamageLife_defaults or {})
    for k,v in pairs(runtime) do fresh[k]=v end
    DamageLifeDB=fresh
    applyTree(DamageLifeDB,tree)
    return true,"Профиль DL3 импортирован. Выполните /reload."
end

function Profiles:GetSlotCount() return PROFILE_SLOTS end
function Profiles:GetActiveSlot() return tonumber(DamageLifeDB and DamageLifeDB.activeProfileSlot) or 1 end

function Profiles:SaveSlot(slot,name)
    slot=math.max(1,math.min(PROFILE_SLOTS,tonumber(slot) or 1))
    DamageLifeDB.profiles=DamageLifeDB.profiles or {}
    local code=self:Export()
    DamageLifeDB.profiles[slot]={name=tostring(name or ("Профиль "..slot)),code=code}
    DamageLifeDB.activeProfileSlot=slot
    return true
end

function Profiles:LoadSlot(slot)
    slot=math.max(1,math.min(PROFILE_SLOTS,tonumber(slot) or 1))
    local profile=DamageLifeDB and DamageLifeDB.profiles and DamageLifeDB.profiles[slot]
    if not profile or not profile.code then return false,"Профиль "..slot.." пуст." end
    local ok,message=self:Import(profile.code)
    if ok then DamageLifeDB.activeProfileSlot=slot end
    return ok,message
end

function Profiles:DeleteSlot(slot)
    slot=math.max(1,math.min(PROFILE_SLOTS,tonumber(slot) or 1))
    if DamageLifeDB.profiles then DamageLifeDB.profiles[slot]=nil end
    return true
end

function Profiles:GetSlotName(slot)
    local profile=DamageLifeDB and DamageLifeDB.profiles and DamageLifeDB.profiles[tonumber(slot) or 1]
    return profile and profile.name or "Пустой слот"
end



function Profiles:SetDetail(value)
    DamageLifeDB.notificationDetail=value=="IMPORTANT" and "IMPORTANT" or "FULL"
    if DamageLifeAbilitySounds and DamageLifeAbilitySounds.ClearVoiceQueue then DamageLifeAbilitySounds:ClearVoiceQueue() end
end
function Profiles:ApplyPreset(key)
    if key~="ARENA" and key~="BG" and key~="MINIMAL" then return false end
    DamageLifeDB.tactical=DamageLifeDB.tactical or {}
    local t=DamageLifeDB.tactical;t.enabled=true;t.target=true;t.focus=key=="ARENA"
    DamageLifeDB.combatAdvisor=DamageLifeDB.combatAdvisor or {}
    DamageLifeDB.combatAdvisor.cast=DamageLifeDB.combatAdvisor.cast or {}
    local c=DamageLifeDB.combatAdvisor.cast;c.enabled=true;c.quiet=key=="MINIMAL";c.soundInterval=key=="BG" and 3 or 2
    self:SetDetail(key=="MINIMAL" and "IMPORTANT" or "FULL")
    DamageLifeDB.notificationPreset=key
    return true
end
function Profiles:AllowsNotification(category)
    if not DamageLifeDB or DamageLifeDB.notificationDetail~="IMPORTANT" then return true end
    return category~="CRITICAL" and category~="BURST" and category~="KILL" and category~="DEFENSE_REGAINED"
end


function Profiles:AllowsSound(category)
    if DamageLifeDB and DamageLifeDB.smartNotifications==false then return true end
    return category~="CRITICAL" and category~="BURST" and category~="KILL" and category~="DEFENSE_REGAINED"
end
