local GlobalSoundEffects = {};

GlobalSoundEffects.SendAudio = function(player, args)
    sendServerCommand("GlobalSoundEffects", "ReceiveAudio", args);
end

Events.OnClientCommand.Add(function(module, command, player, args)
    if module == "GlobalSoundEffects" and GlobalSoundEffects[command] then
        GlobalSoundEffects[command](player, args);
    end
end);