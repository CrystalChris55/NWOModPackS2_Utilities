ISNWODicePanelUI = ISCollapsableWindow:derive("ISNWODicePanelUI");
local NWODiceRollUtils = require("NWODice_RollUtils")
local NWODiceMaps = require("NWODice_Maps")
local NWODiceUtils = require("NWODice_Utils")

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

    if btn.isToggledOn then
        btn.backgroundColor = { r = 0.6, g = 0, b = 0, a = 1 }
        btn.backgroundColorMouseOver = { r = 0.3, g = 0, b = 0, a = 1 }
        btn.textColor = { r = 1, g = 1, b = 1, a = 1 }
        btn.isToggledOn = false
    else
        btn.backgroundColor = { r = 0, g = 0.6, b = 0, a = 1 }
        btn.backgroundColorMouseOver = { r = 0, g = 0.3, b = 0, a = 1 }
        btn.textColor = { r = 0.1, g = 0.1, b = 0.1, a = 1 }
        btn.isToggledOn = true
    end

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
                NWODiceUtils.sendMessage(self.character, username .. " will trigger a melee opportunity attack!")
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
        toggleBtn.backgroundColor = { r = 0.6, g = 0, b = 0, a = 1 }
        toggleBtn.backgroundColorMouseOver = { r = 0.3, g = 0, b = 0, a = 1 }
        toggleBtn.textColor = { r = 1, g = 1, b = 1, a = 1 }
        toggleBtn.isToggledOn = false
    end

    local username = self.character:getDescriptor():getForename()
    NWODiceUtils.sendMessage(self.character, username .. " ended their turn!")
end

function ISNWODicePanelUI:createInitiativeTrackerPanel()
    local trackerX = self.initiativeBorder.x
    local trackerY = self.initiativeButton:getBottom() + 10
    local trackerWidth = self.initiativeBorder.width
    local trackerHeight = self.initiativeBorder.y + self.initiativeBorder.height - trackerY

    self.initiativeTrackerPanel = ISScrollingListBox:new(trackerX, trackerY, trackerWidth, trackerHeight)
    self.initiativeTrackerPanel:initialise()
    self.initiativeTrackerPanel:instantiate()
    self.initiativeTrackerPanel.itemheight = 20
    self.initiativeTrackerPanel.font = UIFont.Small
    self.initiativeTrackerPanel.drawBorder = true
    self:addChild(self.initiativeTrackerPanel)
end



function ISNWODicePanelUI:updateInitiativeTracker()
    local tracker = {}
    for i, entry in ipairs(self.initiativeTracker) do
        table.insert(tracker, entry)
    end

    table.sort(tracker, function(a, b)
        return a.initiative > b.initiative
    end)

    self.initiativeTrackerSorted = tracker
    self:drawInitiativeTracker()
end


function ISNWODicePanelUI:drawInitiativeTracker()
    if not self.initiativeTrackerSorted or not self.initiativeTrackerPanel then return end

    self.initiativeTrackerPanel:clear()

    for i, entry in ipairs(self.initiativeTrackerSorted) do
        local text = string.format("%d - %s: %d", i, entry.name, entry.initiative)
        self.initiativeTrackerPanel:addItem(text, entry)
    end
end

