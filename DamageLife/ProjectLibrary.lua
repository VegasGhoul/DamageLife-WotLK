
local P=DamageLifeProject
local function label(parent,text,x,y,width)
    local f=parent:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    f:SetPoint("TOPLEFT",x,y);f:SetWidth(width or 590);f:SetJustifyH("LEFT");f:SetText(text);return f
end
local function button(parent,text,x,y,width,action)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate");b:SetPoint("TOPLEFT",x,y);b:SetSize(width,28);b:SetText(text);b:SetScript("OnClick",action);return b
end
local function panel(name,title,width,height)
    local f=CreateFrame("Frame",name,UIParent);f:SetSize(width,height);f:SetPoint("CENTER");f:SetFrameStrata("FULLSCREEN_DIALOG");f:EnableMouse(true)
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1});f:SetBackdropColor(.06,.07,.08,.98);f:SetBackdropBorderColor(1,.48,.12,1)
    f:SetClampedToScreen(true);f:SetMovable(true);f:RegisterForDrag("LeftButton");f:SetScript("OnDragStart",function(self) self:StartMoving() end);f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    label(f,title,18,-18,width-140):SetTextColor(1,.55,.2)
    button(f,"Закрыть",width-110,-10,95,function() f:Hide() end)
    if UISpecialFrames then UISpecialFrames[#UISpecialFrames+1]=name end
    return f
end
local examples={
    {"Минимализм",1,false,"Одна карточка цели. Список противников и совместные функции выключены."},
    {"Рейд-лидер",3,true,"Три карточки, список противников и совместные функции включены."},
    {"Целитель",2,true,"Две карточки, список противников, метки целителей и карта включены."},
    {"Фокус урона",5,true,"Пять карточек и список противников. Совместные сигналы выключены."},
}
function P:PreviewPreset(index)
    local data=examples[index];if not data then return end
    if not self.previewWindow then
        local f=panel("DamageLifePresetPreview","ПРЕДПРОСМОТР НАБОРА",640,440);self.previewWindow=f
        f.heading=label(f,"",18,-62,600);f.note=label(f,"",18,-94,600);f.note:SetHeight(50);f.note:SetWordWrap(true);f.cards={}
        for i=1,5 do
            local row=CreateFrame("Frame",nil,f);row:SetPoint("TOPLEFT",18,-155-(i-1)*43);row:SetSize(285,36)
            row:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"});row:SetBackdropColor(.13,.14,.16,.9)
            label(row,"Цель "..i.."  ·  способности и защиты",9,-11,266);f.cards[i]=row
        end
        f.roster=label(f,"ПРОТИВНИКИ\n\nЦелитель  +       91%\nВоин                  82%\nМаг                     73%",330,-163,280)
        f.roster:SetTextColor(.5,.75,1);label(f,"Образец оформления. Настройки не изменены; игровые данные здесь не используются.",18,-390,600):SetHeight(38)
    end
    local f=self.previewWindow;f.heading:SetText(data[1]);f.note:SetText(data[4])
    for i,row in ipairs(f.cards) do if i<=data[2] then row:Show() else row:Hide() end end
    if data[3] then f.roster:Show() else f.roster:Hide() end;f:Show()
end
function P:LibraryWindow()
    if self.libraryWindow then self.libraryWindow:Show();return end
    local f=panel("DamageLifeProfileLibrary","БИБЛИОТЕКА НАБОРОВ",660,600);self.libraryWindow=f
    local function field(title,y,height)
        label(f,title,20,y,620)
        local edit=CreateFrame("EditBox",nil,f,"InputBoxTemplate");edit:SetPoint("TOPLEFT",26,y-24);edit:SetSize(610,height or 25);edit:SetFontObject(GameFontHighlightSmall);edit:SetAutoFocus(false);edit:SetMaxLetters(500)
        return edit
    end
    local title=field("Название набора",-58);title:SetText("Мой набор")
    local author=field("Автор / игровой ник (необязательно)",-118);author:SetText(UnitName("player") or "")
    local role=field("Роль: например, целитель или лидер БГ",-178);role:SetText("Любая")
    local description=field("Описание: что изменяется",-238);description:SetMaxLetters(500)
    local code=field("Код DLSET1 для обмена с другими игроками",-298,80);code:SetMultiLine(true);code:SetMaxLetters(202000)
    local status=label(f,"Наборы хранятся локально. Код передаёте вы сами.",20,-417,620);status:SetHeight(65);status:SetWordWrap(true)
    local selected=0
    button(f,"Сохранить текущие",20,-480,195,function()
        local ok,msg=P:SaveLibrary(title:GetText(),author:GetText(),role:GetText(),description:GetText())
        status:SetText(ok and "Настройки сохранены с описанием и версией." or msg)
    end)
    button(f,"Выбрать сохранённый",229,-480,210,function()
        local list=DamageLifeDB.projectLibrary or {};if #list==0 then status:SetText("Библиотека пуста");return end
        selected=selected%#list+1;local item=list[selected];title:SetText(item.title);author:SetText(item.author);role:SetText(item.role);description:SetText(item.description or "");code:SetText(P:LibraryCode(item));code:HighlightText();status:SetText("Версия: "..item.version..". Перед применением проверьте описание.")
    end)
    button(f,"Импорт в библиотеку",450,-480,190,function() local ok,msg=P:ReadLibraryCode(code:GetText());status:SetText(ok and "Набор добавлен. Выберите его перед применением." or msg) end)
    button(f,"Применить выбранный",20,-528,210,function()
        local item=(DamageLifeDB.projectLibrary or {})[selected];if not item then status:SetText("Сначала выберите сохранённый набор");return end
        local current=GetAddOnMetadata("DamageLife","Version") or ""
        if item.version:match("^(%d+%.%d+)")~=current:match("^(%d+%.%d+)") then status:SetText("Набор для другой основной версии. Запросите обновлённый код у автора.");return end
        if InCombatLockdown() then status:SetText("Применение доступно после боя");return end
        P.presetBackup={code=P:Export(),team=DamageLifeDB.teamplay};local ok,msg=P:Import(item.code);status:SetText(ok and "Применено. Отмена доступна кнопкой «Отменить набор» в основном окне." or tostring(msg))
    end)
    button(f,"Удалить выбранный",247,-528,195,function()
        local list=DamageLifeDB.projectLibrary or {};if list[selected] then table.remove(list,selected);selected=0;status:SetText("Набор удалён из библиотеки");code:SetText("") end
    end)
    button(f,"Копировать код",460,-528,180,function() code:HighlightText();code:SetFocus();status:SetText("Нажмите Ctrl+C, чтобы скопировать код.") end)
end
