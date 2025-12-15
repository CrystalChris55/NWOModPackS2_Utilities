local NWODiceEnvironment = {}

function NWODiceEnvironment.getWeatherPenalty(character)

    if not character then
        return 0 
    end
    
    local square = character:getCurrentSquare()

    if not square then
        return 0 
    end

    if not square:isOutside() then 
        return 0
    end

    --

    local weatherPenalty = 0
    local climateManager = getClimateManager()
    
    local fogLevel = climateManager:getFogIntensity()
    local rainLevel = climateManager:getPrecipitationIntensity()
    weatherPenalty = rainLevel + fogLevel

    -- [[ Snow can add up to 25% ]]
    local snowLevel = math.min(climateManager:getSnowStrength(), 1)
    weatherPenalty = weatherPenalty + (snowLevel / 4)

    weatherPenalty = math.min(weatherPenalty, 3)
    return weatherPenalty

end

function NWODiceEnvironment.getLightLevelPenalty(character)

    if not character then
        return 0 
    end
    
    local square = character:getCurrentSquare()

    if not square then
        return 0
    end

    --

    local lightPenalty = 0
    local climateManager = getClimateManager()

    local lightLevel = square:getLightLevel(character:getPlayerNum())
    local dayLightStrength = climateManager:getDayLightStrength()

    -- [[ If light is 80% then make it 100% ]]
    if lightLevel > 0.8 then
        lightLevel = 1
    end

    if square:isOutside() then
        lightPenalty = math.max(dayLightStrength, lightLevel)
    else
        lightPenalty = math.min(lightLevel, 1)
    end

    lightPenalty = 1 - lightPenalty
    return lightPenalty

end

return NWODiceEnvironment