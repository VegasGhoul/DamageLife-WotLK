DamageLifeDB = DamageLifeDB or {}; DamageLifeDB.keyPress = DamageLifeDB.keyPress or {keys={}, animation=true, enable=true}; DamageLifeKeyPressSV = DamageLifeDB.keyPress;
if(SnowfallKeyPress and SnowfallKeyPress.animation and SnowfallKeyPress.animation.defaultHandler)then
SnowfallKeyPress.animation.savedDefaultHandler=SnowfallKeyPress.animation.defaultHandler;end
