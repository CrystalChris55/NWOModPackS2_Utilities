if not getActivatedMods():contains("BTSE_Farming") then return end

require "Farming/farming_vegetableconf"

local veg = rawget(_G, "farming_vegetableconf")
if type(veg) ~= "table" then
    print("[NWOFarming] farming_vegetableconf not a table. Aborting vanilla strip.")
    return
end
local VANILLA_VEG = {
  Broccoli = true,
  Cabbages = true,
  Carrots = true,
  Potatoes = true,
  Radishes = true,
  ["Strawberry plant"] = true,
}

local props = veg.props or veg.vegetableConf or veg.vegetables
if type(props) == "table" then
    for k in pairs(VANILLA_VEG) do
        if props[k] ~= nil then props[k] = nil end
    end
else
    print("[NWOFarming] No props table found in farming_vegetableconf.")
end

local seedMap = veg.seeds or veg.seedTypeOfItem or veg.items or veg.seedType
if type(seedMap) == "table" then
    local VANILLA_SEEDS = {
        ["Base.BroccoliSeed"]=true,
        ["Base.CabbageSeed"]=true,
        ["Base.CarrotSeed"]=true,
        ["Base.PotatoSeed"]=true,
        ["Base.RadishSeed"]=true,
        ["Base.StrawberrySeed"]=true,
        ["Base.Strewberriesseed"]=true,
        ["Base.Strewberrieseeds"]=true,
        ["Base.TomatoSeed"]=true
    }
    for fullType in pairs(VANILLA_SEEDS) do
        if seedMap[fullType] ~= nil then seedMap[fullType] = nil end
    end
else
    print("[NWOFarming] No seed map table found in farming_vegetableconf.")
end

if type(veg.isSeedTypeKnown) == "function" then
    local _isKnown = veg.isSeedTypeKnown
    veg.isSeedTypeKnown = function(fullType)
        local r = _isKnown(fullType)
        if not r then return false end
        if type(r) == "string" and VANILLA_VEG[r] then return false end
        return r
    end
end
