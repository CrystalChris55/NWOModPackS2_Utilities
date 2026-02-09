if not isClient() then return end

require "ISUI/ISCollapsableWindow"
require "ISUI/ISScrollingListBox"
require "ISUI/ISComboBox"

ChatColorsMenu = ISCollapsableWindow:derive("ChatColorsMenu")

local FONT_HGT_SMALL = getTextManager():getFontHeight(UIFont.Small)
local WC_CHECKMARK_TEXTURE = getTexture("media/ui/WCcheckmark.png")
local WC_SLIDER_THUMB_TEXTURE = getTexture("media/ui/WCsliderThumb.png")

function ChatColorsMenu:new(x, y, width, height)
    local o = ISCollapsableWindow:new(x, y, width, height)
    setmetatable(o, self)
    self.__index = self
    o:setResizable(false)
    o.title = "Chat Colors/Sounds Menu"
    o.colorSettings = {}
    o.minimumWidth = 850
    o.minimumHeight = 945
    o.activeTab = "colors"
    o.colorTabControls = {}
    o.soundTabControls = {}
    o.diceTabControls = {}
    o.adminTabControls = {}
    o.diceColorSettings = {}
    o.adminIconOptions = nil
    o.selectedAdminIcon = "Item_Hammer"
    return o
end

function ChatColorsMenu:createChildren()
    ISCollapsableWindow.createChildren(self)
    self:populatePanel()
end

function ChatColorsMenu:getExamplePlayerNameText(suffix)
    local name = "John"
    local player = getPlayer()
    if player then
        local username = player:getUsername()
        if WRC.Meta.GetName then
            name = WRC.Meta.GetName(username) or username or name
        else
            name = username or name
        end
    end
    return tostring(name) .. (suffix or " ")
end

function ChatColorsMenu:getExamplePlayerNameColor()
    local player = getPlayer()
    if player and WRC.Meta.GetNameColor then
        return self:parseColorString(WRC.Meta.GetNameColor(player:getUsername()))
    end
    return self:parseColorString(WRC.ChatColors["playerDefault"])
end

function ChatColorsMenu:isAdminUser()
    local player = getPlayer()
    if not player or not player.getAccessLevel then
        return false
    end
    local access = player:getAccessLevel() or "None"
    return access == "Admin"
end

function ChatColorsMenu:registerTabControl(control, tabKey)
    if tabKey == "sounds" then
        table.insert(self.soundTabControls, control)
    elseif tabKey == "dice" then
        table.insert(self.diceTabControls, control)
    elseif tabKey == "admin" then
        table.insert(self.adminTabControls, control)
    else
        table.insert(self.colorTabControls, control)
    end
    control:setVisible(self.activeTab == tabKey)
end

function ChatColorsMenu:registerTabControls(controls, tabKey)
    for _, control in ipairs(controls) do
        self:registerTabControl(control, tabKey)
    end
end

function ChatColorsMenu:updateTabButtons()
    if self.colorsTabButton then
        self.colorsTabButton:setTitle(self.activeTab == "colors" and "[Chat Colors]" or "Chat Colors")
    end
    if self.diceTabButton then
        self.diceTabButton:setTitle(self.activeTab == "dice" and "[Dice]" or "Dice")
    end
    if self.adminTabButton then
        self.adminTabButton:setTitle(self.activeTab == "admin" and "[Admin]" or "Admin")
    end
    if self.soundsTabButton then
        self.soundsTabButton:setTitle(self.activeTab == "sounds" and "[Sound Settings]" or "Sound Settings")
    end
end

function ChatColorsMenu:setActiveTab(tabKey)
    self.activeTab = tabKey
    for _, control in ipairs(self.colorTabControls) do
        control:setVisible(tabKey == "colors")
    end
    for _, control in ipairs(self.diceTabControls) do
        control:setVisible(tabKey == "dice")
    end
    for _, control in ipairs(self.adminTabControls) do
        control:setVisible(tabKey == "admin")
    end
    for _, control in ipairs(self.soundTabControls) do
        control:setVisible(tabKey == "sounds")
    end
    if tabKey == "admin" then
        self:clearAdminIconSearch(true)
        self:clearAdminPlayerSearch(true)
    end
    self:updateTabButtons()
end

function ChatColorsMenu:onTabButtonClick(button)
    if button and button.tabKey then
        self:setActiveTab(button.tabKey)
    end
end

