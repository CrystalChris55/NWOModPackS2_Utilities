-- GSE Multi-Tab Extension
-- This file extends the Global Sound Effects mod with multiple categorized tabs. Original UI code by Elyon. Heavily modified with their blessing.
require("GlobalSoundEffects_Main")

-- Define sound categories with their respective sound effects
GSE_SoundCategories = {
    ["Ambience"] = {
        "GSE_Ambience_Bells",
        "GSE_Ambience_Breaking_Glass",
        "GSE_Ambience_Breaking_Glass2",
        "GSE_Ambience_Breaking_Glass3",
        "GSE_Ambience_Breaking_Plate",
        "GSE_Ambience_Chain_Fence_Rattle",
        "GSE_Ambience_Coughing_Indoor",
        "GSE_Ambience_Coughing_Indoor2",
        "GSE_Ambience_Coughing_Indoor3",
        "GSE_Ambience_Curtain_Flap",
        "GSE_Ambience_Curtain_Flap2",
        "GSE_Ambience_Door_Rattle",
        "GSE_Ambience_Door_Smash",
        "GSE_Ambience_Explosion_Distant",
        "GSE_Ambience_Explosion_Distant2",
        "GSE_Ambience_Explosion_Distant3",
        "GSE_Ambience_Explosion_Distant4",
        "GSE_Ambience_Fence_Movement",
        "GSE_Ambience_Fence_Movement2",
        "GSE_Ambience_Footsteps_Dirt",
        "GSE_Ambience_Footsteps_Echo",
        "GSE_Ambience_Footsteps_Grass",
        "GSE_Ambience_Footsteps_Grass2",
        "GSE_Ambience_Footsteps_Grass4",
        "GSE_Ambience_Footsteps_Gravel",
        "GSE_Ambience_Footsteps_Halls",
        "GSE_Ambience_Footsteps_Heavy",
        "GSE_Ambience_Footsteps_Snow",
        "GSE_Ambience_Footsteps_Upstairs",
        "GSE_Ambience_Footsteps_Upstairs2",
        "GSE_Ambience_Footsteps_Wood",
        "GSE_Ambience_ForestFire",
        "GSE_Ambience_Fridge",
        "GSE_Ambience_Guns_Distant4",
        "GSE_Ambience_Leafes",
        "GSE_Ambience_Leafes2",
        "GSE_Ambience_Leafes3",
        "GSE_Ambience_Lift_Gate",
        "GSE_Ambience_Night_Crickets",
        "GSE_Ambience_Panic",
        "GSE_Ambience_Phone_Dead",
        "GSE_Ambience_Rain",
        "GSE_Ambience_Rain_Gentle",
        "GSE_Ambience_Rain2",
        "GSE_Ambience_Scream",
        "GSE_Ambience_Scream2",
        "GSE_Ambience_Scream3",
        "GSE_Ambience_Sewers_Infested",
        "GSE_Ambience_Sewers_Rat",
        "GSE_Ambience_Sewers2",
        "GSE_Ambience_Talking_Muffled_Indoor",
        "GSE_Ambience_Traffic_Jam",
        "GSE_Ambience_Water_Distant",
        "GSE_Ambience_Water_River",
        "GSE_Ambience_Water_River2",
        "GSE_Ambience_Wind",
        "GSE_Ambience_Wind2",
        "GSE_Ambience_Wind3",
    },
    ["AmbienceMusic"] = {
        "GSE_AmbienceMusic_Hope2",
        "GSE_AmbienceMusic_Quiet",
        "GSE_AmbienceMusic_HeartBreak",
        "GSE_AmbienceMusic_TensionRising",
        "GSE_AmbienceMusic_Sad",
        "GSE_AmbienceMusic_Sad2",
        "GSE_AmbienceMusic_Sinister",
        "GSE_AmbienceMusic_Depressing",
        "GSE_AmbienceMusic_EyeForEye",
        "GSE_AmbienceMusic_Grieving",
        "GSE_AmbienceMusic_Smugglers",
        "GSE_AmbienceMusic_TheHunters",
        "GSE_AmbienceMusic_Old_Town_Horror",
        "GSE_AmbienceMusic_Pulse_and_Anxiety",
        "GSE_AmbienceMusic_Longing",
        "GSE_AmbienceMusic_Rattlers",
        "GSE_AmbienceMusic_Disgustipated",
        "GSE_AmbienceMusic_TheChase",
        "GSE_AmbienceMusic_Heartbeat",
        "GSE_AmbienceMusic_Sanitarium",
        "GSE_AmbienceMusic_Invader",
        "GSE_AmbienceMusic_TheButcher",
        "GSE_AmbienceMusic_Underground",
        "GSE_AmbienceMusic_TunnelMusic",
        "GSE_AmbienceMusic_SinisterChittering",
        "GSE_AmbienceMusic_Fade",
        "GSE_AmbienceMusic_PianoHorror",
        "GSE_AmbienceMusic_MysteriousIntrigue",
        "GSE_AmbienceMusic_HorrorRising",
        "GSE_AmbienceMusic_Somber",
        "GSE_AmbienceMusic_P-is-For-piano",
        "GSE_AmbientMusic_CrystalLight",
        "GSE_AmbientMusic_BeginningOfTheEnd",
        "GSE_Ambientmusic_Adulthood",
        "GSE_AmbientMusic_TheFleshSurrounds",
        "GSE_AmbientMusic_BootsThroughTheUndergrowth",
        "GSE_AmbientMusic_Doomlord",
        "GSE_AmbientMusic_Meat",
        "GSE_AmbientMusic_RHNegative",
        "GSE_AmbientMusic_SlateColoredStorm",
        "GSE_AmbientMusic_Sand",
        "GSE_AmbientMusic_AWayOut",
        "GSE_AmbientMusic_BoundUniverse",
        "GSE_AmbientMusic_FollowingADream",
        "GSE_AmbienceMusic_SweepsOfDesert",
        "GSE_AmbienceMusic_AboveAllDreams",
        "GSE_AmbienceMusic_EmpireSystems",
        "GSE_AmbienceMusic_DecayWaves",
        "GSE_AmbienceMusic_PointSur",
        "GSE_AmbienceMusic_SmallishCirculation",
        "GSE_AmbientMusic_SanChristobal",
        "GSE_AmbientMusic_TheHuntAlien",
        "GSE_AmbientMusic_RedGate",
        "GSE_AmbientMusic_OilFields",

    },
    ["Animals"] = {
        "GSE_Animals_Cicada",
        "GSE_Animals_Cicada2",
        "GSE_Animals_Cicada3",
        "GSE_Animals_Cicada4",
        "GSE_Animals_Cicada5",
        "GSE_Animals_Dog_Bark",
        "GSE_Animals_Dog_Bark2",
        "GSE_Animals_Dog_Bark3",
        "GSE_Animals_Dog_Bark4",
        "GSE_Animals_Rats_Run",
        "GSE_Animals_Toad",
        "GSE_Animals_Toad2",
    },
    ["BattleMusic"] = {
        "GSE_CombatMusic_RelentlessHeaps",
        "GSE_BattleMusic_BloodStarvedBeast",
        "GSE_BattleMusic_InTheSky",
        "GSE_BattleMusic_Deadwalk",
        "GSE_BattleMusic_Peril",
        "GSE_BattleMusic_LowTense",
        "GSE_BattleMusic_Tension2",
        "GSE_BattleMusic_Tension4",
        "GSE_BattleMusic_Tension5",
        "GSE_BattleMusic_Tension6",
        "GSE_BattleMusic_Tension7",
        "GSE_BattleMusic_Tension8",
        "GSE_BattleMusic_VeryTense",
        "GSE_BattleMusic_Intense",
        "GSE_BattleMusic_NoWayOut",
        "GSE_BattleMusic_LastStand-Escape",
        "GSE_BattleMusic_TorchlessFinal",
        "GSE_BattleMusic_CloseQuarters",
        "GSE_BattleMusic_RatKingPT2-WhereIsYourGod",
        "GSE_BattleMusic_RatKingPT1",
        "GSE_BattleMusic_TriumphantNextChapter",
        "GSE_BattleMusic_Warchants",
        "GSE_BattleMusic_TriumphRising",
        "GSE_BattleMusic_VictoryRising",
        "GSE_BattleMusic_HorrorCombat",
        "GSE_BattleMusic_HorrorCombat2",
        "GSE_BattleMusic_CombatSkills",
        "GSE_BattleMusic_TheKilling",
        "GSE_BattleMusic_NoTurningBack",
        "GSE_BattleMusic_Claustrophobia",
    },
    ["Infected"] = {
    },
    ["Weapon"] = {
        "GSE_Weapon_Flamethrower",
        "GSE_Weapon_Grenade_Explode",
        "GSE_Weapon_Guns_Distant1",
        "GSE_Weapon_Guns_Distant2",
        "GSE_Weapon_Guns_Distant3",
        "GSE_Weapon_Molotov",
        "GSE_Weapon_Molotov_Burn",
        "GSE_Weapon_Molotov_Burn2",
        "GSE_Weapon_Molotov_Explode",
        "GSE_Weapon_Pistol_Empty",
        "GSE_Weapon_Smoke_Bomb",
    },
}

