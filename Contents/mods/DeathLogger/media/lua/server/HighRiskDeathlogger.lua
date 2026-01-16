local safeZones = {}

local function addSafeZone(x1, y1, x2, y2)
    safeZones[#safeZones + 1] = {
        minX = math.min(x1, x2),
        maxX = math.max(x1, x2),
        minY = math.min(y1, y2),
        maxY = math.max(y1, y2)
    }
end

-- Defined safe zones.
addSafeZone(2872, 962, 3536, 1194)
addSafeZone(3021, 1253, 3141, 1349)
addSafeZone(3537, 1079, 3600, 1152)
addSafeZone(3600, 1152, 3664, 1190)
addSafeZone(9406, 17475, 10471, 17760)
addSafeZone(3231, 1483, 3287, 1539)

local function inSafeZone(x, y)
    for _, z in ipairs(safeZones) do
        if x >= z.minX and x <= z.maxX
        and y >= z.minY and y <= z.maxY then
            return true
        end
    end
    return false
end

local LOGGER_NAME = "HighRiskDeathLog"

local function logHighRiskDeath(player, x, y, z)
    local d         = player:getDescriptor()
    local username  = player:getUsername()                 or "UnknownUser"
    local forename  = d and d:getForename()                or "UnknownFirst"
    local surname   = d and d:getSurname()                 or "UnknownLast"
    local ts        = os.date("%Y-%m-%d %H:%M:%S")

    local line = string.format(
        "[%s][%s][%s %s][HighRiskDeath][%d,%d,%d] Player died outside safe zone",
        ts, username, forename, surname, x, y, z)

    if ISLogSystem then
        if isClient() then
            ISLogSystem.sendLog(player, LOGGER_NAME, line)
        else
            ISLogSystem.writeLog(player, {loggerName = LOGGER_NAME, logText = line})
        end
    else
        writeLog(LOGGER_NAME, line)
    end
end

local function onPlayerDeath(player)
    if not player then return end
    local x, y, z = player:getX(), player:getY(), player:getZ()
    -- Log death if player is NOT in safe zone
    if not inSafeZone(x, y) then
        logHighRiskDeath(player, x, y, z)
        print(("High-risk death logged for %s @ %d,%d,%d")
              :format(username or "Unknown", x, y, z))
    end
end

Events.OnPlayerDeath.Add(onPlayerDeath)