function ChatColorsMenu:populatePanel()
    local titleBarHeight = self:titleBarHeight()
    local tabY = titleBarHeight + 8
    local tabHeight = 24
    local tabGap = 10
    local y = tabY + tabHeight + tabGap
    local leftCol = 10
    local rightCol = self.width / 2 + 10
    local colWidth = (self.width - 30) / 2

    self.colorsTabButton = ISButton:new(10, tabY, 140, 24, "Chat Colors", self, ChatColorsMenu.onTabButtonClick)
    self.colorsTabButton:initialise()
    self.colorsTabButton:instantiate()
    self.colorsTabButton.tabKey = "colors"
    self:addChild(self.colorsTabButton)

    self.soundsTabButton = ISButton:new(156, tabY, 140, 24, "Sound Settings", self, ChatColorsMenu.onTabButtonClick)
    self.soundsTabButton:initialise()
    self.soundsTabButton:instantiate()
    self.soundsTabButton.tabKey = "sounds"
    self:addChild(self.soundsTabButton)

    self.diceTabButton = ISButton:new(302, tabY, 140, 24, "Dice", self, ChatColorsMenu.onTabButtonClick)
    self.diceTabButton:initialise()
    self.diceTabButton:instantiate()
    self.diceTabButton.tabKey = "dice"
    self:addChild(self.diceTabButton)

    if self:isAdminUser() then
        self.adminTabButton = ISButton:new(448, tabY, 140, 24, "Admin", self, ChatColorsMenu.onTabButtonClick)
        self.adminTabButton:initialise()
        self.adminTabButton:instantiate()
        self.adminTabButton.tabKey = "admin"
        self:addChild(self.adminTabButton)
    end
    
    self.colorSettings = {
        {
            key="SayColor", 
            label="Say", 
            getter=WRC.Meta.GetSayColor, 
            setter=WRC.Meta.SetSayColor,
            x=leftCol, 
            y=y, 
            width=colWidth,
            exampleParts={
                {text="[Normal] ", colorGetter=function() return self:parseColorString(WRC.Meta.GetSayColor()) end},
                {text=self:getExamplePlayerNameText(" "), colorGetter=function() return self:getExamplePlayerNameColor() end},
                {text="says", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end},
                {text=", \"Hello there!\"", colorGetter=function() return self:parseColorString(WRC.Meta.GetSayColor()) end},
                {text=" as they smiles.", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end}
            }
        },
        {
            key="EmoteColor", 
            label="Emote / Me", 
            getter=WRC.Meta.GetEmoteColor, 
            setter=WRC.Meta.SetEmoteColor,
            x=rightCol, 
            y=y, 
            width=colWidth,
            exampleParts={
                {text=self:getExamplePlayerNameText(" "), colorGetter=function() return self:getExamplePlayerNameColor() end},
                {text="waves enthusiastically", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end}
            }
        },
        {
            key="DoColor", 
            label="Do / Environment", 
            getter=WRC.Meta.GetDoColor, 
            setter=WRC.Meta.SetDoColor,
            x=leftCol, 
            y=y + 120, 
            width=colWidth,
            exampleParts={
                {text="The door creaks open slowly", colorGetter=function() return self:parseColorString(WRC.Meta.GetDoColor()) end}
            }
        },
        {
            key="OocColor", 
            label="OOC", 
            getter=WRC.Meta.GetOocColor, 
            setter=WRC.Meta.SetOocColor,
            x=rightCol, 
            y=y + 120, 
            width=colWidth,
            exampleParts={
                {text=self:getExamplePlayerNameText(": "), colorGetter=function() return self:getExamplePlayerNameColor() end},
                {text="((Out of character))", colorGetter=function() return self:parseColorString(WRC.Meta.GetOocColor()) end}
            }
        },
        {
            key="WhisperVolumeColor", 
            label="Whisper", 
            getter=WRC.Meta.GetWhisperVolumeColor, 
            setter=WRC.Meta.SetWhisperVolumeColor,
            x=leftCol, 
            y=y + 240, 
            width=colWidth,
            exampleParts={
                {text="[Whisper] ", colorGetter=function() return self:parseColorString(WRC.Meta.GetWhisperVolumeColor()) end},
                {text=self:getExamplePlayerNameText(" "), colorGetter=function() return self:getExamplePlayerNameColor() end},
                {text="whispers", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end},
                {text=", \"Psst...\"", colorGetter=function() return self:parseColorString(WRC.Meta.GetWhisperVolumeColor()) end},
                {text=" as they lean in.", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end}
            }
        },
        {
            key="LowVolumeColor", 
            label="Low / Quiet", 
            getter=WRC.Meta.GetLowVolumeColor, 
            setter=WRC.Meta.SetLowVolumeColor,
            x=rightCol, 
            y=y + 240, 
            width=colWidth,
            exampleParts={
                {text="[Quiet] ", colorGetter=function() return self:parseColorString(WRC.Meta.GetLowVolumeColor()) end},
                {text=self:getExamplePlayerNameText(" "), colorGetter=function() return self:getExamplePlayerNameColor() end},
                {text="quietly says", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end},
                {text=", \"Shh...\"", colorGetter=function() return self:parseColorString(WRC.Meta.GetLowVolumeColor()) end},
                {text=" while checking the hall.", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end}
            }
        },
        {
            key="LoudVolumeColor", 
            label="Yell / Loud", 
            getter=WRC.Meta.GetLoudVolumeColor, 
            setter=WRC.Meta.SetLoudVolumeColor,
            x=rightCol, 
            y=y + 360, 
            width=colWidth,
            exampleParts={
                {text="[Loud] ", colorGetter=function() return self:parseColorString(WRC.Meta.GetLoudVolumeColor()) end},
                {text=self:getExamplePlayerNameText(" "), colorGetter=function() return self:getExamplePlayerNameColor() end},
                {text="loudly says", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end},
                {text=", \"Watch out!\"", colorGetter=function() return self:parseColorString(WRC.Meta.GetLoudVolumeColor()) end},
                {text=" as they point ahead.", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end}
            }
        },
        {
            key="ShoutVolumeColor",
            label="Shout",
            getter=WRC.Meta.GetShoutVolumeColor,
            setter=WRC.Meta.SetShoutVolumeColor,
            x=leftCol,
            y=y + 480,
            width=colWidth,
            exampleParts={
                {text="[Shout] ", colorGetter=function() return self:parseColorString(WRC.Meta.GetShoutVolumeColor()) end},
                {text=self:getExamplePlayerNameText(" "), colorGetter=function() return self:getExamplePlayerNameColor() end},
                {text="shouts", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end},
                {text=", \"HELP!\"", colorGetter=function() return self:parseColorString(WRC.Meta.GetShoutVolumeColor()) end},
                {text=" while waving both arms.", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end}
            }
        },
        {
            key="HighlightColor",
            label="Bracket Highlighting",
            getter=WRC.Meta.GetHighlightColor,
            setter=WRC.Meta.SetHighlightColor,
            x=rightCol,
            y=y + 480,
            width=colWidth,
            exampleParts={
                {text=self:getExamplePlayerNameText(" "), colorGetter=function() return self:getExamplePlayerNameColor() end},
                {text=" performs a  ", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end},
                {text="[GRAPPLE]", colorGetter=function() return self:parseColorString(WRC.Meta.GetHighlightColor()) end},                
                {text=" against Powley.", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end},
            }
        },
        {
            key="SlashHighlightColor",
            label="Slash Highlighting",
            getter=WRC.Meta.GetSlashHighlightColor,
            setter=WRC.Meta.SetSlashHighlightColor,
            x=leftCol,
            y=y + 600,
            width=colWidth,
            exampleParts={
                {text="\"What are you ", colorGetter=function() return self:parseColorString(WRC.Meta.GetSayColor()) end},
                {text="/doing/", colorGetter=function() return self:parseColorString(WRC.Meta.GetSlashHighlightColor()) end},
                {text="?!\"", colorGetter=function() return self:parseColorString(WRC.Meta.GetSayColor()) end}
            }
        },
        {
            key="AsteriskHighlightColor",
            label="Asterisk Highlighting",
            getter=WRC.Meta.GetAsteriskHighlightColor,
            setter=WRC.Meta.SetAsteriskHighlightColor,
            x=rightCol,
            y=y + 600,
            width=colWidth,
            exampleParts={
                {text="\"Stay ", colorGetter=function() return self:parseColorString(WRC.Meta.GetSayColor()) end},
                {text="*close*", colorGetter=function() return self:parseColorString(WRC.Meta.GetAsteriskHighlightColor()) end},
                {text=" and keep moving.\"", colorGetter=function() return self:parseColorString(WRC.Meta.GetSayColor()) end}
            }
        },
        {
            key="DoubleAsteriskHighlightColor",
            label="Double Asterisk Highlighting",
            getter=WRC.Meta.GetDoubleAsteriskHighlightColor,
            setter=WRC.Meta.SetDoubleAsteriskHighlightColor,
            x=leftCol,
            y=y + 720,
            width=colWidth,
            exampleParts={
                {text="\"Move ", colorGetter=function() return self:parseColorString(WRC.Meta.GetSayColor()) end},
                {text="**NOW**", colorGetter=function() return self:parseColorString(WRC.Meta.GetDoubleAsteriskHighlightColor()) end},
                {text="!\"", colorGetter=function() return self:parseColorString(WRC.Meta.GetSayColor()) end}
            }
        },
        {
            key="PlayerNameColor",
            label="Player Name",
            getter=function()
                local player = getPlayer()
                if not player then
                    return WRC.ChatColors["playerDefault"]
                end
                return WRC.Meta.GetNameColor(player:getUsername())
            end,
            setter=function(color)
                local nr, ng, nb = self:parseColorString(color)
                local player = getPlayer()
                if player then
                    WRC.PlayerColors = WRC.PlayerColors or {}
                    WRC.PlayerColors[player:getUsername()] = {r = nr, g = ng, b = nb}
                end
                WRC.Meta.SetNameColor(nr, ng, nb)
            end,
            x=leftCol, 
            y=y + 360, 
            width=colWidth,
            exampleParts={
                {
                    text=self:getExamplePlayerNameText(" "),
                    colorGetter=function() return self:getExamplePlayerNameColor() end
                },
                {text="says", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end},
                {text=", \"This is my chat name color.\"", colorGetter=function() return self:parseColorString(WRC.Meta.GetSayColor()) end},
                {text=" with a grin.", colorGetter=function() return self:parseColorString(WRC.Meta.GetEmoteColor()) end}
            }
        },
    }
    
    for _, setting in ipairs(self.colorSettings) do
        self:createColorSetting(setting)
    end

    self.diceColorSettings = {
        {
            key="DiceMeleeAttackColor",
            label="Melee Attack",
            getter=WRC.Meta.GetDiceMeleeAttackColor,
            setter=WRC.Meta.SetDiceMeleeAttackColor,
            x=leftCol,
            y=y,
            width=colWidth,
            tabKey="dice",
            exampleParts={
                {text="[Dice] Melee Attack roll result preview", colorGetter=function() return self:parseColorString(WRC.Meta.GetDiceMeleeAttackColor()) end}
            }
        },
        {
            key="DiceMeleeDefenseColor",
            label="Melee Defense",
            getter=WRC.Meta.GetDiceMeleeDefenseColor,
            setter=WRC.Meta.SetDiceMeleeDefenseColor,
            x=rightCol,
            y=y,
            width=colWidth,
            tabKey="dice",
            exampleParts={
                {text="[Dice] Melee Defense roll result preview", colorGetter=function() return self:parseColorString(WRC.Meta.GetDiceMeleeDefenseColor()) end}
            }
        },
        {
            key="DiceRangedAttackColor",
            label="Ranged Attack",
            getter=WRC.Meta.GetDiceRangedAttackColor,
            setter=WRC.Meta.SetDiceRangedAttackColor,
            x=leftCol,
            y=y + 120,
            width=colWidth,
            tabKey="dice",
            exampleParts={
                {text="[Dice] Ranged Attack roll result preview", colorGetter=function() return self:parseColorString(WRC.Meta.GetDiceRangedAttackColor()) end}
            }
        },
        {
            key="DiceRangedDefenseColor",
            label="Ranged Defense",
            getter=WRC.Meta.GetDiceRangedDefenseColor,
            setter=WRC.Meta.SetDiceRangedDefenseColor,
            x=rightCol,
            y=y + 120,
            width=colWidth,
            tabKey="dice",
            exampleParts={
                {text="[Dice] Ranged Defense roll result preview", colorGetter=function() return self:parseColorString(WRC.Meta.GetDiceRangedDefenseColor()) end}
            }
        },
        {
            key="DiceSkillColor",
            label="Skill Rolls",
            getter=WRC.Meta.GetDiceSkillColor,
            setter=WRC.Meta.SetDiceSkillColor,
            x=leftCol,
            y=y + 240,
            width=colWidth,
            tabKey="dice",
            exampleParts={
                {text="[Dice] Skill roll result preview", colorGetter=function() return self:parseColorString(WRC.Meta.GetDiceSkillColor()) end}
            }
        },
        {
            key="DicePerceptionColor",
            label="Perception",
            getter=WRC.Meta.GetDicePerceptionColor,
            setter=WRC.Meta.SetDicePerceptionColor,
            x=rightCol,
            y=y + 240,
            width=colWidth,
            tabKey="dice",
            exampleParts={
                {text="[Dice] Perception roll result preview", colorGetter=function() return self:parseColorString(WRC.Meta.GetDicePerceptionColor()) end}
            }
        },
        {
            key="DiceHidingColor",
            label="Hiding",
            getter=WRC.Meta.GetDiceHidingColor,
            setter=WRC.Meta.SetDiceHidingColor,
            x=leftCol,
            y=y + 360,
            width=colWidth,
            tabKey="dice",
            exampleParts={
                {text="[Dice] Hiding roll result preview", colorGetter=function() return self:parseColorString(WRC.Meta.GetDiceHidingColor()) end}
            }
        },
        {
            key="DiceResolveColor",
            label="Resolve",
            getter=WRC.Meta.GetDiceResolveColor,
            setter=WRC.Meta.SetDiceResolveColor,
            x=rightCol,
            y=y + 360,
            width=colWidth,
            tabKey="dice",
            exampleParts={
                {text="[Dice] Resolve roll result preview", colorGetter=function() return self:parseColorString(WRC.Meta.GetDiceResolveColor()) end}
            }
        },
        {
            key="DiceRobustnessColor",
            label="Robustness",
            getter=WRC.Meta.GetDiceRobustnessColor,
            setter=WRC.Meta.SetDiceRobustnessColor,
            x=leftCol,
            y=y + 480,
            width=colWidth,
            tabKey="dice",
            exampleParts={
                {text="[Dice] Robustness roll result preview", colorGetter=function() return self:parseColorString(WRC.Meta.GetDiceRobustnessColor()) end}
            }
        }
    }

    for _, setting in ipairs(self.diceColorSettings) do
        self:createColorSetting(setting)
    end

    local soundCardWidth = 520
    local soundCardX = math.floor((self.width - soundCardWidth) / 2)
    self:createSoundSettings(soundCardX, y + 4, soundCardWidth)

    if self:isAdminUser() then
        self:createAdminSettings(10, y + 4, self.width - 20)
    end
    
    local buttonY = y + 850
    self.okButton = ISButton:new(self.width - 120, buttonY, 100, 25, "OK", self, ChatColorsMenu.onOK)
    self.okButton:initialise()
    self.okButton:instantiate()
    self:addChild(self.okButton)

    self:setActiveTab("colors")
