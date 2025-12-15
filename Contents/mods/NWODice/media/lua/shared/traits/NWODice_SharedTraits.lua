--New costs
local newCosts = {
    ["Organized"] = 2,
    ["Disorganized"] = -1,
    ["Dextrous"] = 2,
    ["AllThumbs"] = -1,
    ["Illiterate"] = -2,
    ["FastReader"] = 1,
    ["SlowReader"] = -1,
    ["IronGut"] = 2,
    ["WeakStomach"] = -1,
    ["SpeedDemon"] = 1,
    ["SundayDriver"] = -1,
    ["Agoraphobic"] = -1,
    ["Claustophobic"] = -1,
    ["FastLearner"] = 2,
    ["SlowLearner"] = -1,
    ["LightEater"] = 2,
    ["HeartyAppitite"] = -1,
    ["NightVision"] = 2,
    ["EagleEyed"] = 3,
    ["KeenHearing"] = 2,
    ["ShortSighted"] = -2,
    ["HardOfHearing"] = -2,
    ["Deaf"] = -4,
    ["Graceful"] = 1,
    ["Inconspicuous"] = 1,
    ["Conspicuous"] = -1,
    ["Clumsy"] = -1,
    ["AdrenalineJunkie"] = 2,
    ["Pacifist"] = -3,
    ["Brave"] = 2,
    ["Hemophobic"] = -1,
    ["Cowardly"] = -2,
    ["Outdoorsman"] = 2,
    ["Smoker"] = -1,
    ["FastHealer"] = 2,
    ["SlowHealer"] = -1,
    ["Resilient"] = 2,
    ["Thinskinned"] = -2,
    ["ProneToIllness"] = -1,
    ["ThickSkinned"] = 2,
    ["HighThirst"] = -2,
    ["LowThirst"] = 2,
    ["Herbalist"] = 1,
}

--Removed traits
local removedTraits =
{
    ["NeedsLessSleep"] = true, --Wakeful
    ["Fishing"] = true,        --Angler
    ["BaseballPlayer"] = true,
    ["FirstAid"] = true,
    ["Gardener"] = true,
    ["Lucky"] = true,
    ["Nutritionist"] = true,
    ["Nutritionist2"] = true,
    ["Jogger"] = true,
    ["Tailor"] = true,
    ["Mechanics"] = true,
    ["Gymnast"] = true,
    ["Brawler"] = true,
    ["Cook"] = true,
    ["Formerscout"] = true,
    ["Hiker"] = true,
    ["Handy"] = true,
    ["Hunter"] = true,
    ["NeedsMoreSleep"] = true, --Sleepyhead
    ["Unlucky"] = true,
    ["Asthmatic"] = true,
    ["Overweight"] = true,
    ["Insomniac"] = true, --Restless Sleeper
    ["Underweight"] = true,
    ["Obese"] = true,
    ["Very Underweight"] = true,
    -- Removed Passive Traits
     ["Strong"] = true,
     ["Fit"] = true,
     ["Weak"] = true,
     ["Unfit"] = true,
     ["Feeble"] = true,
     ["Out of Shape"] = true,
     ["Stout"] = true,
     ["Athletic"] = true,
}

-- Create a namespace for your mod
local modifiedCosts = {} -- Table to hold new cost values by trait type

-- Function to change a trait's cost.
local function setTraitCost(trait, newCost)
    local traitType = trait:getType()
    modifiedCosts[traitType] = newCost
end

-- Override the getCost method so it returns our modified cost if available.
local traitClass = Trait.class
local metatable = __classmetatables[traitClass].__index
local old_getCost = metatable.getCost

metatable.getCost = function(self)
    local traitType = self:getType()
    if modifiedCosts[traitType] ~= nil then
        return modifiedCosts[traitType]
    else
        return old_getCost(self)
    end
end

local old_getRightLabel = metatable.getRightLabel
metatable.getRightLabel = function(self)
    local traitType = self:getType()
    if modifiedCosts[traitType] then
        local cost = modifiedCosts[traitType]
        local label = (cost > 0 and "-" or cost < 0 and "+" or "")
        return label .. math.abs(cost)
    else
        return old_getRightLabel(self)
    end
end

local function OverrideTraits()
    trait = TraitFactory.getTrait("Desensitized")
    trait:setRemoveInMP(true)
    TraitFactory.addTrait("Desensitized", getText("UI_trait_Desensitized"), 3, getText("UI_trait_DesensitizedDesc"),
        false);
    TraitFactory.setMutualExclusive("Desensitized", "Hemophobic");
    TraitFactory.setMutualExclusive("Desensitized", "Cowardly");
    TraitFactory.setMutualExclusive("Desensitized", "Brave");
    TraitFactory.setMutualExclusive("Desensitized", "Agoraphobic");
    TraitFactory.setMutualExclusive("Desensitized", "Claustophobic");
    TraitFactory.setMutualExclusive("Desensitized", "AdrenalineJunkie");

    for traitName, _ in pairs(removedTraits) do
        if TraitFactory.getTrait(traitName) then
            trait = TraitFactory.getTrait(traitName)
            trait:setRemoveInMP(true)
            print("Removed trait: " .. traitName)
        else
            print("Warning: Trait not found for removal: " .. traitName)
        end
    end

    for traitType, newCost in pairs(newCosts) do
        trait = TraitFactory.getTrait(traitType)
        if trait then
            setTraitCost(trait, newCost)
            print("Overrided trait cost for trait:" .. traitType)
        else
            print("Warning: Trait not found for cost override: " .. traitType)
        end
    end
end


Events.OnGameBoot.Add(OverrideTraits)