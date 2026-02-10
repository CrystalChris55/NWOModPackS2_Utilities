ISNWODicePanelUI = ISCollapsableWindow:derive("ISNWODicePanelUI");
local NWODiceRollUtils = require("NWODice_RollUtils")
local NWODiceMaps = require("NWODice_Maps")
local NWODiceUtils = require("NWODice_Utils")
require "ISUI/ISNWODicePanelUI_AdminTracker"
require "ISUI/ISNWODicePanelUI_AdminHPFeed"
require "ISUI/ISNWODicePanelUI_Initiative"
require "ISUI/ISNWODicePanelUI_AdminNPCHP"

local function clamp(value, minValue, maxValue)
    local n = tonumber(value) or minValue
    if n < minValue then return minValue end
    if n > maxValue then return maxValue end
    return n
end

local function copyInitiativeTracker(entries)
    local copied = {}
    if type(entries) ~= "table" then
        return copied
    end

    for _, entry in ipairs(entries) do
        if type(entry) == "table" then
            table.insert(copied, {
                name = entry.name,
                username = entry.username,
                initiative = tonumber(entry.initiative) or 0
            })
        end
    end

    return copied
end

function ISNWODicePanelUI:getDefaultHealthPoints()
    local base = 4
    local character = self.character or getPlayer()
    if not character then
        return base
    end
    local healthModifier = NWODiceUtils.getFitnessMultiplier(character)
    local mod = (healthModifier and healthModifier.HP) or -1
    return clamp(base + mod, 0, 6)
end

function ISNWODicePanelUI:isMachineGunOrLMGEquipped()
    local character = self.character or getPlayer()
    if not character then
        return false
    end

    local weapon = character:getPrimaryHandItem()
    if not weapon then
        return false
    end

    local fullType = weapon.getFullType and weapon:getFullType() or nil
    return fullType and NWODiceMaps.LMGs and NWODiceMaps.LMGs[fullType] == true
end

function ISNWODicePanelUI:isTwoHandedFirearmEquipped()
    local character = self.character or getPlayer()
    if not character then
        return false
    end

    local weapon = character:getPrimaryHandItem()
    if not weapon then
        return false
    end

    local isFirearm = weapon.isAimedFirearm and weapon:isAimedFirearm()
    local isTwoHanded = weapon.isTwoHandWeapon and weapon:isTwoHandWeapon()
    return isFirearm and isTwoHanded
end

function ISNWODicePanelUI:getPrimaryWeaponFullType()
    local character = self.character or getPlayer()
    if not character then
        return nil
    end

    local weapon = character:getPrimaryHandItem()
    if not weapon or not weapon.getFullType then
        return nil
    end

    return weapon:getFullType()
end

function ISNWODicePanelUI:getSelectedArmourType()
    if self.armourComboBox and self.armourComboBox.getSelectedText then
        return self.armourComboBox:getSelectedText()
    end
    return nil
end

function ISNWODicePanelUI:refreshMovementHighlightOnLoadoutChange()
    local weaponType = self:getPrimaryWeaponFullType()
    local armourType = self:getSelectedArmourType()

    local weaponChanged = weaponType ~= self.lastTrackedPrimaryWeaponType
    local armourChanged = armourType ~= self.lastTrackedArmourType

    if not weaponChanged and not armourChanged then
        return
    end

    self.lastTrackedPrimaryWeaponType = weaponType
    self.lastTrackedArmourType = armourType

    if self.movementToggleButton and self.movementToggleButton.isToggledOn then
        self:UpdateMovementHighlight()
    end
end

function ISNWODicePanelUI:syncHealthPointsForAdmins()
    local character = self.character or getPlayer()
    if not character then
        return
    end

    local hp = clamp(self.healthPoints or self:getDefaultHealthPoints(), 0, 6)
    local armourPoints = clamp(self.armourPoints or 0, 0, 8)
    local armourType = self:getSelectedArmourType() or self.savedArmourType or "No Armour"
    sendClientCommand("NWODice", "UpdatePlayerHealthState", {
        healthPoints = hp,
        armourPoints = armourPoints,
        armourType = armourType
    })
end

function ISNWODicePanelUI:getPanelState()
    local player = self.character or getPlayer()
    if not player then return nil end

    local modData = player:getModData()
    modData.NWODicePanelState = modData.NWODicePanelState or {}
    local state = modData.NWODicePanelState

    if type(state.initiativeTracker) ~= "table" then
        state.initiativeTracker = {}
    end
    if state.armourPoints == nil then
        state.armourPoints = 0
    end
    if state.healthPoints == nil then
        state.healthPoints = self:getDefaultHealthPoints()
    end
    if state.armourType == nil then
        state.armourType = "No Armour"
    end
    if state.guaranteedCritEnabled == nil then
        state.guaranteedCritEnabled = false
    end
    if state.guaranteedCritFailEnabled == nil then
        state.guaranteedCritFailEnabled = false
    end
    if type(state.adminTrackerPlayers) ~= "table" then
        state.adminTrackerPlayers = {}
    end
    if type(state.adminStatusEffects) ~= "table" then
        state.adminStatusEffects = self:getDefaultAdminStatusEffects()
    end
    if state.adminRoundCount == nil then
        state.adminRoundCount = 1
    end

    return state
end

function ISNWODicePanelUI:loadPanelState()
    local state = self:getPanelState()
    self.panelState = state

    if not state then
        self.armourPoints = self.armourPoints or 0
        self.healthPoints = self.healthPoints or self:getDefaultHealthPoints()
        self.initiativeTracker = self.initiativeTracker or {}
        return
    end

    self.armourPoints = clamp(state.armourPoints, 0, 8)
    self.healthPoints = clamp(state.healthPoints, 0, 6)
    self.savedArmourType = state.armourType
    self.savedGuaranteedCritEnabled = state.guaranteedCritEnabled == true
    self.savedGuaranteedCritFailEnabled = state.guaranteedCritFailEnabled == true
    self.initiativeTracker = copyInitiativeTracker(state.initiativeTracker)
    self.adminTrackerPlayers = self:copyAdminTrackerPlayers(state.adminTrackerPlayers)
    self.adminStatusEffects = self:copyAdminStatusEffects(state.adminStatusEffects)
    self.adminRoundCount = tonumber(state.adminRoundCount) or 1
    self:ensureAdminTrackerState()
end

function ISNWODicePanelUI:savePanelState()
    local state = self.panelState or self:getPanelState()
    if not state then return end

    state.armourPoints = clamp(self.armourPoints or 0, 0, 8)
    state.healthPoints = clamp(self.healthPoints or self:getDefaultHealthPoints(), 0, 6)
    state.armourType = self.armourComboBox and self.armourComboBox.getSelectedText and
        self.armourComboBox:getSelectedText() or self.savedArmourType or "No Armour"
    if self.guaranteedCritTickBox and self.guaranteedCritTickBox.selected then
        state.guaranteedCritEnabled = self.guaranteedCritTickBox.selected[1] == true
    else
        state.guaranteedCritEnabled = self.savedGuaranteedCritEnabled == true
    end
    if self.guaranteedCritFailTickBox and self.guaranteedCritFailTickBox.selected then
        state.guaranteedCritFailEnabled = self.guaranteedCritFailTickBox.selected[1] == true
    else
        state.guaranteedCritFailEnabled = self.savedGuaranteedCritFailEnabled == true
    end
    state.initiativeTracker = copyInitiativeTracker(self.initiativeTracker)
    state.adminTrackerPlayers = self:copyAdminTrackerPlayers(self.adminTrackerPlayers)
    state.adminStatusEffects = self:copyAdminStatusEffects(self.adminStatusEffects)
    state.adminRoundCount = tonumber(self.adminRoundCount) or 1
    self.panelState = state
end

function ISNWODicePanelUI:isAdminUser()
    local player = self.character or getPlayer()
    if not player then return false end

    if isAdmin and type(isAdmin) == "function" and isAdmin() then
        return true
    end

    local accessLevel = player.getAccessLevel and player:getAccessLevel() or "None"
    return accessLevel == "Admin"
end

local function setElementVisibleEnabled(element, isVisible)
    if not element then
        return
    end
    if element.setVisible then
        element:setVisible(isVisible)
    end
    if element.setEnable then
        element:setEnable(isVisible)
    end
    if element.enable ~= nil then
        element.enable = isVisible
    end
    if element.setEditable then
        element:setEditable(isVisible)
    end
end

local function isChildAttachedTo(parent, child)
    if not parent or not child then
        return false
    end
    local children = nil
    if parent.getChildren then
        children = parent:getChildren()
    end
    if not children then
        children = parent.children
    end
    if not children then
        return false
    end

    if children.size and children.get then
        for i = 0, children:size() - 1 do
            if children:get(i) == child then
                return true
            end
        end
        return false
    end

    for _, c in pairs(children) do
        if c == child then
            return true
        end
    end
    return false
end

local function setControlTabAttachment(window, control, shouldAttach)
    if not window or not control then
        return
    end

    if shouldAttach then
        if control.__nwo_tabHidden then
            if control.setX and control.__nwo_tabOrigX ~= nil then
                control:setX(control.__nwo_tabOrigX)
            end
            if control.setY and control.__nwo_tabOrigY ~= nil then
                control:setY(control.__nwo_tabOrigY)
            end
            control.__nwo_tabHidden = false
        end
    else
        if not control.__nwo_tabHidden then
            if control.getX then
                control.__nwo_tabOrigX = control:getX()
            end
            if control.getY then
                control.__nwo_tabOrigY = control:getY()
            end
            control.__nwo_tabHidden = true
        end
    end

    local attached = isChildAttachedTo(window, control)
    if shouldAttach and not attached then
        window:addChild(control)
    elseif (not shouldAttach) and attached then
        window:removeChild(control)
    end

    setElementVisibleEnabled(control, shouldAttach)
    if not shouldAttach then
        if control.setX then
            control:setX(-10000)
        end
        if control.setY then
            control:setY(-10000)
        end
    end
end

local function makePanelMousePassthrough(panel)
    if not panel then
        return
    end
    panel.onMouseDown = function() return false end
    panel.onMouseUp = function() return false end
    panel.onMouseMove = function() return false end
    panel.onMouseMoveOutside = function() return false end
    panel.onMouseUpOutside = function() return false end
end

local function setRootTabState(root, isActive)
    if not root then
        return
    end

    if isActive then
        if root.__nwo_tabHidden then
            if root.setX and root.__nwo_tabOrigX ~= nil then
                root:setX(root.__nwo_tabOrigX)
            end
            if root.setY and root.__nwo_tabOrigY ~= nil then
                root:setY(root.__nwo_tabOrigY)
            end
            root.__nwo_tabHidden = false
        end
        setElementVisibleEnabled(root, true)
    else
        if not root.__nwo_tabHidden then
            if root.getX then root.__nwo_tabOrigX = root:getX() end
            if root.getY then root.__nwo_tabOrigY = root:getY() end
            root.__nwo_tabHidden = true
        end
        setElementVisibleEnabled(root, false)
        if root.setX then root:setX(-10000) end
        if root.setY then root:setY(-10000) end
    end
end

function ISNWODicePanelUI:registerTopTabControl(control, tabKey)
    if not control then
        return
    end
    if tabKey == "admin" then
        self.adminTabControls = self.adminTabControls or {}
        table.insert(self.adminTabControls, control)
    elseif tabKey == "adminhp" then
        self.adminHPTabControls = self.adminHPTabControls or {}
        table.insert(self.adminHPTabControls, control)
    else
        self.diceTabControls = self.diceTabControls or {}
        table.insert(self.diceTabControls, control)
    end
end

function ISNWODicePanelUI:addDiceTabControl(control)
    if not control then
        return
    end
    local parent = self.diceTabRoot or self
    parent:addChild(control)
    self:registerTopTabControl(control, "dice")
end

function ISNWODicePanelUI:addAdminTabControl(control)
    if not control then
        return
    end
    local parent = self.adminTabRoot or self
    parent:addChild(control)
    self:registerTopTabControl(control, "admin")
end

