



DamageLifeSpecDatabase={version="0.6.0",gameVersion="3.3.5a",reviewDate="2026-09-24",specs={},byId={},byClass={},signatureIDs={},healerPackages={}}
local DB=DamageLifeSpecDatabase
local function add(id,role,signatures,defensive,burst,control,execute,healing)
 local class,name=id:match("^([^_]+)_(.+)$")
 local label=name:gsub("_"," "):lower():gsub("^%l",string.upper)
 local e={id=id,class=class,name=label,role=role,signatureIDs=signatures,
 defensive=defensive,burst=burst,control=control,execute=execute,healing=healing or {},
 referenceBuild="PvP variants / 3.3.5a",source="Talented 3.3.5 talent data",confidence="reference",
 fingerprint={},talentNames={},notes="Optional talents require observations; unknown is not ready."}
 for _,spellId in ipairs(signatures) do
  local spellName=GetSpellInfo and GetSpellInfo(spellId)
  if spellName then e.talentNames[#e.talentNames+1]=spellName end
 end
 e.fingerprint=e.talentNames
 if role=="HEALER" then
  e.healingBurst=burst; e.healingDefensive=defensive
  DB.healerPackages[id]={healing=e.healing,burst=burst,defensive=defensive}
 end
 DB.specs[#DB.specs+1]=e; DB.byId[id]=e; DB.signatureIDs[id]=signatures
 DB.byClass[class]=DB.byClass[class] or {}; DB.byClass[class][#DB.byClass[class]+1]=e
end
add("DEATHKNIGHT_BLOOD","DAMAGER",{55050,55233,49028},{48792,48707,48743,55233,48982},{49028,49016,47568},{49576,45524,47528,47476},{},{})
add("DEATHKNIGHT_FROST","DAMAGER",{49143,49184,49203,51271},{48792,48707,48743,51271},{51271,47568},{49576,45524,47528,47476,49203},{},{})
add("DEATHKNIGHT_UNHOLY","DAMAGER",{55090,49206,49222},{48792,48707,48743,49222,51052},{49206,47568},{49576,45524,47528,47476},{},{})
add("DRUID_BALANCE","RANGED",{48505,50516,33831},{22812},{48505,33831},{33786,53308,8983,61384},{},{})
add("DRUID_FERAL","DAMAGER",{50334,33876,33878},{22812,61336,22842},{50334,5217},{33786,8983,49802,49376},{},{})
add("DRUID_RESTORATION","HEALER",{18562,33891,48438},{22812},{17116,18562},{33786,53308,8983,18658},{},{18562,53251,48441,48443,48451,50464,48378})
add("HUNTER_BEAST_MASTERY","RANGED",{19574,34692},{19263,5384,781},{19574,3045},{19577,14311,13809,5116,53271},{61006},{})
add("HUNTER_MARKSMANSHIP","RANGED",{53209,34490},{19263,5384,781},{3045,23989},{34490,14311,13809,5116},{61006},{})
add("HUNTER_SURVIVAL","RANGED",{53301,19386,3674},{19263,5384,781},{3045},{49012,14311,13809,5116},{61006},{})
add("MAGE_ARCANE","RANGED",{44425,12042,31589},{45438,66,43020},{12042,12043},{2139,12826,42917,31589},{},{})
add("MAGE_FIRE","RANGED",{44457,31661,11129},{45438,66,43020},{11129},{2139,12826,42917,42950,42945},{},{})
add("MAGE_FROST","RANGED",{11426,44572,31687},{45438,43039,66},{12472,11958},{2139,12826,42917,44572},{},{})
add("PALADIN_HOLY","HEALER",{20473,53563,31842},{642,498,10278,6940},{31884,20216,31842},{10308},{},{48825,48782,48785,53563,53601,48788})
add("PALADIN_PROTECTION","DAMAGER",{31935,53595,20925},{642,498,10278,6940,64205},{31884},{10308,48827},{},{})
add("PALADIN_RETRIBUTION","DAMAGER",{35395,53385,20066},{642,498,10278,6940},{31884},{10308,20066},{48806},{})
add("PRIEST_DISCIPLINE","HEALER",{47540,33206,10060},{33206,48173,48066},{10060,64843},{10890,9484},{},{53007,48066,48113,48071,48063,48068})
add("PRIEST_HOLY","HEALER",{34861,47788,724},{47788,48173,48066},{64843},{10890,9484},{},{48089,48087,48071,48063,48068,48113})
add("PRIEST_SHADOW","RANGED",{34914,47585},{47585,48173,48066},{},{15487,64044,10890},{48158},{})
add("ROGUE_ASSASSINATION","DAMAGER",{1329,51662},{31224,26669,26889},{14177,51662},{2094,8643,1833,1776,51722},{},{})
add("ROGUE_COMBAT","DAMAGER",{13750,51690},{31224,26669,26889},{13750,51690,13877},{2094,8643,1833,1776,51722},{},{})
add("ROGUE_SUBTLETY","DAMAGER",{36554,51713,14183},{31224,26669,26889,14185},{51713,14183},{2094,8643,1833,1776,51722},{},{})
add("SHAMAN_ELEMENTAL","RANGED",{16166,51490,30706},{},{16166,2825,32182},{51514,57994,2484,51490},{},{})
add("SHAMAN_ENHANCEMENT","DAMAGER",{17364,60103,51533},{30823},{51533,2825,32182},{51514,57994,2484},{},{})
add("SHAMAN_RESTORATION","HEALER",{974,61295,16190},{49284},{16188,55198,16190,2825,32182},{51514,57994,2484},{},{61301,49284,49273,49276,55459})
add("WARLOCK_AFFLICTION","RANGED",{30108,48181,18220},{48020,47860,29858},{},{6215,47860,47897},{},{})
add("WARLOCK_DEMONOLOGY","RANGED",{30146,47241,47193},{48020,47860,29858},{47241,47193},{6215,47860,47897},{},{})
add("WARLOCK_DESTRUCTION","RANGED",{50796,30283},{48020,47860,29858},{17962},{6215,47860,47897,47847},{},{})
add("WARRIOR_ARMS","DAMAGER",{12294,46924},{871,23920,55694},{1719,46924},{5246,72,676,1715},{47471},{})
add("WARRIOR_FURY","DAMAGER",{23881,46917},{871,23920,55694},{1719,12292},{5246,72,676,1715},{47471},{})
add("WARRIOR_PROTECTION","DAMAGER",{20243,46968},{871,12975,23920,55694,2565},{1719},{46968,12809,5246,676},{47471},{})




local function extend(id,field,ids)
 local list=DB.byId[id][field]
 for _,spellId in ipairs(ids) do
  local found=false
  for _,old in ipairs(list) do if old==spellId then found=true; break end end
  if not found then list[#list+1]=spellId end
 end
end
local function remove(id,field,spellId)
 local list=DB.byId[id][field]
 for i=#list,1,-1 do if list[i]==spellId then table.remove(list,i) end end
end
for _,id in ipairs({"DEATHKNIGHT_BLOOD","DEATHKNIGHT_FROST","DEATHKNIGHT_UNHOLY"}) do
 extend(id,"burst",{45529})
end
extend("DEATHKNIGHT_FROST","defensive",{49039})
extend("DEATHKNIGHT_UNHOLY","defensive",{49039})
extend("DEATHKNIGHT_BLOOD","defensive",{49005})
for _,id in ipairs({"DRUID_BALANCE","DRUID_FERAL","DRUID_RESTORATION"}) do
 extend(id,"defensive",{22842})
end
extend("DRUID_RESTORATION","burst",{29166})
for _,id in ipairs({"HUNTER_BEAST_MASTERY","HUNTER_MARKSMANSHIP","HUNTER_SURVIVAL"}) do
 extend(id,"defensive",{53271,53480})
end
remove("HUNTER_BEAST_MASTERY","control",53271)
extend("HUNTER_MARKSMANSHIP","control",{19503})
extend("HUNTER_SURVIVAL","control",{19503})
for _,id in ipairs({"MAGE_ARCANE","MAGE_FIRE","MAGE_FROST"}) do
 extend(id,"defensive",{1953,43010,43012,43020})
 extend(id,"burst",{55342})
end
extend("MAGE_ARCANE","burst",{12472})
extend("MAGE_FROST","burst",{31687})
for _,id in ipairs({"PALADIN_HOLY","PALADIN_PROTECTION","PALADIN_RETRIBUTION"}) do
 extend(id,"defensive",{1044,53601,64205})
end
extend("PALADIN_HOLY","defensive",{31821})
extend("PALADIN_HOLY","burst",{54428})
remove("PRIEST_SHADOW","defensive",48173)
for _,id in ipairs({"PRIEST_DISCIPLINE","PRIEST_HOLY","PRIEST_SHADOW"}) do
 extend(id,"defensive",{6346})
 extend(id,"burst",{34433,14751})
end
extend("PRIEST_DISCIPLINE","burst",{64901})
extend("PRIEST_HOLY","burst",{64901})
extend("PRIEST_SHADOW","defensive",{586})
for _,id in ipairs({"ROGUE_ASSASSINATION","ROGUE_COMBAT","ROGUE_SUBTLETY"}) do
 extend(id,"defensive",{11305})
 extend(id,"control",{1766,51724})
end
extend("ROGUE_SUBTLETY","defensive",{36554})
extend("ROGUE_ASSASSINATION","defensive",{14185})
for _,id in ipairs({"SHAMAN_ELEMENTAL","SHAMAN_ENHANCEMENT","SHAMAN_RESTORATION"}) do
 extend(id,"defensive",{8177,8143,58582})
end
extend("SHAMAN_ENHANCEMENT","defensive",{58875})
for _,id in ipairs({"WARLOCK_AFFLICTION","WARLOCK_DEMONOLOGY","WARLOCK_DESTRUCTION"}) do
 remove(id,"defensive",29858)
 extend(id,"defensive",{47891,47986,18708})
end
extend("WARLOCK_DEMONOLOGY","defensive",{47241})
extend("WARRIOR_ARMS","defensive",{2565,18499})
extend("WARRIOR_ARMS","burst",{12328})
extend("WARRIOR_ARMS","control",{12323,6552})
extend("WARRIOR_PROTECTION","defensive",{18499})
extend("WARRIOR_PROTECTION","control",{72,6552})




DB.cooldowns={
 [18499]=30,[12328]=30,[1044]=25,[64205]=120,[31821]=120,
 [14751]=180,[6346]=180,[34433]=300,[64901]=360,
 [12051]=240,[55342]=180,[31687]=180,[11958]=480,[19503]=30,
 [14185]=480,[36554]=30,[18708]=180,[49039]=120,[49005]=180,
 [47568]=300,[49028]=90,[29166]=180,[47241]=180,
 [8177]=15,[58582]=30,[53271]=60,
 [19574]=120,
}
DB.abilityNotes={
 [49005]="Необязательный талант «Метка крови»; есть не в каждом билде.",
 [49039]="Необязательный талант ветки «Лёд»; гибридные билды могут отличаться.",
 [64205]="Талант ветки «Защита»; его наличие у цели нужно подтвердить.",
 [31821]="Талант ветки «Свет»; наличие и доступность требуют данных.",
 [12472]="Талант ветки «Лёд»; встречается также в гибридных аркан-билдах.",
 [53271]="Требует живого доступного питомца. Наличие питомца ещё не подтверждает готовность.",
 [53480]="Способность определённых питомцев охотника. Без подтверждения — нет данных.",
 [58582]="Защитный щит игрока требует символа тотема каменного когтя; сам тотем его не доказывает.",
 [58875]="Способность призрачных волков; требует призванных духов.",
 [47986]="Жертвоприношение демона Бездны; зависит от выбранного демона.",
 [18708]="Необязательный талант «Господство Скверны».",
 [22842]="Неистовое восстановление требует облика медведя и ярости.",
 [2565]="Блок щитом требует щита и подходящей стойки.",
 [54428]="Восполнение маны; во время действия снижает исходящее исцеление.",
 [14751]="Необязательный талант «Внутреннее сосредоточение».",
 [14185]="Талант «Подготовка»; присутствует также в гибридных мути-билдах.",
 [586]="Освобождение от ограничений движения требует таланта «Улучшенный облик Тьмы».",
}

for _,entry in ipairs(DB.specs) do
 if entry.id~="WARRIOR_FURY" then
  entry.packageReview="2026-09-24: user talent builds, WoWCircle PvP guides and 3.3.5 spell records"
 end
end


local signatureByName
function DB:CanonicalSignatureID(id,name)
 if not signatureByName then
  signatureByName={}
  for _,entry in ipairs(self.specs) do
   for _,spellId in ipairs(entry.signatureIDs) do
    local n=GetSpellInfo and GetSpellInfo(spellId)
    if n then signatureByName[n]=spellId end
   end
  end
 end
 return signatureByName[name or (GetSpellInfo and GetSpellInfo(id))] or id
end
