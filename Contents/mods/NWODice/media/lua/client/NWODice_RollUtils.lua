local NWODiceRollUtils = {}
local NWODiceModifiers = require("NWODice_Modifiers")
local NWODiceUtils = require("NWODice_Utils")
local NWODiceMaps = require("NWODice_Maps")
local NWODiceEnvironment = require("NWODice_WeatherPenalties")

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

function NWODiceRollUtils.rollInitiative(character)
    local baseRoll = 0
    local modifiers = 0

    -- 1- Dice Roll
    local roll1 = ZombRand(1, 7)
    local roll2 = ZombRand(1, 7)
    baseRoll = roll1 + roll2

    -- 2- Traits modifiers
    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "INI")
    modifiers = modifiers + traitsModifiers

    -- 3- Half of nimble level
    local nimbleLevel = character:getPerkLevel(Perks.Nimble)
    local nimbleModifier = math.floor(nimbleLevel / 2)
    modifiers = modifiers + nimbleModifier

    -- 4- Armour Modifier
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

    local totalResult = baseRoll + modifiers

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult
    }
    NWODiceUtils.sendRollResult(character, "Initiative", result)
end

function NWODiceRollUtils.rollMeleeAttack(character)
    local baseRoll = 0
    local modifiers = 0
    local isCritical = false
    local damage = 0

    -- 1- Dice Roll
    local roll1 = ZombRand(1, 7)
    local roll2 = ZombRand(1, 7)
    baseRoll = roll1 + roll2

    -- 2- Traits Modifiers
    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "MATK")
    modifiers = modifiers + traitsModifiers

    -- 3- Strength Modifiers
    local strengthMod = NWODiceUtils.getStrengthMultiplier(character)
    modifiers = modifiers + strengthMod.MATK

    -- 4- Weapon type modifier. If no weapon, use Nimble as fallback
    local weapon = character:getPrimaryHandItem()
    local mainCategory = nil
    local perk = Perks.Nimble -- default fallback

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

    -- Get the player's skill level in the chosen perk
    local weaponPerkLevel = character:getPerkLevel(perk)
    local weaponPerkModifier = math.floor(weaponPerkLevel / 2)
    modifiers = modifiers + weaponPerkModifier