function ISNWODicePanelUI:addAdminHPTabControl(control)
    if not control then
        return
    end
    local parent = self.adminHPFeedRoot or self
    parent:addChild(control)
    self:registerTopTabControl(control, "adminhp")
end

function ISNWODicePanelUI:applyTopTabVisibility()
    if not self.showAdminTopTabs then
        return
    end

    local isDiceTab = self.activeTopTab == "dice"
    local isAdminTab = self.activeTopTab == "admin"
    local isAdminHPTab = self.activeTopTab == "adminhp"

    if self.diceTabRoot then
        setRootTabState(self.diceTabRoot, isDiceTab)
    else
        for _, control in ipairs(self.diceTabControls or {}) do
            setControlTabAttachment(self, control, isDiceTab)
        end
    end

    if self.adminTabRoot then
        setRootTabState(self.adminTabRoot, isAdminTab)
    else
        for _, control in ipairs(self.adminTabControls or {}) do
            setControlTabAttachment(self, control, isAdminTab)
        end
    end

    if self.adminHPFeedRoot then
        setRootTabState(self.adminHPFeedRoot, isAdminHPTab)
    else
        for _, control in ipairs(self.adminHPTabControls or {}) do
            setControlTabAttachment(self, control, isAdminHPTab)
        end
    end

    setElementVisibleEnabled(self.headerLabel, true)
    setElementVisibleEnabled(self.topTabDiceButton, true)
    setElementVisibleEnabled(self.topTabAdminButton, true)
    setElementVisibleEnabled(self.topTabAdminHPButton, true)
    setElementVisibleEnabled(self.resetUIButton, true)
    setElementVisibleEnabled(self.closeButton, true)

    if self.adminToolsPanel then
        setElementVisibleEnabled(self.adminToolsPanel, isAdminTab)
    end
    if self.adminHPFeedPanel then
        setElementVisibleEnabled(self.adminHPFeedPanel, isAdminHPTab)
    end

    if self.adminInitiativeNameEntry and self.adminInitiativeNameEntry.setEditable then
        self.adminInitiativeNameEntry:setEditable(isAdminTab)
    end
    if self.adminInitiativeValueEntry and self.adminInitiativeValueEntry.setEditable then
        self.adminInitiativeValueEntry:setEditable(isAdminTab)
    end
    if self.adminInitiativeAddButton and self.adminInitiativeAddButton.setEnable then
        self.adminInitiativeAddButton:setEnable(isAdminTab)
    end
    if self.adminHPAddRowButton and self.adminHPAddRowButton.setEnable then
        self.adminHPAddRowButton:setEnable(isAdminTab)
    end
    if self.adminHPResetListButton and self.adminHPResetListButton.setEnable then
        self.adminHPResetListButton:setEnable(isAdminTab)
    end
    for _, row in ipairs(self.adminHPRows or {}) do
        if row.nameEntry and row.nameEntry.setEditable then
            row.nameEntry:setEditable(isAdminTab)
        end
        if row.hpEntry and row.hpEntry.setEditable then
            row.hpEntry:setEditable(isAdminTab)
        end
        if row.sendButton and row.sendButton.setEnable then
            row.sendButton:setEnable(isAdminTab)
        end
        if row.removeButton and row.removeButton.setEnable then
            row.removeButton:setEnable(isAdminTab)
        end
    end

    if self.topTabDiceButton then
        self.topTabDiceButton.backgroundColor = isDiceTab and { r = 0.2, g = 0.6, b = 0.2, a = 1 } or { r = 0.4, g = 0.4, b = 0.4, a = 1 }
        self.topTabDiceButton.backgroundColorMouseOver = isDiceTab and { r = 0.3, g = 0.7, b = 0.3, a = 1 } or { r = 0.5, g = 0.5, b = 0.5, a = 1 }
    end
    if self.topTabAdminButton then
        self.topTabAdminButton.backgroundColor = isAdminTab and { r = 0.2, g = 0.6, b = 0.2, a = 1 } or { r = 0.4, g = 0.4, b = 0.4, a = 1 }
        self.topTabAdminButton.backgroundColorMouseOver = isAdminTab and { r = 0.3, g = 0.7, b = 0.3, a = 1 } or { r = 0.5, g = 0.5, b = 0.5, a = 1 }
    end
    if self.topTabAdminHPButton then
        self.topTabAdminHPButton.backgroundColor = isAdminHPTab and { r = 0.2, g = 0.6, b = 0.2, a = 1 } or { r = 0.4, g = 0.4, b = 0.4, a = 1 }
        self.topTabAdminHPButton.backgroundColorMouseOver = isAdminHPTab and { r = 0.3, g = 0.7, b = 0.3, a = 1 } or { r = 0.5, g = 0.5, b = 0.5, a = 1 }
    end
end

function ISNWODicePanelUI:setTopTab(tabName)
    if not self.showAdminTopTabs then return end

    self.activeTopTab = tabName or "dice"
    self:applyTopTabVisibility()
    if self.activeTopTab == "adminhp" then
        self:clearNearbyHPFeed()
        self:requestNearbyPlayerHPSnapshot()
        self:requestAdminTrackerSnapshot()
    end
end

function ISNWODicePanelUI:onTopTabClicked(button, x, y)
    if not button or not button.internal then return end
    if button.internal == "TopTabAdmin" then
        self:setTopTab("admin")
    elseif button.internal == "TopTabAdminHP" then
        self:setTopTab("adminhp")
    else
        self:setTopTab("dice")
    end
end

function ISNWODicePanelUI:setToggleButtonVisual(toggleBtn, isOn)
    if not toggleBtn then return end
    if isOn then
        toggleBtn.backgroundColor = { r = 0, g = 0.6, b = 0, a = 1 }
        toggleBtn.backgroundColorMouseOver = { r = 0, g = 0.3, b = 0, a = 1 }
        toggleBtn.textColor = { r = 0.1, g = 0.1, b = 0.1, a = 1 }
        toggleBtn.isToggledOn = true
    else
        toggleBtn.backgroundColor = { r = 0.6, g = 0, b = 0, a = 1 }
        toggleBtn.backgroundColorMouseOver = { r = 0.3, g = 0, b = 0, a = 1 }
        toggleBtn.textColor = { r = 1, g = 1, b = 1, a = 1 }
        toggleBtn.isToggledOn = false
    end
end

function ISNWODicePanelUI:clearActiveCooldowns()
    for groupName, _ in pairs(NWODiceMaps.ActiveCooldowns) do
        NWODiceMaps.ActiveCooldowns[groupName] = nil
    end
    for _, groupName in pairs(NWODiceMaps.CooldownGroups) do
        self:updateButtonStateForGroup(groupName, true)
    end
end

function ISNWODicePanelUI:resetPanelToDefaults()
    self:clearActiveCooldowns()

    self.savedArmourType = "No Armour"
    self.armourPoints = 0
    if self.armourComboBox then
        self.armourComboBox.selected = 1
    end
    if self.armourButtons then
        self:updateArmourButtons()
    end

    self.healthPoints = self:getDefaultHealthPoints()
    if self.healthButtons then
        self:updateHealthButtons()
    end
    if self.healthStatusComboBox then
        self.healthStatusComboBox.selected = 1
    end

    if self.coverTickBox and self.coverTickBox.selected then
        self.coverTickBox.selected[1] = false
    end
    if self.help1TickBox and self.help1TickBox.selected then
        self.help1TickBox.selected[1] = false
    end
    if self.help2TickBox and self.help2TickBox.selected then
        self.help2TickBox.selected[1] = false
    end
    if self.guaranteedCritTickBox and self.guaranteedCritTickBox.selected then
        self.guaranteedCritTickBox.selected[1] = false
    end
    if self.guaranteedCritFailTickBox and self.guaranteedCritFailTickBox.selected then
        self.guaranteedCritFailTickBox.selected[1] = false
    end
    self.savedGuaranteedCritEnabled = false
    self.savedGuaranteedCritFailEnabled = false

    self:setToggleButtonVisual(self.actionToggleButton, false)
    self:setToggleButtonVisual(self.engagedToggleButton, false)
    self:setToggleButtonVisual(self.movementToggleButton, false)
    self.isMeleeOpportunityAttack = false
    self.isCanShootLongFirearm = true

    if self.marker then
        self.marker:remove()
        self.marker = nil
    end
    self:UpdateMovementHighlight()

    self.initiativeTracker = {}
    self.initiativeTrackerSorted = {}
    if self.initiativeTrackerPanel then
        self.initiativeTrackerPanel:clear()
    end
    if self.refreshNearbyHPFeedList then
        self:refreshNearbyHPFeedList()
    end
    if self.adminInitiativeNameEntry then
        self.adminInitiativeNameEntry:setText("")
    end
    if self.adminInitiativeValueEntry then
        self.adminInitiativeValueEntry:setText("0")
    end
    if self.clearAdminNPCHealthList then
        self:clearAdminNPCHealthList(true)
    end

    self:setTopTab("dice")
    self:savePanelState()
    self:syncHealthPointsForAdmins()
end

function ISNWODicePanelUI:startCooldown(groupName)
    NWODiceMaps.ActiveCooldowns[groupName] = getTimestampMs()
    self:updateButtonStateForGroup(groupName, false)
end

function ISNWODicePanelUI:updateCooldowns()
    for group, startTime in pairs(NWODiceMaps.ActiveCooldowns) do
        if getTimestampMs() - startTime >= NWODiceMaps.getCooldownTime(group) then
            self:updateButtonStateForGroup(group, true)
            NWODiceMaps.ActiveCooldowns[group] = nil
        end
    end
end

function ISNWODicePanelUI:updateButtonStateForGroup(groupName, enable)
    local setEnableFn = function(btn)
        if btn and btn.setEnable then
            btn:setEnable(enable)
        end
    end

    if groupName == NWODiceMaps.CooldownGroups.Dice then
        for _, item in ipairs(self.combatRollButtons) do setEnableFn(item.button) end
        setEnableFn(self.initiativeButton)
        setEnableFn(self.skillRollButton)
        setEnableFn(self.resolveBtn)
        setEnableFn(self.robustnessBtn)
    elseif groupName == NWODiceMaps.CooldownGroups.Toggle then
        setEnableFn(self.actionToggleButton)
        setEnableFn(self.engagedToggleButton)
        setEnableFn(self.movementToggleButton)
    elseif groupName == NWODiceMaps.CooldownGroups.DeathInjury then
        setEnableFn(self.normalDISButton)
        setEnableFn(self.mediumDISButton)
        setEnableFn(self.deathZoneDISButton)
        setEnableFn(self.injuryDiceButton)
    elseif groupName == NWODiceMaps.CooldownGroups.ArmourHP then
        for _, btn in ipairs(self.armourButtons) do setEnableFn(btn) end
        for _, btn in ipairs(self.healthButtons) do setEnableFn(btn) end
    elseif groupName == NWODiceMaps.CooldownGroups.EndTurn then
        setEnableFn(self.endTurnButton)
    end
end

function ISNWODicePanelUI:OnUpdateArmour()
    local selectedArmour = self.armourComboBox:getSelectedText()
    local username = self.character:getDescriptor():getForename()
    
    if selectedArmour == "No Armour" then
        self.armourPoints = 0
        NWODiceUtils.sendMessage(self.character, username .. " set their armour to None!")
    elseif selectedArmour == "Light Armour" then
        self.armourPoints = 2
        NWODiceUtils.sendMessage(self.character, username .. " set their armour to Light!")
    elseif selectedArmour == "Medium Armour" then
        self.armourPoints = 4
        NWODiceUtils.sendMessage(self.character, username .. " set their armour to Medium!")
    elseif selectedArmour == "Heavy Armour" then
        self.armourPoints = 8
        NWODiceUtils.sendMessage(self.character, username .. " set their armour to Heavy!")
    end

    self:updateArmourButtons()
    self:savePanelState()
    self:syncHealthPointsForAdmins()

    if self.movementToggleButton.isToggledOn then
        self:UpdateMovementHighlight()
    end
end

