local NWODiceSoundManager = {}

NWODiceSoundManager.SOUND_RADIUS = 50

NWODiceSoundManager.CriticalSounds = {
    "NWODiceCriticalHit",
    "NWODiceCriticalDefense",
}

function NWODiceSoundManager.isSoundEnabled()
    local player = getPlayer()
    if not player then return true end
    
    local modData = player:getModData()
    if modData.NWODiceCriticalSoundEnabled == nil then
        modData.NWODiceCriticalSoundEnabled = true
    end
    
    return modData.NWODiceCriticalSoundEnabled
end

function NWODiceSoundManager.setSoundEnabled(enabled)
    local player = getPlayer()
    if not player then return end
    
    local modData = player:getModData()
    modData.NWODiceCriticalSoundEnabled = enabled
end

function NWODiceSoundManager.toggleSound()
    local enabled = NWODiceSoundManager.isSoundEnabled()
    NWODiceSoundManager.setSoundEnabled(not enabled)
    return not enabled
end

function NWODiceSoundManager.getRandomCriticalSound()
    local count = #NWODiceSoundManager.CriticalSounds
    if count == 0 then return nil end
    local index = ZombRand(1, count + 1)
    return NWODiceSoundManager.CriticalSounds[index]
end

function NWODiceSoundManager.playCriticalSound(sourceX, sourceY, sourceZ)
    if not NWODiceSoundManager.isSoundEnabled() then return end
    
    local player = getPlayer()
    if not player then return end
    
    local playerX = player:getX()
    local playerY = player:getY()
    local playerZ = player:getZ()
    
    local dx = playerX - sourceX
    local dy = playerY - sourceY
    local dz = playerZ - sourceZ
    local distSq = dx * dx + dy * dy + dz * dz
    local radiusSq = NWODiceSoundManager.SOUND_RADIUS * NWODiceSoundManager.SOUND_RADIUS
    
    if distSq <= radiusSq then
        local dist = math.sqrt(distSq)
        local volume = 1.0 - (dist / NWODiceSoundManager.SOUND_RADIUS)
        volume = math.max(0, math.min(1, volume))
        
        local soundName = NWODiceSoundManager.getRandomCriticalSound()
        if not soundName then return end
        
        local emitter = player:getEmitter()
        if emitter then
            local soundId = emitter:playSoundImpl(soundName, nil)
            if soundId and soundId ~= 0 then
                emitter:setVolume(soundId, volume)
            end
        end
    end
end

return NWODiceSoundManager