function ISNWODicePanelUI:createChildren()
    ISCollapsableWindow.createChildren(self)

    local titleBarHeight = self:titleBarHeight()
    local headerHeight = 40
    local margin = 20
    local boxSpacing = 10
    
    self.headerLabel = ISLabel:new(self.width / 2, titleBarHeight + 10, headerHeight - 20, "NWO Dice System", 1, 1, 1, 1, UIFont.Large, true)
    self.headerLabel:setX(self.width / 2 - self.headerLabel.width / 2)
    self:addChild(self.headerLabel)

    local contentStartY = titleBarHeight + headerHeight
    local leftSidebarWidth = 180
    local rightSidebarWidth = 180
    local centerWidth = self.width - leftSidebarWidth - rightSidebarWidth - margin * 4

    local contentStartY = titleBarHeight + headerHeight
    local rightSidebarWidth = 180
    local centerWidth = self.width - rightSidebarWidth - margin * 3

    local centerX = margin
    local boxHeight = 220

    local centerX = margin
    local boxHeight = 220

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
    self:addChild(meleeAttackLabel)
    local meleeAttackButton = ISButton:new(meleeAttackLabel.x - 35, meleeAttackLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    meleeAttackButton:initialise()
    meleeAttackButton:instantiate()
    meleeAttackButton:setImage(getTexture("media/ui/dice.png"))
    meleeAttackButton:forceImageSize(35, 35)
    meleeAttackButton:setBorderRGBA(1, 1, 1, 0)
    meleeAttackButton.tooltip = "Roll: Melee Attack Roll"
    meleeAttackButton.internal = "Melee Attack"
    self:addChild(meleeAttackButton)
    table.insert(self.combatRollButtons, { label = meleeAttackLabel, button = meleeAttackButton })

    local rangedAttackLabel = ISLabel:new(rightColumnX, yStart, 10, "Ranged Attack Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addChild(rangedAttackLabel)
    local rangedAttackButton = ISButton:new(rangedAttackLabel.x - 35, rangedAttackLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    rangedAttackButton:initialise()
    rangedAttackButton:instantiate()
    rangedAttackButton:setImage(getTexture("media/ui/dice.png"))
    rangedAttackButton:forceImageSize(35, 35)
    rangedAttackButton:setBorderRGBA(1, 1, 1, 0)
    rangedAttackButton.tooltip = "Roll: Ranged Attack Roll"
    rangedAttackButton.internal = "Ranged Attack"
    self:addChild(rangedAttackButton)
    table.insert(self.combatRollButtons, { label = rangedAttackLabel, button = rangedAttackButton })

    local meleeDefenceLabel = ISLabel:new(leftColumnX, yStart + spacing, 10, "Melee Defence Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addChild(meleeDefenceLabel)
    local meleeDefenceButton = ISButton:new(meleeDefenceLabel.x - 35, meleeDefenceLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    meleeDefenceButton:initialise()
    meleeDefenceButton:instantiate()
    meleeDefenceButton:setImage(getTexture("media/ui/dice.png"))
    meleeDefenceButton:forceImageSize(35, 35)
    meleeDefenceButton:setBorderRGBA(1, 1, 1, 0)
    meleeDefenceButton.tooltip = "Roll: Melee Defence Roll"
    meleeDefenceButton.internal = "Melee Defence"
    self:addChild(meleeDefenceButton)
    table.insert(self.combatRollButtons, { label = meleeDefenceLabel, button = meleeDefenceButton })

    local rangedDefenseLabel = ISLabel:new(rightColumnX, yStart + spacing, 10, "Ranged Defence Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addChild(rangedDefenseLabel)
    local rangedDefenseButton = ISButton:new(rangedDefenseLabel.x - 35, rangedDefenseLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    rangedDefenseButton:initialise()
    rangedDefenseButton:instantiate()
    rangedDefenseButton:setImage(getTexture("media/ui/dice.png"))
    rangedDefenseButton:forceImageSize(35, 35)
    rangedDefenseButton:setBorderRGBA(1, 1, 1, 0)
    rangedDefenseButton.tooltip = "Roll: Ranged Defence Roll"
    rangedDefenseButton.internal = "Ranged Defence"
    self:addChild(rangedDefenseButton)
    table.insert(self.combatRollButtons, { label = rangedDefenseLabel, button = rangedDefenseButton })

    local throwableLabel = ISLabel:new(leftColumnX, yStart + spacing * 2, 10, "Throwable Attack", 1, 1, 1, 1, UIFont.Large, true)
    self:addChild(throwableLabel)
    self.throwableButton = ISButton:new(throwableLabel.x - 35, throwableLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    self.throwableButton:initialise()
    self.throwableButton:instantiate()
    self.throwableButton:setImage(getTexture("media/ui/dice.png"))
    self.throwableButton:forceImageSize(35, 35)
    self.throwableButton:setBorderRGBA(1, 1, 1, 0)
    self.throwableButton.tooltip = "Roll: Throwable Attack"
    self.throwableButton.internal = "Throwable Attack"
    self:addChild(self.throwableButton)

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
    self:addChild(self.coverTickBox)

    self.help1TickBox = ISTickBox:new(combatBorderX + 17 + tickboxSpacing, tickboxY, 200, 25, nil, self, ISNWODicePanelUI.onHelp1Toggle)
    self.help1TickBox.choicesColor = { r = 1, g = 1, b = 1, a = 1 }
    self.help1TickBox.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    self.help1TickBox.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.help1TickBox:initialise()
    self.help1TickBox:instantiate()
    self.help1TickBox:setFont(UIFont.Large)
    self.help1TickBox:addOption("Help x1")
    self.help1TickBox.tooltip = "+3 to all rolls"
    self:addChild(self.help1TickBox)

    self.help2TickBox = ISTickBox:new(combatBorderX + 17 + tickboxSpacing * 2, tickboxY, 200, 25, nil, self, ISNWODicePanelUI.onHelp2Toggle)
    self.help2TickBox.choicesColor = { r = 1, g = 1, b = 1, a = 1 }
    self.help2TickBox.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    self.help2TickBox.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self.help2TickBox:initialise()
    self.help2TickBox:instantiate()
    self.help2TickBox:setFont(UIFont.Large)
    self.help2TickBox:addOption("Help x2")
    self.help2TickBox.tooltip = "+6 to all rolls"
    self:addChild(self.help2TickBox)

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
    self:addChild(hidingLabel)

    local hidingButton = ISButton:new(hidingLabel.x - 35, hidingLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    hidingButton:initialise()
    hidingButton:instantiate()
    hidingButton:setImage(getTexture("media/ui/dice.png"))
    hidingButton:forceImageSize(35, 35)
    hidingButton:setBorderRGBA(1, 1, 1, 0)
    hidingButton.tooltip = "Roll: Hiding Roll"
    hidingButton.internal = "Hiding"
    self:addChild(hidingButton)

    local nimbleLabel = ISLabel:new(rightColumnX, uYStart, 10, "Nimble Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addChild(nimbleLabel)

    local nimbleButton = ISButton:new(nimbleLabel.x - 35, nimbleLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    nimbleButton:initialise()
    nimbleButton:instantiate()
    nimbleButton:setImage(getTexture("media/ui/dice.png"))
    nimbleButton:forceImageSize(35, 35)
    nimbleButton:setBorderRGBA(1, 1, 1, 0)
    nimbleButton.tooltip = "Roll: Nimble Roll"
    nimbleButton.internal = "Nimble"
    self:addChild(nimbleButton)

    local perceptionLabel = ISLabel:new(leftColumnX, uYStart + uSpacing, 10, "Perception Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addChild(perceptionLabel)

    local perceptionButton = ISButton:new(perceptionLabel.x - 35, perceptionLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    perceptionButton:initialise()
    perceptionButton:instantiate()
    perceptionButton:setImage(getTexture("media/ui/dice.png"))
    perceptionButton:forceImageSize(35, 35)
    perceptionButton:setBorderRGBA(1, 1, 1, 0)
    perceptionButton.tooltip = "Roll: Perception Roll"
    perceptionButton.internal = "Perception"
    self:addChild(perceptionButton)

    local strengthLabel = ISLabel:new(rightColumnX, uYStart + uSpacing, 10, "Strength Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addChild(strengthLabel)

    local strengthButton = ISButton:new(strengthLabel.x - 35, strengthLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    strengthButton:initialise()
    strengthButton:instantiate()
    strengthButton:setImage(getTexture("media/ui/dice.png"))
    strengthButton:forceImageSize(35, 35)
    strengthButton:setBorderRGBA(1, 1, 1, 0)
    strengthButton.tooltip = "Roll: Strength Roll"
    strengthButton.internal = "Strength"
    self:addChild(strengthButton)

    local skillLabelY = uYStart + uSpacing * 2
    local skillLabel = ISLabel:new(leftColumnX, skillLabelY, 10, "Skill Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addChild(skillLabel)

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
    self:addChild(self.skillComboBox)

    self.skillRollButton = ISButton:new(skillLabel.x - 35, skillLabelY - 10, 35, 35, "", self,
        ISNWODicePanelUI.onRoll)
    self.skillRollButton:initialise()
    self.skillRollButton:instantiate()
    self.skillRollButton:setImage(getTexture("media/ui/dice.png"))
    self.skillRollButton:forceImageSize(35, 35)
    self.skillRollButton:setBorderRGBA(0, 0, 0, 0)
    self.skillRollButton.tooltip = "Roll selected skill"
    self.skillRollButton.internal = "Skill"
    self:addChild(self.skillRollButton)

    local fitnessLabel = ISLabel:new(rightColumnX, skillLabelY, 10, "Fitness Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addChild(fitnessLabel)

    local fitnessButton = ISButton:new(fitnessLabel.x - 35, fitnessLabel.y - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    fitnessButton:initialise()
    fitnessButton:instantiate()
    fitnessButton:setImage(getTexture("media/ui/dice.png"))
    fitnessButton:forceImageSize(35, 35)
    fitnessButton:setBorderRGBA(1, 1, 1, 0)
    fitnessButton.tooltip = "Roll: Fitness Roll"
    fitnessButton.internal = "Fitness"
    self:addChild(fitnessButton)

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
    self:addChild(self.normalDISButton)

    local normalDISLabel = ISLabel:new(normalDISX + iconSize + labelSpacing, disY + 7, 10, "Normal DIS", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(normalDISLabel)

    local mediumDISX = normalDISX + itemWidth + itemSpacing
    self.mediumDISButton = ISButton:new(mediumDISX, disY, iconSize, iconSize, "", self, ISNWODicePanelUI.onRoll)
    self.mediumDISButton:initialise()
    self.mediumDISButton:instantiate()
    self.mediumDISButton:setImage(getTexture("media/ui/skull.png"))
    self.mediumDISButton:forceImageSize(iconSize, iconSize)
    self.mediumDISButton:setBorderRGBA(0.5, 0.5, 0.5, 0.8)
    self.mediumDISButton.internal = "Medium DIS"
    self.mediumDISButton.tooltip = "Medium Risk DIS Roll"
    self:addChild(self.mediumDISButton)

    local mediumDISLabel = ISLabel:new(mediumDISX + iconSize + labelSpacing, disY + 8, 10, "Medium DIS", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(mediumDISLabel)

    local deathZoneDISX = mediumDISX + itemWidth + itemSpacing
    self.deathZoneDISButton = ISButton:new(deathZoneDISX, disY, iconSize, iconSize, "", self, ISNWODicePanelUI.onRoll)
    self.deathZoneDISButton:initialise()
    self.deathZoneDISButton:instantiate()
    self.deathZoneDISButton:setImage(getTexture("media/ui/skull.png"))
    self.deathZoneDISButton:forceImageSize(iconSize, iconSize)
    self.deathZoneDISButton:setBorderRGBA(0.5, 0.5, 0.5, 0.8)
    self.deathZoneDISButton.internal = "Death Zone DIS"
    self.deathZoneDISButton.tooltip = "Death Zone DIS Roll"
    self:addChild(self.deathZoneDISButton)

    local deathZoneDISLabel = ISLabel:new(deathZoneDISX + iconSize + labelSpacing, disY + 8, 10, "Death Zone", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(deathZoneDISLabel)

    local injuryDISX = deathZoneDISX + itemWidth + itemSpacing
    self.injuryDiceButton = ISButton:new(injuryDISX, disY, iconSize, iconSize, "", self, ISNWODicePanelUI.onRoll)
    self.injuryDiceButton:initialise()
    self.injuryDiceButton:instantiate()
    self.injuryDiceButton:setImage(getTexture("media/ui/bone.png"))
    self.injuryDiceButton:forceImageSize(iconSize, iconSize)
    self.injuryDiceButton:setBorderRGBA(0.5, 0.5, 0.5, 0.8)
    self.injuryDiceButton.internal = "Injury"
    self.injuryDiceButton.tooltip = "Injury Dice"
    self:addChild(self.injuryDiceButton)

    local injuryLabel = ISLabel:new(injuryDISX + iconSize + labelSpacing, disY + 8, 10, "Injury Roll", 1, 1, 1, 1, UIFont.Small, true)
    self:addChild(injuryLabel)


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
    self:addChild(robustnessLabel)

    self.robustnessBtn = ISButton:new(robustnessLabel.x - 35, btnY - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    self.robustnessBtn:initialise()
    self.robustnessBtn:instantiate()
    self.robustnessBtn:setImage(getTexture("media/ui/dice.png"))
    self.robustnessBtn:forceImageSize(35, 35)
    self.robustnessBtn:setBorderRGBA(0, 0, 0, 0)
    self.robustnessBtn.internal = "Robustness"
    self.robustnessBtn.tooltip = "Roll: Robustness"
    self:addChild(self.robustnessBtn)

    local resolveLabelX = resolveBorderX + resolveBorderWidth / 2 + 10
    local resolveLabel = ISLabel:new(resolveLabelX + 40, btnY, 10, "Resolve Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addChild(resolveLabel)

    self.resolveBtn = ISButton:new(resolveLabel.x - 35, btnY - 10, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    self.resolveBtn:initialise()
    self.resolveBtn:instantiate()
    self.resolveBtn:setImage(getTexture("media/ui/dice.png"))
    self.resolveBtn:forceImageSize(35, 35)
    self.resolveBtn:setBorderRGBA(0, 0, 0, 0)
    self.resolveBtn.internal = "Resolve"
    self.resolveBtn.tooltip = "Roll: Resolve"
    self:addChild(self.resolveBtn)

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
    self:addChild(armourHeaderLabel)
    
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
    self:addChild(self.armourComboBox)

    self.armourPoints = 0;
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
        self:addChild(btn)
        table.insert(self.armourButtons, btn)
    end

    local armourSectionHeight = buttonsAreaTop + (2 * (armourButtonHeight + armourVerticalSpacing)) - self.rightSection.y + 5
    self.rightSectionDividerY = self.rightSection.y + armourSectionHeight

    local healthHeaderLabel = ISLabel:new(self.rightSection.x + self.rightSection.width / 2, self.rightSectionDividerY + 5, 20, "Health Tracker", 1, 1, 1, 1, UIFont.Small, true)
    healthHeaderLabel:setX(self.rightSection.x + self.rightSection.width / 2 - healthHeaderLabel.width / 2)
    self:addChild(healthHeaderLabel)

    self.healthPoints = 4;
    local healthModifier = NWODiceUtils.getFitnessMultiplier(getPlayer())
    self.healthPoints = self.healthPoints + healthModifier.HP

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
        self:addChild(healthBtn)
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
    self:addChild(self.healthStatusComboBox)
    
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
    self:addChild(initiativeHeaderLabel)

    self.initiativeButton = ISButton:new(initiativeX + 10, initiativeHeaderLabel:getBottom() + 5, 35, 35, "", self, ISNWODicePanelUI.onRoll)
    self.initiativeButton:initialise()
    self.initiativeButton:instantiate()
    self.initiativeButton:setImage(getTexture("media/ui/dice.png"))
    self.initiativeButton:forceImageSize(35, 35)
    self.initiativeButton:setBorderRGBA(0, 0, 0, 0)
    self.initiativeButton.tooltip = "Roll Initiative"
    self.initiativeButton.internal = "Initiative"
    self:addChild(self.initiativeButton)

    local initiativeRollLabel = ISLabel:new(self.initiativeButton:getRight() + 5, self.initiativeButton.y + 7, 10, "Initiative Roll", 1, 1, 1, 1, UIFont.Large, true)
    self:addChild(initiativeRollLabel)

    self.initiativeTracker = {}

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
    self:addChild(self.actionToggleButton)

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
    self:addChild(self.engagedToggleButton)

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
    self:addChild(self.movementToggleButton)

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
    self:addChild(self.endTurnButton)

    local f = 0.8
    self.closeButton = ISButton:new(self.width - 70 * f - 10, endTurnY, 70 * f, 30, "Close", self,
        ISNWODicePanelUI.close)
    self.closeButton.anchorTop = false
    self.closeButton.anchorBottom = true
    self.closeButton:initialise()
    self.closeButton:instantiate()
    self.closeButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    self:addChild(self.closeButton)
end

function ISNWODicePanelUI:update()
    self:updateCooldowns()
end

function ISNWODicePanelUI:prerender()
    ISCollapsableWindow.prerender(self)
    
    if self.headerLabel then
        self.headerLabel:setX(self.width / 2 - self.headerLabel.width / 2)
    end
end

function ISNWODicePanelUI:render()
    if self.initiativeBorder then
        local b = self.initiativeBorder
        self:drawRectBorder(b.x, b.y, b.width, b.height, 1, 1, 1, 1)
    end

    if self.combatBorder then
        local b = self.combatBorder
        self:drawRectBorder(b.x, b.y, b.width, b.height, 1, 1, 1, 1)
    end

    if self.utilityBorder then
        local b = self.utilityBorder
        self:drawRectBorder(b.x, b.y, b.width, b.height, 1, 1, 1, 1)
    end

    if self.disBorder then
        local b = self.disBorder
        self:drawRectBorder(b.x, b.y, b.width, b.height, 1, 1, 1, 1)
    end

    if self.resolveBorder then
        local b = self.resolveBorder
        self:drawRectBorder(b.x, b.y, b.width, b.height, 1, 1, 1, 1)
    end

    if self.rightSection then
        local b = self.rightSection
        self:drawRectBorder(b.x, b.y, b.width, b.height, 1, 1, 1, 1)
        self:drawRect(self.rightSection.x, self.rightSectionDividerY, self.rightSection.width, 1, 1, 1, 1, 1)
    end

    if self.initiativeTrackerPanel then
        self:drawInitiativeTracker()
    end

    ISCollapsableWindow.render(self)
end

function ISNWODicePanelUI:onConfirmClose(button)
    if button.internal == "YES" then
        if self.marker then
            self.marker:remove()
            self.marker = nil
        end
        
        ISNWODicePanelUI.instance = nil
        self:setVisible(false)
        self:removeFromUIManager()
    end
end

function ISNWODicePanelUI:close()
    local modal = ISModalDialog:new(0, 0, 350, 150, "Are you sure? HP, Armor, and Initiative will be reset.", true, self, ISNWODicePanelUI.onConfirmClose)
    modal:initialise()
    modal:addToUIManager()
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
    ISNWODicePanelUI.instance = o;
    return o;
end