end

function ChatColorsMenu:parseColorString(colorStr)
    if type(colorStr) == "table" then
        return colorStr.r or 1, colorStr.g or 1, colorStr.b or 1
    end
    
    if type(colorStr) ~= "string" then
        return 1, 1, 1
    end
    
    local r, g, b = colorStr:match("<RGB:([%d%.]+),([%d%.]+),([%d%.]+)>")
    if r and g and b then
        return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1
    end
    
    return 1, 1, 1
end

function ChatColorsMenu:formatColorString(r, g, b)
    if type(r) == "table" then
        return string.format("<RGB:%.2f,%.2f,%.2f>", r.r or 0, r.g or 0, r.b or 0)
    end
    return string.format("<RGB:%.2f,%.2f,%.2f>", r or 0, g or 0, b or 0)
end

function ChatColorsMenu:refreshAllColorExamples()
    local settingsGroups = { self.colorSettings or {}, self.diceColorSettings or {} }
    for _, settings in ipairs(settingsGroups) do
        for _, setting in ipairs(settings) do
            if setting.exampleLabels then
                for _, exampleData in ipairs(setting.exampleLabels) do
                    local partR, partG, partB = exampleData.part.colorGetter()
                    exampleData.label:setColor(partR, partG, partB)
                end
            end
        end
    end
end

function ChatColorsMenu:createColorSetting(setting)
    local currentColor = setting.getter()
    local r, g, b = self:parseColorString(currentColor)
    local controls = {}
    local function add(control)
        self:addChild(control)
        table.insert(controls, control)
    end

    local settingCard = ISPanel:new(setting.x - 5, setting.y - 6, setting.width, 118)
    settingCard:initialise()
    settingCard:instantiate()
    settingCard.backgroundColor = {r = 0, g = 0, b = 0, a = 0}
    settingCard.borderColor = {r = 0.45, g = 0.45, b = 0.45, a = 1}
    add(settingCard)
    
    local label = ISLabel:new(setting.x, setting.y, FONT_HGT_SMALL, setting.label .. ":", 1, 1, 1, 1, UIFont.Small, true)
    label:initialise()
    label:instantiate()
    add(label)
    
    local exampleY = setting.y + 16
    setting.exampleLabels = {}
    local currentX = setting.x
    
    for i, part in ipairs(setting.exampleParts) do
        local partR, partG, partB = part.colorGetter()
        
        local partLabel = ISLabel:new(currentX, exampleY, FONT_HGT_SMALL, part.text, partR, partG, partB, 1, UIFont.Small, true)
        partLabel:initialise()
        partLabel:instantiate()
        add(partLabel)
        
        setting.exampleLabels[i] = {label=partLabel, part=part}
        
        local textWidth = getTextManager():MeasureStringX(UIFont.Small, part.text)
        currentX = currentX + textWidth
    end
    
    local hexLabel = ISLabel:new(setting.x, setting.y + 38, FONT_HGT_SMALL, "Hex:", 1, 1, 1, 1, UIFont.Small, true)
    hexLabel:initialise()
    hexLabel:instantiate()
    add(hexLabel)
    
    local initialHex = self:rgbToHex(r, g, b)
    
    local hexEntry = ISTextEntryBox:new(initialHex, setting.x + 35, setting.y + 38, 70, 18)
    hexEntry:initialise()
    hexEntry:instantiate()
    hexEntry:setOnlyNumbers(false)
    hexEntry:setMaxTextLength(7)
    add(hexEntry)
    
    local rLabel = ISLabel:new(setting.x, setting.y + 62, FONT_HGT_SMALL, "R:", 1, 1, 1, 1, UIFont.Small, true)
    rLabel:initialise()
    rLabel:instantiate()
    add(rLabel)
    
    local rEntry = ISTextEntryBox:new(tostring(math.floor(r * 255 + 0.5)), setting.x + 20, setting.y + 62, 40, 18)
    rEntry:initialise()
    rEntry:instantiate()
    rEntry:setOnlyNumbers(true)
    rEntry:setMaxTextLength(3)
    add(rEntry)
    
    local gLabel = ISLabel:new(setting.x + 70, setting.y + 62, FONT_HGT_SMALL, "G:", 1, 1, 1, 1, UIFont.Small, true)
    gLabel:initialise()
    gLabel:instantiate()
    add(gLabel)
    
    local gEntry = ISTextEntryBox:new(tostring(math.floor(g * 255 + 0.5)), setting.x + 90, setting.y + 62, 40, 18)
    gEntry:initialise()
    gEntry:instantiate()
    gEntry:setOnlyNumbers(true)
    gEntry:setMaxTextLength(3)
    add(gEntry)
    
    local bLabel = ISLabel:new(setting.x + 140, setting.y + 62, FONT_HGT_SMALL, "B:", 1, 1, 1, 1, UIFont.Small, true)
    bLabel:initialise()
    bLabel:instantiate()
    add(bLabel)
    
    local bEntry = ISTextEntryBox:new(tostring(math.floor(b * 255 + 0.5)), setting.x + 160, setting.y + 62, 40, 18)
    bEntry:initialise()
    bEntry:instantiate()
    bEntry:setOnlyNumbers(true)
    bEntry:setMaxTextLength(3)
    add(bEntry)
    
    local previewPanel = ISPanel:new(setting.x, setting.y + 85, setting.width - 10, 20)
    previewPanel:initialise()
    previewPanel:instantiate()
    previewPanel.backgroundColor = {r=r, g=g, b=b, a=1}
    previewPanel.borderColor = {r=0.5, g=0.5, b=0.5, a=1}
    add(previewPanel)
    
    local applyHexColor = function()
        local hex = hexEntry:getText()
        if hex:sub(1,1) == "#" then
            hex = hex:sub(2)
        end
        if #hex == 6 then
            local nr, ng, nb = self:hexToRgb(hex)
            if nr and ng and nb then
                setting.setter(self:formatColorString(nr, ng, nb))
                
                rEntry:setText(tostring(math.floor(nr * 255 + 0.5)))
                gEntry:setText(tostring(math.floor(ng * 255 + 0.5)))
                bEntry:setText(tostring(math.floor(nb * 255 + 0.5)))
                previewPanel.backgroundColor = {r=nr, g=ng, b=nb, a=1}
                self:refreshAllColorExamples()
            end
        end
    end
    
    hexEntry.onCommandEntered = applyHexColor
    hexEntry.onTextChange = applyHexColor
    
    local updateFromRGB = function()
        local nr = tonumber(rEntry:getText()) or 0
        local ng = tonumber(gEntry:getText()) or 0
        local nb = tonumber(bEntry:getText()) or 0
        
        nr = math.max(0, math.min(255, nr))
        ng = math.max(0, math.min(255, ng))
        nb = math.max(0, math.min(255, nb))
        
        local nrf = nr / 255
        local ngf = ng / 255
        local nbf = nb / 255
        
        setting.setter(self:formatColorString(nrf, ngf, nbf))
        
        hexEntry:setText(self:rgbToHex(nrf, ngf, nbf))
        previewPanel.backgroundColor = {r=nrf, g=ngf, b=nbf, a=1}
        self:refreshAllColorExamples()
    end
    
    rEntry.onTextChange = updateFromRGB
    gEntry.onTextChange = updateFromRGB
    bEntry.onTextChange = updateFromRGB
    rEntry.onCommandEntered = updateFromRGB
    gEntry.onCommandEntered = updateFromRGB
    bEntry.onCommandEntered = updateFromRGB
    
    setting.hexEntry = hexEntry
    setting.rEntry = rEntry
    setting.gEntry = gEntry
    setting.bEntry = bEntry
    setting.previewPanel = previewPanel
    setting.settingCard = settingCard
    setting.controls = controls
    self:registerTabControls(controls, setting.tabKey or "colors")
