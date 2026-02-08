if isClient() then return end

local Json = require "WLR_Auto_json"

WLR_Auto = WLR_Auto or {}

--- @class WLR_Auto.Definition
--- @field id string
--- @field enabled boolean
--- @field range WLR_Auto.Range
--- @field containerChance number
--- @field itemChance number
--- @field itemCountToIgnore number
--- @field maxItems number
--- @field frequencyHours number
--- @field ignoredCategories table<string, boolean>
--- @field ignoredItems table<string, boolean>
--- @field gasFillChance number
--- @field gasFillRange number[]|nil
WLR_Auto.Definition = WLR_Auto.Definition or WLBaseObject:derive("Definition")

local function arrayToLookup(tbl)
    if not tbl then return {} end
    local lookup = {}
    for k, v in pairs(tbl) do
        if type(k) == "number" then
            lookup[v] = true
        else
            lookup[k] = v
        end
    end
    return lookup
end

--- @param src table
--- @return WLR_Auto.Definition
function WLR_Auto.Definition:new(src)
    local o = self:super()
    o.id = src.id or getRandomUUID()
    o.enabled = src.enabled
    o.range = WLR_Auto.Range:new(src.x1, src.y1, src.x2, src.y2)
    o.containerChance = src.containerChance ~= nil and src.containerChance or 1.0
    o.itemChance = src.itemChance ~= nil and src.itemChance or 1.0
    o.chanceLocked = src.chanceLocked ~= nil and src.chanceLocked or 500
    o.itemCountToIgnore = src.itemCountToIgnore or 10
    o.maxItems = src.maxItems or 30
    o.frequencyHours = src.frequencyHours or 168 -- 7 days
    o.ignoredCategories = arrayToLookup(src.ignoredCategories)
    o.ignoredItems = arrayToLookup(src.ignoredItems)
    o.gasFillChance = src.gasFillChance or 0
    o.gasFillRange = src.gasFillRange or {0, 0}
    return o
end

--- @param self WLR_Auto.Definition
--- @param range WLR_Auto.Range
--- @return boolean
function WLR_Auto.Definition:intersects(range)
    return range:intersects(self.range)
end

--- @param self WLR_Auto.Definition
--- @param range WLR_Auto.Range
--- @return WLR_Auto.Range
function WLR_Auto.Definition:getOverlap(range)
    return range:intersection(self.range)
end