function ISNWODicePanelUI:UpdateMovementHighlight()
    if self.movementToggleButton and self.movementToggleButton.isToggledOn then
        if self.marker then
            self.marker:remove()
        end

        local radius = 7
        
        local selectedArmour = self.armourComboBox:getSelectedText()
        if selectedArmour == "Medium Armour" then
            radius = radius - 1
        elseif selectedArmour == "Heavy Armour" then
            radius = radius - 2
        end
        
        if self.actionToggleButton and self.actionToggleButton.isToggledOn then
            radius = radius - 3
        end

        if self:isMachineGunOrLMGEquipped() then
            radius = radius - 2
        end

        -- Keep a minimal visible circle around the player instead of disappearing.
        radius = math.max(radius, 0.5)

        self.marker = getWorldMarkers():addGridSquareMarker(self.character:getSquare(), 0, 1, 0.0, true, radius)
        self.marker:setScaleCircleTexture(true)
    else
        if self.marker then
            self.marker:remove()
            self.marker = nil
        end
    end
end

function ISNWODicePanelUI:onCoverToggle()
end

function ISNWODicePanelUI:onHelp1Toggle()
end

function ISNWODicePanelUI:onHelp2Toggle()
end

function ISNWODicePanelUI:onGuaranteedCritToggle()
    if self.guaranteedCritTickBox and self.guaranteedCritTickBox.selected and self.guaranteedCritTickBox.selected[1] then
        if self.guaranteedCritFailTickBox and self.guaranteedCritFailTickBox.selected then
            self.guaranteedCritFailTickBox.selected[1] = false
        end
    end

    self.savedGuaranteedCritEnabled = self.guaranteedCritTickBox and self.guaranteedCritTickBox.selected and
        self.guaranteedCritTickBox.selected[1] or false
    self.savedGuaranteedCritFailEnabled = self.guaranteedCritFailTickBox and self.guaranteedCritFailTickBox.selected and
        self.guaranteedCritFailTickBox.selected[1] or false
    self:savePanelState()
end

function ISNWODicePanelUI:onGuaranteedCritFailToggle()
    if self.guaranteedCritFailTickBox and self.guaranteedCritFailTickBox.selected and self.guaranteedCritFailTickBox.selected[1] then
        if self.guaranteedCritTickBox and self.guaranteedCritTickBox.selected then
            self.guaranteedCritTickBox.selected[1] = false
        end
    end

    self.savedGuaranteedCritEnabled = self.guaranteedCritTickBox and self.guaranteedCritTickBox.selected and
        self.guaranteedCritTickBox.selected[1] or false
    self.savedGuaranteedCritFailEnabled = self.guaranteedCritFailTickBox and self.guaranteedCritFailTickBox.selected and
        self.guaranteedCritFailTickBox.selected[1] or false
    self:savePanelState()
end

function ISNWODicePanelUI:validateTreatmentRange(text)
    local num = tonumber(text)
    return num ~= nil and num >= -20 and num <= 20
end

function ISNWODicePanelUI:OnSetTreatmentModifier(button, character)
    local instance = ISNWODicePanelUI.instance
    if instance then instance.modal = nil end

    if button.internal == "OK" then
        local text = button.parent.entry:getText()
        NWODiceRollUtils.rollInjury(character, tonumber(text))
    end
end

function ISNWODicePanelUI:onRoll(btn, x, y)
    local internal = btn.internal

    if internal == "Ranged Attack" and self.engagedToggleButton and self.engagedToggleButton.isToggledOn and self:isTwoHandedFirearmEquipped() then
        local username = self.character:getDescriptor():getForename()
        NWODiceUtils.sendMessage(self.character,
            username .. " cannot make a ranged attack with a two-handed firearm while engaged!")
        return
    end

    if internal == "Initiative" or
        internal:find("Attack") or
        internal:find("Defence") or
        internal == "Skill" or
        internal == "Robustness" or
        internal == "Resolve" or
        internal == "Hiding" or
        internal == "Perception" or
        internal == "Nimble" or
        internal == "Strength" or
        internal == "Fitness" then
        self:startCooldown(NWODiceMaps.CooldownGroups.Dice)
    elseif internal == "Normal DIS" or internal == "Medium DIS" or internal == "Death Zone DIS" or internal == "Injury" then
        self:startCooldown(NWODiceMaps.CooldownGroups.DeathInjury)
    end

    if internal == "Initiative" then
        NWODiceRollUtils.rollInitiative(self.character)
    elseif internal == "Melee Attack" then
        NWODiceRollUtils.rollMeleeAttack(self.character)
    elseif internal == "Melee Defence" then
        NWODiceRollUtils.rollMeleeDefence(self.character)
    elseif internal == "Ranged Attack" then
        NWODiceRollUtils.rollRangedAttack(self.character)
    elseif internal == "Throwable Attack" then
        NWODiceRollUtils.rollThrowableAttack(self.character)
    elseif internal == "Ranged Defence" then
        NWODiceRollUtils.rollRangedDefense(self.character)
    elseif internal == "Hiding" then
        NWODiceRollUtils.rollHiding(self.character)
    elseif internal == "Perception" then
        NWODiceRollUtils.rollPerception(self.character)
    elseif internal == "Nimble" then
        NWODiceRollUtils.rollNimble(self.character)
    elseif internal == "Strength" then
        NWODiceRollUtils.rollStrength(self.character)
    elseif internal == "Fitness" then
        NWODiceRollUtils.rollFitness(self.character)
    elseif internal == "Skill" then
        NWODiceRollUtils.rollSkill(self.character)
    elseif internal == "Robustness" then
        NWODiceRollUtils.rollRobustness(self.character)
    elseif internal == "Resolve" then
        NWODiceRollUtils.rollResolve(self.character)
    elseif internal == "Normal DIS" then
        NWODiceRollUtils.rollNormalDIS(self.character)
    elseif internal == "Medium DIS" then
        NWODiceRollUtils.rollMediumDIS(self.character)
    elseif internal == "Death Zone DIS" then
        NWODiceRollUtils.rollDeathZoneDIS(self.character)
    elseif internal == "Injury" then
        if not self.modal then
            self.modal = ISTextBox:new(0, 0, 280, 180, "Set Treatment Modifier", "0", nil,
                ISNWODicePanelUI.OnSetTreatmentModifier, nil, self.character)
            self.modal:initialise()
            self.modal:addToUIManager()
            self.modal:setOnlyNumbers(true);
            self.modal:setValidateFunction(self, ISNWODicePanelUI.validateTreatmentRange)
            self.modal.font = UIFont.NewLarge
        end
    end
end

function ISNWODicePanelUI:updateArmourButtons()
    for i, btn in ipairs(self.armourButtons) do
        if i <= self.armourPoints then
            btn.toggled = true
            btn:setImage(getTexture("media/ui/armourfull.png"))
        else
            btn.toggled = false
            btn:setImage(getTexture("media/ui/healthempty.png"))
        end
    end
end

function ISNWODicePanelUI:onArmourButtonClick(button, x, y)
    self:startCooldown(NWODiceMaps.CooldownGroups.ArmourHP)
    local username = self.character:getDescriptor():getForename()

    local clicked = tonumber(button.internal)
    local current = self.armourPoints or 0
    local maxValue = 8
    if clicked > current then
        if current < maxValue then
            self.armourPoints = current + 1
            NWODiceUtils.sendMessage(self.character, username .. " added an armour point!")
        end
    else
        if current > 0 then
            self.armourPoints = current - 1
            NWODiceUtils.sendMessage(self.character, username .. " removed an armour point!")
        end
    end
    self:updateArmourButtons()
    self:savePanelState()
    self:syncHealthPointsForAdmins()
end

function ISNWODicePanelUI:onHealthButtonClick(button, x, y)
    self:startCooldown(NWODiceMaps.CooldownGroups.ArmourHP)
    local username = self.character:getDescriptor():getForename()

    local clicked = tonumber(button.internal)
    local current = self.healthPoints or 0
    local maxValue = 8
    if clicked > current then
        if current < maxValue then
            self.healthPoints = current + 1
            NWODiceUtils.sendMessage(self.character, username .. " added a health point!")
        end
    else
        if current > 0 then
            self.healthPoints = current - 1
            NWODiceUtils.sendMessage(self.character, username .. " removed a health point!")
        end
    end
    self:updateHealthButtons()
    self:savePanelState()
    self:syncHealthPointsForAdmins()
end

function ISNWODicePanelUI:updateHealthButtons()
    for i, btn in ipairs(self.healthButtons) do
        if i <= self.healthPoints then
            btn.toggled = true
            btn:setImage(getTexture("media/ui/healthfull.png"))
        else
            btn.toggled = false
            btn:setImage(getTexture("media/ui/healthempty.png"))
        end
    end
end

function ISNWODicePanelUI:onToggleButton(btn, x, y)
    self:startCooldown(NWODiceMaps.CooldownGroups.Toggle)

    self:setToggleButtonVisual(btn, not btn.isToggledOn)

    if btn.internal == "Movement" or btn.internal == "Action" then
        self:UpdateMovementHighlight()
    end

    local username = self.character:getDescriptor():getForename()

    if btn.internal == "Engaged" then
        if btn.isToggledOn then
            NWODiceUtils.sendMessage(self.character, username .. " is now engaged!")
        else
            NWODiceUtils.sendMessage(self.character, username .. " is no longer engaged!")
        end
    end

    if btn.internal == "Action" then
        if btn.isToggledOn then
            NWODiceUtils.sendMessage(self.character, username .. " will take an Action this turn!")
        else
            NWODiceUtils.sendMessage(self.character, username .. " will not take an Action this turn!")
        end
    end

    if btn.internal == "Movement" then
        if btn.isToggledOn then
            NWODiceUtils.sendMessage(self.character, username .. " will make a Movement this turn!")
        else
            NWODiceUtils.sendMessage(self.character, username .. " will not make a Movement this turn!")
        end
    end

    if btn.internal == "Movement" or btn.internal == "Engaged" then
        local movementOn = self.movementToggleButton.isToggledOn
        local engagedOn = self.engagedToggleButton.isToggledOn

        if movementOn and engagedOn then
            if not self.isMeleeOpportunityAttack then
                NWODiceUtils.sendMessage(self.character,
                    "Warning: Movement while engaged may trigger a melee opportunity attack!")
                self.isMeleeOpportunityAttack = true
            end
        else
            if self.isMeleeOpportunityAttack then
                NWODiceUtils.sendMessage(self.character,
                    username .. " is no longer triggering a melee opportunity attack!")
                self.isMeleeOpportunityAttack = false
            end
        end
    end

    if btn.internal == "Action" or btn.internal == "Engaged" then
        local actionOn = self.actionToggleButton.isToggledOn
        local engagedOn = self.engagedToggleButton.isToggledOn

        if actionOn and engagedOn then
            if self.isCanShootLongFirearm ~= false then
                NWODiceUtils.sendMessage(self.character, username .. " can't shoot with a long firearm!")
                self.isCanShootLongFirearm = false
            end
        else
            if self.isCanShootLongFirearm == false then
                NWODiceUtils.sendMessage(self.character, username .. " can now shoot with a long firearm!")
                self.isCanShootLongFirearm = true
            end
        end
    end
end

function ISNWODicePanelUI:OnEndTurn(btn, x, y)
    self:startCooldown(NWODiceMaps.CooldownGroups.EndTurn)

    local buttonsToToggle =
    {
        self.actionToggleButton,
        self.movementToggleButton,
        self.engagedToggleButton
    }

    for i, toggleBtn in ipairs(buttonsToToggle) do
        self:setToggleButtonVisual(toggleBtn, false)
    end

    self:UpdateMovementHighlight()

    local username = self.character:getDescriptor():getForename()
    NWODiceUtils.sendMessage(self.character, username .. " ended their turn!")
end

