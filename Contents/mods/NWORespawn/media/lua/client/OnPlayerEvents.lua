Events.OnCreatePlayer.Add(function(id, player)
    if (player:isNPC()) then return end
    print("[Keep Inventory & Respawn] OnCreatePlayer -> Owner Index: ", getPlayer():getPlayerNum(), " | Event Online ID: ", getPlayer():getOnlineID(), " | Owner Name: ", getPlayer():getDisplayName(), " | Event Index: ", id, " | Event Online ID: ", player:getOnlineID(),  " | Event Name: ", player:getDisplayName(), " | Respawning: ", (Respawn[id] and Respawn[id].Respawning));

    -- Load player here, because this is only place where we have access to player object
    -- Respawning others players will not happen, because Respawn[id].Respawning will always be nil for other players
    if (Respawn[id] and Respawn[id].Respawning) then respawnPlayer(player, id); end

    --Save player location when created new character
    if (player:getHoursSurvived() == 0) then setPlayerRespawn(player); end
end);

--Other players on MP also recive this event
--For themselve's and other's player death
Events.OnCharacterDeath.Add(function(player)
    if (not instanceof(player, "IsoPlayer")) then return end
    if (player:isNPC()) then return end

    local isMe = (player:getOnlineID() == getPlayer():getOnlineID());
    print("[Keep Inventory & Respawn] OnCharacterDeath -> Owner Index: ", getPlayer():getPlayerNum(), " | Owner Online ID: ", getPlayer():getOnlineID(), " | Owner Name: ", getPlayer():getDisplayName(), " | Event Index: ", player:getPlayerNum(), " | Event Online ID: ", player:getOnlineID(),  " | Event Name: ", player:getDisplayName());

    --Save and remove our items from hands
    if (isClient() and isMe and SandboxVars.Respawn.KeepInventory) then saveEquipItems(player); end
    if (not isClient() and SandboxVars.Respawn.KeepInventory) then saveEquipItems(player); end

    --Save our player data, don't care if we save other's player data (WE DO CARE, BECAUSE OTHER PLAYERS FOR SOME FUCKING REASON HAVE SAME PLAYER NUM AS OURS)
    if (isClient() and isMe) then savePlayer(player) end
    if (not isClient()) then savePlayer(player) end

    --Clear inventory for our and other players
    if (SandboxVars.Respawn.KeepInventory) then clearInventory(player); end

    --The next code is only for MP other players
    --Fix corpse duplication glitch on MP
    if (isClient() and not isMe) then player:setOnDeathDone(true); end
end);