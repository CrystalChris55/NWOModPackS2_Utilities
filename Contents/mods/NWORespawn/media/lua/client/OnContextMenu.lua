local function onAutoRespawn(object, playerId)
    local player = getSpecificPlayer(playerId);
    local bAutoRespawn = not isAutoRespawn(player);
    setAutoRespawn(player, bAutoRespawn);
    player:Say(getText("IGUI_Respawn_SayAuto" .. (bAutoRespawn and "Enabled" or "Disabled")));
end

local function onSetRespawn(object, playerId)
    local player = getSpecificPlayer(playerId);
    if (not object:getSquare() or not luautils.walkAdj(player, object:getSquare())) then return end
    ISTimedActionQueue.add(SpawnpointAction:new(player, SandboxVars.Respawn.SpawnpointTimer, object));
end

Events.OnFillWorldObjectContextMenu.Add(function(playerId, context, worldobjects, test)
    for _, object in ipairs(worldobjects) do
        if (instanceof(object, "IsoTelevision")) then
            if (SandboxVars.Respawn.AllowSpawnpoint) then context:addOption(getText("ContextMenu_Respawn_SetRespawn"), object, onSetRespawn, playerId); end
            local bAutoRespawn = isAutoRespawn(getSpecificPlayer(playerId));
            context:addOption(getText("ContextMenu_Respawn_AutoRespawn" .. (bAutoRespawn and "Disable" or "Enable")), object, onAutoRespawn, playerId);
            return;
        end

        for n = 1, (object:getSquare() and object:getSquare():getObjects():size() or 0) do
            if (instanceof(object:getSquare():getObjects():get(n-1), "IsoTelevision")) then
                if (SandboxVars.Respawn.AllowSpawnpoint) then context:addOption(getText("ContextMenu_Respawn_SetRespawn"), object, onSetRespawn, playerId); end
                local bAutoRespawn = isAutoRespawn(getSpecificPlayer(playerId));
                context:addOption(getText("ContextMenu_Respawn_AutoRespawn" .. (bAutoRespawn and "Disable" or "Enable")), object, onAutoRespawn, playerId);
                return;
            end
        end
    end
end);