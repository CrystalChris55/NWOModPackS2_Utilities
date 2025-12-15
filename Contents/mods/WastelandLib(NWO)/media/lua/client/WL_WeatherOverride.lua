if not isClient() then return end

-- Initialize the WeatherOverride module
WL_WeatherOverride = WL_WeatherOverride or {}

-- Climate manager constants
local FLOAT_DESATURATION = 0
local FLOAT_GLOBAL_LIGHT_INTENSITY = 1
local FLOAT_NIGHT_STRENGTH = 2
local FLOAT_PRECIPITATION_INTENSITY = 3
local FLOAT_TEMPERATURE = 4
local FLOAT_FOG_INTENSITY = 5
local FLOAT_WIND_INTENSITY = 6
local FLOAT_WIND_ANGLE_INTENSITY = 7
local FLOAT_CLOUD_INTENSITY = 8
local FLOAT_AMBIENT = 9
local FLOAT_VIEW_DISTANCE = 10
local FLOAT_DAYLIGHT_STRENGTH = 11
local FLOAT_HUMIDITY = 12
local COLOR_GLOBAL_LIGHT = 0
local COLOR_NEW_FOG = 1
local BOOL_IS_SNOW = 0

-- Data structures to track overrides
-- Format: overrides[type][key] = { value = value, timestamp = timestamp }
WL_WeatherOverride.overrides = {}
-- Format: activeOverrides[type] = { key = key, value = value }
WL_WeatherOverride.activeOverrides = {}

-- Weather types
WL_WeatherOverride.WEATHER_TYPES = {
    "Wind",
    "Clouds",
    "Fog",
    "Precipitation",
    "Temperature",
    "Darkness",
    "Desaturation",
    "Light"
}

-- Initialize the overrides tables
for _, weatherType in ipairs(WL_WeatherOverride.WEATHER_TYPES) do
    WL_WeatherOverride.overrides[weatherType] = {}
end

-----------------------------------------------------------
-- API Functions
-----------------------------------------------------------

--- Sets a weather override with the specified key
--- @param key string A unique identifier for the mod setting the override
--- @param weatherType string The type of weather override (Wind, Clouds, Fog, etc.)
--- @param value table The value to set for the override, format depends on weatherType:
---   - Wind: { intensity = number } (0.0 to 1.0)
---   - Clouds: { intensity = number } (0.0 to 1.0)
---   - Fog: { intensity = number } (0.0 to 1.0)
---   - Precipitation: { intensity = number, isSnow = boolean } (intensity 0.0 to 1.0)
---   - Temperature: { value = number } (in Celsius)
---   - Darkness: { value = number } (0.0 to 1.0)
---   - Desaturation: { value = number } (0.0 to 1.0)
---   - Light: { intR = number, intG = number, intB = number, intA = number, 
---              extR = number, extG = number, extB = number, extA = number } (0-255)
function WL_WeatherOverride.SetOverride(key, weatherType, value)
    if not key or not weatherType or not value then
        print("WL_WeatherOverride.SetOverride: Missing required parameters")
        return false
    end
    
    -- Validate weather type
    if not WL_WeatherOverride.IsValidWeatherType(weatherType) then
        print("WL_WeatherOverride.SetOverride: Invalid weather type: " .. weatherType)
        return false
    end
    
    -- Validate value based on weather type
    if not WL_WeatherOverride.IsValidValue(weatherType, value) then
        print("WL_WeatherOverride.SetOverride: Invalid value for weather type: " .. weatherType)
        return false
    end
    
    -- Store the override with current timestamp
    WL_WeatherOverride.overrides[weatherType][key] = {
        value = value,
        timestamp = getTimestampMs()
    }
    
    -- Update active override if this is now the most recent
    WL_WeatherOverride.UpdateActiveOverride(weatherType)
    
    return true
end

--- Unsets a weather override with the specified key
--- @param key string The identifier for the mod that set the override
--- @param weatherType string The type of weather override to unset
function WL_WeatherOverride.UnsetOverride(key, weatherType)
    if not key or not weatherType then
        print("WL_WeatherOverride.UnsetOverride: Missing required parameters")
        return false
    end
    
    -- Validate weather type
    if not WL_WeatherOverride.IsValidWeatherType(weatherType) then
        print("WL_WeatherOverride.UnsetOverride: Invalid weather type: " .. weatherType)
        return false
    end
    
    -- Remove the override
    WL_WeatherOverride.overrides[weatherType][key] = nil
    
    -- Update active override
    WL_WeatherOverride.UpdateActiveOverride(weatherType)
    
    return true
end

