-- NWODice_RollUtils.lua
local NWODiceRollUtils = {}
local NWODiceModifiers = require("NWODice_Modifiers")
local NWODiceUtils = require("NWODice_Utils")
local NWODiceMaps = require("NWODice_Maps")

function NWODiceRollUtils.getHelpModifier()
    local helpMod = 0
    local instance = ISNWODicePanelUI and ISNWODicePanelUI.instance or nil
    if instance then
        if instance.help1TickBox and instance.help1TickBox.selected[1] then
            helpMod = helpMod + 3
        end
        if instance.help2TickBox and instance.help2TickBox.selected[1] then
            helpMod = helpMod + 6
        end
    end
    return helpMod
end

function NWODiceRollUtils.getTraitsModifer(character, stat)
    local total = 0

    if not character or not stat then
        return 0
    end

    for traitName, modifiers in pairs(NWODiceModifiers.Traits) do
        if character:HasTrait(traitName) then
            local mod = modifiers[stat]
            if mod then
                total = total + mod
            end
        end
    end

    return total
end

local function getPanelInstance()
    return ISNWODicePanelUI and ISNWODicePanelUI.instance or nil
end

local function getCriticalOverrideMode()
    local instance = getPanelInstance()
    if not instance or not instance.isAdminUser or not instance:isAdminUser() then
        return nil
    end

    if instance.guaranteedCritFailTickBox and instance.guaranteedCritFailTickBox.selected and instance.guaranteedCritFailTickBox.selected[1] then
        return "GUARANTEED CRIT FAIL"
    end
    if instance.guaranteedCritTickBox and instance.guaranteedCritTickBox.selected and instance.guaranteedCritTickBox.selected[1] then
        return "GUARANTEED CRIT"
    end

    return nil
end

local function rollD6Pair()
    local roll1 = ZombRand(1, 7)
    local roll2 = ZombRand(1, 7)
    local criticalMode = getCriticalOverrideMode()

    if criticalMode == "GUARANTEED CRIT" then
        roll1, roll2 = 6, 6
    elseif criticalMode == "GUARANTEED CRIT FAIL" then
        roll1, roll2 = 1, 1
    end

    return roll1, roll2, criticalMode
end

local function isSnakeEyes(roll1, roll2)
    return roll1 == 1 and roll2 == 1
end

local function applyCriticalOverride(criticalMode, isCritical, isCriticalFail)
    if criticalMode == "GUARANTEED CRIT" then
        return true, false, "override"
    end
    if criticalMode == "GUARANTEED CRIT FAIL" then
        return false, true, "override"
    end
    return isCritical, isCriticalFail, nil
end

local function evaluateCriticalState(roll1, roll2, criticalMode)
    local isCritical = (roll1 == 6 and roll2 == 6)
    local isCriticalFail = isSnakeEyes(roll1, roll2)
    return applyCriticalOverride(criticalMode, isCritical, isCriticalFail)
end

local function applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail, criticalSource)
    result.isCritical = isCritical or false
    result.isCriticalFail = isCriticalFail or false

    if result.isCritical then
        result.criticalType = "success"
    elseif result.isCriticalFail then
        result.criticalType = "fail"
    end

    if criticalMode then
        result.criticalOverride = criticalMode
    end
    if criticalSource then
        result.criticalSource = criticalSource
    end
end