end

function ChatColorsMenu:formatToggleTitle(label, enabled)
    return string.format("[%s] %s", enabled and "X" or " ", label)
end

function ChatColorsMenu:applyCheckboxVisual(button, enabled)
    if not button then return end
    if WC_CHECKMARK_TEXTURE then
        button:setImage(enabled and WC_CHECKMARK_TEXTURE or nil)
        button:setTitle("")
    else
        button:setImage(nil)
        button:setTitle(enabled and "X" or "")
    end
end

function ChatColorsMenu:getNotificationSoundOptions()
    if WRC.Meta.GetNotificationSoundOptions then
        return WRC.Meta.GetNotificationSoundOptions()
    end
    return {
        { id = "chatreceive", label = "chatreceive.ogg" },
        { id = "WC-Type-Writer", label = "WC-Type-Writer.ogg" },
    }
end

function ChatColorsMenu:getNotificationSoundLabel(soundId)
    for _, option in ipairs(self:getNotificationSoundOptions()) do
        if option.id == soundId then
            return option.label
        end
    end
    return tostring(soundId or "chatreceive")
end

function ChatColorsMenu:setLabelText(label, text)
    if not label then return end
    if label.setName then
        label:setName(text)
    else
        label.name = text
    end
end

function ChatColorsMenu:refreshSoundSelectorLabel(label, getter)
    if not label or not getter then return end
    local soundId = getter()
    local text = self:getNotificationSoundLabel(soundId)
    self:setLabelText(label, text)

    if label.nextButton then
        local textWidth = 0
        local textManager = getTextManager()
        if textManager and textManager.MeasureStringX then
            textWidth = textManager:MeasureStringX(UIFont.Small, text)
        end
        local targetX = label.x + textWidth + 10
        if label.nextButton.minX then
            targetX = math.max(label.nextButton.minX, targetX)
        end
        if label.nextButton.maxX then
            targetX = math.min(label.nextButton.maxX, targetX)
        end
        label.nextButton:setX(targetX)
    end
end

function ChatColorsMenu:onSoundOptionStep(button)
    if not button or not button.soundGetter or not button.soundSetter then return end
    local options = self:getNotificationSoundOptions()
    if #options <= 0 then return end

    local currentId = button.soundGetter()
    local currentIndex = 1
    for i, option in ipairs(options) do
        if option.id == currentId then
            currentIndex = i
            break
        end
    end

    local direction = button.soundStep or 1
    local nextIndex = currentIndex + direction
    if nextIndex < 1 then
        nextIndex = #options
    elseif nextIndex > #options then
        nextIndex = 1
    end

    button.soundSetter(options[nextIndex].id)
    self:refreshSoundSelectorLabel(button.soundLabel, button.soundGetter)
end

function ChatColorsMenu:getAdminIconOptions()
    if self.adminIconOptions then
        return self.adminIconOptions
    end

    local seen = {}
    local options = {}
    local function addIconName(iconName)
        local icon = tostring(iconName or "")
        if icon == "" then return end
        if not icon:find("^Item_") then
            icon = "Item_" .. icon
        end
        if seen[icon] then return end
        if getTexture(icon) then
            seen[icon] = true
            table.insert(options, icon)
        end
    end

    addIconName("Item_Hammer")

    if getAllItems then
        local allItems = getAllItems()
        if allItems and allItems.size then
            for i = 0, allItems:size() - 1 do
                local item = allItems:get(i)
                if item and item.getIcon then
                    addIconName(item:getIcon())
                end
            end
        end
    end

    table.sort(options, function(a, b)
        return tostring(a or "") < tostring(b or "")
    end)
    self.adminIconOptions = options
    return self.adminIconOptions
end

function ChatColorsMenu:refreshAdminIconPreview()
    if not self.adminIconPreviewPanel then return end
    if not self.selectedAdminIcon or self.selectedAdminIcon == "" then
        self.selectedAdminIcon = "Item_Hammer"
    end
    self.adminIconPreviewPanel.iconName = self.selectedAdminIcon
    if self.adminSelectedIconLabel then
        self:setLabelText(self.adminSelectedIconLabel, self.selectedAdminIcon)
    end
end

function ChatColorsMenu:refreshAdminIconList()
    if not self.adminIconList then return end
    local searchText = ""
    if self.adminIconSearchEntry then
        searchText = string.lower(tostring(self.adminIconSearchEntry:getText() or ""))
    end

    local previousSelection = self.selectedAdminIcon
    local options = self:getAdminIconOptions()
    self.adminIconList:clear()

    local selectedIndex = 0
    local rowCount = 0
    for _, iconName in ipairs(options) do
        local safeIconName = tostring(iconName or "")
        local lowerName = string.lower(safeIconName)
        if searchText == "" or string.find(lowerName, searchText, 1, true) then
            local data = {
                iconName = safeIconName,
                texture = getTexture(safeIconName)
            }
            self.adminIconList:addItem(safeIconName, data)
            rowCount = rowCount + 1
            if safeIconName == previousSelection then
                selectedIndex = rowCount
            end
        end
    end

    local listItems = self.adminIconList.items or {}
    selectedIndex = tonumber(selectedIndex) or 0
    if selectedIndex > 0 then
        self.adminIconList.selected = selectedIndex
    elseif #listItems > 0 then
        self.adminIconList.selected = 1
        local first = listItems[1]
        if first and first.item and first.item.iconName then
            self.selectedAdminIcon = first.item.iconName
        end
    end

    self:refreshAdminIconPreview()