--- Unsets all weather overrides set by a specific key
--- @param key string The identifier for the mod that set the overrides
function WL_WeatherOverride.UnsetAllOverrides(key)
    if not key then
        print("WL_WeatherOverride.UnsetAllOverrides: Missing required parameter")
        return false
    end
    
    -- Remove all overrides for this key
    for weatherType, _ in pairs(WL_WeatherOverride.overrides) do
        WL_WeatherOverride.overrides[weatherType][key] = nil
        WL_WeatherOverride.UpdateActiveOverride(weatherType)
    end
    
    return true
end

--- Sets multiple weather overrides at once with the specified key
--- @param key string A unique identifier for the mod setting the overrides
--- @param overrides table A table of weather overrides where keys are weather types and values are the override values
--- @return boolean True if all overrides were set successfully, false otherwise. If false, some values may still have been set.
function WL_WeatherOverride.SetBulkOverrides(key, overrides)
    if not key or not overrides then
        print("WL_WeatherOverride.SetBulkOverrides: Missing required parameters")
        return false
    end
    
    if type(overrides) ~= "table" then
        print("WL_WeatherOverride.SetBulkOverrides: Overrides must be a table")
        return false
    end
    
    local timestamp = getTimestampMs()
    local success = true
    
    -- Process each override
    for weatherType, value in pairs(overrides) do
        local isValid = true
        
        -- Validate weather type
        if not WL_WeatherOverride.IsValidWeatherType(weatherType) then
            print("WL_WeatherOverride.SetBulkOverrides: Invalid weather type: " .. weatherType)
            success = false
            isValid = false
        end
        
        -- Validate value based on weather type
        if isValid and not WL_WeatherOverride.IsValidValue(weatherType, value) then
            print("WL_WeatherOverride.SetBulkOverrides: Invalid value for weather type: " .. weatherType)
            success = false
            isValid = false
        end
        
        -- Only store and update if valid
        if isValid then
            -- Store the override with current timestamp
            WL_WeatherOverride.overrides[weatherType][key] = {
                value = value,
                timestamp = timestamp
            }
            
            -- Update active override if this is now the most recent
            WL_WeatherOverride.UpdateActiveOverride(weatherType)
        end
    end
    
    return success
end

--- Gets the currently active override for a specific type
--- @param weatherType string The type of weather override
--- @return table|nil The active override value or nil if none is active
function WL_WeatherOverride.GetActiveOverride(weatherType)
    if not weatherType then
        print("WL_WeatherOverride.GetActiveOverride: Missing required parameter")
        return nil
    end
    
    -- Validate weather type
    if not WL_WeatherOverride.IsValidWeatherType(weatherType) then
        print("WL_WeatherOverride.GetActiveOverride: Invalid weather type: " .. weatherType)
        return nil
    end
    
    local activeOverride = WL_WeatherOverride.activeOverrides[weatherType]
    if activeOverride then
        return activeOverride.value
    end
    
    return nil
end

-----------------------------------------------------------
-- Internal Functions
-----------------------------------------------------------

--- Checks if a weather type is valid
--- @param weatherType string The weather type to check
--- @return boolean True if valid, false otherwise
function WL_WeatherOverride.IsValidWeatherType(weatherType)
    for _, validType in ipairs(WL_WeatherOverride.WEATHER_TYPES) do
        if weatherType == validType then
            return true
        end
    end
    return false
end

--- Validates a value based on the weather type
--- @param weatherType string The type of weather
--- @param value table The value to validate
--- @return boolean True if valid, false otherwise
function WL_WeatherOverride.IsValidValue(weatherType, value)
    if weatherType == "Wind" or weatherType == "Clouds" or weatherType == "Fog" then
        return value.intensity ~= nil and type(value.intensity) == "number"
    elseif weatherType == "Precipitation" then
        return value.intensity ~= nil and type(value.intensity) == "number" and
               value.isSnow ~= nil and type(value.isSnow) == "boolean"
    elseif weatherType == "Temperature" or weatherType == "Darkness" or weatherType == "Desaturation" then
        return value.value ~= nil and type(value.value) == "number"
    elseif weatherType == "Light" then
        return value.intR ~= nil and value.intG ~= nil and value.intB ~= nil and value.intA ~= nil and
               value.extR ~= nil and value.extG ~= nil and value.extB ~= nil and value.extA ~= nil
    end
    return false
end