function NWODiceRollUtils.rollInitiative(character)
    local baseRoll = 0
    local modifiers = 0
    local isCritical = false
    local isCriticalFail = false

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "INI")
    modifiers = modifiers + traitsModifiers

    local nimbleLevel = character:getPerkLevel(Perks.Nimble)
    local nimbleModifier = math.floor(nimbleLevel / 2)
    modifiers = modifiers + nimbleModifier

    local panelInstance = ISNWODicePanelUI.instance
    if not panelInstance then return end

    local armourComboBox = panelInstance.armourComboBox
    if not armourComboBox then return end

    local selectedOption = armourComboBox:getSelectedText()
    if not selectedOption then return end

    if selectedOption == "Medium Armour" then
        modifiers = modifiers - 1
    elseif selectedOption == "Heavy Armour" then
        modifiers = modifiers - 2
    end

    if panelInstance.help1TickBox and panelInstance.help1TickBox.selected[1] then
        modifiers = modifiers + 3
    end
    if panelInstance.help2TickBox and panelInstance.help2TickBox.selected[1] then
        modifiers = modifiers + 6
    end

    local totalResult = baseRoll + modifiers
    isCritical, isCriticalFail = applyCriticalOverride(criticalMode, (roll1 == 6 and roll2 == 6), isSnakeEyes(roll1, roll2))

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Initiative", result)
end

function NWODiceRollUtils.rollMeleeAttack(character)
    local baseRoll = 0
    local modifiers = 0
    local isCritical = false
    local isCriticalFail = false
    local damage = 0

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "MATK")
    modifiers = modifiers + traitsModifiers

    local strengthMod = NWODiceUtils.getStrengthMultiplier(character)
    modifiers = modifiers + strengthMod.MATK

    local weapon = character:getPrimaryHandItem()
    local mainCategory = nil
    local perk = Perks.Nimble
    local weaponCategoryName = "Unarmed"

    local isGunOrCrossbow = false

    if weapon then
        if weapon:isAimedFirearm() then
            isGunOrCrossbow = true
            weaponCategoryName = "Gun"
        elseif NWODiceMaps.Crossbows[weapon:getFullType()] then
            isGunOrCrossbow = true
            weaponCategoryName = "Crossbow"
        else
            local categories = weapon:getCategories()
            for i = 0, categories:size() - 1 do
                local category = categories:get(i)
                if NWODiceMaps.CategoriesMap[category] then
                    mainCategory = NWODiceMaps.CategoriesMap[category]
                    weaponCategoryName = mainCategory
                    break
                end
            end

            if mainCategory and NWODiceMaps.PerksMap[mainCategory] then
                perk = NWODiceMaps.PerksMap[mainCategory]
            end
        end
    end

    local weaponPerkLevel = character:getPerkLevel(perk)
    local weaponPerkModifier = math.floor(weaponPerkLevel / 2)
    modifiers = modifiers + weaponPerkModifier

    
    local function matchesCrit(roll1, roll2, pairsList)
        if not pairsList then return false end
        for i = 1, #pairsList do
            local a, b = pairsList[i][1], pairsList[i][2]
            if (roll1 == a and roll2 == b) or (roll1 == b and roll2 == a) then
                return true
            end
        end
        return false
    end

    if isGunOrCrossbow then
        damage = 1
        if roll1 == 6 and roll2 == 6 then
            damage = damage + 1
            isCritical = true
        end
    else
        if weapon then
            local fullType = weapon.getFullType and weapon:getFullType()
                             or ((weapon.getModule and weapon:getModule() or "Base") .. "." .. (weapon.getType and weapon:getType() or ""))
            local ov = fullType and NWODICE_MELEE_DAMAGE_OVERRIDES[fullType] or nil

            if ov and ov.replace then
                damage = ov.base or 0
                if matchesCrit(roll1, roll2, ov.critPairs) then
                    damage = damage + (ov.critBonus or 0)
                    isCritical = true
                end