end

function ChatColorsMenu:onAdminIconListMouseDown(item)
    if not item or not item.item or not item.item.iconName then return end
    self.selectedAdminIcon = item.item.iconName
    self:refreshAdminIconPreview()
end

function ChatColorsMenu:onAdminIconSearchChanged()
    self:refreshAdminIconList()
end

function ChatColorsMenu:clearAdminIconSearch(refreshList)
    if self.adminIconSearchEntry then
        local currentText = tostring(self.adminIconSearchEntry:getText() or "")
        if currentText ~= "" then
            self.adminIconSearchEntry:setText("")
        end
    end
    if refreshList and self.adminIconList then
        self:refreshAdminIconList()
    end
end

function ChatColorsMenu:onAdminIconApply()
    local selected = self.adminIconList and self.adminIconList.selected or 0
    local row = self.adminIconList and self.adminIconList.items and self.adminIconList.items[selected] or nil
    if not row or not row.item or not row.item.iconName then return end

    self.selectedAdminIcon = row.item.iconName
    if WRC.Meta and WRC.Meta.SetAdminIcon then
        WRC.Meta.SetAdminIcon(self.selectedAdminIcon)
    end
    self:clearAdminIconSearch(true)
    self:refreshAdminIconPreview()
end

function ChatColorsMenu:getSelectedComboData(combo)
    if not combo then return nil end
    local selectedIndex = combo.selected or 0
    if selectedIndex <= 0 then return nil end
    return combo:getOptionData(selectedIndex)
end

function ChatColorsMenu:addLocalInfo(text)
    if WL_Utils and WL_Utils.addInfoToChat then
        WL_Utils.addInfoToChat(tostring(text or ""))
    end
end

function ChatColorsMenu:refreshAdminPlayerOptions()
    if not self.adminPlayerList then return end
    local currentlySelected = self:getSelectedAdminPlayerUsername()
    local searchText = ""
    if self.adminPlayerSearchEntry then
        searchText = string.lower(tostring(self.adminPlayerSearchEntry:getText() or ""))
    end
    self.adminPlayerList:clear()

    local players = {}
    local onlinePlayers = getOnlinePlayers()
    if onlinePlayers then
        for i = 0, onlinePlayers:size() - 1 do
            local player = onlinePlayers:get(i)
            if player then
                local username = player:getUsername()
                local displayName = WRC.Meta.GetName and WRC.Meta.GetName(username) or username
                table.insert(players, {
                    label = tostring(displayName) .. " (" .. tostring(username) .. ")",
                    username = username
                })
            end
        end
    end

    table.sort(players, function(a, b)
        return tostring(a.label or "") < tostring(b.label or "")
    end)
    local selectedIndex = 0
    local rowCount = 0
    for i, playerData in ipairs(players) do
        local lowerLabel = string.lower(tostring(playerData.label or ""))
        local lowerUser = string.lower(tostring(playerData.username or ""))
        if searchText == ""
            or string.find(lowerLabel, searchText, 1, true)
            or string.find(lowerUser, searchText, 1, true) then
            self.adminPlayerList:addItem(playerData.label, playerData)
            rowCount = rowCount + 1
            if currentlySelected and currentlySelected == playerData.username then
                selectedIndex = rowCount
            end
        end
    end

    local listItems = self.adminPlayerList.items or {}
    if selectedIndex > 0 then
        self.adminPlayerList.selected = selectedIndex
    elseif #listItems > 0 then
        self.adminPlayerList.selected = 1
    end
end

function ChatColorsMenu:getSelectedAdminPlayerUsername()
    local list = self.adminPlayerList
    if not list then return nil end
    local selectedIndex = tonumber(list.selected) or 0
    if selectedIndex <= 0 then return nil end
    local row = list.items and list.items[selectedIndex] or nil
    if not row or not row.item then return nil end
    return row.item.username
end

function ChatColorsMenu:onAdminPlayerListMouseDown(item)
    if not item then return end
    local index = item.index or tonumber(item) or 0
    if index <= 0 then return end
    if self.adminPlayerList then
        self.adminPlayerList.selected = index
    end
end

function ChatColorsMenu:onAdminPlayerSearchChanged()
    self:refreshAdminPlayerOptions()
end

function ChatColorsMenu:clearAdminPlayerSearch(refreshList)
    if self.adminPlayerSearchEntry then
        local currentText = tostring(self.adminPlayerSearchEntry:getText() or "")
        if currentText ~= "" then
            self.adminPlayerSearchEntry:setText("")
        end
    end
    if refreshList and self.adminPlayerList then
        self:refreshAdminPlayerOptions()
    end
end

function ChatColorsMenu:refreshAdminLanguageOptions()
    if not self.adminLanguageCombo then return end
    local currentlySelected = self:getSelectedComboData(self.adminLanguageCombo)
    self.adminLanguageCombo:clear()

    local languages = {}
    for code, language in pairs(WRC.Languages or {}) do
        table.insert(languages, {
            code = code,
            label = tostring(language.name) .. " (" .. tostring(code) .. ")"
        })
    end
    table.sort(languages, function(a, b)
        return tostring(a.label or "") < tostring(b.label or "")
    end)

    local selectedIndex = 1
    for i, languageData in ipairs(languages) do
        self.adminLanguageCombo:addOptionWithData(languageData.label, languageData.code)
        if currentlySelected and currentlySelected == languageData.code then
            selectedIndex = i
        end
    end

    if #languages > 0 then
        self.adminLanguageCombo.selected = selectedIndex
    end
end

function ChatColorsMenu:onAdminLanguageAction(button)
    local username = self:getSelectedAdminPlayerUsername()
    local languageCode = self:getSelectedComboData(self.adminLanguageCombo)
    if not username or not languageCode then return end

    local myPlayer = getPlayer()
    if not myPlayer then return end

    local isAddAction = button and button.isAddLanguage
    local languageName = languageCode
    if WRC.Languages and WRC.Languages[languageCode] and WRC.Languages[languageCode].name then
        languageName = WRC.Languages[languageCode].name
    end

    local displayName = username
    if WRC.Meta and WRC.Meta.GetName then
        local name = WRC.Meta.GetName(username)
        if name and name ~= "" then
            displayName = tostring(name) .. " (" .. tostring(username) .. ")"
        end
    end

    if username == myPlayer:getUsername() then
        if isAddAction then
            WRC.Meta.AddKnownLanguage(languageCode)
            self:addLocalInfo("Added language " .. tostring(languageName) .. " to " .. displayName .. ".")
        else
            WRC.Meta.RemoveKnownLanguage(languageCode)
            self:addLocalInfo("Removed language " .. tostring(languageName) .. " from " .. displayName .. ".")
        end
        self:clearAdminPlayerSearch(true)
        return
    end

    if isAddAction then
        WRC.Meta.AddLanguageTo(username, languageCode)
        self:addLocalInfo("Added language " .. tostring(languageName) .. " to " .. displayName .. ".")
    else
        WRC.Meta.RemoveLanguageFrom(username, languageCode)
        self:addLocalInfo("Removed language " .. tostring(languageName) .. " from " .. displayName .. ".")
    end
    self:clearAdminPlayerSearch(true)
end

function ChatColorsMenu:onAdminToggleButton(button)
    if not button or not button.toggleGetter or not button.toggleSetter then return end
    local newValue = not button.toggleGetter()
    button.toggleSetter(newValue)
    self:applyCheckboxVisual(button, newValue)
end

