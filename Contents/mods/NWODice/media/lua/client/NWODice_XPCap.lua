local function GetTargetLevel(character, perkType)
    if perkType == Perks.Strength then
        if character:HasTrait("NWODiceVeryStrong") then return 10
        elseif character:HasTrait("NWODiceStrong") then return 8
        elseif character:HasTrait("NWODiceWeak") then return 4
        elseif character:HasTrait("NWODiceVeryWeak") then return 2
        else return 6 end
    elseif perkType == Perks.Fitness then
        if character:HasTrait("NWODiceVeryFit") then return 10
        elseif character:HasTrait("NWODiceFit") then return 8
        elseif character:HasTrait("NWODiceUnfit") then return 4
        elseif character:HasTrait("NWODiceVeryUnfit") then return 2
        else return 6 end
    else
        local xpBoost = character:getXp():getPerkBoost(perkType)
        
        if xpBoost == 0 then return nil
        elseif xpBoost == 1 then return 6
        elseif xpBoost == 2 then return 8
        else return 10 end
    end
end

local function SetPerkToCap(character)
    if not character then return end
    
    print("[NWODice XPCap] Setting perk caps for: " .. character:getUsername())
    
    for i = 0, Perks.getMaxIndex() - 1 do
        local perkEnum = Perks.fromIndex(i)
        local perk = perkEnum and PerkFactory.getPerk(perkEnum)
        if perk then
            local perkType = perk:getType()
            local currentLevel = character:getPerkLevel(perk)
            local targetLevel = GetTargetLevel(character, perkType)
            
            if targetLevel then
                if currentLevel < targetLevel then
                    print("[NWODice XPCap]   Leveling " .. perk:getName() .. " from " .. currentLevel .. " to " .. targetLevel)
                    for lvl = currentLevel + 1, targetLevel do
                        character:LevelPerk(perk, false)
                        character:getXp():setXPToLevel(perk, character:getPerkLevel(perk))
                        if SyncXp then SyncXp(character) end
                    end
                elseif currentLevel > targetLevel then
                    print("[NWODice XPCap]   Reducing " .. perk:getName() .. " from " .. currentLevel .. " to " .. targetLevel)
                    for lvl = currentLevel, targetLevel + 1, -1 do
                        character:LoseLevel(perk)
                        character:getXp():setXPToLevel(perk, character:getPerkLevel(perk))
                        if SyncXp then SyncXp(character) end
                    end
                end
            end
        end
    end
    print("[NWODice XPCap] Finished setting perk caps")
end

local function OnCreatePlayerCap(_, character)
    local playerID = character:getUsername()
    
    print("[NWODice XPCap] ===== OnCreatePlayer START =====")
    print("[NWODice XPCap] OnCreatePlayer triggered for: " .. playerID)
    
    local strLevel = character:getPerkLevel(Perks.Strength)
    local fitLevel = character:getPerkLevel(Perks.Fitness)
    print("[NWODice XPCap] Current Strength level: " .. strLevel)
    print("[NWODice XPCap] Current Fitness level: " .. fitLevel)
    
    print("[NWODice XPCap] Applying caps based on trait XP boosts")
    SetPerkToCap(character)
    
    strLevel = character:getPerkLevel(Perks.Strength)
    fitLevel = character:getPerkLevel(Perks.Fitness)
    print("[NWODice XPCap] After cap application - Strength: " .. strLevel .. ", Fitness: " .. fitLevel)
    print("[NWODice XPCap] ===== OnCreatePlayer END =====")
end
Events.OnCreatePlayer.Add(OnCreatePlayerCap)

local function PreventXPGain(character, perk, amount)
    if not character then return end
    
    local perkType = perk:getType()
    local perkName = perk:getName()
    local currentLevel = character:getPerkLevel(perk)
    
    if perkType == Perks.Strength or perkType == Perks.Fitness then
        print("[NWODice XPCap] PreventXPGain called for " .. perkName .. " (level " .. currentLevel .. "), amount: " .. amount)
    end
    
    local targetLevel = GetTargetLevel(character, perkType)
    
    if perkType == Perks.Strength or perkType == Perks.Fitness then
        if currentLevel >= targetLevel then
            print("[NWODice XPCap] Blocking XP gain for " .. character:getUsername() .. " - " .. perkName .. " (at cap: " .. targetLevel .. ")")
            local xp = character:getXp()
            xp:AddXP(perkType, -amount, false, false, true)
            if sendAddXp and character:isLocalPlayer() then
                sendAddXp(character, perkType, -amount)
            end
        end
        return
    end
    
    if currentLevel < 4 then return end
    
    if not targetLevel then
        if currentLevel >= 4 then
            print("[NWODice XPCap] Blocking XP gain for " .. character:getUsername() .. " - " .. perkName .. " (at no-trait cap: 4)")
            local xp = character:getXp()
            xp:AddXP(perkType, -amount, false, false, true)
            if sendAddXp and character:isLocalPlayer() then
                sendAddXp(character, perkType, -amount)
            end
        end
        return
    end
    
    if currentLevel >= targetLevel then
        print("[NWODice XPCap] Blocking XP gain for " .. character:getUsername() .. " - " .. perkName .. " (at trait cap: " .. targetLevel .. ")")
        local xp = character:getXp()
        xp:AddXP(perkType, -amount, false, false, true)
        if sendAddXp and character:isLocalPlayer() then
            sendAddXp(character, perkType, -amount)
        end
    end
end
Events.AddXP.Add(PreventXPGain)