else
                if weapon:isTwoHandWeapon() then
                    damage = 4
                    if (roll1 == 5 and roll2 == 5) or (roll1 == 6 and roll2 == 6) then
                        if mainCategory == "Axe" then
                            damage = 8
                        else
                            damage = 6
                        end
                        isCritical = true
                    end
                else
                    if mainCategory == "LongBlade" or mainCategory == "Axe" then
                        damage = 3
                        if roll1 == 6 and roll2 == 6 then
                            if mainCategory == "Axe" then
                                damage = 6
                            else
                                damage = 4
                            end
                            isCritical = true
                        end
                    else
                        damage = 2
                        if roll1 == 6 and roll2 == 6 then
                            damage = damage + 2
                            isCritical = true
                        end
                    end
                end

                if ov and not ov.replace then
                    if ov.base then damage = ov.base end
                    if matchesCrit(roll1, roll2, ov.critPairs) then
                        damage = damage + (ov.critBonus or 0)
                        isCritical = true
                    end
                end
            end
        else
            damage = 1
            if roll1 == 6 and roll2 == 6 then
                damage = damage + 1
                isCritical = true
            end
        end
    end

    local instance = ISNWODicePanelUI.instance
    if instance then
        local injuryComboBox = instance.healthStatusComboBox
        if injuryComboBox then
            local selectedOption = injuryComboBox:getSelectedText()
            if selectedOption then
                if selectedOption == "Lightly Injured" then
                    modifiers = modifiers - 1
                elseif selectedOption == "Injured" then
                    modifiers = modifiers - 2
                elseif selectedOption == "Heavily Injured" then
                    modifiers = modifiers - 3
                end
            end
        end

        if instance.help1TickBox and instance.help1TickBox.selected[1] then
            modifiers = modifiers + 3
        end
        if instance.help2TickBox and instance.help2TickBox.selected[1] then
            modifiers = modifiers + 6
        end
    end

    local totalResult = baseRoll + modifiers
    isCriticalFail = isSnakeEyes(roll1, roll2)
    isCritical, isCriticalFail = applyCriticalOverride(criticalMode, isCritical, isCriticalFail)

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,
        isCritical = isCritical,
        isCriticalFail = isCriticalFail,
        damage = damage,
        weaponCategory = weaponCategoryName
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Melee Attack", result)
end

function NWODiceRollUtils.rollMeleeDefence(character)
    local baseRoll = 0
    local modifiers = 0
    local isCritical = false
    local isCriticalFail = false

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "MDEF")
    modifiers = modifiers + traitsModifiers

    local strengthMod = NWODiceUtils.getStrengthMultiplier(character)
    modifiers = modifiers + strengthMod.MDEF

    local weapon = character:getPrimaryHandItem()
    local mainCategory = nil
    local perk = Perks.Nimble
    local isGunOrCrossbow = false

    if weapon then
        if weapon:isAimedFirearm() then
            isGunOrCrossbow = true
        elseif NWODiceMaps.Crossbows[weapon:getFullType()] then
            isGunOrCrossbow = true
        else
            local categories = weapon:getCategories()
            for i = 0, categories:size() - 1 do
                local category = categories:get(i)
                if NWODiceMaps.CategoriesMap[category] then
                    mainCategory = NWODiceMaps.CategoriesMap[category]
                    break
                end
            end

            if mainCategory and NWODiceMaps.PerksMap[mainCategory] then
                perk = NWODiceMaps.PerksMap[mainCategory]
            end
        end
    end

    local weaponPerkModifier = 0
    if not isGunOrCrossbow then
        local weaponPerkLevel = character:getPerkLevel(perk)
        weaponPerkModifier = math.floor(weaponPerkLevel / 2)
    end
    modifiers = modifiers + weaponPerkModifier

    -- 5- Check for critical defense
    if roll1 == 6 and roll2 == 6 then
        isCritical = true
    end

    local instance = ISNWODicePanelUI.instance
    if instance then
        local injuryComboBox = instance.healthStatusComboBox
        if injuryComboBox then
            local selectedOption = injuryComboBox:getSelectedText()
            if selectedOption then
                if selectedOption == "Lightly Injured" then
                    modifiers = modifiers - 1
                elseif selectedOption == "Injured" then
                    modifiers = modifiers - 2
                elseif selectedOption == "Heavily Injured" then
                    modifiers = modifiers - 3
                end
            end
        end

        if instance.help1TickBox and instance.help1TickBox.selected[1] then
            modifiers = modifiers + 3
        end
        if instance.help2TickBox and instance.help2TickBox.selected[1] then
            modifiers = modifiers + 6
        end
    end

    local totalResult = baseRoll + modifiers
    isCriticalFail = isSnakeEyes(roll1, roll2)
    isCritical, isCriticalFail = applyCriticalOverride(criticalMode, isCritical, isCriticalFail)

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,
        isCritical = isCritical,
        isCriticalFail = isCriticalFail,
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Melee Defence", result)
end