GlobalSoundEffects_Panel = ISPanel:derive("GlobalSoundEffects_Menu")
GlobalSoundEffects_Panel.instance = nil

local FONT_HGT_LARGE = getTextManager():getFontHeight(UIFont.Large)

--************************************************************************--
--** GlobalSoundEffects_Panel:new
--**
--************************************************************************--
function GlobalSoundEffects_Panel:new(x, y, width, height, playerObj, square)
    local o = {}
    o = ISPanel:new(x, y, width, height)
    setmetatable(o, self)
    self.__index = self
    if y == 0 then
        o.y = o:getMouseY() - (height / 2)
        o:setY(o.y)
    end
    if x == 0 then
        o.x = o:getMouseX() - (width / 2)
        o:setX(o.x)
    end
    o.borderColor = {r = 0.4, g = 0.4, b = 0.4, a = 1}
    o.backgroundColor = {r = 0, g = 0, b = 0, a = 0.8}
    o.width = width
    o.height = height
    o.playerObj = playerObj
    o.moveWithMouse = true

    o.playButtonTex = getTexture("media/ui/GSE_play_button.png")
    o.playButtonPadX = 5
    o.playButtonWidth = o.playButtonTex and o.playButtonTex:getWidth() or 13

    o.isSoundGlobal = true
    o.isLooping = false

    o.selectX = square:getX()
    o.selectY = square:getY()
    o.selectZ = square:getZ()
    o:addMarker(square, 1)

    -- Initialize tab system
    o.currentTab = 1
    o.tabButtons = {}
    o.tabNames = {}

    -- Populate tab names from categories
    for tabName, _ in pairs(GSE_SoundCategories) do
        table.insert(o.tabNames, tabName)
    end
    table.sort(o.tabNames)

    return o