function ChatColorsMenu:createAdminSettings(x, y, width)
    local controls = {}
    local function add(control)
        self:addChild(control)
        table.insert(controls, control)
    end

    local label = ISLabel:new(x, y, FONT_HGT_SMALL, "Admin Settings:", 1, 1, 1, 1, UIFont.Small, true)
    label:initialise()
    label:instantiate()
    add(label)

    local sectionX = x - 5
    local sectionWidth = width
    local sectionGap = 10
    local sectionY = y + 18

    local function addSectionCard(yy, height)
        local card = ISPanel:new(sectionX, yy, sectionWidth, height)
        card:initialise()
        card:instantiate()
        card.backgroundColor = {r = 0, g = 0, b = 0, a = 0}
        card.borderColor = {r = 0.45, g = 0.45, b = 0.45, a = 1}
        add(card)
    end

    local function makeToggleSection(yy, title, description, getter, setter)
        local sectionHeight = 56
        addSectionCard(yy, sectionHeight)

        local checkbox = ISButton:new(x + 6, yy + 8, 22, 20, "", self, ChatColorsMenu.onAdminToggleButton)
        checkbox:initialise()
        checkbox:instantiate()
        checkbox.toggleGetter = getter
        checkbox.toggleSetter = setter
        checkbox.borderColor = {r = 0.65, g = 0.65, b = 0.65, a = 1}
        checkbox.backgroundColor = {r = 0.1, g = 0.1, b = 0.1, a = 0.8}
        checkbox.backgroundColorMouseOver = {r = 0.2, g = 0.2, b = 0.2, a = 0.9}
        self:applyCheckboxVisual(checkbox, getter())
        add(checkbox)

        local titleLabel = ISLabel:new(x + 34, yy + 10, FONT_HGT_SMALL, title, 1, 1, 1, 1, UIFont.Small, true)
        titleLabel:initialise()
        titleLabel:instantiate()
        add(titleLabel)

        local descLabel = ISLabel:new(x + 34, yy + 24, FONT_HGT_SMALL, description, 0.75, 0.75, 0.75, 1, UIFont.Small, true)
        descLabel:initialise()
        descLabel:instantiate()
        add(descLabel)

        return yy + sectionHeight + sectionGap
    end

    local me = getPlayer()
    local myUsername = me and me:getUsername() or ""

    sectionY = makeToggleSection(
        sectionY,
        "NPC Tag",
        "Toggles [NPC] chat tag for your messages.",
        function() return WRC.Meta.HasNpcTag(myUsername) end,
        function(value)
            if value then WRC.Meta.EnableNpcTag() else WRC.Meta.DisableNpcTag() end
        end
    )

    sectionY = makeToggleSection(
        sectionY,
        "Admin Chat Override",
        "Bypasses roleplay chat restrictions.",
        function() return not WRC.Meta.DisableOverride end,
        function(value)
            WRC.Meta.DisableOverride = not value
            if value == true then
                self:addLocalInfo("Admin chat override enabled.")
            else
                self:addLocalInfo("Admin chat override disabled.")
            end
        end
    )

    sectionY = makeToggleSection(
        sectionY,
        "Radio Jammer",
        "Blocks radio delivery for players.",
        function() return WRC.Meta.GetRadioJammer() == true end,
        function(value)
            WRC.Meta.SetRadioJammer(value == true)
            if value == true then
                self:addLocalInfo("Radio jammer enabled.")
            else
                self:addLocalInfo("Radio jammer disabled.")
            end
        end
    )

    local iconSectionHeight = 286
    addSectionCard(sectionY, iconSectionHeight)

    local iconTitle = ISLabel:new(x + 6, sectionY + 10, FONT_HGT_SMALL, "Admin Icon", 1, 1, 1, 1, UIFont.Small, true)
    iconTitle:initialise()
    iconTitle:instantiate()
    add(iconTitle)

    local iconToggle = ISButton:new(x + 6, sectionY + 28, 22, 20, "", self, ChatColorsMenu.onAdminToggleButton)
    iconToggle:initialise()
    iconToggle:instantiate()
    iconToggle.toggleGetter = function() return WRC.Meta.IsAdminIconEnabled(myUsername) end
    iconToggle.toggleSetter = function(value) WRC.Meta.SetAdminIconEnabled(value == true) end
    iconToggle.borderColor = {r = 0.65, g = 0.65, b = 0.65, a = 1}
    iconToggle.backgroundColor = {r = 0.1, g = 0.1, b = 0.1, a = 0.8}
    iconToggle.backgroundColorMouseOver = {r = 0.2, g = 0.2, b = 0.2, a = 0.9}
    self:applyCheckboxVisual(iconToggle, iconToggle.toggleGetter())
    add(iconToggle)

    local iconToggleLabel = ISLabel:new(x + 34, sectionY + 30, FONT_HGT_SMALL, "Show [Admin] tag and icon", 1, 1, 1, 1, UIFont.Small, true)
    iconToggleLabel:initialise()
    iconToggleLabel:instantiate()
    add(iconToggleLabel)

    local searchLabel = ISLabel:new(x + 6, sectionY + 56, FONT_HGT_SMALL, "Search:", 0.85, 0.85, 0.85, 1, UIFont.Small, true)
    searchLabel:initialise()
    searchLabel:instantiate()
    add(searchLabel)

    local searchEntry = ISTextEntryBox:new("", x + 58, sectionY + 54, sectionWidth - 70, 20)
    searchEntry:initialise()
    searchEntry:instantiate()
    searchEntry.onTextChange = function() self:onAdminIconSearchChanged() end
    add(searchEntry)
    self.adminIconSearchEntry = searchEntry

    local listY = sectionY + 80
    local listH = 150
    local iconList = ISScrollingListBox:new(x + 6, listY, sectionWidth - 12, listH)
    iconList:initialise()
    iconList:instantiate()
    iconList.font = UIFont.Small
    iconList.itemheight = 22
    iconList.drawBorder = true
    iconList.onmousedown = function(a, b)
        local row = b or a
        self:onAdminIconListMouseDown(row)
    end
    iconList.doDrawItem = function(listbox, yy, item, alt)
        listbox:drawRectBorder(0, yy, listbox:getWidth(), listbox.itemheight - 1, 0.9, listbox.borderColor.r, listbox.borderColor.g, listbox.borderColor.b)
        if listbox.selected == item.index then
            listbox:drawRect(0, yy, listbox:getWidth(), listbox.itemheight - 1, 0.3, 0.4, 0.65, 0.2)
        end
        local data = item.item or {}
        if data.texture then
            listbox:drawTextureScaledAspect(data.texture, 4, yy + 2, 18, 18, 1.0, 1.0, 1.0, 1.0)
        end
        listbox:drawText(data.iconName or item.text, 28, yy + 3, 1, 1, 1, 1, UIFont.Small)
        return yy + listbox.itemheight
    end
    add(iconList)
    self.adminIconList = iconList

    self.selectedAdminIcon = WRC.Meta.GetAdminIcon and WRC.Meta.GetAdminIcon(myUsername) or "Item_Hammer"

    local selectedLabelTitle = ISLabel:new(x + 6, sectionY + 236, FONT_HGT_SMALL, "Selected:", 0.85, 0.85, 0.85, 1, UIFont.Small, true)
    selectedLabelTitle:initialise()
    selectedLabelTitle:instantiate()
    add(selectedLabelTitle)

    local selectedIconLabel = ISLabel:new(x + 66, sectionY + 236, FONT_HGT_SMALL, self.selectedAdminIcon, 1, 1, 1, 1, UIFont.Small, true)
    selectedIconLabel:initialise()
    selectedIconLabel:instantiate()
    add(selectedIconLabel)
    self.adminSelectedIconLabel = selectedIconLabel

    local previewPanel = ISPanel:new(x + 6, sectionY + 252, sectionWidth - 130, 24)
    previewPanel:initialise()
    previewPanel:instantiate()
    previewPanel.backgroundColor = {r = 0.08, g = 0.08, b = 0.08, a = 0.8}
    previewPanel.borderColor = {r = 0.4, g = 0.4, b = 0.4, a = 1}
    previewPanel.iconName = self.selectedAdminIcon
    previewPanel.owner = self
    previewPanel.render = function(panel)
        ISPanel.render(panel)
        local iconName = panel.iconName or "Item_Hammer"
        local texture = getTexture(iconName)
        if texture then
            panel:drawTextureScaledAspect(texture, 4, 2, 20, 20, 1.0, 1.0, 1.0, 1.0)
        end
        panel:drawText(iconName, 28, 4, 1, 1, 1, 1, UIFont.Small)
    end
    add(previewPanel)
    self.adminIconPreviewPanel = previewPanel

    local applyIconButton = ISButton:new(x + sectionWidth - 116, sectionY + 252, 110, 24, "Apply Icon", self, ChatColorsMenu.onAdminIconApply)
    applyIconButton:initialise()
    applyIconButton:instantiate()
    add(applyIconButton)

    sectionY = sectionY + iconSectionHeight + sectionGap

    local languageSectionHeight = 220
    addSectionCard(sectionY, languageSectionHeight)

    local langTitle = ISLabel:new(x + 6, sectionY + 10, FONT_HGT_SMALL, "Admin Language Tools", 1, 1, 1, 1, UIFont.Small, true)
    langTitle:initialise()
    langTitle:instantiate()
    add(langTitle)

    local playerLabel = ISLabel:new(x + 6, sectionY + 32, FONT_HGT_SMALL, "Player Search:", 0.85, 0.85, 0.85, 1, UIFont.Small, true)
    playerLabel:initialise()
    playerLabel:instantiate()
    add(playerLabel)

    local playerSearchEntry = ISTextEntryBox:new("", x + 96, sectionY + 30, sectionWidth - 102, 20)
    playerSearchEntry:initialise()
    playerSearchEntry:instantiate()
    playerSearchEntry.onTextChange = function() self:onAdminPlayerSearchChanged() end
    add(playerSearchEntry)
    self.adminPlayerSearchEntry = playerSearchEntry

    local playerList = ISScrollingListBox:new(x + 6, sectionY + 56, sectionWidth - 12, 88)
    playerList:initialise()
    playerList:instantiate()
    playerList.font = UIFont.Small
    playerList.itemheight = 22
    playerList.drawBorder = true
    playerList.onmousedown = function(a, b)
        local row = b or a
        self:onAdminPlayerListMouseDown(row)
    end
    add(playerList)
    self.adminPlayerList = playerList

    local languageLabel = ISLabel:new(x + 6, sectionY + 150, FONT_HGT_SMALL, "Language:", 0.85, 0.85, 0.85, 1, UIFont.Small, true)
    languageLabel:initialise()
    languageLabel:instantiate()
    add(languageLabel)

    local languageCombo = ISComboBox:new(x + 60, sectionY + 148, sectionWidth - 66, 20, self, nil)
    languageCombo:initialise()
    languageCombo:instantiate()
    add(languageCombo)
    self.adminLanguageCombo = languageCombo

    local addLanguageButton = ISButton:new(x + 6, sectionY + 176, 110, 22, "Add Language", self, ChatColorsMenu.onAdminLanguageAction)
    addLanguageButton:initialise()
    addLanguageButton:instantiate()
    addLanguageButton.isAddLanguage = true
    add(addLanguageButton)

    local removeLanguageButton = ISButton:new(x + 122, sectionY + 176, 126, 22, "Remove Language", self, ChatColorsMenu.onAdminLanguageAction)
    removeLanguageButton:initialise()
    removeLanguageButton:instantiate()
    removeLanguageButton.isAddLanguage = false
    add(removeLanguageButton)

    self:refreshAdminPlayerOptions()
    self:refreshAdminLanguageOptions()
    self:refreshAdminIconList()
    self:refreshAdminIconPreview()

    self:registerTabControls(controls, "admin")
