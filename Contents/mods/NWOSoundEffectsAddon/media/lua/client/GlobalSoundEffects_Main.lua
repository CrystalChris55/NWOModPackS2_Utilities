require ("OptionScreens/MainOptions");

NWOGlobalSoundEffects = {
    initialized = false,
    soundEmitter = FMODSoundEmitter.new(),
    currentSound = nil,
    originalSoundVolume = getSoundManager():getSoundVolume(),
};

function NWOGlobalSoundEffects.init()
    if NWOGlobalSoundEffects.initialized then return; end
    Events.OnTick.Add(NWOGlobalSoundEffects.update);
    NWOGlobalSoundEffects.initialized = true;

    local applyOptions = MainOptions.apply;
    function MainOptions:apply(closeAfter)
        applyOptions(self, closeAfter);
        NWOGlobalSoundEffects.syncVolume();
    end
end
Events.OnCreatePlayer.Add(NWOGlobalSoundEffects.init);

function NWOGlobalSoundEffects.syncVolume()
    local soundManager = getSoundManager();
    NWOGlobalSoundEffects.soundEmitter:setVolumeAll(soundManager:getSoundVolume());
    NWOGlobalSoundEffects.originalSoundVolume = soundManager:getSoundVolume();
end

function NWOGlobalSoundEffects.update()
    NWOGlobalSoundEffects.soundEmitter:tick()
    if not NWOGlobalSoundEffects.soundEmitter:isPlaying(NWOGlobalSoundEffects.currentSound) then
        NWOGlobalSoundEffects.restoreVolume();
    end
end

function NWOGlobalSoundEffects.playSound(file)
    if NWOGlobalSoundEffects.currentSound then
        if NWOGlobalSoundEffects.soundEmitter:isPlaying(NWOGlobalSoundEffects.currentSound) then
            NWOGlobalSoundEffects.soundEmitter:stopSoundLocal(NWOGlobalSoundEffects.currentSound);
        end
    end
    NWOGlobalSoundEffects.currentSound = NWOGlobalSoundEffects.soundEmitter:playSoundImpl(file, false, nil);
end

function NWOGlobalSoundEffects.stop()
    if NWOGlobalSoundEffects.currentSound then
        NWOGlobalSoundEffects.soundEmitter:stopSoundLocal(NWOGlobalSoundEffects.currentSound);
        NWOGlobalSoundEffects.currentSound = nil;
    end
end

function NWOGlobalSoundEffects.setVolume(value)
    local soundManager = getSoundManager();
    if not NWOGlobalSoundEffects.soundVolume then
        NWOGlobalSoundEffects.soundVolume = soundManager:getSoundVolume();
    end
    soundManager:setSoundVolume(value);
end

function NWOGlobalSoundEffects.restoreVolume()
    local soundManager = getSoundManager();
    if NWOGlobalSoundEffects.soundVolume then
        soundManager:setSoundVolume(NWOGlobalSoundEffects.originalSoundVolume);
        NWOGlobalSoundEffects.soundVolume = nil;
    end
end

function NWOGlobalSoundEffects.ReceiveAudio(args)
    local playerObj = getPlayer();
    if not playerObj then return; end

    if playerObj:getAccessLevel() == "Admin" or isDebugEnabled() then
        print('[Global Sound Effects] ' .. tostring(args.audioSFX) .. "  volume:" .. tostring(args.volume) .. " soundGlobal:" .. tostring(args.soundGlobal) .. " x:" .. args.x .. " y:" .. args.y .. " z:" .. args.z .. " radius:" .. args.radius);
    end

    if tostring(args.audioSFX) == "GSE_stop" then
        -- Check if stop should be global or radius-based
        if args.soundGlobal then
            NWOGlobalSoundEffects.stop();
            NWOGlobalSoundEffects.restoreVolume();
        else
            -- Only stop if player is within the radius
            local playerX, playerY = playerObj:getX(), playerObj:getY();
            local distance = math.sqrt((playerX - args.x)^2 + (playerY - args.y)^2);
            
            if distance <= args.radius then
                NWOGlobalSoundEffects.stop();
                NWOGlobalSoundEffects.restoreVolume();
            end
        end
    else
        if args.soundGlobal then
            NWOGlobalSoundEffects.playSound(args.audioSFX)
            NWOGlobalSoundEffects.setVolume(args.volume)
        else
            -- calculate the distance between the player and the sound source
            local playerX, playerY = playerObj:getX(), playerObj:getY();
            local distance = math.sqrt((playerX - args.x)^2 + (playerY - args.y)^2);

            -- if the player is within the radius, play the sound
            if distance <= args.radius then
                NWOGlobalSoundEffects.playSound(args.audioSFX)
                NWOGlobalSoundEffects.setVolume(args.volume)
            end
        end
    end
end


Events.OnServerCommand.Add(function(module, command, args)
    if module == "NWOGlobalSoundEffects" and NWOGlobalSoundEffects[command] then
        NWOGlobalSoundEffects[command](args);
    end
end)

return NWOGlobalSoundEffects