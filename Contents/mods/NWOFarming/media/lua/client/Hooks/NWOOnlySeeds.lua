require "Farming/ISUI/ISFarmingMenu"

BTSE = BTSE or {}
BTSE.Farming = BTSE.Farming or {}
BTSE.Farming.customCrops = BTSE.Farming.customCrops or {}

local allowed = {}
for _, cfg in pairs(BTSE.Farming.customCrops) do
    if type(cfg) == "table" and cfg.seedItemType then
        allowed[cfg.seedItemType] = true
    end
end

local function isAllowedSeed(item)
    return item and allowed[item:getFullType()] == true
end

local _createSeedGroupItems = BTSE.Farming.createSeedGroupContextMenuItems
if type(_createSeedGroupItems) == "function" then
    BTSE.Farming.createSeedGroupContextMenuItems = function(targetMenu, groupedItems, playerObj, furrow, square)
        local filtered = {_count = 0}
        for k, v in pairs(groupedItems or {}) do
            if k ~= "_count" and type(v) == "table" then
                local keep = {}
                for i = 1, #v do
                    if isAllowedSeed(v[i]) then keep[#keep+1] = v[i] end
                end
                if #keep > 0 then
                    filtered[k] = keep
                    filtered._count = filtered._count + 1
                end
            end
        end
        if filtered._count == 0 then return end
        return _createSeedGroupItems(targetMenu, filtered, playerObj, furrow, square)
    end
else
    print("[NWOFarming] BTSE.Farming.createSeedGroupContextMenuItems missing. Menu filter not patched.")
end
