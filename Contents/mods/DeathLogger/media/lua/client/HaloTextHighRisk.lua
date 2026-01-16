-- safe zones table
local knownSafeZones = {
    {2872, 962, 3536, 1194},
    {3021, 1253, 3141, 1349},
    {3537, 1079, 3600, 1152},
    {3600, 1152, 3709, 1190},
    {3231, 1483, 3287, 1539}, -- Pathfinder Outpost
    {9406, 17475, 10471, 17760}, -- Basements
}

-- Safe zone logic
local safeZones = {}
local function addSafeZone(x1, y1, x2, y2)
    safeZones[#safeZones + 1] = {
        minX = math.min(x1, x2),
        maxX = math.max(x1, x2),
        minY = math.min(y1, y2),
        maxY = math.max(y1, y2)
    }
end

local function inSafeZone(x, y)
    for _, z in ipairs(safeZones) do
        if x >= z.minX and x <= z.maxX and y >= z.minY and y <= z.maxY then
            return true
        end
    end
    return false
end

-- Load all known safe zones
for _, zone in ipairs(knownSafeZones) do
    addSafeZone(zone[1], zone[2], zone[3], zone[4])
end

-- Zone detection variables
local wasInSafeZone = false
local lastZoneChangeTime = 0
local lastDebugTime = 0
local HALO_COOLDOWN = 20
local HALO_DURATION = 500
local DEBUG_INTERVAL = 500

local function warnOnZoneTransition()
    local player = getSpecificPlayer(0)
    if not player or player:isDead() then return end
   
    local x, y = player:getX(), player:getY()
    local inZone = inSafeZone(x, y)
    local timeNow = getTimestampMs()
    
    -- Zone transition detection
    if not inZone and wasInSafeZone then
        if timeNow - lastZoneChangeTime > HALO_COOLDOWN then
            player:setHaloNote("Warning: You have left the Safe Zone.", 255, 64, 64, HALO_DURATION)
            lastZoneChangeTime = timeNow
        end
    end
   
    if inZone and not wasInSafeZone then
        if timeNow - lastZoneChangeTime > HALO_COOLDOWN then
            player:setHaloNote("You have entered the Safe Zone.", HALO_DURATION)
            lastZoneChangeTime = timeNow
        end
    end
    wasInSafeZone = inZone
end

Events.OnPlayerUpdate.Add(warnOnZoneTransition)