function ISNWODicePanelUI:onAddManualInitiative(button, x, y)
    if not self:isAdminUser() then
        return
    end

    local name = self.adminInitiativeNameEntry and self.adminInitiativeNameEntry:getText() or ""
    name = tostring(name or ""):gsub("^%s*(.-)%s*$", "%1")
    if name == "" then
        name = "NPC"
    end

    local bonusText = self.adminInitiativeValueEntry and self.adminInitiativeValueEntry:getText() or ""
    local modifierBonus = tonumber(bonusText)
    if not modifierBonus then
        NWODiceUtils.addLineInChat("Invalid initiative modifier. Enter a number.", { color = { r = 1, g = 0.2, b = 0.2 } })
        return
    end

    modifierBonus = math.floor(modifierBonus)

    self:startCooldown(NWODiceMaps.CooldownGroups.Dice)
    local args = {
        label = name,
        modifierBonus = modifierBonus
    }
    sendClientCommand("NWODice", "ManualInitiativeRoll", args)

    if self.adminInitiativeNameEntry then
        self.adminInitiativeNameEntry:setText("")
    end
end

function ISNWODicePanelUI:createAdminTopTabsAndPanels(titleBarHeight, contentStartY, margin)
    local tabY = titleBarHeight + 2
    local tabH = 22
    local tabW = 78
    local tabGap = 4
    local tabStartX = margin

    self.topTabDiceButton = ISButton:new(tabStartX, tabY, tabW, tabH, "Dice", self, ISNWODicePanelUI.onTopTabClicked)
    self.topTabDiceButton:initialise()
    self.topTabDiceButton:instantiate()
    self.topTabDiceButton.internal = "TopTabDice"
    self.topTabDiceButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self:addChild(self.topTabDiceButton)

    self.topTabAdminButton = ISButton:new(tabStartX + tabW + tabGap, tabY, tabW, tabH, "Admin", self, ISNWODicePanelUI.onTopTabClicked)
    self.topTabAdminButton:initialise()
    self.topTabAdminButton:instantiate()
    self.topTabAdminButton.internal = "TopTabAdmin"
    self.topTabAdminButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self:addChild(self.topTabAdminButton)

    self.topTabAdminHPButton = ISButton:new(tabStartX + (tabW + tabGap) * 2, tabY, tabW + 22, tabH, "Player HP",
        self, ISNWODicePanelUI.onTopTabClicked)
    self.topTabAdminHPButton:initialise()
    self.topTabAdminHPButton:instantiate()
    self.topTabAdminHPButton.internal = "TopTabAdminHP"
    self.topTabAdminHPButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self:addChild(self.topTabAdminHPButton)

    local panelY = contentStartY
    local panelX = margin
    local panelW = self.width - (margin * 2)
    local panelH = self.height - panelY - 120
    self.adminToolsPanel = ISPanel:new(panelX, panelY, panelW, panelH)
    self.adminToolsPanel:initialise()
    self.adminToolsPanel:instantiate()
    self.adminToolsPanel.backgroundColor = { r = 0, g = 0, b = 0, a = 0.35 }
    self.adminToolsPanel.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    makePanelMousePassthrough(self.adminToolsPanel)
    self:addAdminTabControl(self.adminToolsPanel)

    self.adminHPFeedPanel = ISPanel:new(panelX, panelY, panelW, panelH)
    self.adminHPFeedPanel:initialise()
    self.adminHPFeedPanel:instantiate()
    self.adminHPFeedPanel.backgroundColor = { r = 0, g = 0, b = 0, a = 0.35 }
    self.adminHPFeedPanel.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    makePanelMousePassthrough(self.adminHPFeedPanel)
    self:addAdminHPTabControl(self.adminHPFeedPanel)

    local nearbyTitle = ISLabel:new(0, 8, 10, "Nearby Player HP / Armour Monitor", 1, 0.85, 0.4, 1, UIFont.Medium, false)
    nearbyTitle:setX((self.adminHPFeedPanel.width - nearbyTitle.width) / 2)
    self.adminHPFeedPanel:addChild(nearbyTitle)

    self.adminHPFeedRefreshButton = ISButton:new(self.adminHPFeedPanel.width - 100, 6, 92, 22, "Refresh", self,
        ISNWODicePanelUI.onRefreshNearbyHPButton)
    self.adminHPFeedRefreshButton:initialise()
    self.adminHPFeedRefreshButton:instantiate()
    self.adminHPFeedRefreshButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminHPFeedRefreshButton.tooltip = "Refresh nearby player HP snapshot."
    self.adminHPFeedPanel:addChild(self.adminHPFeedRefreshButton)

    local listY = nearbyTitle:getBottom() + 10
    local trackerPanelWidth = 285
    local gap = 8
    local nearbyListWidth = self.adminHPFeedPanel.width - trackerPanelWidth - (gap * 3)
    if nearbyListWidth < 260 then
        nearbyListWidth = 260
        trackerPanelWidth = self.adminHPFeedPanel.width - nearbyListWidth - (gap * 3)
    end

    self.adminNearbyHPList = ISScrollingListBox:new(8, listY, nearbyListWidth,
        self.adminHPFeedPanel.height - listY - 8)
    self.adminNearbyHPList:initialise()
    self.adminNearbyHPList:instantiate()
    self.adminNearbyHPList.itemheight = 34
    self.adminNearbyHPList.font = UIFont.Small
    self.adminNearbyHPList.drawBorder = true
    self.adminNearbyHPList.doDrawItem = ISNWODicePanelUI.doDrawNearbyHPItem
    self.adminHPFeedPanel:addChild(self.adminNearbyHPList)

    local trackerX = self.adminNearbyHPList:getRight() + gap
    local trackerY = listY
    local trackerW = self.adminHPFeedPanel.width - trackerX - 8
    local trackerH = self.adminHPFeedPanel.height - trackerY - 8
    self.adminStatusTrackerPanel = ISPanel:new(trackerX, trackerY, trackerW, trackerH)
    self.adminStatusTrackerPanel:initialise()
    self.adminStatusTrackerPanel:instantiate()
    self.adminStatusTrackerPanel.backgroundColor = { r = 0, g = 0, b = 0, a = 0.25 }
    self.adminStatusTrackerPanel.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminHPFeedPanel:addChild(self.adminStatusTrackerPanel)

    local trackerPad = 8
    local trackerInnerX = trackerPad
    local trackerInnerW = self.adminStatusTrackerPanel.width - (trackerPad * 2)

    self.adminRoundLabel = ISLabel:new(trackerInnerX, 8, 10, "Round: 1", 1, 0.85, 0.4, 1, UIFont.Small, false)
    self.adminRoundLabelBaseX = trackerInnerX
    self.adminStatusTrackerPanel:addChild(self.adminRoundLabel)

    local endRoundButtonW = 86
    local resetRoundButtonW = 92
    local roundButtonGap = 4

    self.adminEndRoundButton = ISButton:new(self.adminStatusTrackerPanel.width - trackerPad - endRoundButtonW, 6, endRoundButtonW, 20, "End Round", self,
        ISNWODicePanelUI.onEndRoundClicked)
    self.adminEndRoundButton:initialise()
    self.adminEndRoundButton:instantiate()
    self.adminEndRoundButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminEndRoundButton.tooltip = "Increments round counter and clears all player turn checkboxes."
    self.adminStatusTrackerPanel:addChild(self.adminEndRoundButton)

    self.adminResetRoundButton = ISButton:new(self.adminEndRoundButton.x - roundButtonGap - resetRoundButtonW, 6, resetRoundButtonW,
        20, "Reset Round", self, ISNWODicePanelUI.onResetRoundClicked)
    self.adminResetRoundButton:initialise()
    self.adminResetRoundButton:instantiate()
    self.adminResetRoundButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminResetRoundButton.tooltip = "Resets the round counter back to 1."
    self.adminStatusTrackerPanel:addChild(self.adminResetRoundButton)

    self.adminTurnTakenTickBox = ISTickBox:new(trackerInnerX, self.adminRoundLabel:getBottom() + 6,
        trackerInnerW, 20, nil, self, ISNWODicePanelUI.onTrackedTurnTakenToggle)
    self.adminTurnTakenTickBox.choicesColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminTurnTakenTickBox.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    self.adminTurnTakenTickBox.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminTurnTakenTickBox:initialise()
    self.adminTurnTakenTickBox:instantiate()
    self.adminTurnTakenTickBox:setFont(UIFont.Small)
    self.adminTurnTakenTickBox:addOption("Selected Player Turn Taken")
    self.adminTurnTakenTickBox.tooltip = "Toggle whether the selected player's turn is complete."
    self.adminStatusTrackerPanel:addChild(self.adminTurnTakenTickBox)

    self.adminAvailableStatusHeader = ISLabel:new(trackerInnerX, self.adminTurnTakenTickBox:getBottom() + 8, 10, "Available Effects",
        1, 1, 1, 1, UIFont.Small, false)
    self.adminAvailableStatusHeaderBaseX = trackerInnerX
    self.adminStatusTrackerPanel:addChild(self.adminAvailableStatusHeader)

    self.adminAvailableStatusList = ISScrollingListBox:new(trackerInnerX, self.adminAvailableStatusHeader:getBottom() + 3,
        trackerInnerW, 90)
    self.adminAvailableStatusList:initialise()
    self.adminAvailableStatusList:instantiate()
    self.adminAvailableStatusList.itemheight = 20
    self.adminAvailableStatusList.font = UIFont.Small
    self.adminAvailableStatusList.drawBorder = true
    self.adminAvailableStatusList.doDrawItem = ISNWODicePanelUI.doDrawStatusEffectItem
    self.adminStatusTrackerPanel:addChild(self.adminAvailableStatusList)

    local addStatusButtonY = self.adminAvailableStatusList:getBottom() + 5
    self.adminAddStatusButton = ISButton:new(trackerInnerX, addStatusButtonY,
        trackerInnerW, 20, "Add Effect", self,
        ISNWODicePanelUI.onAddStatusToSelectedPlayer)
    self.adminAddStatusButton:initialise()
    self.adminAddStatusButton:instantiate()
    self.adminAddStatusButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminAddStatusButton.tooltip = "Adds the selected effect to the selected player."
    self.adminStatusTrackerPanel:addChild(self.adminAddStatusButton)

    self.adminPlayerStatusesHeader = ISLabel:new(trackerInnerX, self.adminAddStatusButton:getBottom() + 7, 10,
        "Current Effects", 1, 1, 1, 1, UIFont.Small, false)
    self.adminPlayerStatusesHeaderBaseX = trackerInnerX
    self.adminStatusTrackerPanel:addChild(self.adminPlayerStatusesHeader)

    local statusesListY = self.adminPlayerStatusesHeader:getBottom() + 3
    local removeButtonH = 20
    local removeButtonY = self.adminStatusTrackerPanel.height - trackerPad - removeButtonH
    local statusesListHeight = removeButtonY - statusesListY - 4
    if statusesListHeight < 70 then
        statusesListHeight = 70
        removeButtonY = statusesListY + statusesListHeight + 4
    end
    self.adminPlayerStatusesList = ISScrollingListBox:new(trackerInnerX, statusesListY, trackerInnerW,
        statusesListHeight)
    self.adminPlayerStatusesList:initialise()
    self.adminPlayerStatusesList:instantiate()
    self.adminPlayerStatusesList.itemheight = 20
    self.adminPlayerStatusesList.font = UIFont.Small
    self.adminPlayerStatusesList.drawBorder = true
    self.adminPlayerStatusesList.doDrawItem = ISNWODicePanelUI.doDrawStatusEffectItem
    self.adminStatusTrackerPanel:addChild(self.adminPlayerStatusesList)

    self.adminRemoveStatusButton = ISButton:new(trackerInnerX, removeButtonY,
        trackerInnerW, removeButtonH, "Remove Selected Effect", self,
        ISNWODicePanelUI.onRemoveStatusFromSelectedPlayer)
    self.adminRemoveStatusButton:initialise()
    self.adminRemoveStatusButton:instantiate()
    self.adminRemoveStatusButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminRemoveStatusButton.tooltip = "Remove selected effect from the selected player."
    self.adminStatusTrackerPanel:addChild(self.adminRemoveStatusButton)

    self.adminNearbyHPEntries = self.adminNearbyHPEntries or {}
    self:ensureAdminTrackerState()
    self:updateRoundLabel()
    self:refreshAvailableStatusList()
    self:refreshPlayerStatusList()
    self:refreshTurnTakenTickBox()

    self.adminNearbyHPList.onMouseDown = function(list, x, y)
        local handled = ISScrollingListBox.onMouseDown(list, x, y)
        self:onAdminNearbyPlayerSelected()

        return handled
    end

    local criticalCardX = 8
    local criticalCardW = self.adminToolsPanel.width - 16
    local criticalCardH = 96
    local criticalCardBaseY = self.adminToolsPanel.height - criticalCardH - 8
    local criticalCardY = criticalCardBaseY + 6
    self.adminCriticalCard = ISPanel:new(criticalCardX, criticalCardY, criticalCardW, criticalCardH)
    self.adminCriticalCard:initialise()
    self.adminCriticalCard:instantiate()
    self.adminCriticalCard.backgroundColor = { r = 0, g = 0, b = 0, a = 0.3 }
    self.adminCriticalCard.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminToolsPanel:addChild(self.adminCriticalCard)

    local criticalHeader = ISLabel:new(0, 10, 10, "DEBUG CRITICAL OVERRIDES", 1, 0.95, 0.0, 1, UIFont.Large, false)
    criticalHeader:setX((self.adminCriticalCard.width - criticalHeader.width) / 2)
    self.adminCriticalCard:addChild(criticalHeader)

    local warningText = "[ONLY USE FOR TESTING PURPOSES ONLY.]"
    local criticalWarning = ISLabel:new(0, criticalHeader:getBottom() + 3, 10, warningText,
        1, 0.2, 0.2, 1, UIFont.Small, false)
    criticalWarning:setX((self.adminCriticalCard.width - criticalWarning.width) / 2)
    self.adminCriticalCard:addChild(criticalWarning)

    local criticalTickY = criticalWarning:getBottom() + 6

    self.guaranteedCritTickBox = ISTickBox:new(12, criticalTickY, 240, 25, nil, self, ISNWODicePanelUI.onGuaranteedCritToggle)
    self.guaranteedCritTickBox.choicesColor = { r = 1, g = 1, b = 1, a = 1 }
    self.guaranteedCritTickBox.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    self.guaranteedCritTickBox.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.guaranteedCritTickBox:initialise()
    self.guaranteedCritTickBox:instantiate()
    self.guaranteedCritTickBox:setFont(UIFont.Medium)
    self.guaranteedCritTickBox:addOption("GUARANTEED CRIT")
    self.guaranteedCritTickBox.tooltip = "Admin debug cheat: forces CRITICAL SUCCESS."
    self.adminCriticalCard:addChild(self.guaranteedCritTickBox)

    self.guaranteedCritFailTickBox = ISTickBox:new(12, self.guaranteedCritTickBox:getBottom() + 2, 280, 25, nil, self,
        ISNWODicePanelUI.onGuaranteedCritFailToggle)
    self.guaranteedCritFailTickBox.choicesColor = { r = 1, g = 1, b = 1, a = 1 }
    self.guaranteedCritFailTickBox.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    self.guaranteedCritFailTickBox.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.guaranteedCritFailTickBox:initialise()
    self.guaranteedCritFailTickBox:instantiate()
    self.guaranteedCritFailTickBox:setFont(UIFont.Medium)
    self.guaranteedCritFailTickBox:addOption("GUARANTEED CRIT FAIL")
    self.guaranteedCritFailTickBox.tooltip = "Admin debug cheat: forces CRITICAL FAIL."
    self.adminCriticalCard:addChild(self.guaranteedCritFailTickBox)

    if self.savedGuaranteedCritFailEnabled then
        self.guaranteedCritFailTickBox.selected[1] = true
        self.guaranteedCritTickBox.selected[1] = false
    elseif self.savedGuaranteedCritEnabled then
        self.guaranteedCritTickBox.selected[1] = true
        self.guaranteedCritFailTickBox.selected[1] = false
    end

    local adminTitle = ISLabel:new(0, 8, 10, "Admin NPC Initiative Roll", 1, 0.85, 0.4, 1, UIFont.Small, false)
    adminTitle:setX((self.adminToolsPanel.width - adminTitle.width) / 2)
    self.adminToolsPanel:addChild(adminTitle)

    local rowY = adminTitle:getBottom() + 24
    local nameX = 8
    local nameWidth = self.adminToolsPanel.width - 260
    self.adminInitiativeNameEntry = ISTextEntryBox:new("", nameX, rowY, nameWidth, 22)
    self.adminInitiativeNameEntry:initialise()
    self.adminInitiativeNameEntry:instantiate()
    if self.adminInitiativeNameEntry.setPlaceholderText then
        self.adminInitiativeNameEntry:setPlaceholderText("NPC Label (e.g., Raider 1)")
    end
    self.adminToolsPanel:addChild(self.adminInitiativeNameEntry)

    local bonusX = self.adminInitiativeNameEntry:getRight() + 8
    self.adminInitiativeValueEntry = ISTextEntryBox:new("0", bonusX, rowY, 52, 22)
    self.adminInitiativeValueEntry:initialise()
    self.adminInitiativeValueEntry:instantiate()
    self.adminToolsPanel:addChild(self.adminInitiativeValueEntry)

    local labelY = rowY - getTextManager():getFontHeight(UIFont.Small) - 2
    local nameLabel = ISLabel:new(nameX, labelY, 10, "NPC Name", 1, 1, 1, 1, UIFont.Small, false)
    nameLabel:setX(self.adminInitiativeNameEntry:getX() + (self.adminInitiativeNameEntry.width - nameLabel.width) / 2)
    self.adminToolsPanel:addChild(nameLabel)

    local bonusLabel = ISLabel:new(bonusX, labelY, 10, "Bonus", 1, 1, 1, 1, UIFont.Small, false)
    bonusLabel:setX(self.adminInitiativeValueEntry:getX() + (self.adminInitiativeValueEntry.width - bonusLabel.width) / 2)
    self.adminToolsPanel:addChild(bonusLabel)

    local addX = self.adminInitiativeValueEntry:getRight() + 8
    local addW = self.adminToolsPanel.width - addX - 8
    self.adminInitiativeAddButton = ISButton:new(addX, rowY, addW, 22, "Roll NPC Initiative", self,
        ISNWODicePanelUI.onAddManualInitiative)
    self.adminInitiativeAddButton:initialise()
    self.adminInitiativeAddButton:instantiate()
    self.adminInitiativeAddButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminInitiativeAddButton.tooltip = "Roll 2d6 + modifier for a custom NPC label."
    self.adminToolsPanel:addChild(self.adminInitiativeAddButton)

    local hpCardY = rowY + 56
    local hpCardX = 8
    local hpCardW = self.adminToolsPanel.width - 16
    local hpCardH = criticalCardY - hpCardY - 8
    if hpCardH < 100 then
        hpCardH = 100
    end

    self.adminNPCHealthCard = ISPanel:new(hpCardX, hpCardY, hpCardW, hpCardH)
    self.adminNPCHealthCard:initialise()
    self.adminNPCHealthCard:instantiate()
    self.adminNPCHealthCard.backgroundColor = { r = 0, g = 0, b = 0, a = 0.25 }
    self.adminNPCHealthCard.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminToolsPanel:addChild(self.adminNPCHealthCard)

    local hpCardTitle = ISLabel:new(0, 6, 10, "NPC HP Tracker", 1, 0.85, 0.4, 1, UIFont.Small, false)
    hpCardTitle:setX((self.adminNPCHealthCard.width - hpCardTitle.width) / 2)
    self.adminNPCHealthCard:addChild(hpCardTitle)

    self.adminHPAddRowButton = ISButton:new(self.adminNPCHealthCard.width - 30, 6, 22, 20, "+", self,
        ISNWODicePanelUI.onAddAdminNPCHealthRow)
    self.adminHPAddRowButton:initialise()
    self.adminHPAddRowButton:instantiate()
    self.adminHPAddRowButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminHPAddRowButton.tooltip = "Add NPC HP row"
    self.adminNPCHealthCard:addChild(self.adminHPAddRowButton)

    self.adminHPResetListButton = ISButton:new(self.adminNPCHealthCard.width - 150, 6, 112, 20, "Reset NPC List", self,
        ISNWODicePanelUI.onResetAdminNPCHealthList)
    self.adminHPResetListButton:initialise()
    self.adminHPResetListButton:instantiate()
    self.adminHPResetListButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.adminHPResetListButton.tooltip = "Clears all NPC HP rows and resets to one entry."
    self.adminNPCHealthCard:addChild(self.adminHPResetListButton)

    self.adminHPRowsStartY = 50
    self.adminHPRows = {}
    self.adminHPNameHeaderLabel = ISLabel:new(8, self.adminHPRowsStartY - 18, 10, "NPC Name", 1, 1, 1, 1, UIFont.Small, false)
    self.adminNPCHealthCard:addChild(self.adminHPNameHeaderLabel)
    self.adminHPValueHeaderLabel = ISLabel:new(8, self.adminHPRowsStartY - 18, 10, "HP", 1, 1, 1, 1, UIFont.Small, false)
    self.adminNPCHealthCard:addChild(self.adminHPValueHeaderLabel)

    self:addAdminNPCHealthRow("", "")

    if self.adminCriticalCard then
        self.adminToolsPanel:removeChild(self.adminCriticalCard)
        self.adminToolsPanel:addChild(self.adminCriticalCard)
    end