--- Updates the active override for a specific weather type
--- @param weatherType string The type of weather override
function WL_WeatherOverride.UpdateActiveOverride(weatherType)
    local overridesForType = WL_WeatherOverride.overrides[weatherType]
    local mostRecentKey = nil
    local mostRecentTimestamp = 0
    local mostRecentValue = nil
    
    -- Find the most recent override
    for key, override in pairs(overridesForType) do
        if override.timestamp > mostRecentTimestamp then
            mostRecentKey = key
            mostRecentTimestamp = override.timestamp
            mostRecentValue = override.value
        end
    end
    
    -- Update active override
    if mostRecentKey then
        WL_WeatherOverride.activeOverrides[weatherType] = {
            key = mostRecentKey,
            value = mostRecentValue
        }
        -- Apply the override immediately
        WL_WeatherOverride.ApplyOverride(weatherType, mostRecentValue)
    else
        -- No active overrides, clear this weather type
        WL_WeatherOverride.activeOverrides[weatherType] = nil
        WL_WeatherOverride.ClearOverride(weatherType)
    end
end

--- Applies a specific weather override
--- @param weatherType string The type of weather override
--- @param value table The value to apply
function WL_WeatherOverride.ApplyOverride(weatherType, value)
    local cm = getClimateManager()
    
    if weatherType == "Wind" then
        cm:getClimateFloat(FLOAT_WIND_INTENSITY):setModdedValue(value.intensity)
        cm:getClimateFloat(FLOAT_WIND_INTENSITY):setModdedInterpolate(1.0)
        cm:getClimateFloat(FLOAT_WIND_INTENSITY):setEnableModded(true)
        cm:getClimateFloat(FLOAT_WIND_INTENSITY):setEnableOverride(false)
    elseif weatherType == "Clouds" then
        cm:getClimateFloat(FLOAT_CLOUD_INTENSITY):setModdedValue(value.intensity)
        cm:getClimateFloat(FLOAT_CLOUD_INTENSITY):setModdedInterpolate(1.0)
        cm:getClimateFloat(FLOAT_CLOUD_INTENSITY):setEnableModded(true)
        cm:getClimateFloat(FLOAT_CLOUD_INTENSITY):setEnableOverride(false)
    elseif weatherType == "Fog" then
        cm:getClimateFloat(FLOAT_FOG_INTENSITY):setModdedValue(value.intensity)
        cm:getClimateFloat(FLOAT_FOG_INTENSITY):setModdedInterpolate(1.0)
        cm:getClimateFloat(FLOAT_FOG_INTENSITY):setEnableModded(true)
        cm:getClimateFloat(FLOAT_FOG_INTENSITY):setEnableOverride(false)
    elseif weatherType == "Precipitation" then
        cm:getClimateFloat(FLOAT_PRECIPITATION_INTENSITY):setModdedValue(value.intensity)
        cm:getClimateFloat(FLOAT_PRECIPITATION_INTENSITY):setModdedInterpolate(1.0)
        cm:getClimateFloat(FLOAT_PRECIPITATION_INTENSITY):setEnableModded(true)
        cm:getClimateFloat(FLOAT_PRECIPITATION_INTENSITY):setEnableOverride(false)
        cm:getClimateBool(BOOL_IS_SNOW):setModdedValue(value.isSnow)
        cm:getClimateBool(BOOL_IS_SNOW):setEnableModded(true)
        cm:getClimateBool(BOOL_IS_SNOW):setEnableOverride(false)
    elseif weatherType == "Temperature" then
        cm:getClimateFloat(FLOAT_TEMPERATURE):setModdedValue(value.value - 40) -- Adjust for game's temperature scale
        cm:getClimateFloat(FLOAT_TEMPERATURE):setModdedInterpolate(1.0)
        cm:getClimateFloat(FLOAT_TEMPERATURE):setEnableModded(true)
        cm:getClimateFloat(FLOAT_TEMPERATURE):setEnableOverride(false)
    elseif weatherType == "Darkness" then
        cm:getClimateFloat(FLOAT_DAYLIGHT_STRENGTH):setModdedValue(1.0 - value.value)
        cm:getClimateFloat(FLOAT_DAYLIGHT_STRENGTH):setModdedInterpolate(1.0)
        cm:getClimateFloat(FLOAT_DAYLIGHT_STRENGTH):setEnableModded(true)
        cm:getClimateFloat(FLOAT_DAYLIGHT_STRENGTH):setEnableOverride(false)
        cm:getClimateFloat(FLOAT_NIGHT_STRENGTH):setModdedValue(value.value)
        cm:getClimateFloat(FLOAT_NIGHT_STRENGTH):setModdedInterpolate(1.0)
        cm:getClimateFloat(FLOAT_NIGHT_STRENGTH):setEnableModded(true)
        cm:getClimateFloat(FLOAT_NIGHT_STRENGTH):setEnableOverride(false)
        cm:getClimateFloat(FLOAT_AMBIENT):setModdedValue(1.0 - value.value)
        cm:getClimateFloat(FLOAT_AMBIENT):setModdedInterpolate(1.0)
        cm:getClimateFloat(FLOAT_AMBIENT):setEnableModded(true)
        cm:getClimateFloat(FLOAT_AMBIENT):setEnableOverride(false)
    elseif weatherType == "Desaturation" then
        cm:getClimateFloat(FLOAT_DESATURATION):setModdedValue(value.value)
        cm:getClimateFloat(FLOAT_DESATURATION):setModdedInterpolate(1.0)
        cm:getClimateFloat(FLOAT_DESATURATION):setEnableModded(true)
        cm:getClimateFloat(FLOAT_DESATURATION):setEnableOverride(false)
    elseif weatherType == "Light" then
        local overrideColor = ClimateColorInfo.new(
            value.intR/255, value.intG/255, value.intB/255, value.intA/255,
            value.extR/255, value.extG/255, value.extB/255, value.extA/255
        )
        cm:getClimateColor(COLOR_GLOBAL_LIGHT):setModdedValue(overrideColor)
        cm:getClimateColor(COLOR_GLOBAL_LIGHT):setModdedInterpolate(1.0)
        cm:getClimateColor(COLOR_GLOBAL_LIGHT):setEnableModded(true)
        cm:getClimateColor(COLOR_GLOBAL_LIGHT):setEnableOverride(false)
    end