-- 5- Damage and Critical Logic
-- Per-item damage overrides by full type (module.name)
-- Each entry can replace the baseline damage and define custom crit rules.
local MELEE_DAMAGE_OVERRIDES = {
    ["Base.Machete"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["Base.HandAxe"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["Base.StoneAxe"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["BCGTools.RancherMachete"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["BCGTools.KukriMachete"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["SOMW.MilitaryMachete"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["SOMW.HookMachete"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["SOMW.Kukri"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["BCGTools.SplittingAxe"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["BCGTools.HandHatchet"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["SOMW.CampingHatchet"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["SWeapons.SalvagedClimbingAxe"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["SWeapons.TireIronAxe"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["SWeapons.ScrapMachete"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["IvyMod.SheetMachete"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["IvyMod.MacheteHacker"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["IvyMod.Jian"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["IvyMod.Sabrecheap"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
    ["IvyMod.Sabre"] = {
        base = 3,
        critBonus = 2,
        critPairs = { {6,6} },
        replace = true
    },
}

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

local isCritical = false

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
        local ov = fullType and MELEE_DAMAGE_OVERRIDES[fullType] or nil

        if ov and ov.replace then
            damage = ov.base or 0
            if matchesCrit(roll1, roll2, ov.critPairs) then
                damage = damage + (ov.critBonus or 0)
                isCritical = true
            end

        else
            -- Baseline Logic for non-defined items.
            if mainCategory == "Spear" then
                damage = 2
                if roll1 == 6 and roll2 == 6 then
                    damage = damage + 1
                    isCritical = true
                end
            else
                if weapon:isTwoHandWeapon() then
                    damage = 3
                    if (roll1 == 5 and roll2 == 5) or (roll1 == 6 and roll2 == 6) then
                        damage = damage + 1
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
        -- Bare-handed fallback
        damage = 1
        if roll1 == 6 and roll2 == 6 then
            damage = damage + 1
            isCritical = true
        end
    end
end


    -- 6- Modifier based on injury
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
    end

    local totalResult = baseRoll + modifiers

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,
        isCritical = isCritical,
        damage = damage
    }
    NWODiceUtils.sendRollResult(character, "Melee Attack", result)
end

function NWODiceRollUtils.rollMeleeDefence(character)
    local baseRoll = 0
    local modifiers = 0

    -- 1- Dice Roll
    local roll1 = ZombRand(1, 7)
    local roll2 = ZombRand(1, 7)
    baseRoll = roll1 + roll2

    -- 2- Traits Modifiers
    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "MDEF")
    modifiers = modifiers + traitsModifiers

    -- 3- Strength Modifiers
    local strengthMod = NWODiceUtils.getStrengthMultiplier(character)
    modifiers = modifiers + strengthMod.MDEF

    -- 4- Weapon type modifier. If no weapon, use Nimble as fallback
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

    -- 5- Modifier based on injury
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
    end

    local totalResult = baseRoll + modifiers

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult
    }
    NWODiceUtils.sendRollResult(character, "Melee Defence", result)
end

-- Per-item ranged damage overrides by full type (module.name)
-- Each entry can replace the baseline damage and define custom crit rules.
local RANGED_DAMAGE_OVERRIDES = {
    ["Base.M60"] = {
        base = 5,                 -- damage on a non-crit
        critBonus = 2,            -- how much to add on a crit
        critPairs = { {6,6} },    -- which dice pairs count as crits
        replace = true            -- if true, skip baseline weapon-type logic entirely
    },
}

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
    local totalPenalty = 0  -- ensure defined even if weapon checks fail

    local weapon = character and character:getPrimaryHandItem() or nil
    if weapon and weapon.isAimedFirearm and weapon:isAimedFirearm() then
        -- 1- Dice Roll
        local roll1 = ZombRand(1, 7)
        local roll2 = ZombRand(1, 7)
        baseRoll = roll1 + roll2

        -- 2- Traits Modifiers
        local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "RATK")
        modifiers = modifiers + (traitsModifiers or 0)

        -- 3- Aiming level modifier
        local aimingPerkLevel = character:getPerkLevel(Perks.Aiming) or 0
        local aimingPerkModifier = math.floor(aimingPerkLevel / 2)
        modifiers = modifiers + aimingPerkModifier

        -- 4- Gun type modifier (baseline)
        local fullType = weapon.getFullType and weapon:getFullType()
        local ov = fullType and RANGED_DAMAGE_OVERRIDES[fullType] or nil

        if ov and ov.replace then
            -- Use override exclusively
            damage = ov.base or 0
            if matchesCrit(roll1, roll2, ov.critPairs) then
                damage = damage + (ov.critBonus or 0)
                isCritical = true
            end
        else
            -- Baseline weapon-type logic
            local weaponType = WeaponType.getWeaponType(weapon)
            if weaponType == WeaponType.firearm then
                damage = 4
                if (roll1 == 6 and roll2 == 6) then
                    damage = damage + 2
                    isCritical = true
                end
            elseif weaponType == WeaponType.handgun then
                damage = 3
                if (roll1 == 6 and roll2 == 6) then
                    damage = damage + 1
                    isCritical = true
                end
            else
                if NWODiceMaps.AssaultRifles[fullType] then
                    damage = 4
                    if (roll1 == 5 and roll2 == 5) or (roll1 == 6 and roll2 == 6) then
                        damage = damage + 2
                        isCritical = true
                    end
                elseif NWODiceMaps.Crossbows[fullType] then
                    damage = 4
                    if (roll1 == 6 and roll2 == 6) then
                        damage = damage + 1
                        isCritical = true
                    end
                elseif NWODiceMaps.Flamethrowers[fullType] then
                    damage = 4
                    if (roll1 == 5 and roll2 == 5) or (roll1 == 6 and roll2 == 6) then
                        damage = damage + 4
                        isCritical = true
                    end
                end
            end

            -- Optional additive override: tweak baseline instead of replacing it
            if ov and not ov.replace then
                if ov.base then
                    damage = ov.base -- treat as baseline replacement but still allow custom crit below
                end
                if matchesCrit(roll1, roll2, ov.critPairs) then
                    damage = damage + (ov.critBonus or 0)
                    isCritical = true
                end
            end
        end

        -- 5- Modifier based on injury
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

        -- 6- Flat -2 modifier if both movement and action are turned on
        if instance then
            local movementButton = instance.movementToggleButton
            local actionButton = instance.actionToggleButton
            if movementButton and actionButton and movementButton.isToggledOn and actionButton.isToggledOn then
                modifiers = modifiers - 2
            end
        end

        -- 7- Environmental Penalties (Light + Weather)
        local weatherPenalty = NWODiceEnvironment.getWeatherPenalty(character) or 0
        local lightPenalty = NWODiceEnvironment.getLightLevelPenalty(character) or 0
        totalPenalty = math.ceil((weatherPenalty + lightPenalty) * 2)
        modifiers = modifiers - totalPenalty

        totalResult = baseRoll + modifiers
    end

    local result = {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,
        isCritical = isCritical,
        damage = damage,
        environmentalPenalty = totalPenalty
    }
    NWODiceUtils.sendRollResult(character, "Ranged Attack", result)
end


function NWODiceRollUtils.rollRangedDefense(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0

    -- 1- Dice Roll
    local roll1 = ZombRand(1, 7)
    local roll2 = ZombRand(1, 7)
    baseRoll = roll1 + roll2

    -- 2- Traits Modifiers
    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "RDEF")
    modifiers = modifiers + traitsModifiers

    -- 3- Cover state modifier
    local instance = ISNWODicePanelUI.instance
    if instance then
        local inCover = instance.coverTickBox.selected[1]
        if inCover then
            modifiers = modifiers + 6
        end
    end

    -- 4- Modifier based on injury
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

    totalResult = baseRoll + modifiers

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,

    }
    NWODiceUtils.sendRollResult(character, "Ranged Defense", result)
end

function NWODiceRollUtils.rollHiding(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0

    -- 1- Dice Roll
    local roll1 = ZombRand(1, 7)
    local roll2 = ZombRand(1, 7)
    baseRoll = roll1 + roll2

    -- 2- Traits Modifiers
    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "STL")
    modifiers = modifiers + traitsModifiers

    -- 3- Sneaking Level Modifier
    local sneakPerkLevel = character:getPerkLevel(Perks.Sneak)
    local sneakPerkModifier = math.floor(sneakPerkLevel / 2)
    modifiers = modifiers + sneakPerkModifier

    -- 4 Environmental Bonuses (Calculated from penalties)
    local weatherPenalty = NWODiceEnvironment.getWeatherPenalty(character)
    local lightPenalty = NWODiceEnvironment.getLightLevelPenalty(character)
    local totalBonus = math.ceil((weatherPenalty + lightPenalty) * 2)
    modifiers = modifiers + totalBonus

    totalResult = baseRoll + modifiers

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,

    }
    NWODiceUtils.sendRollResult(character, "Hiding", result)
end

function NWODiceRollUtils.rollPerception(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0

    -- 1- Dice Roll
    local roll1 = ZombRand(1, 7)
    local roll2 = ZombRand(1, 7)
    baseRoll = roll1 + roll2

    -- 2- Traits Modifiers
    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "PER")
    modifiers = modifiers + traitsModifiers
    

    -- 3- +2 Flat Modifier
    modifiers = modifiers + 2

     
    -- 5- Final Result
    totalResult = baseRoll + modifiers

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,

    }
    NWODiceUtils.sendRollResult(character, "Perception", result)
end

function NWODiceRollUtils.rollSkill(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0
    local skillText = "ERROR: SKILL NOT FOUND"

    -- 1- Dice Roll
    local roll1 = ZombRand(1, 7)
    local roll2 = ZombRand(1, 7)
    baseRoll = roll1 + roll2

    -- 2- Half selected skill modifier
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

        totalResult = baseRoll + modifiers


        local result =
        {
            baseRoll = baseRoll,
            modifiers = modifiers,
            totalResult = totalResult,

        }
        NWODiceUtils.sendRollResult(character, skillText, result)
    end
end

function NWODiceRollUtils.rollRobustness(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0

    -- 1- Dice Roll
    local roll1 = ZombRand(1, 7)
    local roll2 = ZombRand(1, 7)
    baseRoll = roll1 + roll2

    -- 2- Traits Modifiers
    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "ROB")
    modifiers = modifiers + traitsModifiers

    -- 3- Sneaking Level Modifier
    local sneakingPerkLevel = character:getPerkLevel(Perks.Fitness)
    local sneakingPerkModifier = math.floor(sneakingPerkLevel / 2)
    modifiers = modifiers + sneakingPerkModifier

    totalResult = baseRoll + modifiers

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,

    }
    NWODiceUtils.sendRollResult(character, "Robustness", result)
end

function NWODiceRollUtils.rollResolve(character)
    local baseRoll = 0
    local modifiers = 0
    local totalResult = 0

    -- 1- Dice Roll
    local roll1 = ZombRand(1, 7)
    local roll2 = ZombRand(1, 7)
    baseRoll = roll1 + roll2

    -- 2- Traits Modifiers
    local traitsModifiers = NWODiceRollUtils.getTraitsModifer(character, "RSV")
    modifiers = modifiers + traitsModifiers

    -- 3- +3 flat modifier
    modifiers = modifiers + 3

    totalResult = baseRoll + modifiers

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,

    }
    NWODiceUtils.sendRollResult(character, "Resolve", result)
end


function NWODiceRollUtils.rollNormalDIS(character)
    local baseRoll = ZombRand(1, 13)
    local outcome = ""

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
    NWODiceUtils.sendRollResult(character, "Normal DIS", result)
end

function NWODiceRollUtils.rollMediumDIS(character)
    local baseRoll = ZombRand(1, 13)
    local outcome = ""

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
    NWODiceUtils.sendRollResult(character, "Medium DIS", result)
end

function NWODiceRollUtils.rollDeathZoneDIS(character)
    local baseRoll = ZombRand(1, 13)
    local outcome = ""

    if baseRoll >= 1 and baseRoll <= 6 then
        outcome = "Instant Death"
    elseif baseRoll >= 7 and baseRoll <= 12 then
        outcome = "Permanent Injury"
    end

    local result =
    {
        baseRoll = baseRoll,
        modifiers = 0,
        totalResult = baseRoll,
        outcome = outcome
    }
    NWODiceUtils.sendRollResult(character, "Death Zone DIS", result)
end

function NWODiceRollUtils.rollInjury(character, number)
    local modifiers = 0
    local totalResult = 0

    -- 1- Dice Roll
    local baseRoll = ZombRand(1, 21)

    -- 2- Modifiers
    modifiers = modifiers + number

    totalResult = baseRoll + modifiers

    -- 3- Get mapped injury
    local injury = NWODiceMaps.InjuriesMap[totalResult]

    if totalResult < 1 then
        injury = "Blind"
    elseif totalResult > 20 then
        injury = "Battle-Hardened"
    end

    local result =
    {
        baseRoll = baseRoll,
        modifiers = modifiers,
        totalResult = totalResult,
        injury = injury
    }
    NWODiceUtils.sendRollResult(character, "Injury", result)
end

return NWODiceRollUtils