local function matchesCrit(roll1, roll2, pairsList)
    if not pairsList then return false end
    for i = 1, #pairsList do
        local a, b = pairsList[i][1], pairsList[i][2]
        if (roll1 == a and roll2 == b) or (roll1 == b and roll2 == a) then
            return true
        end
    end
    return false
end

function NWODiceRollUtils.rollRangedAttack(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0
    local damage = 0
    local isCritical = false
    local isCriticalFail = false
    local weaponCategoryName = nil
    local criticalMode = nil

    local weapon = character and character:getPrimaryHandItem() or nil
    if weapon and weapon.isAimedFirearm and weapon:isAimedFirearm() then
        local roll1, roll2
        roll1, roll2, criticalMode = rollD6Pair()
        baseRoll = roll1 + roll2

        local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "RATK")
        modifiers = modifiers + (traitsModifiers or 0)

        local aimingPerkLevel = character:getPerkLevel(Perks.Aiming) or 0
        local aimingPerkModifier = math.floor(aimingPerkLevel / 2)
        modifiers = modifiers + aimingPerkModifier

        local fullType = weapon.getFullType and weapon:getFullType()
        local ov = fullType and NWODICE_RANGED_DAMAGE_OVERRIDES[fullType] or nil

        if ov and ov.replace then
            damage = ov.base or 0
            if matchesCrit(roll1, roll2, ov.critPairs) then
                damage = damage + (ov.critBonus or 0)
                isCritical = true
            end
        else
            if NWODiceMaps.Handguns[fullType] then
                weaponCategoryName = "Handgun"
                damage = 3
                if roll1 == 6 and roll2 == 6 then
                    damage = 5
                    isCritical = true
                end
            elseif NWODiceMaps.Revolvers[fullType] then
                weaponCategoryName = "Revolver"
                damage = 3
                if roll1 == 6 and roll2 == 6 then
                    damage = 5
                    isCritical = true
                end
            elseif NWODiceMaps.Shotguns[fullType] then
                weaponCategoryName = "Shotgun"
                damage = 4
                if (roll1 == 5 and roll2 == 5) or (roll1 == 6 and roll2 == 6) then
                    damage = 6
                    isCritical = true
                end
            elseif NWODiceMaps.BoltActionRifles[fullType] then
                weaponCategoryName = "BoltActionRifle"
                damage = 4
                if roll1 == 6 and roll2 == 6 then
                    damage = 8
                    isCritical = true
                end
            elseif NWODiceMaps.LeverActionRifles[fullType] then
                weaponCategoryName = "LeverAction"
                damage = 4
                if roll1 == 6 and roll2 == 6 then
                    damage = 6
                    isCritical = true
                end
            elseif NWODiceMaps.AssaultRifles[fullType] then
                weaponCategoryName = "AssaultRifle"
                damage = 4
                if (roll1 == 5 and roll2 == 5) or (roll1 == 6 and roll2 == 6) then
                    damage = 6
                    isCritical = true
                end
            elseif NWODiceMaps.LMGs[fullType] then
                weaponCategoryName = "LMG"
                damage = 5
                if (roll1 == 5 and roll2 == 5) or (roll1 == 6 and roll2 == 6) then
                    damage = 7
                    isCritical = true
                end
            elseif NWODiceMaps.SMGs[fullType] then
                weaponCategoryName = "SMG"
                damage = 3
                if (roll1 == 5 and roll2 == 5) or (roll1 == 6 and roll2 == 6) then
                    damage = 5
                    isCritical = true
                end
            elseif NWODiceMaps.Crossbows[fullType] then
                weaponCategoryName = "Crossbow"
                damage = 4
                if roll1 == 6 and roll2 == 6 then
                    damage = 6
                    isCritical = true
                end
            elseif NWODiceMaps.Flamethrowers[fullType] then
                weaponCategoryName = "Flamethrower"
                damage = 4
                if (roll1 == 5 and roll2 == 5) or (roll1 == 6 and roll2 == 6) then
                    damage = 8
                    isCritical = true
                end
            else
                local weaponType = WeaponType.getWeaponType(weapon)
                if weaponType == WeaponType.firearm then
                    weaponCategoryName = "Firearm"
                    damage = 4
                    if roll1 == 6 and roll2 == 6 then
                        damage = 6
                        isCritical = true
                    end
                elseif weaponType == WeaponType.handgun then
                    weaponCategoryName = "Handgun"
                    damage = 3
                    if roll1 == 6 and roll2 == 6 then
                        damage = 5
                        isCritical = true
                    end
                end
            end

            if ov and not ov.replace then
                if ov.base then
                    damage = ov.base
                end
                if matchesCrit(roll1, roll2, ov.critPairs) then
                    damage = damage + (ov.critBonus or 0)
                    isCritical = true
                end
            end
        end

        local instance = ISNWODicePanelUI and ISNWODicePanelUI.instance or nil
        if instance then
            local injuryComboBox = instance.healthStatusComboBox
            if injuryComboBox and injuryComboBox.getSelectedText then
                local selectedOption = injuryComboBox:getSelectedText()
                if selectedOption == "Lightly Injured" then
                    modifiers = modifiers - 1
                elseif selectedOption == "Injured" then
                    modifiers = modifiers - 2
                elseif selectedOption == "Heavily Injured" then
                    modifiers = modifiers - 3
                end
            end
        end

        if instance then
            local movementButton = instance.movementToggleButton
            local actionButton = instance.actionToggleButton
            if movementButton and actionButton and movementButton.isToggledOn and actionButton.isToggledOn then
                modifiers = modifiers - 2
            end

            if instance.help1TickBox and instance.help1TickBox.selected[1] then
                modifiers = modifiers + 3
            end
            if instance.help2TickBox and instance.help2TickBox.selected[1] then
                modifiers = modifiers + 6
            end
        end

        totalResult = baseRoll + modifiers
        isCriticalFail = isSnakeEyes(roll1, roll2)
    end

    isCritical, isCriticalFail = applyCriticalOverride(criticalMode, isCritical, isCriticalFail)

    local result = {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,
        isCritical = isCritical,
        isCriticalFail = isCriticalFail,
        damage = damage,
        weaponCategory = weaponCategoryName
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Ranged Attack", result)
end

function NWODiceRollUtils.rollThrowableAttack(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0
    local isCritical = false
    local isCriticalFail = false

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "RATK")
    modifiers = modifiers + (traitsModifiers or 0)

    local aimingPerkLevel = character:getPerkLevel(Perks.Aiming) or 0
    local aimingPerkModifier = math.floor(aimingPerkLevel / 2)
    modifiers = modifiers + aimingPerkModifier

    local instance = ISNWODicePanelUI and ISNWODicePanelUI.instance or nil
    if instance then
        local injuryComboBox = instance.healthStatusComboBox
        if injuryComboBox and injuryComboBox.getSelectedText then
            local selectedOption = injuryComboBox:getSelectedText()
            if selectedOption == "Lightly Injured" then
                modifiers = modifiers - 1
            elseif selectedOption == "Injured" then
                modifiers = modifiers - 2
            elseif selectedOption == "Heavily Injured" then
                modifiers = modifiers - 3
            end
        end
    end

    if instance then
        local movementButton = instance.movementToggleButton
        local actionButton = instance.actionToggleButton
        if movementButton and actionButton and movementButton.isToggledOn and actionButton.isToggledOn then
            modifiers = modifiers - 2
        end
    end

    modifiers = modifiers + NWODiceRollUtils.getHelpModifier()

    totalResult = baseRoll + modifiers
    isCritical, isCriticalFail = evaluateCriticalState(roll1, roll2, criticalMode)

    local result = {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Throwable Attack", result)
end

function NWODiceRollUtils.rollRangedDefense(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0
    local isCritical = false
    local isCriticalFail = false

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "RDEF")
    modifiers = modifiers + traitsModifiers

    local instance = ISNWODicePanelUI.instance
    if instance then
        local inCover = instance.coverTickBox.selected[1]
        if inCover then
            modifiers = modifiers + 6
        end
    end

    -- 4- Check for critical defense
    if roll1 == 6 and roll2 == 6 then
        isCritical = true
    end

    if instance then
        local injuryComboBox = instance.healthStatusComboBox
        if injuryComboBox then
            local selectedOption = injuryComboBox:getSelectedText()
            if selectedOption then
                if selectedOption == "Lightly Injured" then
                    modifiers = modifiers - 1
                elseif selectedOption == "Injured" then
                    modifiers = modifiers - 2
                elseif selectedOption == "Heavily Injured" then
                    modifiers = modifiers - 3
                end
            end
        end
    end

    modifiers = modifiers + NWODiceRollUtils.getHelpModifier()

    totalResult = baseRoll + modifiers
    isCriticalFail = isSnakeEyes(roll1, roll2)
    isCritical, isCriticalFail = applyCriticalOverride(criticalMode, isCritical, isCriticalFail)

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,
        isCritical = isCritical,
        isCriticalFail = isCriticalFail,
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Ranged Defense", result)
end

function NWODiceRollUtils.rollHiding(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0
    local isCritical = false
    local isCriticalFail = false

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "STL")
    modifiers = modifiers + traitsModifiers

    local sneakPerkLevel = character:getPerkLevel(Perks.Sneak)
    local sneakPerkModifier = math.floor(sneakPerkLevel / 2)
    modifiers = modifiers + sneakPerkModifier

    modifiers = modifiers + NWODiceRollUtils.getHelpModifier()

    totalResult = baseRoll + modifiers
    isCritical, isCriticalFail = evaluateCriticalState(roll1, roll2, criticalMode)

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,

    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Hiding", result)
end

function NWODiceRollUtils.rollPerception(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0
    local isCritical = false
    local isCriticalFail = false

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "PER")
    modifiers = modifiers + traitsModifiers

    modifiers = modifiers + 2

    modifiers = modifiers + NWODiceRollUtils.getHelpModifier()
     
    totalResult = baseRoll + modifiers
    isCritical, isCriticalFail = evaluateCriticalState(roll1, roll2, criticalMode)

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,

    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Perception", result)
end

function NWODiceRollUtils.rollSkill(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0
    local skillText = "ERROR: SKILL NOT FOUND"
    local isCritical = false
    local isCriticalFail = false

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local instance = ISNWODicePanelUI.instance
    if instance then
        local skillComboBox = instance.skillComboBox
        if skillComboBox then
            skillText = skillComboBox:getSelectedText()
            local perk = NWODiceMaps.SkillRollMap[skillText]
            if perk then
                local skillPerkLevel = character:getPerkLevel(perk)
                local skillPerkModifier = math.floor(skillPerkLevel / 2)
                modifiers = modifiers + skillPerkModifier
            end
        end

        modifiers = modifiers + NWODiceRollUtils.getHelpModifier()

        totalResult = baseRoll + modifiers
        isCritical, isCriticalFail = evaluateCriticalState(roll1, roll2, criticalMode)


        local result =
        {
            baseRoll = baseRoll,
            modifiers = modifiers,
            totalResult = totalResult,

        }
        applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
        NWODiceUtils.sendRollResult(character, skillText, result)
    end
end

function NWODiceRollUtils.rollRobustness(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0
    local isCritical = false
    local isCriticalFail = false

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "ROB")
    modifiers = modifiers + traitsModifiers

    local sneakingPerkLevel = character:getPerkLevel(Perks.Fitness)
    local sneakingPerkModifier = math.floor(sneakingPerkLevel / 2)
    modifiers = modifiers + sneakingPerkModifier

    modifiers = modifiers + NWODiceRollUtils.getHelpModifier()

    totalResult = baseRoll + modifiers
    isCritical, isCriticalFail = evaluateCriticalState(roll1, roll2, criticalMode)

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,

    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Robustness", result)
end

function NWODiceRollUtils.rollResolve(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0
    local isCritical = false
    local isCriticalFail = false

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "RSV")
    modifiers = modifiers + traitsModifiers

    modifiers = modifiers + 3

    modifiers = modifiers + NWODiceRollUtils.getHelpModifier()

    totalResult = baseRoll + modifiers
    isCritical, isCriticalFail = evaluateCriticalState(roll1, roll2, criticalMode)

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,

    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Resolve", result)
end


function NWODiceRollUtils.rollNormalDIS(character)
    local baseRoll = ZombRand(1, 13)
    local outcome = ""
    local roll1, roll2, criticalMode = rollD6Pair()
    local isCritical, isCriticalFail, criticalSource = evaluateCriticalState(roll1, roll2, criticalMode)

    if isCriticalFail and not criticalSource then
        criticalSource = "snake_eyes"
    end
    if isCriticalFail then
        baseRoll = 1
    elseif isCritical then
        baseRoll = 12
    end

    if baseRoll >= 1 and baseRoll <= 3 then
        outcome = "Instant Death"
    elseif baseRoll >= 4 and baseRoll <= 6 then
        outcome = "Permanent Injury"
    elseif baseRoll >= 7 and baseRoll <= 8 then
        outcome = "Heavily Injured"
    elseif baseRoll >= 9 and baseRoll <= 10 then
        outcome = "Injured"
    elseif baseRoll == 11 then
        outcome = "Lightly Injured"
    elseif baseRoll == 12 then
        outcome = "Unscathed"
    end

    local result =
    {
        baseRoll = baseRoll,
        modifiers = 0,
        totalResult = baseRoll,
        outcome = outcome
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail, criticalSource)
    NWODiceUtils.sendRollResult(character, "Normal DIS", result)
end

function NWODiceRollUtils.rollMediumDIS(character)
    local baseRoll = ZombRand(1, 13)
    local outcome = ""
    local roll1, roll2, criticalMode = rollD6Pair()
    local isCritical, isCriticalFail, criticalSource = evaluateCriticalState(roll1, roll2, criticalMode)

    if isCriticalFail and not criticalSource then
        criticalSource = "snake_eyes"
    end
    if isCriticalFail then
        baseRoll = 1
    elseif isCritical then
        baseRoll = 12
    end

    if baseRoll >= 1 and baseRoll <= 3 then
        outcome = "Instant Death"
    elseif baseRoll >= 4 and baseRoll <= 9 then
        outcome = "Permanent Injury"
    elseif baseRoll >= 10 and baseRoll <= 12 then
        outcome = "Heavily Injured"
    end

    local result =
    {
        baseRoll = baseRoll,
        modifiers = 0,
        totalResult = baseRoll,
        outcome = outcome
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail, criticalSource)
    NWODiceUtils.sendRollResult(character, "Medium DIS", result)
end

function NWODiceRollUtils.rollDeathZoneDIS(character)
    local baseRoll = ZombRand(1, 13)
    local outcome = ""
    local roll1, roll2, criticalMode = rollD6Pair()
    local isCritical, isCriticalFail, criticalSource = evaluateCriticalState(roll1, roll2, criticalMode)

    if isCriticalFail and not criticalSource then
        criticalSource = "snake_eyes"
    end
    if isCriticalFail then
        baseRoll = 1
    elseif isCritical then
        baseRoll = 12
    end

    if baseRoll >= 1 and baseRoll <= 4 then
        outcome = "Instant Death"
    elseif baseRoll >= 5 and baseRoll <= 12 then
        outcome = "Permanent Injury"
    end

    local result =
    {
        baseRoll = baseRoll,
        modifiers = 0,
        totalResult = baseRoll,
        outcome = outcome
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail, criticalSource)
    NWODiceUtils.sendRollResult(character, "Death Zone DIS", result)
end

function NWODiceRollUtils.rollInjury(character, number)
    local modifiers = 0
    local totalResult = 0

    local baseRoll = ZombRand(1, 21)
    local roll1, roll2, criticalMode = rollD6Pair()
    local isCritical, isCriticalFail, criticalSource = evaluateCriticalState(roll1, roll2, criticalMode)

    modifiers = modifiers + (tonumber(number) or 0)

    if isCriticalFail and not criticalSource then
        criticalSource = "snake_eyes"
    end

    local injury = nil
    if isCriticalFail then
        baseRoll = 1
        totalResult = 0
        injury = "Blind"
    elseif isCritical then
        baseRoll = 20
        totalResult = 21
        injury = "Battle-Hardened"
    else
        totalResult = baseRoll + modifiers
        injury = NWODiceMaps.InjuriesMap[totalResult]

        if totalResult < 1 then
            injury = "Blind"
        elseif totalResult > 20 then
            injury = "Battle-Hardened"
        end
    end

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,
        injury = injury
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail, criticalSource)
    NWODiceUtils.sendRollResult(character, "Injury", result)
end

function NWODiceRollUtils.rollNimble(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0
    local isCritical = false
    local isCriticalFail = false

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local nimblePerkLevel = character:getPerkLevel(Perks.Nimble)
    local nimblePerkModifier = math.floor(nimblePerkLevel / 2)
    modifiers = modifiers + nimblePerkModifier

    modifiers = modifiers + NWODiceRollUtils.getHelpModifier()

    totalResult = baseRoll + modifiers
    isCritical, isCriticalFail = evaluateCriticalState(roll1, roll2, criticalMode)

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Nimble", result)
end

function NWODiceRollUtils.rollStrength(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0
    local isCritical = false
    local isCriticalFail = false

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local strengthPerkLevel = character:getPerkLevel(Perks.Strength)
    local strengthPerkModifier = math.floor(strengthPerkLevel / 2)
    modifiers = modifiers + strengthPerkModifier

    modifiers = modifiers + NWODiceRollUtils.getHelpModifier()

    totalResult = baseRoll + modifiers
    isCritical, isCriticalFail = evaluateCriticalState(roll1, roll2, criticalMode)

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Strength", result)
end

function NWODiceRollUtils.rollFitness(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0
    local isCritical = false
    local isCriticalFail = false

    local roll1, roll2, criticalMode = rollD6Pair()
    baseRoll = roll1 + roll2

    local fitnessPerkLevel = character:getPerkLevel(Perks.Fitness)
    local fitnessPerkModifier = math.floor(fitnessPerkLevel / 2)
    modifiers = modifiers + fitnessPerkModifier

    modifiers = modifiers + NWODiceRollUtils.getHelpModifier()

    totalResult = baseRoll + modifiers
    isCritical, isCriticalFail = evaluateCriticalState(roll1, roll2, criticalMode)

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult
    }
    applyCriticalMetadata(result, criticalMode, isCritical, isCriticalFail)
    NWODiceUtils.sendRollResult(character, "Fitness", result)
end

return NWODiceRollUtils