end

function GlobalSoundEffects_Panel:initialise()
    ISPanel.initialise(self)
    local btnWid = 80
    local btnHgt = FONT_HGT_LARGE + 2

    local y = 80 + FONT_HGT_LARGE + 10 

    _, self.volumeSliderTitle = ISDebugUtils.addLabel(self, "Volume", 10, y, "Volume", UIFont.Small, true)
    _, self.volumeSliderLabel = ISDebugUtils.addLabel(self, "Volume", 80, y, "1", UIFont.Small, false)
    _, self.volumeSlider =
        ISDebugUtils.addSlider(self, "Volume", 85, y, 150, 20, GlobalSoundEffects_Panel.onSliderChange)
    self.volumeSlider.pretext = "Volume: "
    self.volumeSlider.valueLabel = self.volumeSliderLabel
    self.volumeSlider:setValues(0, 5, 0.05, 0.05, true)
    self.volumeSlider.currentValue = 1.0
    y = y + 40

    self.radiusNbrLbl = ISLabel:new(10, y, 10, "Radius", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(self.radiusNbrLbl)

    self.boolOptions =
        ISTickBox:new(
        self.width - (btnWid + 20),
        y - 5,
        200,
        20,
        "",
        self,
        GlobalSoundEffects_Panel.onBoolOptionsChange
    )
    self.boolOptions:initialise()
    self:addChild(self.boolOptions)
    self.boolOptions:addOption("Make Global")
    self.boolOptions.selected[1] = false
    self.isSoundGlobal = false

    y = y + 15

    self.radiusNbr = ISTextEntryBox:new("1", self.radiusNbrLbl.x, y, 100, 20)
    self.radiusNbr:initialise()
    self.radiusNbr:instantiate()
    self.radiusNbr:setOnlyNumbers(true)
    self:addChild(self.radiusNbr)

    self.pickNewSq =
        ISButton:new(
        self.width - (btnWid + 20),
        y,
        btnWid,
        20,
        "Pick new square",
        self,
        GlobalSoundEffects_Panel.onSelectNewSquare
    )
    self.pickNewSq.anchorTop = false
    self.pickNewSq.anchorBottom = true
    self.pickNewSq:initialise()
    self.pickNewSq:instantiate()
    self.pickNewSq.borderColor = {r = 1, g = 1, b = 1, a = 0.1}
    self:addChild(self.pickNewSq)
    y = y + 30

    -- Add looping checkbox
    self.loopingCheckbox =
        ISTickBox:new(
        10,
        y,
        200,
        20,
        "",
        self,
        GlobalSoundEffects_Panel.onLoopingChange
    )
    self.loopingCheckbox:initialise()
    self:addChild(self.loopingCheckbox)
    self.loopingCheckbox:addOption("Loop Audio")
    self.loopingCheckbox.selected[1] = false
    self.isLooping = false
    
    y = y + 30

    self.titlesList = ISScrollingListBox:new(10, y, self.width - 20, self.height - (5 + btnHgt + 5) - y)
    self.titlesList:initialise()
    self.titlesList:instantiate()
    self.titlesList.itemheight = FONT_HGT_LARGE + 2 * 2
    self.titlesList.selected = 0
    self.titlesList.joypadParent = self
    self.titlesList.font = UIFont.NewSmall
    self.titlesList.doDrawItem = self.doDrawListItem
    self.titlesList.onMouseDown = self.onMouseDown_List
    self.titlesList.drawBorder = true
    self:addChild(self.titlesList)

    self.stopBtn =
        ISButton:new(
        self.titlesList.x,
        self.titlesList.y + self.titlesList.height + 5,
        btnWid,
        btnHgt,
        getText("UI_btn_stop"),
        self,
        GlobalSoundEffects_Panel.onClick
    )
    self.stopBtn.internal = "STOP"
    self.stopBtn.anchorTop = false
    self.stopBtn.anchorBottom = true
    self.stopBtn:initialise()
    self.stopBtn:instantiate()
    self.stopBtn.borderColor = {r = 0.4, g = 0.4, b = 0.4, a = 0.9}
    self:addChild(self.stopBtn)

    self.closeBtn =
        ISButton:new(
        self.titlesList.x + self.titlesList.width - btnWid,
        self.titlesList.y + self.titlesList.height + 5,
        btnWid,
        btnHgt,
        getText("UI_btn_close"),
        self,
        GlobalSoundEffects_Panel.onClick
    )
    self.closeBtn.internal = "CLOSE"
    self.closeBtn.anchorTop = false
    self.closeBtn.anchorBottom = true
    self.closeBtn:initialise()
    self.closeBtn:instantiate()
    self.closeBtn.borderColor = {r = 0.4, g = 0.4, b = 0.4, a = 0.9}
    self:addChild(self.closeBtn)

    self:createTabs()
    self:populateCurrentTab()
end

function GlobalSoundEffects_Panel:createTabs()
    local tabButtonHeight = 30
    local tabMinWidth = 70
    local maxTabsFit = math.floor((self.width - 20) / tabMinWidth)
    local visibleTabCount = math.min(#self.tabNames, maxTabsFit)
    local tabButtonWidth = math.floor((self.width - 20) / visibleTabCount)
    local startX = 10
    local tabY = 80

    self.tabButtons = {}

    for i, tabName in ipairs(self.tabNames) do
        local tabButton = ISButton:new(
            startX + (i - 1) * tabButtonWidth,
            tabY,
            tabButtonWidth,
            tabButtonHeight,
            tabName,
            self,
            GlobalSoundEffects_Panel.onTabClick
        )
        tabButton.internal = "TAB_" .. i
        tabButton.tabIndex = i
        tabButton:initialise()
        tabButton:instantiate()

        if i == self.currentTab then
            tabButton.backgroundColor = {r = 0.3, g = 0.5, b = 0.3, a = 0.8}
        else
            tabButton.backgroundColor = {r = 0.2, g = 0.2, b = 0.2, a = 0.8}
        end
        tabButton.borderColor = {r = 0.4, g = 0.4, b = 0.4, a = 0.9}

        self:addChild(tabButton)
        table.insert(self.tabButtons, tabButton)
    end
end

function GlobalSoundEffects_Panel:onTabClick(button)
    if button.internal and button.internal:match("^TAB_") then
        local newTab = button.tabIndex
        if newTab ~= self.currentTab then
            self:switchToTab(newTab)
        end
    end
end

function GlobalSoundEffects_Panel:switchToTab(tabIndex)
    self.currentTab = tabIndex
    for i, tabButton in ipairs(self.tabButtons) do
        if i == tabIndex then
            tabButton.backgroundColor = {r = 0.3, g = 0.5, b = 0.3, a = 0.8}
        else
            tabButton.backgroundColor = {r = 0.2, g = 0.2, b = 0.2, a = 0.8}
        end
    end
    self:populateCurrentTab()
end

function GlobalSoundEffects_Panel:populateCurrentTab()
    if not self.titlesList then return end

    self.titlesList:clear()

    local currentTabName = self.tabNames[self.currentTab]
    local sounds = GSE_SoundCategories[currentTabName]

    if sounds then
        for _, soundId in pairs(sounds) do
            local displayName = getText("IGUI_" .. soundId)
            if displayName == "IGUI_" .. soundId then
                displayName = soundId
                    :gsub("GSE_", "")
                    :gsub("_", " ")
                    :gsub("(%S+)", function(word)
                        return word:sub(1,1):upper() .. word:sub(2)
                    end)
            end
            self.titlesList:addItem(displayName, soundId)
        end
    end
end

function GlobalSoundEffects_Panel:onBoolOptionsChange(index, selected)
    if index == 1 then
        if selected then
            self.isSoundGlobal = true
        else
            self.isSoundGlobal = false
        end
    end
end

function GlobalSoundEffects_Panel:onLoopingChange(index, selected)
    if index == 1 then
        if selected then
            self.isLooping = true
        else
            self.isLooping = false
        end
    end
end

function GlobalSoundEffects_Panel:addMarker(square, radius)
    self.marker = getWorldMarkers():addGridSquareMarker(square, 0.0, 0.45, 1.0, true, radius)
    self.marker:setScaleCircleTexture(true)
    local texName = nil
    self.arrow =
        getWorldMarkers():addDirectionArrow(
        self.playerObj,
        self.selectX,
        self.selectY,
        self.selectZ,
        texName,
        0.0, 0.45, 1.0,
        1.0
    )
end

function GlobalSoundEffects_Panel:onSliderChange(newval, slider)
    if slider.valueLabel then
        slider.valueLabel:setName(GlobalSoundEffects_Panel:printAndRound(newval, 3))
    end
end

function GlobalSoundEffects_Panel:printAndRound(v, d)
    local mult = 10 ^ (d or 0)
    return tostring(math.floor(v * mult + 0.5) / mult)
end

function GlobalSoundEffects_Panel:onCommand(effect, command)
    if command == "PLAYSFX" then
        if self.playerObj == getPlayer() then
            local args = {
                audioSFX = effect, 
                volume = self.volumeSlider:getCurrentValue(),
                soundGlobal = self.isSoundGlobal,
                looping = self.isLooping,
                x = self.selectX, 
                y = self.selectY, 
                z = self.selectZ, 
                radius = self:getRadius() + 1
            }

            if isClient() then
                sendClientCommand(getPlayer(), "NWOGlobalSoundEffects", "SendAudio", args)
            else
                NWOGlobalSoundEffects.ReceiveAudio(args)
            end
        end
    end
end

function GlobalSoundEffects_Panel:onClick(button)
    if button.internal == "CLOSE" then
        self:close()
    elseif button.internal == "STOP" then
        self:onCommand("GSE_stop", "PLAYSFX")
    end
end

function GlobalSoundEffects_Panel:populateList()
    self:populateCurrentTab()
end

function GlobalSoundEffects_Panel:getPlayButtonX()
    local scrollBarWid = self.titlesList:isVScrollBarVisible() and 13 or 0
    return self.titlesList:getWidth() - scrollBarWid - self.playButtonPadX - self.playButtonWidth - self.playButtonPadX
end

function GlobalSoundEffects_Panel:isMouseOverFavorite(x)
    return (x >= self:getPlayButtonX()) and not self.titlesList:isMouseOverScrollBar()
end

function GlobalSoundEffects_Panel:doDrawListItem(y, item, alt)
    local fontHeight = getTextManager():getFontHeight(self.font)

    local a = 0.9
    self:drawRectBorder(
        0,
        y,
        self:getWidth(),
        self.itemheight - 1,
        a,
        self.borderColor.r,
        self.borderColor.g,
        self.borderColor.b
    )
    if self.selected == item.index then
        self:drawRect(0, (y), self:getWidth(), self.itemheight - 1, 0.3, 0.7, 0.35, 0.15)
    end
    self:drawText(item.text, 10, y + (self.itemheight - fontHeight) / 2, 1, 1, 1, a, self.font)

    local GSEPanel = self.parent
    local playButton = GSEPanel.playButtonTex
    local playButtonAlpha = 0.5

    if item.index == self.mouseoverselected and not self:isMouseOverScrollBar() then
        if self:getMouseX() >= GSEPanel:getPlayButtonX() then
            playButtonAlpha = 1
        end
    end

    if playButton then
        self:drawTexture(
            playButton,
            GSEPanel:getPlayButtonX() + GSEPanel.playButtonPadX,
            y + (item.height / 2 - playButton:getHeight() / 2),
            playButtonAlpha,
            1,
            1,
            1
        )
    end

    return y + self.itemheight
end

function GlobalSoundEffects_Panel:onMouseDown_List(x, y)
    local row = self:rowAt(x, y)
    if row == -1 then
        return
    end
    if self.parent:isMouseOverFavorite(x) then
        self.parent:onCommand(self.items[row].item, "PLAYSFX")
    elseif not self:isMouseOverScrollBar() then
        self.selected = row
    end
end

function GlobalSoundEffects_Panel:prerender()
    local z = 10
    self:drawRect(
        0,
        0,
        self.width,
        self.height,
        self.backgroundColor.a,
        self.backgroundColor.r,
        self.backgroundColor.g,
        self.backgroundColor.b
    )
    self:drawRectBorder(
        0,
        0,
        self.width,
        self.height,
        self.borderColor.a,
        self.borderColor.r,
        self.borderColor.g,
        self.borderColor.b
    )
    self:drawText(
        getText("IGUI_GlobalSoundEffects"),
        self.width / 2 - (getTextManager():MeasureStringX(UIFont.Large, getText("IGUI_GlobalSoundEffects")) / 2),
        z,
        1,
        1,
        1,
        1,
        UIFont.Large
    )
    local radius = (self:getRadius() + 1)
    if self.marker and (self.marker:getSize() ~= radius) then
        self.marker:setSize(radius)
    end
end

function GlobalSoundEffects_Panel:onSelectNewSquare()
    self.cursor = ISSelectCursor:new(self.playerObj, self, self.onSquareSelected)
    getCell():setDrag(self.cursor, self.playerObj:getPlayerNum())
end

function GlobalSoundEffects_Panel:onSquareSelected(square)
    self.cursor = nil
    self:removeMarker()
    self.selectX = square:getX()
    self.selectY = square:getY()
    self.selectZ = square:getZ()
    self:addMarker(square, self:getRadius() + 1)
end

function GlobalSoundEffects_Panel:getRadius()
    local radius = self.radiusNbr:getInternalText()
    return (tonumber(radius) or 1) - 1
end

function GlobalSoundEffects_Panel:removeMarker()
    if self.marker then
        self.marker:remove()
        self.marker = nil
    end
    if self.arrow then
        self.arrow:remove()
        self.arrow = nil
    end
end

function GlobalSoundEffects_Panel:close()
    self:removeMarker()
    self:setVisible(false)
    self:removeFromUIManager()
    GlobalSoundEffects_Panel.instance = nil
end

function GlobalSoundEffects_Panel.openPanel(x, y, playerObj, square)
    if GlobalSoundEffects_Panel.instance == nil then
        local window = GlobalSoundEffects_Panel:new(x, y, 600, 720, playerObj, square) -- Increased size for tabs
        window:initialise()
        window:addToUIManager()
        GlobalSoundEffects_Panel.instance = window
    end
end

-- Utility functions for adding sounds and categories
function GSE_AddSoundToCategory(categoryName, soundId)
    if not GSE_SoundCategories[categoryName] then
        GSE_SoundCategories[categoryName] = {}
    end
    table.insert(GSE_SoundCategories[categoryName], soundId)
end

function GSE_CreateCategory(categoryName, sounds)
    GSE_SoundCategories[categoryName] = sounds or {}
end

local function onFillWorldObjectContextMenu(player, context, worldobjects, test)
    if not player then
        return
    end

    local hasAccess = false
    if not isClient() and not isServer() then
        hasAccess = true
    elseif isClient() then
        hasAccess = isAdmin()
    end

    if getCore():getDebug() then
        hasAccess = true
    end

    local square = nil
    for i, v in ipairs(worldobjects) do
        square = v:getSquare()
        break
    end

    if hasAccess then
        local playerObj = getSpecificPlayer(player)
        local GSE_contextMenu =
            context:addOptionOnTop(
            "Global Sound Effects Menu",
            worldobjects,
            function()
                local x = getCore():getScreenWidth() / 1.5
                local y = getCore():getScreenHeight() / 6
                GlobalSoundEffects_Panel.openPanel(x, y, playerObj, square)
            end
        )
        GSE_contextMenu.iconTexture = getTexture("media/ui/GSE_volume.png")
    end
end
Events.OnFillWorldObjectContextMenu.Add(onFillWorldObjectContextMenu)