end

function ISNWODicePanelUI:createChildren()
    ISCollapsableWindow.createChildren(self)
    self:loadPanelState()
    self.diceTabControls = {}
    self.adminTabControls = {}
    self.adminHPTabControls = {}

    local titleBarHeight = self:titleBarHeight()
    local headerHeight = 40
    local margin = 20
    local boxSpacing = 10

    self.headerLabel = ISLabel:new(self.width / 2, titleBarHeight + 10, headerHeight - 20, "NWO Dice System", 1, 1, 1, 1, UIFont.Large, true)
    self.headerLabel:setX(self.width / 2 - self.headerLabel.width / 2)
    self:addChild(self.headerLabel)

    self.showAdminTopTabs = self:isAdminUser()

    self.diceTabRoot = ISPanel:new(0, 0, self.width, self.height)
    self.diceTabRoot:initialise()
    self.diceTabRoot:instantiate()
    self.diceTabRoot.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    self.diceTabRoot.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    makePanelMousePassthrough(self.diceTabRoot)
    self:addChild(self.diceTabRoot)

    if self.showAdminTopTabs then
        self.adminTabRoot = ISPanel:new(0, 0, self.width, self.height)
        self.adminTabRoot:initialise()
        self.adminTabRoot:instantiate()
        self.adminTabRoot.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
        self.adminTabRoot.borderColor = { r = 0, g = 0, b = 0, a = 0 }
        makePanelMousePassthrough(self.adminTabRoot)
        self:addChild(self.adminTabRoot)

        self.adminHPFeedRoot = ISPanel:new(0, 0, self.width, self.height)
        self.adminHPFeedRoot:initialise()
        self.adminHPFeedRoot:instantiate()
        self.adminHPFeedRoot.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
        self.adminHPFeedRoot.borderColor = { r = 0, g = 0, b = 0, a = 0 }
        makePanelMousePassthrough(self.adminHPFeedRoot)
        self:addChild(self.adminHPFeedRoot)
    end

    local contentStartY = titleBarHeight + headerHeight
    local rightSidebarWidth = 180
    local centerWidth = self.width - rightSidebarWidth - margin * 3
    local centerX = margin
    local boxHeight = 220

    if self.showAdminTopTabs then
        self:createAdminTopTabsAndPanels(titleBarHeight, contentStartY, margin)
    end

    local combatBorderX = centerX
    local combatBorderY = contentStartY
    local combatBorderWidth = centerWidth
    local combatBorderHeight = 220

    self.combatBorder = {
        x = combatBorderX,
        y = combatBorderY,
        width = combatBorderWidth,
        height = combatBorderHeight
    }

    self.combatRollButtons = {}
    local yStart = combatBorderY + 20
    local spacing = 35
    local leftColumnX = combatBorderX + 50
    local rightColumnX = combatBorderX + combatBorderWidth / 2 + 50

    local meleeAttackLabel = ISLabel:new(leftColumnX, yStart, 10, "Melee Attack Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(meleeAttackLabel)
    local meleeAttackButton = ISButton:new(meleeAttackLabel.x - 35, meleeAttackLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    meleeAttackButton:initialise()
    meleeAttackButton:instantiate()
    meleeAttackButton:setImage(getTexture("media/ui/dice.png"))
    meleeAttackButton:forceImageSize(35, 35)
    meleeAttackButton:setBorderRGBA(1, 1, 1, 0)
    meleeAttackButton.tooltip = "Roll: Melee Attack Roll"
    meleeAttackButton.internal = "Melee Attack"
    self:addDiceTabControl(meleeAttackButton)
    table.insert(self.combatRollButtons, { label = meleeAttackLabel, button = meleeAttackButton })

    local rangedAttackLabel = ISLabel:new(rightColumnX, yStart, 10, "Ranged Attack Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(rangedAttackLabel)
    local rangedAttackButton = ISButton:new(rangedAttackLabel.x - 35, rangedAttackLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    rangedAttackButton:initialise()
    rangedAttackButton:instantiate()
    rangedAttackButton:setImage(getTexture("media/ui/dice.png"))
    rangedAttackButton:forceImageSize(35, 35)
    rangedAttackButton:setBorderRGBA(1, 1, 1, 0)
    rangedAttackButton.tooltip = "Roll: Ranged Attack Roll"
    rangedAttackButton.internal = "Ranged Attack"
    self:addDiceTabControl(rangedAttackButton)
    table.insert(self.combatRollButtons, { label = rangedAttackLabel, button = rangedAttackButton })

    local meleeDefenceLabel = ISLabel:new(leftColumnX, yStart + spacing, 10, "Melee Defence Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(meleeDefenceLabel)
    local meleeDefenceButton = ISButton:new(meleeDefenceLabel.x - 35, meleeDefenceLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    meleeDefenceButton:initialise()
    meleeDefenceButton:instantiate()
    meleeDefenceButton:setImage(getTexture("media/ui/dice.png"))
    meleeDefenceButton:forceImageSize(35, 35)
    meleeDefenceButton:setBorderRGBA(1, 1, 1, 0)
    meleeDefenceButton.tooltip = "Roll: Melee Defence Roll"
    meleeDefenceButton.internal = "Melee Defence"
    self:addDiceTabControl(meleeDefenceButton)
    table.insert(self.combatRollButtons, { label = meleeDefenceLabel, button = meleeDefenceButton })

    local rangedDefenseLabel = ISLabel:new(rightColumnX, yStart + spacing, 10, "Ranged Defence Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(rangedDefenseLabel)
    local rangedDefenseButton = ISButton:new(rangedDefenseLabel.x - 35, rangedDefenseLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    rangedDefenseButton:initialise()
    rangedDefenseButton:instantiate()
    rangedDefenseButton:setImage(getTexture("media/ui/dice.png"))
    rangedDefenseButton:forceImageSize(35, 35)
    rangedDefenseButton:setBorderRGBA(1, 1, 1, 0)
    rangedDefenseButton.tooltip = "Roll: Ranged Defence Roll"
    rangedDefenseButton.internal = "Ranged Defence"
    self:addDiceTabControl(rangedDefenseButton)
    table.insert(self.combatRollButtons, { label = rangedDefenseLabel, button = rangedDefenseButton })

    local throwableLabel = ISLabel:new(leftColumnX, yStart + spacing * 2, 10, "Throwable Attack", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(throwableLabel)
    self.throwableButton = ISButton:new(throwableLabel.x - 35, throwableLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    self.throwableButton:initialise()
    self.throwableButton:instantiate()
    self.throwableButton:setImage(getTexture("media/ui/dice.png"))
    self.throwableButton:forceImageSize(35, 35)
    self.throwableButton:setBorderRGBA(1, 1, 1, 0)
    self.throwableButton.tooltip = "Roll: Throwable Attack"
    self.throwableButton.internal = "Throwable Attack"
    self:addDiceTabControl(self.throwableButton)

    local tickboxY = yStart + spacing * 4 + 5
    local tickboxSpacing = 120

    self.coverTickBox = ISTickBox:new(combatBorderX + 17, tickboxY, 200, 25, nil, self, ISNWODicePanelUI.onCoverToggle)
    self.coverTickBox.choicesColor = { r = 1, g = 1, b = 1, a = 1 }
    self.coverTickBox.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    self.coverTickBox.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.coverTickBox:initialise()
    self.coverTickBox:instantiate()
    self.coverTickBox:setFont(UIFont.Large)
    self.coverTickBox:addOption("Cover")
    self.coverTickBox.tooltip = "+6 Ranged Defense"
    self:addDiceTabControl(self.coverTickBox)

    self.help1TickBox = ISTickBox:new(combatBorderX + 17 + tickboxSpacing, tickboxY, 200, 25, nil, self, ISNWODicePanelUI.onHelp1Toggle)
    self.help1TickBox.choicesColor = { r = 1, g = 1, b = 1, a = 1 }
    self.help1TickBox.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    self.help1TickBox.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.help1TickBox:initialise()
    self.help1TickBox:instantiate()
    self.help1TickBox:setFont(UIFont.Large)
    self.help1TickBox:addOption("Help x1")
    self.help1TickBox.tooltip = "+3 to all rolls"
    self:addDiceTabControl(self.help1TickBox)

    self.help2TickBox = ISTickBox:new(combatBorderX + 17 + tickboxSpacing * 2, tickboxY, 200, 25, nil, self, ISNWODicePanelUI.onHelp2Toggle)
    self.help2TickBox.choicesColor = { r = 1, g = 1, b = 1, a = 1 }
    self.help2TickBox.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    self.help2TickBox.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.help2TickBox:initialise()
    self.help2TickBox:instantiate()
    self.help2TickBox:setFont(UIFont.Large)
    self.help2TickBox:addOption("Help x2")
    self.help2TickBox.tooltip = "+6 to all rolls"
    self:addDiceTabControl(self.help2TickBox)

    local utilityBorderX = centerX
    local utilityBorderY = combatBorderY + combatBorderHeight + boxSpacing
    local utilityBorderWidth = centerWidth
    local utilityBorderHeight = 135

    self.utilityBorder = {
        x = utilityBorderX,
        y = utilityBorderY,
        width = utilityBorderWidth,
        height = utilityBorderHeight
    }

    local uYStart = utilityBorderY + 20
    local uSpacing = 35
    local leftColumnX = utilityBorderX + 50
    local rightColumnX = utilityBorderX + utilityBorderWidth / 2 + 50

    local hidingLabel = ISLabel:new(leftColumnX, uYStart, 10, "Hiding Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(hidingLabel)

    local hidingButton = ISButton:new(hidingLabel.x - 35, hidingLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    hidingButton:initialise()
    hidingButton:instantiate()
    hidingButton:setImage(getTexture("media/ui/dice.png"))
    hidingButton:forceImageSize(35, 35)
    hidingButton:setBorderRGBA(1, 1, 1, 0)
    hidingButton.tooltip = "Roll: Hiding Roll"
    hidingButton.internal = "Hiding"
    self:addDiceTabControl(hidingButton)

    local nimbleLabel = ISLabel:new(rightColumnX, uYStart, 10, "Nimble Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(nimbleLabel)

    local nimbleButton = ISButton:new(nimbleLabel.x - 35, nimbleLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    nimbleButton:initialise()
    nimbleButton:instantiate()
    nimbleButton:setImage(getTexture("media/ui/dice.png"))
    nimbleButton:forceImageSize(35, 35)
    nimbleButton:setBorderRGBA(1, 1, 1, 0)
    nimbleButton.tooltip = "Roll: Nimble Roll"
    nimbleButton.internal = "Nimble"
    self:addDiceTabControl(nimbleButton)

    local perceptionLabel = ISLabel:new(leftColumnX, uYStart + uSpacing, 10, "Perception Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(perceptionLabel)

    local perceptionButton = ISButton:new(perceptionLabel.x - 35, perceptionLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    perceptionButton:initialise()
    perceptionButton:instantiate()
    perceptionButton:setImage(getTexture("media/ui/dice.png"))
    perceptionButton:forceImageSize(35, 35)
    perceptionButton:setBorderRGBA(1, 1, 1, 0)
    perceptionButton.tooltip = "Roll: Perception Roll"
    perceptionButton.internal = "Perception"
    self:addDiceTabControl(perceptionButton)

    local strengthLabel = ISLabel:new(rightColumnX, uYStart + uSpacing, 10, "Strength Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(strengthLabel)

    local strengthButton = ISButton:new(strengthLabel.x - 35, strengthLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    strengthButton:initialise()
    strengthButton:instantiate()
    strengthButton:setImage(getTexture("media/ui/dice.png"))
    strengthButton:forceImageSize(35, 35)
    strengthButton:setBorderRGBA(1, 1, 1, 0)
    strengthButton.tooltip = "Roll: Strength Roll"
    strengthButton.internal = "Strength"
    self:addDiceTabControl(strengthButton)

    local skillLabelY = uYStart + uSpacing * 2
    local skillLabel = ISLabel:new(leftColumnX, skillLabelY, 10, "Skill Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(skillLabel)

    self.skillComboBox = ISComboBox:new(skillLabel:getRight() + 10, skillLabelY - 5, 110, 25)
    self.skillComboBox:initialise()
    self.skillComboBox:instantiate()
    self.skillComboBox.font = UIFont.NewMedium
    self.skillComboBox.borderColor = { r = 1, g = 1, b = 1, a = 1 };
    for i = 0, Perks.getMaxIndex() - 1 do
        local perk = PerkFactory.getPerk(Perks.fromIndex(i))
        local perkName = perk:getName()
        local perkParent = perk:getParent():getName()
        if perkParent == "Crafting" or perkParent == "Survivalist" or perkParent == "Passive" then
            self.skillComboBox:addOptionWithData(perkName, perkName)
        end
    end
    self.skillComboBox:addOptionWithData("Reloading", "Reloading")
    self.skillComboBox:addOptionWithData("Nimble", "Nimble")
    self.skillComboBox:addOptionWithData("Strength", "Strength")
    self.skillComboBox:addOptionWithData("Fitness", "Fitness")
    self.skillComboBox:addOptionWithData("Reloading", "Reloading")
    self:addDiceTabControl(self.skillComboBox)

    self.skillRollButton = ISButton:new(skillLabel.x - 35, skillLabelY - 10, 35, 35, "", self,
        ISNWODicePanelUI.onRoll)
    self.skillRollButton:initialise()
    self.skillRollButton:instantiate()
    self.skillRollButton:setImage(getTexture("media/ui/dice.png"))
    self.skillRollButton:forceImageSize(35, 35)
    self.skillRollButton:setBorderRGBA(0, 0, 0, 0)
    self.skillRollButton.tooltip = "Roll selected skill"
    self.skillRollButton.internal = "Skill"
    self:addDiceTabControl(self.skillRollButton)

    local fitnessLabel = ISLabel:new(rightColumnX, skillLabelY, 10, "Fitness Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(fitnessLabel)

    local fitnessButton = ISButton:new(fitnessLabel.x - 35, fitnessLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    fitnessButton:initialise()
    fitnessButton:instantiate()
    fitnessButton:setImage(getTexture("media/ui/dice.png"))
    fitnessButton:forceImageSize(35, 35)
    fitnessButton:setBorderRGBA(1, 1, 1, 0)
    fitnessButton.tooltip = "Roll: Fitness Roll"
    fitnessButton.internal = "Fitness"
    self:addDiceTabControl(fitnessButton)

    local disBorderX = centerX
    local disBorderY = utilityBorderY + utilityBorderHeight + boxSpacing
    local disBorderWidth = centerWidth
    local disBorderHeight = 100

    self.disBorder = {
        x = disBorderX,
        y = disBorderY,
        width = disBorderWidth,
        height = disBorderHeight
    }

    local iconSize = 30
    local labelSpacing = 4
    local itemSpacing = 8
    local itemWidth = iconSize + labelSpacing + 65
    local totalWidth = (itemWidth * 4) + (itemSpacing * 3)
    local disStartX = disBorderX + (disBorderWidth - totalWidth) / 2 + 10
    local disY = disBorderY + (disBorderHeight - iconSize) / 2

    local normalDISX = disStartX
    self.normalDISButton = ISButton:new(normalDISX, disY, iconSize, iconSize, "", self, ISNWODicePanelUI.onRoll)
    self.normalDISButton:initialise()
    self.normalDISButton:instantiate()
    self.normalDISButton:setImage(getTexture("media/ui/skull.png"))
    self.normalDISButton:forceImageSize(iconSize, iconSize)
    self.normalDISButton:setBorderRGBA(0.5, 0.5, 0.5, 0.8)
    self.normalDISButton.internal = "Normal DIS"
    self.normalDISButton.tooltip = "Normal Risk DIS Roll"
    self:addDiceTabControl(self.normalDISButton)

    local normalDISLabel = ISLabel:new(normalDISX + iconSize + labelSpacing, disY + 7, 10, "Normal DIS", 1, 1, 1, 1, UIFont.Small, true)
    self:addDiceTabControl(normalDISLabel)

    local mediumDISX = normalDISX + itemWidth + itemSpacing
    self.mediumDISButton = ISButton:new(mediumDISX, disY, iconSize, iconSize, "", self, ISNWODicePanelUI.onRoll)
    self.mediumDISButton:initialise()
    self.mediumDISButton:instantiate()
    self.mediumDISButton:setImage(getTexture("media/ui/skull.png"))
    self.mediumDISButton:forceImageSize(iconSize, iconSize)
    self.mediumDISButton:setBorderRGBA(0.5, 0.5, 0.5, 0.8)
    self.mediumDISButton.internal = "Medium DIS"
    self.mediumDISButton.tooltip = "Medium Risk DIS Roll"
    self:addDiceTabControl(self.mediumDISButton)

    local mediumDISLabel = ISLabel:new(mediumDISX + iconSize + labelSpacing, disY + 8, 10, "Medium DIS", 1, 1, 1, 1, UIFont.Small, true)
    self:addDiceTabControl(mediumDISLabel)

    local deathZoneDISX = mediumDISX + itemWidth + itemSpacing
    self.deathZoneDISButton = ISButton:new(deathZoneDISX, disY, iconSize, iconSize, "", self, ISNWODicePanelUI.onRoll)
    self.deathZoneDISButton:initialise()
    self.deathZoneDISButton:instantiate()
    self.deathZoneDISButton:setImage(getTexture("media/ui/skull.png"))
    self.deathZoneDISButton:forceImageSize(iconSize, iconSize)
    self.deathZoneDISButton:setBorderRGBA(0.5, 0.5, 0.5, 0.8)
    self.deathZoneDISButton.internal = "Death Zone DIS"
    self.deathZoneDISButton.tooltip = "Death Zone DIS Roll"
    self:addDiceTabControl(self.deathZoneDISButton)

    local deathZoneDISLabel = ISLabel:new(deathZoneDISX + iconSize + labelSpacing, disY + 8, 10, "Death Zone", 1, 1, 1, 1, UIFont.Small, true)
    self:addDiceTabControl(deathZoneDISLabel)

    local injuryDISX = deathZoneDISX + itemWidth + itemSpacing
    self.injuryDiceButton = ISButton:new(injuryDISX, disY, iconSize, iconSize, "", self, ISNWODicePanelUI.onRoll)
    self.injuryDiceButton:initialise()
    self.injuryDiceButton:instantiate()
    self.injuryDiceButton:setImage(getTexture("media/ui/bone.png"))
    self.injuryDiceButton:forceImageSize(iconSize, iconSize)
    self.injuryDiceButton:setBorderRGBA(0.5, 0.5, 0.5, 0.8)
    self.injuryDiceButton.internal = "Injury"
    self.injuryDiceButton.tooltip = "Injury Dice"
    self:addDiceTabControl(self.injuryDiceButton)

    local injuryLabel = ISLabel:new(injuryDISX + iconSize + labelSpacing, disY + 8, 10, "Injury Roll", 1, 1, 1, 1, UIFont.Small, true)
    self:addDiceTabControl(injuryLabel)


    local resolveBorderX = centerX
    local resolveBorderY = disBorderY + disBorderHeight + boxSpacing
    local resolveBorderWidth = centerWidth
    local resolveBorderHeight = 60

    self.resolveBorder = {
        x = resolveBorderX,
        y = resolveBorderY,
        width = resolveBorderWidth,
        height = resolveBorderHeight
    }

    local btnY = resolveBorderY + 25

    local robustnessLabel = ISLabel:new(resolveBorderX + 60, btnY, 10, "Robustness Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(robustnessLabel)

    self.robustnessBtn = ISButton:new(robustnessLabel.x - 35, btnY - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    self.robustnessBtn:initialise()
    self.robustnessBtn:instantiate()
    self.robustnessBtn:setImage(getTexture("media/ui/dice.png"))
    self.robustnessBtn:forceImageSize(35, 35)
    self.robustnessBtn:setBorderRGBA(0, 0, 0, 0)
    self.robustnessBtn.internal = "Robustness"
    self.robustnessBtn.tooltip = "Roll: Robustness"
    self:addDiceTabControl(self.robustnessBtn)

    local resolveLabelX = resolveBorderX + resolveBorderWidth / 2 + 10
    local resolveLabel = ISLabel:new(resolveLabelX + 40, btnY, 10, "Resolve Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(resolveLabel)

    self.resolveBtn = ISButton:new(resolveLabel.x - 35, btnY - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    self.resolveBtn:initialise()
    self.resolveBtn:instantiate()
    self.resolveBtn:setImage(getTexture("media/ui/dice.png"))
    self.resolveBtn:forceImageSize(35, 35)
    self.resolveBtn:setBorderRGBA(0, 0, 0, 0)
    self.resolveBtn.internal = "Resolve"
    self.resolveBtn.tooltip = "Roll: Resolve"
    self:addDiceTabControl(self.resolveBtn)

    local rightSectionX = centerX + centerWidth + margin
    local rightSectionY = contentStartY
    local rightSectionWidth = rightSidebarWidth
    local rightSectionHeight = self.height - contentStartY - 120

    self.rightSection = {
        x = rightSectionX,
        y = rightSectionY,
        width = rightSectionWidth,
        height = rightSectionHeight
    }

    local comboMargin = 5
    local comboWidth = rightSectionWidth - 2 * comboMargin
    local comboHeight = 25
    
    local armourHeaderLabel = ISLabel:new(self.rightSection.x + self.rightSection.width / 2, self.rightSection.y + 5, 20, "Armour Tracker", 1, 1, 1, 1, UIFont.Small, true)
    armourHeaderLabel:setX(self.rightSection.x + self.rightSection.width / 2 - armourHeaderLabel.width / 2)
    self:addDiceTabControl(armourHeaderLabel)
    
    self.armourComboBox = ISComboBox:new(self.rightSection.x + comboMargin, armourHeaderLabel:getBottom() + 5, comboWidth,
        comboHeight, self, ISNWODicePanelUI.OnUpdateArmour)
    self.armourComboBox:initialise()
    self.armourComboBox:instantiate()
    self.armourComboBox.font = UIFont.NewMedium
    self.armourComboBox.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.armourComboBox:addOption("No Armour")
    self.armourComboBox:addOption("Light Armour")
    self.armourComboBox:addOption("Medium Armour")
    self.armourComboBox:addOption("Heavy Armour")
    local armourType = self.savedArmourType
    if not armourType then
        if self.armourPoints >= 5 then
            armourType = "Heavy Armour"
        elseif self.armourPoints >= 3 then
            armourType = "Medium Armour"
        elseif self.armourPoints >= 1 then
            armourType = "Light Armour"
        else
            armourType = "No Armour"
        end
    end
    local armourOptionIndex = {
        ["No Armour"] = 1,
        ["Light Armour"] = 2,
        ["Medium Armour"] = 3,
        ["Heavy Armour"] = 4
    }
    self.armourComboBox.selected = armourOptionIndex[armourType] or 1
    self:addDiceTabControl(self.armourComboBox)

    self.armourPoints = clamp(self.armourPoints or 0, 0, 8)
    local armourButtonWidth = 30
    local armourButtonHeight = 30
    local armourHorizontalSpacing = 2
    local armourVerticalSpacing = 5

    local buttonsAreaTop = self.armourComboBox:getBottom() + 10
    local buttonsPerRow = 4
    local totalRowWidth = (armourButtonWidth * buttonsPerRow) + (armourHorizontalSpacing * (buttonsPerRow - 1))
    local startX = self.rightSection.x + (self.rightSection.width - totalRowWidth) / 2

    self.armourButtons = {}

    for i = 1, 8 do
        local row = math.floor((i - 1) / buttonsPerRow)
        local col = (i - 1) % buttonsPerRow
        local xPos = startX + (col * (armourButtonWidth + armourHorizontalSpacing))
        local yPos = buttonsAreaTop + (row * (armourButtonHeight + armourVerticalSpacing))
        
        local btn = ISButton:new(xPos, yPos, armourButtonWidth, armourButtonHeight, "", self, self.onArmourButtonClick)
        btn:initialise()
        btn:instantiate()
        btn.internal = tostring(i)
        if i <= self.armourPoints then
            btn.toggled = true
            btn:setImage(getTexture("media/ui/armourfull.png"))
        else
            btn.toggled = false
            btn:setImage(getTexture("media/ui/healthempty.png"))
        end
        btn:forceImageSize(25, 25)
        btn:setBorderRGBA(1, 1, 1, 0)
        btn.tooltip = "Armour Point " .. i
        self:addDiceTabControl(btn)
        table.insert(self.armourButtons, btn)
    end

    local armourSectionHeight = buttonsAreaTop + (2 * (armourButtonHeight + armourVerticalSpacing)) - self.rightSection.y + 5
    self.rightSectionDividerY = self.rightSection.y + armourSectionHeight

    local healthHeaderLabel = ISLabel:new(self.rightSection.x + self.rightSection.width / 2, self.rightSectionDividerY + 5, 20, "Health Tracker", 1, 1, 1, 1, UIFont.Small, true)
    healthHeaderLabel:setX(self.rightSection.x + self.rightSection.width / 2 - healthHeaderLabel.width / 2)
    self:addDiceTabControl(healthHeaderLabel)

    self.healthPoints = clamp(self.healthPoints or self:getDefaultHealthPoints(), 0, 6)

    local healthButtonWidth = 30
    local healthButtonHeight = 30
    local healthHorizontalSpacing = 2
    local healthVerticalSpacing = 5

    local healthAreaTop = healthHeaderLabel:getBottom() + 10
    local healthButtonsPerRow = 3
    local totalHealthRowWidth = (healthButtonWidth * healthButtonsPerRow) + (healthHorizontalSpacing * (healthButtonsPerRow - 1))
    local healthStartX = self.rightSection.x + (self.rightSection.width - totalHealthRowWidth) / 2

    self.healthButtons = {}

    for i = 1, 6 do
        local row = math.floor((i - 1) / healthButtonsPerRow)
        local col = (i - 1) % healthButtonsPerRow
        local xPos = healthStartX + (col * (healthButtonWidth + healthHorizontalSpacing))
        local yPos = healthAreaTop + (row * (healthButtonHeight + healthVerticalSpacing))
        
        local healthBtn = ISButton:new(xPos, yPos, healthButtonWidth, healthButtonHeight, "", self,
            self.onHealthButtonClick)
        healthBtn:initialise()
        healthBtn:instantiate()
        healthBtn.internal = tostring(i)
        if i <= self.healthPoints then
            healthBtn.toggled = true
            healthBtn:setImage(getTexture("media/ui/healthfull.png"))
        else
            healthBtn.toggled = false
            healthBtn:setImage(getTexture("media/ui/healthempty.png"))
        end
        healthBtn:forceImageSize(25, 25)
        healthBtn:setBorderRGBA(1, 1, 1, 0)
        healthBtn.tooltip = "Health " .. i
        self:addDiceTabControl(healthBtn)
        table.insert(self.healthButtons, healthBtn)
    end

    local healthComboY = healthAreaTop + (2 * (healthButtonHeight + healthVerticalSpacing)) + 5

    self.healthStatusComboBox = ISComboBox:new(self.rightSection.x + comboMargin, healthComboY, comboWidth, comboHeight)
    self.healthStatusComboBox:initialise()
    self.healthStatusComboBox:instantiate()
    self.healthStatusComboBox.font = UIFont.NewMedium
    self.healthStatusComboBox.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.healthStatusComboBox:addOption("Healthy")
    self.healthStatusComboBox:addOption("Lightly Injured")
    self.healthStatusComboBox:addOption("Injured")
    self.healthStatusComboBox:addOption("Heavily Injured")
    self.healthStatusComboBox.selected = 1
    self:addDiceTabControl(self.healthStatusComboBox)
    
    local healthSectionHeight = healthComboY + comboHeight - self.rightSectionDividerY + 10
    self.rightSection.height = armourSectionHeight + healthSectionHeight

    local initiativeX = self.rightSection.x
    local initiativeY = self.rightSection.y + self.rightSection.height + 10
    local initiativeWidth = rightSectionWidth
    local initiativeHeight = 250

    self.initiativeBorder = {
        x = initiativeX,
        y = initiativeY,
        width = initiativeWidth,
        height = initiativeHeight
    }

    local initiativeHeaderLabel = ISLabel:new(initiativeX + initiativeWidth / 2, initiativeY + 5, 20, "Initiative Tracker", 1, 1, 1, 1, UIFont.Medium, true)
    initiativeHeaderLabel:setX(initiativeX + initiativeWidth / 2 - initiativeHeaderLabel.width / 2)
    self:addDiceTabControl(initiativeHeaderLabel)

    self.initiativeButton = ISButton:new(initiativeX + 10, initiativeHeaderLabel:getBottom() + 5, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    self.initiativeButton:initialise()
    self.initiativeButton:instantiate()
    self.initiativeButton:setImage(getTexture("media/ui/dice.png"))
    self.initiativeButton:forceImageSize(35, 35)
    self.initiativeButton:setBorderRGBA(0, 0, 0, 0)
    self.initiativeButton.tooltip = "Roll Initiative"
    self.initiativeButton.internal = "Initiative"
    self:addDiceTabControl(self.initiativeButton)

    local initiativeRollLabel = ISLabel:new(self.initiativeButton:getRight() + 5, self.initiativeButton.y + 7, 10, "Initiative Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addDiceTabControl(initiativeRollLabel)

    self.initiativeTrackerTopY = self.initiativeButton:getBottom() + 10

    self.initiativeTracker = self.initiativeTracker or {}

    self:createInitiativeTrackerPanel()
    self:updateInitiativeTracker()

    local toggleButtonsY = resolveBorderY + resolveBorderHeight + 10
    local toggleSectionX = centerX
    local toggleSectionWidth = centerWidth
    local toggleSpacing = 5
    local totalSpacing = 2 * toggleSpacing
    local toggleButtonWidth = (toggleSectionWidth - totalSpacing) / 3
    local toggleButtonHeight = 50

    self.actionToggleButton = ISButton:new(toggleSectionX, toggleButtonsY, toggleButtonWidth, toggleButtonHeight,
        "Action Toggle", self, ISNWODicePanelUI.onToggleButton)
    self.actionToggleButton:initialise()
    self.actionToggleButton:instantiate()
    self.actionToggleButton.backgroundColor = { r = 0.6, g = 0, b = 0, a = 1 }
    self.actionToggleButton.backgroundColorMouseOver = { r = 0.3, g = 0, b = 0, a = 1 }
    self.actionToggleButton.textColor = { r = 1, g = 1, b = 1, a = 1 }
    self.actionToggleButton.font = UIFont.NewMedium
    self.actionToggleButton.isToggledOn = false
    self.actionToggleButton.internal = "Action"
    self.actionToggleButton.tooltip =
    "Flat -3 modifier to movement range, applies armour penalty to movement, and -2 to ranged rolls. If toggled with engaged, you can't shoot with a long firearm."
    self:addDiceTabControl(self.actionToggleButton)

    self.engagedToggleButton = ISButton:new(toggleSectionX + toggleButtonWidth + toggleSpacing, toggleButtonsY,
        toggleButtonWidth, toggleButtonHeight, "Engaged Toggle", self, ISNWODicePanelUI.onToggleButton)
    self.engagedToggleButton:initialise()
    self.engagedToggleButton:instantiate()
    self.engagedToggleButton.backgroundColor = { r = 0.6, g = 0, b = 0, a = 1 }
    self.engagedToggleButton.backgroundColorMouseOver = { r = 0.3, g = 0, b = 0, a = 1 }
    self.engagedToggleButton.textColor = { r = 1, g = 1, b = 1, a = 1 }
    self.engagedToggleButton.font = UIFont.NewMedium
    self.engagedToggleButton.isToggledOn = false
    self.engagedToggleButton.internal = "Engaged"
    self.engagedToggleButton.tooltip =
    "If triggered with action, can't shoot a long firearm. If triggered with movement, triggers a melee attack opportunity."
    self:addDiceTabControl(self.engagedToggleButton)

    self.movementToggleButton = ISButton:new(toggleSectionX + 2 * (toggleButtonWidth + toggleSpacing), toggleButtonsY,
        toggleButtonWidth, toggleButtonHeight, "Movement Toggle", self, ISNWODicePanelUI.onToggleButton)
    self.movementToggleButton:initialise()
    self.movementToggleButton:instantiate()
    self.movementToggleButton.backgroundColor = { r = 0.6, g = 0, b = 0, a = 1 }
    self.movementToggleButton.backgroundColorMouseOver = { r = 0.3, g = 0, b = 0, a = 1 }
    self.movementToggleButton.textColor = { r = 1, g = 1, b = 1, a = 1 }
    self.movementToggleButton.font = UIFont.NewMedium
    self.movementToggleButton.isToggledOn = false
    self.movementToggleButton.internal = "Movement"
    self.movementToggleButton.tooltip =
    "Shows your movement range. Range is affected by action toggle, giving a flat -3 tiles, in addition to armour penalty."
    self:addDiceTabControl(self.movementToggleButton)

    local endTurnButtonWidth = 150
    local endTurnButtonHeight = 40
    local endTurnX = (self.width - endTurnButtonWidth) / 2
    local endTurnY = toggleButtonsY + toggleButtonHeight + 10
    self.endTurnButton = ISButton:new(endTurnX, endTurnY, endTurnButtonWidth, endTurnButtonHeight, "End Turn", self,
        ISNWODicePanelUI.OnEndTurn)
    self.endTurnButton:initialise()
    self.endTurnButton:instantiate()
    self.endTurnButton.backgroundColor = { r = 0.6, g = 0, b = 0, a = 1 }
    self.endTurnButton.backgroundColorMouseOver = { r = 0.3, g = 0, b = 0, a = 1 }
    self.endTurnButton.textColor = { r = 1, g = 1, b = 1, a = 1 }
    self.endTurnButton.font = UIFont.NewLarge
    self:addDiceTabControl(self.endTurnButton)

    local f = 0.8
    local closeWidth = 70 * f
    local resetWidth = 90 * f
    local closeX = self.width - closeWidth - 10
    local resetX = closeX - resetWidth - 8

    self.resetUIButton = ISButton:new(resetX, endTurnY, resetWidth, 30, "Reset UI", self,
        ISNWODicePanelUI.onResetUIButtonClicked)
    self.resetUIButton.anchorTop = false
    self.resetUIButton.anchorBottom = true
    self.resetUIButton:initialise()
    self.resetUIButton:instantiate()
    self.resetUIButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.resetUIButton.tooltip = "Reset HP, Armour, Initiative, and panel toggles."
    self:addChild(self.resetUIButton)

    self.closeButton = ISButton:new(closeX, endTurnY, closeWidth, 30, "Close", self,
        ISNWODicePanelUI.close)
    self.closeButton.anchorTop = false
    self.closeButton.anchorBottom = true
    self.closeButton:initialise()
    self.closeButton:instantiate()
    self.closeButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self:addChild(self.closeButton)

    if self.showAdminTopTabs then
        self:setTopTab("dice")
    end

    self:syncHealthPointsForAdmins()
end

function ISNWODicePanelUI:update()
    if self.showAdminTopTabs then
        self:applyTopTabVisibility()
    end
    self:updateCooldowns()
    self:refreshMovementHighlightOnLoadoutChange()
end

function ISNWODicePanelUI:prerender()
    ISCollapsableWindow.prerender(self)
    
    if self.headerLabel then
        self.headerLabel:setX(self.width / 2 - self.headerLabel.width / 2)
    end
end

function ISNWODicePanelUI:render()
    local showDiceLayout = (not self.showAdminTopTabs) or (self.activeTopTab == "dice")

    if showDiceLayout and self.initiativeBorder then
        local b = self.initiativeBorder
        self:drawRectBorder(b.x, b.y, b.width, b.height, 1, 1, 1, 1)
    end

    if showDiceLayout and self.combatBorder then
        local b = self.combatBorder
        self:drawRectBorder(b.x, b.y, b.width, b.height, 1, 1, 1, 1)
    end

    if showDiceLayout and self.utilityBorder then
        local b = self.utilityBorder
        self:drawRectBorder(b.x, b.y, b.width, b.height, 1, 1, 1, 1)
    end

    if showDiceLayout and self.disBorder then
        local b = self.disBorder
        self:drawRectBorder(b.x, b.y, b.width, b.height, 1, 1, 1, 1)
    end

    if showDiceLayout and self.resolveBorder then
        local b = self.resolveBorder
        self:drawRectBorder(b.x, b.y, b.width, b.height, 1, 1, 1, 1)
    end

    if showDiceLayout and self.rightSection then
        local b = self.rightSection
        self:drawRectBorder(b.x, b.y, b.width, b.height, 1, 1, 1, 1)
        self:drawRect(self.rightSection.x, self.rightSectionDividerY, self.rightSection.width, 1, 1, 1, 1, 1)
    end

    ISCollapsableWindow.render(self)
end

function ISNWODicePanelUI:onConfirmReset(button)
    if button.internal == "YES" then
        self:resetPanelToDefaults()
    end
end

function ISNWODicePanelUI:onResetUIButtonClicked()
    local text = "Are you sure? This will reset the Dice UI and clear the Initiative Tracker."
    local modal = ISModalDialog:new(0, 0, 420, 160, text, true, self, ISNWODicePanelUI.onConfirmReset)
    modal:initialise()
    modal:addToUIManager()
end

function ISNWODicePanelUI:close()
    self:savePanelState()

    if self.marker then
        self.marker:remove()
        self.marker = nil
    end

    ISNWODicePanelUI.instance = nil
    self:setVisible(false)
    self:removeFromUIManager()
end

function ISNWODicePanelUI:new(x, y, character)
    local width = 750
    local height = 730
    local o = ISCollapsableWindow.new(self, x, y, width, height);
    o.playerNum = character:getPlayerNum()
    if y == 0 then
        o.y = getPlayerScreenTop(o.playerNum) + (getPlayerScreenHeight(o.playerNum) - height) / 2
        o:setY(o.y)
    end

    if x == 0 then
        local screenWidth = getPlayerScreenWidth(o.playerNum)
        width = o:getWidth()
        local offset = 100
        o.x = getPlayerScreenLeft(o.playerNum) + screenWidth - width - offset
    end

    o.width = width;
    o.height = height;
    o.character = character;
    o.moveWithMouse = true;
    o.anchorLeft = true;
    o.anchorRight = true;
    o.anchorTop = true;
    o.anchorBottom = true;
    o.backgroundColor = { r = 0, g = 0, b = 0, a = 0.9 };
    o.lastHighlightUpdate = 0
    o.lastHighlightPosition = { x = 0, y = 0, z = 0 }
    o.isCanShootLongFirearm = true
    o.resizable = false
    o.activeTopTab = "dice"
    o.diceTabControls = {}
    o.adminTabControls = {}
    o.adminHPTabControls = {}
    o.savedGuaranteedCritEnabled = false
    o.savedGuaranteedCritFailEnabled = false
    o.lastTrackedPrimaryWeaponType = nil
    o.lastTrackedArmourType = nil
    ISNWODicePanelUI.instance = o;
    return o;
end