end

--- Clears a specific weather override
--- @param weatherType string The type of weather override to clear
function WL_WeatherOverride.ClearOverride(weatherType)
    local cm = getClimateManager()
    
    if weatherType == "Wind" then
        WL_WeatherOverride.ResetWeatherFloat(FLOAT_WIND_INTENSITY)
    elseif weatherType == "Clouds" then
        WL_WeatherOverride.ResetWeatherFloat(FLOAT_CLOUD_INTENSITY)
    elseif weatherType == "Fog" then
        WL_WeatherOverride.ResetWeatherFloat(FLOAT_FOG_INTENSITY)
    elseif weatherType == "Precipitation" then
        WL_WeatherOverride.ResetWeatherFloat(FLOAT_PRECIPITATION_INTENSITY)
        cm:getClimateBool(BOOL_IS_SNOW):setEnableModded(false)
        cm:getClimateBool(BOOL_IS_SNOW):setEnableOverride(true)
    elseif weatherType == "Temperature" then
        WL_WeatherOverride.ResetWeatherFloat(FLOAT_TEMPERATURE)
    elseif weatherType == "Darkness" then
        WL_WeatherOverride.ResetWeatherFloat(FLOAT_DAYLIGHT_STRENGTH)
        WL_WeatherOverride.ResetWeatherFloat(FLOAT_NIGHT_STRENGTH)
        WL_WeatherOverride.ResetWeatherFloat(FLOAT_AMBIENT)
    elseif weatherType == "Desaturation" then
        WL_WeatherOverride.ResetWeatherFloat(FLOAT_DESATURATION)
    elseif weatherType == "Light" then
        WL_WeatherOverride.ResetWeatherColor(COLOR_GLOBAL_LIGHT)
    end
end

--- Resets a weather float parameter
--- @param floatType number The climate float type to reset
function WL_WeatherOverride.ResetWeatherFloat(floatType)
    getClimateManager():getClimateFloat(floatType):setEnableModded(false)
    getClimateManager():getClimateFloat(floatType):setEnableOverride(true)
end

--- Resets a weather color parameter
--- @param colorType number The climate color type to reset
function WL_WeatherOverride.ResetWeatherColor(colorType)
    getClimateManager():getClimateColor(colorType):setEnableModded(false)
    getClimateManager():getClimateColor(colorType):setEnableOverride(true)
end

--- Reapplies all active weather overrides
function WL_WeatherOverride.ReapplyOverrides()
    for weatherType, activeOverride in pairs(WL_WeatherOverride.activeOverrides) do
        if activeOverride and activeOverride.value then
            WL_WeatherOverride.ApplyOverride(weatherType, activeOverride.value)
        end
    end
end

--- Climate tick event handler to reapply all active overrides
function WL_WeatherOverride.OnClimateTick()
    WL_WeatherOverride.ReapplyOverrides()
end

-- Register the climate tick event handler
Events.OnTick.Add(WL_WeatherOverride.OnClimateTick)

-- Print initialization message
print("WL_WeatherOverride: Library initialized")