end

function ChatColorsMenu:createSoundSettings(x, y, width)
    local controls = {}
    local function add(control)
        self:addChild(control)
        table.insert(controls, control)
    end

    local label = ISLabel:new(x, y, FONT_HGT_SMALL, "Sound Settings:", 1, 1, 1, 1, UIFont.Small, true)
    label:initialise()
    label:instantiate()
    add(label)

    local sectionX = x - 5
    local sectionWidth = width
    local sectionGap = 10
    local sectionY = y + 18

    local function addSectionCard(yy, height)
        local card = ISPanel:new(sectionX, yy, sectionWidth, height)
        card:initialise()
        card:instantiate()
        card.backgroundColor = {r = 0, g = 0, b = 0, a = 0}
        card.borderColor = {r = 0.45, g = 0.45, b = 0.45, a = 1}
        add(card)
    end

    local function makeToggleSection(yy, title, description, getter, setter, includeSelector, soundGetter, soundSetter)
        local sectionHeight = includeSelector and 82 or 56
        addSectionCard(yy, sectionHeight)

        local checkbox = ISButton:new(x + 6, yy + 8, 22, 20, "", self, ChatColorsMenu.onSoundToggleButton)
        checkbox:initialise()
        checkbox:instantiate()
        checkbox.toggleStyle = "checkbox"
        checkbox.toggleGetter = getter
        checkbox.toggleSetter = setter
        checkbox.borderColor = {r = 0.65, g = 0.65, b = 0.65, a = 1}
        checkbox.backgroundColor = {r = 0.1, g = 0.1, b = 0.1, a = 0.8}
        checkbox.backgroundColorMouseOver = {r = 0.2, g = 0.2, b = 0.2, a = 0.9}
        self:applyCheckboxVisual(checkbox, getter())
        add(checkbox)

        local titleLabel = ISLabel:new(x + 34, yy + 10, FONT_HGT_SMALL, title, 1, 1, 1, 1, UIFont.Small, true)
        titleLabel:initialise()
        titleLabel:instantiate()
        add(titleLabel)

        local descLabel = ISLabel:new(x + 34, yy + 24, FONT_HGT_SMALL, description, 0.75, 0.75, 0.75, 1, UIFont.Small, true)
        descLabel:initialise()
        descLabel:instantiate()
        add(descLabel)

        if includeSelector and soundGetter and soundSetter then
            local selectorY = yy + 48

            local soundLabelTitle = ISLabel:new(x + 34, selectorY + 2, FONT_HGT_SMALL, "Sound:", 0.85, 0.85, 0.85, 1, UIFont.Small, true)
            soundLabelTitle:initialise()
            soundLabelTitle:instantiate()
            add(soundLabelTitle)

            local prevButton = ISButton:new(x + 78, selectorY, 20, 20, "<", self, ChatColorsMenu.onSoundOptionStep)
            prevButton:initialise()
            prevButton:instantiate()
            prevButton.soundStep = -1
            prevButton.soundGetter = soundGetter
            prevButton.soundSetter = soundSetter
            add(prevButton)

            local valueLabel = ISLabel:new(x + 104, selectorY + 2, FONT_HGT_SMALL, "", 1, 1, 1, 1, UIFont.Small, true)
            valueLabel:initialise()
            valueLabel:instantiate()
            add(valueLabel)

            local nextButton = ISButton:new(x + 210, selectorY, 20, 20, ">", self, ChatColorsMenu.onSoundOptionStep)
            nextButton:initialise()
            nextButton:instantiate()
            nextButton.soundStep = 1
            nextButton.soundGetter = soundGetter
            nextButton.soundSetter = soundSetter
            nextButton.minX = valueLabel.x + 30
            nextButton.maxX = x + width - 26
            add(nextButton)

            prevButton.soundLabel = valueLabel
            nextButton.soundLabel = valueLabel
            valueLabel.nextButton = nextButton
            self:refreshSoundSelectorLabel(valueLabel, soundGetter)
        end

        return checkbox, yy + sectionHeight + sectionGap
    end

    self.generalSoundToggle, sectionY = makeToggleSection(
        sectionY,
        "General Chat Receive Sound",
        "Plays for messages sent to the General stream.",
        WRC.Meta.IsChatNotificationSoundEnabled,
        WRC.Meta.SetChatNotificationSoundEnabled,
        true,
        WRC.Meta.GetChatNotificationSound,
        WRC.Meta.SetChatNotificationSound
    )

    self.focusSoundToggle, sectionY = makeToggleSection(
        sectionY,
        "Focus Tab Receive Sound",
        "Plays for messages routed into the Focus stream.",
        WRC.Meta.IsFocusNotificationSoundEnabled,
        WRC.Meta.SetFocusNotificationSoundEnabled,
        true,
        WRC.Meta.GetFocusNotificationSound,
        WRC.Meta.SetFocusNotificationSound
    )

    self.radioSoundToggle, sectionY = makeToggleSection(
        sectionY,
        "Radio Tab Receive Sound",
        "Plays for messages sent to the Radio stream.",
        WRC.Meta.IsRadioNotificationSoundEnabled,
        WRC.Meta.SetRadioNotificationSoundEnabled,
        false
    )

    self.rareSoundToggle, sectionY = makeToggleSection(
        sectionY,
        "Metal Bar Variant (0.1%)",
        "Adds a 0.1% chance for a metal bar sound effect on general tab messages.",
        WRC.Meta.IsChatNotificationRareSoundEnabled,
        WRC.Meta.SetChatNotificationRareSoundEnabled,
        false
    )

    addSectionCard(sectionY, 90)

    local volumeLabel = ISLabel:new(x + 6, sectionY + 10, FONT_HGT_SMALL, "Sound Volume (All Effects):", 1, 1, 1, 1, UIFont.Small, true)
    volumeLabel:initialise()
    volumeLabel:instantiate()
    add(volumeLabel)

    local volumeDesc = ISLabel:new(x + 6, sectionY + 24, FONT_HGT_SMALL, "Controls General, Focus, Radio, and Metal Bar levels.", 0.75, 0.75, 0.75, 1, UIFont.Small, true)
    volumeDesc:initialise()
    volumeDesc:instantiate()
    add(volumeDesc)

    local minusButton = ISButton:new(x + 6, sectionY + 46, 20, 20, "-", self, ChatColorsMenu.onSoundVolumeStep)
    minusButton:initialise()
    minusButton:instantiate()
    minusButton.volumeStep = -5
    add(minusButton)

    local sliderX = x + 32
    local sliderWidth = width - 96
    local sliderTrack = ISPanel:new(sliderX, sectionY + 48, sliderWidth, 16)
    sliderTrack:initialise()
    sliderTrack:instantiate()
    sliderTrack.backgroundColor = {r = 0.12, g = 0.12, b = 0.12, a = 1}
    sliderTrack.borderColor = {r = 0.5, g = 0.5, b = 0.5, a = 1}
    sliderTrack.owner = self
    local trackPadding = 1
    local function getInnerTrackWidth()
        return math.max(1, sliderTrack.width - (trackPadding * 2))
    end
    local function updateFromMousePosition(mx)
        local localX = mx - trackPadding
        local clamped = math.max(0, math.min(getInnerTrackWidth(), localX))
        local percent = math.floor((clamped / getInnerTrackWidth()) * 100 + 0.5)
        sliderTrack.owner:setSoundVolumePercent(percent)
    end
    local function updateFromMouseAbsolute()
        local absoluteX = sliderTrack:getAbsoluteX()
        local mouseX = getMouseX() - absoluteX
        updateFromMousePosition(mouseX)
    end
    function sliderTrack:onMouseDown(mx, my)
        updateFromMouseAbsolute()
        return true
    end
    add(sliderTrack)
    self.soundVolumeTrack = sliderTrack

    local sliderFill = ISPanel:new(sliderX + 1, sectionY + 49, 1, 14)
    sliderFill:initialise()
    sliderFill:instantiate()
    sliderFill.backgroundColor = {r = 0.28, g = 0.72, b = 1.0, a = 1}
    sliderFill.borderColor = {r = 0, g = 0, b = 0, a = 0}
    add(sliderFill)
    self.soundVolumeFill = sliderFill

    local sliderThumb = ISButton:new(sliderX, sectionY + 47, 14, 18, "", self, nil)
    sliderThumb:initialise()
    sliderThumb:instantiate()
    sliderThumb.owner = self
    sliderThumb.backgroundColor = {r = 0.85, g = 0.9, b = 1.0, a = 0.95}
    sliderThumb.backgroundColorMouseOver = {r = 0.95, g = 0.98, b = 1.0, a = 1}
    sliderThumb.borderColor = {r = 0.3, g = 0.45, b = 0.6, a = 1}
    if WC_SLIDER_THUMB_TEXTURE then
        sliderThumb:setImage(WC_SLIDER_THUMB_TEXTURE)
    end
    function sliderThumb:onMouseDown(mx, my)
        self.dragging = true
        self:setCapture(true)
        updateFromMouseAbsolute()
        return true
    end
    function sliderThumb:onMouseMove(mx, my)
        if self.dragging then
            updateFromMouseAbsolute()
        end
    end
    function sliderThumb:onMouseMoveOutside(mx, my)
        if self.dragging then
            updateFromMouseAbsolute()
        end
    end
    function sliderThumb:onMouseUp(mx, my)
        if self.dragging then
            updateFromMouseAbsolute()
            self.dragging = false
            self:setCapture(false)
        end
        return true
    end
    function sliderThumb:onMouseUpOutside(mx, my)
        if self.dragging then
            updateFromMouseAbsolute()
            self.dragging = false
            self:setCapture(false)
        end
        return true
    end
    add(sliderThumb)
    self.soundVolumeThumb = sliderThumb

    local plusButton = ISButton:new(sliderX + sliderWidth + 6, sectionY + 46, 20, 20, "+", self, ChatColorsMenu.onSoundVolumeStep)
    plusButton:initialise()
    plusButton:instantiate()
    plusButton.volumeStep = 5
    add(plusButton)

    local volumeValue = ISLabel:new(sliderX + sliderWidth + 32, sectionY + 49, FONT_HGT_SMALL, "100%", 1, 1, 1, 1, UIFont.Small, true)
    volumeValue:initialise()
    volumeValue:instantiate()
    add(volumeValue)
    self.soundVolumeValueLabel = volumeValue

    self:registerTabControls(controls, "sounds")
    self:refreshSoundVolumeUI()
