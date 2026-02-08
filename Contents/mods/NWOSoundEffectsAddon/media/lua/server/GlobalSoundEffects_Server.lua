local NWOGlobalSoundEffects_Server = {};

NWOGlobalSoundEffects_Server.SendAudio = function(player, args)
    sendServerCommand("NWOGlobalSoundEffects", "ReceiveAudio", args);
end

Events.OnClientCommand.Add(function(module, command, player, args)
    if module == "NWOGlobalSoundEffects" and NWOGlobalSoundEffects_Server[command] then
        NWOGlobalSoundEffects_Server[command](player, args);
    end
end);