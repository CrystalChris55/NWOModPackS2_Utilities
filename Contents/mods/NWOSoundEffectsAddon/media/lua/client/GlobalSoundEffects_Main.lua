require ("OptionScreens/MainOptions");

local GlobalSoundEffects = {
    initialized = false,
    soundEmitter = FMODSoundEmitter.new(),
    currentSound = nil,
    originalSoundVolume = getSoundManager():getSoundVolume(),
};

function GlobalSoundEffects.init()
    if GlobalSoundEffects.initialized then return; end
    Events.OnTick.Add(GlobalSoundEffects.update);
    GlobalSoundEffects.initialized = true;

    local applyOptions = MainOptions.apply;
    function MainOptions:apply(closeAfter)
        applyOptions(self, closeAfter);
        GlobalSoundEffects.syncVolume();
    end
end
Events.OnCreatePlayer.Add(GlobalSoundEffects.init);

function GlobalSoundEffects.syncVolume()
    local soundManager = getSoundManager();
    GlobalSoundEffects.soundEmitter:setVolumeAll(soundManager:getSoundVolume());
    GlobalSoundEffects.originalSoundVolume = soundManager:getSoundVolume();
end

function GlobalSoundEffects.update()
    GlobalSoundEffects.soundEmitter:tick()
    if not GlobalSoundEffects.soundEmitter:isPlaying(GlobalSoundEffects.currentSound) then
        GlobalSoundEffects.restoreVolume();
    end
end

function GlobalSoundEffects.playSound(file)
    if GlobalSoundEffects.currentSound then
        if GlobalSoundEffects.soundEmitter:isPlaying(GlobalSoundEffects.currentSound) then
            GlobalSoundEffects.soundEmitter:stopSoundLocal(GlobalSoundEffects.currentSound);
        end
    end
    GlobalSoundEffects.currentSound = GlobalSoundEffects.soundEmitter:playSoundImpl(file, false, nil);
end

function GlobalSoundEffects.stop()
    if GlobalSoundEffects.currentSound then
        GlobalSoundEffects.soundEmitter:stopSoundLocal(GlobalSoundEffects.currentSound);
        GlobalSoundEffects.currentSound = nil;
    end
end

function GlobalSoundEffects.setVolume(value)
    local soundManager = getSoundManager();
    if not GlobalSoundEffects.soundVolume then
        GlobalSoundEffects.soundVolume = soundManager:getSoundVolume();
    end
    soundManager:setSoundVolume(value);
end

function GlobalSoundEffects.restoreVolume()
    local soundManager = getSoundManager();
    if GlobalSoundEffects.soundVolume then
        soundManager:setSoundVolume(GlobalSoundEffects.originalSoundVolume);
        GlobalSoundEffects.soundVolume = nil;
    end
end

function GlobalSoundEffects.ReceiveAudio(args)
    local playerObj = getPlayer();
    if not playerObj then return; end

    if playerObj:getAccessLevel() == "Admin" or isDebugEnabled() then
        print('[Global Sound Effects] ' .. tostring(args.audioSFX) .. "  volume:" .. tostring(args.volume) .. " soundGlobal:" .. tostring(args.soundGlobal) .. " x:" .. args.x .. " y:" .. args.y .. " z:" .. args.z .. " radius:" .. args.radius);
    end

    if tostring(args.audioSFX) == "GSE_stop" then
        GlobalSoundEffects.stop();
        GlobalSoundEffects.restoreVolume();
    else
        if args.soundGlobal then
            GlobalSoundEffects.playSound(args.audioSFX)
            GlobalSoundEffects.setVolume(args.volume)
        else
            -- calculate the distance between the player and the sound source
            local playerX, playerY = playerObj:getX(), playerObj:getY();
            local distance = math.sqrt((playerX - args.x)^2 + (playerY - args.y)^2);

            -- if the player is within the radius, play the sound
            if distance <= args.radius then
                GlobalSoundEffects.playSound(args.audioSFX)
                GlobalSoundEffects.setVolume(args.volume)
            end
        end
    end
end

Events.OnServerCommand.Add(function(module, command, args)
    if module == "GlobalSoundEffects" and GlobalSoundEffects[command] then
        GlobalSoundEffects[command](args);
    end
end)

return GlobalSoundEffects;