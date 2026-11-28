






local _, DL = ...
DL = DL or {}

local U = {}
U.CURRENT_VERSION = "1.4.1"
U.ADDON_NAME = "DamageLife"
U.PREFIX = "DLifeVer"
U.REPOSITORY = "VegasGhoul/DamageLife-WotLK"
U.RELEASE_PAGE = "https://github.com/" .. U.REPOSITORY .. "/releases/latest"
U.lastResult = nil
U.lastPeer = nil
U.lastRequest = -15
U.requestCooldown = 15
U.noticeCooldown = 60
U.lastNoticeTime = 0
U.lastDirectName = nil
U.lastDirectRequest = 0
U.directRequestCooldown = 20
U.lastManualCheck = 0
U.manualPending = {}
U.manualDeadline = 0
U.manualSent = 0
U.manualResponses = 0
U.manualSummaryShown = false
U.peers = {}
U.manualRoutes = {}
U.peerBuilds = {}

local function getCurrentVersion()
    if GetAddOnMetadata then
        return tostring(GetAddOnMetadata(U.ADDON_NAME, "Version") or U.CURRENT_VERSION)
    end
    return U.CURRENT_VERSION
end

local function parts(v)
    if type(v) ~= "string" or #v > 48 then return nil end
    v = v:gsub("^[vV]", "")
    if v == "" or v:find("[^%d.]") or v:find("..", 1, true) or v:sub(1,1) == "." or v:sub(-1) == "." then return nil end
    local a = {}
    for n in v:gmatch("%d+") do
        if #n > 6 then return nil end
        a[#a + 1] = tonumber(n)
    end
    if #a < 2 or #a > 6 then return nil end
    while #a < 4 do a[#a + 1] = 0 end
    return a
end

function U.CompareVersions(a, b)
    local A, B = parts(a), parts(b)
    if not A or not B then return nil end
    for i = 1, math.max(#A, #B) do
        if (A[i] or 0) > (B[i] or 0) then return 1 end
        if (A[i] or 0) < (B[i] or 0) then return -1 end
    end
    return 0
end

function U.GetCurrentBuild()
    local value=GetAddOnMetadata and tonumber(GetAddOnMetadata(U.ADDON_NAME,"X-DamageLife-Revision"))
    if value and value>=0 and value<=999999 and value==math.floor(value) then return value end
    return 0
end
function U.CompareReleases(a,b,buildA,buildB)
    local cmp=U.CompareVersions(a,b)
    if cmp~=0 then return cmp end
    if buildA==nil or buildB==nil then return 0 end
    return buildA>buildB and 1 or buildA<buildB and -1 or 0
end
local function displayVersion(version,build)
    return tostring(version)..(build == 0 and " RELEASE" or build and (" FIX"..build) or " (сборка неизвестна)")
end
local function peerBuild(sender,version)
    local entry=U.peerBuilds[sender]
    if entry and entry.version==version and (GetTime()-entry.time)<300 then return entry.build end
end
local function comparePeer(sender,version)
    return U.CompareReleases(version,U.GetCurrentVersion(),peerBuild(sender,version),U.GetCurrentBuild())
end

function U.GetCurrentVersion()
    U.CURRENT_VERSION = getCurrentVersion()
    return U.CURRENT_VERSION
end

function U.GetReleasePage() return U.RELEASE_PAGE end
function U.GetStatus() return U.lastResult or U.lastCheck end

local function chatMessage(text)
    local chat = DEFAULT_CHAT_FRAME or ChatFrame1
    if chat and chat.AddMessage then
        chat:AddMessage("|cffd8a84eDamageLife|r: " .. text)
    end
end

local notifyNewerVersion

local function rememberManualPeer(sender, version)
    local now=GetTime and GetTime() or 0
    for name,peer in pairs(U.peers) do if now-peer.time>300 then U.peers[name]=nil end end
    U.peers[sender] = {version=version, time=now}
    if not U.manualPending or U.manualDeadline <= 0 then return end
    local current = U.GetCurrentVersion()
    U.manualPending[sender] = tostring(version or "")
    U.manualResponses = (U.manualResponses or 0) + 1
    if comparePeer(sender,version) > 0 then
        notifyNewerVersion(version, sender, peerBuild(sender,version))
    end
end

local function finishManualCheck(force)
    if not U.manualDeadline or U.manualDeadline <= 0 then return false end
    local now = GetTime and GetTime() or 0
    if not force and now < U.manualDeadline then return false end
    if U.manualSummaryShown then return true end
    U.manualSummaryShown = true
    local count = 0
    local newer = 0
    local same = 0
    local older = 0
    local highest,highestBuild
    for sender, version in pairs(U.manualPending or {}) do
        count = count + 1
        local cmp = comparePeer(sender,version)
        if cmp > 0 then
            newer = newer + 1
            if not highest or U.CompareReleases(version,highest,peerBuild(sender,version),highestBuild)>0 then highest=version;highestBuild=peerBuild(sender,version) end
        elseif cmp == 0 then same = same + 1
        else older = older + 1 end
    end
    U.lastCheck = { checkedPlayers = count, same = same, older = older, newer = newer, source = "peer", available = false }
    if count == 0 then
        chatMessage("за 6 сек. ответов нет. Каналы/игроки: " .. table.concat(U.manualRoutes or {}, ", ") .. ". Это не означает отсутствие аддона: возможны неподдерживаемая старая сборка, отключённый модуль или блокировка addon-сообщений сервером.")
        for sender, peer in pairs(U.peers) do
            if now-peer.time<=300 then chatMessage("Ранее: "..sender.." — "..peer.version.." ("..math.floor(now-peer.time).." сек. назад; не новый ответ)") end
        end
    else
        chatMessage("проверка завершена: ответов " .. count .. "; совпадает " .. same .. "; новее " .. newer .. "; старее " .. older .. ".")
        for sender, version in pairs(U.manualPending or {}) do
            chatMessage(tostring(sender) .. " — DamageLife " .. displayVersion(version,peerBuild(sender,version)) .. " " ..
                (comparePeer(sender,version) > 0 and "(НОВЕЕ)" or
                 comparePeer(sender,version) == 0 and (peerBuild(sender,version) and "(совпадает)" or "(номер совпадает; ревизия не определена)") or "(старее)"))
        end
    end
    if highest then
        chatMessage("Доступна более новая версия у игрока: "..displayVersion(highest,highestBuild).." (у вас "..displayVersion(U.GetCurrentVersion(),U.GetCurrentBuild()).."). Пожалуйста, обновите DamageLife!")
        chatMessage("Скачать обновление: "..U.GetReleasePage())
        if DamageLifeDB then DamageLifeDB.updateNoticeVersion=highest..":"..tostring(highestBuild or "unknown") end
        U.lastNoticeTime=now
    end
    U.manualDeadline = 0
    return true
end

function U.ApplyReleaseMetadata(tagName, name, htmlUrl, assetUrl, publishedAt, prerelease)
    local v = tostring(tagName or ""):gsub("^v", "")
    if not parts(v) then return false end
    U.lastResult = {
        latestVersion = v,
        name = name or "",
        htmlUrl = htmlUrl or U.RELEASE_PAGE,
        assetUrl = assetUrl or "",
        publishedAt = publishedAt or "",
        prerelease = prerelease and true or false,
        available = U.CompareVersions(v, U.GetCurrentVersion()) > 0,
        source = "github"
    }
    return true
end

local function isActiveBattleground()
    if not GetBattlefieldStatus then return false end
    for i = 1, 3 do
        local status = GetBattlefieldStatus(i)
        if status == "active" then return true end
    end
    return false
end

local function getBroadcastChannel()



    if isActiveBattleground() then
        return "BATTLEGROUND"
    end
    if GetNumRaidMembers and GetNumRaidMembers() > 0 then
        return "RAID"
    end
    if GetNumPartyMembers and GetNumPartyMembers() > 0 then
        return "PARTY"
    end
    if IsInGuild and IsInGuild() then
        return "GUILD"
    end
    return nil
end

local function isPlayerUnit(unit)
    return unit and UnitExists and UnitExists(unit) and UnitIsPlayer and UnitIsPlayer(unit)
end

local function getUnitName(unit)
    if not isPlayerUnit(unit) or not UnitName then return nil end
    local name, realm = UnitName(unit)
    if not name or name == "" then return nil end
    if realm and realm~="" then name=name.."-"..realm end
    return name
end

local function isFriendlyPlayerUnit(unit)
    if not isPlayerUnit(unit) then return false end
    if UnitCanAttack then
        local canAttack = UnitCanAttack("player", unit)
        if canAttack and canAttack ~= 0 then return false end
    end
    if UnitIsFriend then
        local friendly = UnitIsFriend("player", unit)
        if friendly and friendly ~= 0 then return true end
    end
    if UnitReaction then
        local reaction = UnitReaction("player", unit)
        if reaction then return reaction >= 5 end
    end


    return false
end

local directRequests, responseTimes = {}, {}
local lastDirectSend = -1
local function pruneTimes(cache, now)
    for key, time in pairs(cache) do if now - time > 60 then cache[key] = nil end end
end

local function requestDirectPlayer(unit, force)
    local name = getUnitName(unit)
    if not name or not SendAddonMessage then return false end

    local playerName = UnitName and UnitName("player") or ""
    if name == playerName then return false end



    if not isFriendlyPlayerUnit(unit) then return false end

    local now = GetTime and GetTime() or 0
    pruneTimes(directRequests, now)
    if not force and directRequests[name] and now - directRequests[name] < U.directRequestCooldown then return false end
    if not force and now - lastDirectSend < 1 then return false end
    directRequests[name], lastDirectSend = now, now

    U.lastDirectName = name
    U.lastDirectRequest = now
    SendAddonMessage(U.PREFIX, "REQ:" .. U.GetCurrentVersion(), "WHISPER", name)
    if force then U.manualRoutes[#U.manualRoutes+1]="WHISPER "..name end
    return true
end

notifyNewerVersion = function(version, sender, build)
    local current = U.GetCurrentVersion()
    if U.CompareReleases(version,current,build,U.GetCurrentBuild())<=0 then return end

    local now = GetTime and GetTime() or 0

    if not U.lastResult or not U.lastResult.available or U.CompareReleases(version,U.lastResult.latestVersion,build,U.lastResult.build)>0 or (U.CompareVersions(version,U.lastResult.latestVersion)==0 and build and not U.lastResult.build) then
        U.lastPeer = sender or "unknown"
        U.lastResult = { latestVersion = version, available = true, source = "peer", sender = U.lastPeer, build=build }
    end
    version=U.lastResult.latestVersion;build=U.lastResult.build
    local noticeKey=version..":"..tostring(build or "unknown")

    if U.manualDeadline and U.manualDeadline>now then return end
    local alreadyNotified = DamageLifeDB and DamageLifeDB.updateNoticeVersion == noticeKey
    if alreadyNotified then return end
    if (U.lastNoticeTime or 0) > 0 and now - U.lastNoticeTime < U.noticeCooldown then return end

    if DamageLifeDB then
        DamageLifeDB.updateNoticeVersion = noticeKey
    end
    U.lastNoticeTime = now

    chatMessage("у игрока обнаружена версия |cff66ff66" .. displayVersion(version,build) .. "|r " ..
        "(у вас " .. displayVersion(current,U.GetCurrentBuild()) .. "). Пожалуйста, обновите DamageLife!")
    chatMessage("Скачать обновление: "..U.GetReleasePage())
end

function U.RequestPeerCheck(force)
    if not SendAddonMessage then return false end

    local sent = false
    local now = GetTime and GetTime() or 0
    local version = U.GetCurrentVersion()

    if force then
        if U.manualDeadline > now then return false end
        wipe(U.manualPending)
        U.manualDeadline = now + 6
        U.manualRetryAt = now + 3
        U.manualRoutes = {}
        U.manualRetryRoutes = {}
        U.manualSent = 0
        U.manualResponses = 0
        U.manualSummaryShown = false
    end

    if force or now - (U.lastRequest or 0) >= U.requestCooldown then
        local channel = getBroadcastChannel()
        if channel then
            U.lastRequest = now
            SendAddonMessage(U.PREFIX, "REQ:" .. version, channel)
            if force then
                U.manualRoutes[#U.manualRoutes+1]=channel
                U.manualRetryRoutes[#U.manualRetryRoutes+1]={channel=channel}
            end
            sent = true
            U.manualSent = (U.manualSent or 0) + 1
        end
    end

    local directSeen = {}
    local function requestUnique(unit)
        local name = getUnitName(unit)
        if not name or directSeen[name] then return false end
        directSeen[name] = true
        local result=requestDirectPlayer(unit, force)
        if result and force then U.manualRetryRoutes[#U.manualRetryRoutes+1]={channel="WHISPER",name=name} end
        return result
    end
    for _, unit in ipairs({"target", "mouseover", "focus"}) do
        if requestUnique(unit) then sent = true; U.manualSent = (U.manualSent or 0) + 1 end
    end
    for i = 1, 5 do
        if requestUnique("arena" .. i) then sent = true; U.manualSent = (U.manualSent or 0) + 1 end
    end

    if force then
        U.lastManualCheck = now
        if sent then
            chatMessage("проверка "..version..": "..table.concat(U.manualRoutes,", ")..". Ожидаю ответы 6 сек.; один повтор через 3 сек.")
        else
            U.manualDeadline = 0
            chatMessage("не найден доступный игрок или общий канал. В открытом мире выберите игрока целью/наведите на него курсор; без этого WoW 3.3.5a не предоставляет канала ближайших игроков.")
        end
    end
    return sent
end

function U.OnAddonMessage(prefix, message, channel, sender)
    if prefix ~= U.PREFIX or type(message) ~= "string" or #message > 64 or type(sender) ~= "string" then return end
    if channel ~= "WHISPER" and channel ~= "PARTY" and channel ~= "RAID" and channel ~= "GUILD" and channel ~= "BATTLEGROUND" then return end

    local playerName = UnitName and UnitName("player") or ""
    if sender == playerName then return end

    if message == "REQ" or message:sub(1, 4) == "REQ:" then
        if message ~= "REQ" and not parts(message:sub(5)) then return end
        if message~="REQ" then rememberManualPeer(sender,message:sub(5)); notifyNewerVersion(message:sub(5),sender) end
        local now = GetTime and GetTime() or 0
        pruneTimes(responseTimes, now)
        local key = channel == "WHISPER" and sender or channel
        if responseTimes[key] and now - responseTimes[key] < 2 then return end
        responseTimes[key] = now
        local version = U.GetCurrentVersion()
        if SendAddonMessage and channel then
            if channel == "WHISPER" then
                SendAddonMessage(U.PREFIX, "VER:" .. version, "WHISPER", sender)
                SendAddonMessage(U.PREFIX,"REV:"..version..":"..U.GetCurrentBuild(),"WHISPER",sender)
            else
                SendAddonMessage(U.PREFIX, "VER:" .. version, channel)
                SendAddonMessage(U.PREFIX,"REV:"..version..":"..U.GetCurrentBuild(),channel)
            end
        end
        return
    end

    local revisionVersion,revision=message:match("^REV:([vV%d.]+):(%d+)$")
    if revisionVersion and parts(revisionVersion) and #revision<=6 then
        local build=tonumber(revision)
        local now=GetTime()
        for name,entry in pairs(U.peerBuilds) do if now-entry.time>300 then U.peerBuilds[name]=nil end end
        U.peerBuilds[sender]={version=revisionVersion,build=build,time=now}
        rememberManualPeer(sender,revisionVersion)
        notifyNewerVersion(revisionVersion,sender,build)
        return
    end
    local version = message:match("^VER:(.+)$")
    if version and parts(version) then
        rememberManualPeer(sender, version)
        notifyNewerVersion(version, sender, peerBuild(sender,version))
    end
end

function U.SetRepository(owner, repo)
    if not owner or not repo or owner == "" or repo == "" then return false end
    U.REPOSITORY = tostring(owner) .. "/" .. tostring(repo)
    U.RELEASE_PAGE = "https://github.com/" .. U.REPOSITORY .. "/releases/latest"
    return true
end



U.frame = CreateFrame("Frame")
U.frame:RegisterEvent("PLAYER_ENTERING_WORLD")
U.frame:RegisterEvent("PARTY_MEMBERS_CHANGED")
U.frame:RegisterEvent("RAID_ROSTER_UPDATE")
U.frame:RegisterEvent("CHAT_MSG_ADDON")
U.frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
U.frame:RegisterEvent("PLAYER_TARGET_CHANGED")
U.frame:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
U.frame:SetScript("OnEvent", function(_, event, ...)
    if event == "CHAT_MSG_ADDON" then
        U.OnAddonMessage(...)
    elseif event == "PLAYER_TARGET_CHANGED" or event == "UPDATE_MOUSEOVER_UNIT" then


        U.RequestPeerCheck(false)
    elseif event == "PLAYER_ENTERING_WORLD" or event == "PARTY_MEMBERS_CHANGED" or event == "RAID_ROSTER_UPDATE" or event == "ZONE_CHANGED_NEW_AREA" then
        if event == "PLAYER_ENTERING_WORLD" then
            if U.frame._dlTimer then return end
            U.frame._dlTimer = true
            local elapsed = 0
            U.frame:SetScript("OnUpdate", function(self, delta)
                elapsed = elapsed + delta
                if elapsed >= 3 then
                    self:SetScript("OnUpdate", nil)
                    self._dlTimer = nil
                    U.RequestPeerCheck(false)
                end
            end)
        else
            U.RequestPeerCheck(false)
        end
    end
end)

U.manualFrame = CreateFrame("Frame")
U.manualFrame:SetScript("OnUpdate", function()
    if U.manualDeadline and U.manualDeadline > 0 then
        local now=GetTime and GetTime() or 0
        if U.manualRetryAt and now>=U.manualRetryAt and now<U.manualDeadline then
            U.manualRetryAt=nil
            for _,route in ipairs(U.manualRetryRoutes or {}) do
                if route.channel~="WHISPER" or not U.manualPending[route.name] then
                    SendAddonMessage(U.PREFIX,"REQ",route.channel,route.name)
                end
            end
        end
        finishManualCheck(false)
    end
end)

if RegisterAddonMessagePrefix then
    RegisterAddonMessagePrefix(U.PREFIX)
end

_G.DamageLifeUpdateChecker = U