end

function ChatColorsMenu:onSoundToggleButton(button)
    if not button or not button.toggleGetter or not button.toggleSetter then return end
    local newValue = not button.toggleGetter()
    button.toggleSetter(newValue)
    if button.toggleStyle == "checkbox" then
        self:applyCheckboxVisual(button, newValue)
    else
        button:setTitle(self:formatToggleTitle(button.toggleTitle, newValue))
    end
end

function ChatColorsMenu:setSoundVolumePercent(percent)
    if not WRC.Meta.SetChatNotificationVolumePercent then return end
    WRC.Meta.SetChatNotificationVolumePercent(percent)
    self:refreshSoundVolumeUI()
end

function ChatColorsMenu:refreshSoundVolumeUI()
    if not self.soundVolumeTrack or not self.soundVolumeFill then return end
    local percent = WRC.Meta.GetChatNotificationVolumePercent and WRC.Meta.GetChatNotificationVolumePercent() or 100
    local trackWidth = math.max(1, self.soundVolumeTrack.width - 2)
    local fillWidth = math.floor((percent / 100) * trackWidth + 0.5)
    fillWidth = math.max(0, math.min(trackWidth, fillWidth))
    self.soundVolumeFill:setWidth(fillWidth)
    if self.soundVolumeThumb then
        local minX = self.soundVolumeTrack.x
        local maxX = self.soundVolumeTrack.x + self.soundVolumeTrack.width - self.soundVolumeThumb.width
        local centerX = self.soundVolumeTrack.x + 1 + fillWidth
        local thumbX = math.floor(centerX - (self.soundVolumeThumb.width / 2) + 0.5)
        thumbX = math.max(minX, math.min(maxX, thumbX))
        self.soundVolumeThumb:setX(thumbX)
    end

    if self.soundVolumeValueLabel then
        local text = tostring(percent) .. "%"
        if self.soundVolumeValueLabel.setName then
            self.soundVolumeValueLabel:setName(text)
        else
            self.soundVolumeValueLabel.name = text
        end
    end
end

function ChatColorsMenu:onSoundVolumeStep(button)
    if not button then return end
    local step = button.volumeStep or 0
    local current = WRC.Meta.GetChatNotificationVolumePercent and WRC.Meta.GetChatNotificationVolumePercent() or 100
    self:setSoundVolumePercent(current + step)
end

function ChatColorsMenu:rgbToHex(r, g, b)
    local rInt = math.floor(r * 255 + 0.5)
    local gInt = math.floor(g * 255 + 0.5)
    local bInt = math.floor(b * 255 + 0.5)
    return string.format("#%02X%02X%02X", rInt, gInt, bInt)
end

function ChatColorsMenu:hexToRgb(hex)
    hex = hex:gsub("#","")
    if #hex ~= 6 then return nil, nil, nil end
    
    local r = tonumber(hex:sub(1,2), 16)
    local g = tonumber(hex:sub(3,4), 16)
    local b = tonumber(hex:sub(5,6), 16)
    
    if not r or not g or not b then return nil, nil, nil end
    
    return r/255, g/255, b/255
end

function ChatColorsMenu:onOK()
    self:close()
end

function ChatColorsMenu:close()
    self:setVisible(false)
    self:removeFromUIManager()
end
