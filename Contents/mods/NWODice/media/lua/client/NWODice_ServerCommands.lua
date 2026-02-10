local NWODiceServerCommands = {}
local NWODiceUtils = require("NWODice_Utils")
local NWODiceMaps = require("NWODice_Maps")

local function appendInitiativeToPersistentState(entry)
    local player = getPlayer()
    if not player then return end

    local modData = player:getModData()
    modData.NWODicePanelState = modData.NWODicePanelState or {}
    modData.NWODicePanelState.initiativeTracker = modData.NWODicePanelState.initiativeTracker or {}
    table.insert(modData.NWODicePanelState.initiativeTracker, entry)
end

local function parseColorPreference(value, fallback)
    if type(value) == "table" then
        return {
            r = tonumber(value.r) or fallback.r,
            g = tonumber(value.g) or fallback.g,
            b = tonumber(value.b) or fallback.b
        }
    end

    if type(value) == "string" then
        local r, g, b = value:match("<RGB:([%d%.]+),([%d%.]+),([%d%.]+)>")
        if r and g and b then
            return {
                r = tonumber(r) or fallback.r,
                g = tonumber(g) or fallback.g,
                b = tonumber(b) or fallback.b
            }
        end
    end

    return fallback
end

local function getDiceResultColor(diceType)
    local defaultColorMap = {
        ["Initiative"]       = { r = 1, g = 0.5, b = 0 },
        ["Melee Attack"]     = { r = 0, g = 0.75, b = 0.75 },
        ["Melee Defence"]    = { r = 0, g = 0.75, b = 0.75 },
        ["Ranged Attack"]    = { r = 0, g = 0.75, b = 0.75 },
        ["Throwable Attack"] = { r = 0, g = 0.75, b = 0.75 },
        ["Ranged Defense"]   = { r = 0, g = 0.75, b = 0.75 },
        ["Hiding"]           = { r = 0.4, g = 0.4, b = 0.4 },
        ["Perception"]       = { r = 1, g = 1, b = 0 },
        ["Nimble"]           = { r = 1, g = 1, b = 1 },
        ["Strength"]         = { r = 1, g = 1, b = 1 },
        ["Fitness"]          = { r = 1, g = 1, b = 1 },
        ["Skill"]            = { r = 1, g = 1, b = 1 },
        ["Robustness"]       = { r = 0.6, g = 0.2, b = 0.2 },
        ["Resolve"]          = { r = 0.6, g = 0.6, b = 1 },
        ["Injury"]           = { r = 1, g = 0.25, b = 0.25 },
        ["Normal DIS"]       = { r = 1, g = 0, b = 0 },
        ["Medium DIS"]       = { r = 1, g = 0, b = 0 },
        ["Death Zone DIS"]   = { r = 1, g = 0, b = 0 }
    }

    local fallback = defaultColorMap[diceType] or { r = 1, g = 1, b = 1 }
    if not (WRC and WRC.Meta) then
        return fallback
    end

    local getterMap = {
        ["Melee Attack"]     = "GetDiceMeleeAttackColor",
        ["Melee Defence"]    = "GetDiceMeleeDefenseColor",
        ["Ranged Attack"]    = "GetDiceRangedAttackColor",
        ["Throwable Attack"] = "GetDiceRangedAttackColor",
        ["Ranged Defense"]   = "GetDiceRangedDefenseColor",
        ["Skill"]            = "GetDiceSkillColor",
        ["Nimble"]           = "GetDiceSkillColor",
        ["Strength"]         = "GetDiceSkillColor",
        ["Fitness"]          = "GetDiceSkillColor",
        ["Perception"]       = "GetDicePerceptionColor",
        ["Hiding"]           = "GetDiceHidingColor",
        ["Resolve"]          = "GetDiceResolveColor",
        ["Robustness"]       = "GetDiceRobustnessColor"
    }

    local getterName = getterMap[diceType]
    if not getterName and NWODiceMaps and NWODiceMaps.SkillRollMap and NWODiceMaps.SkillRollMap[diceType] then
        getterName = "GetDiceSkillColor"
    end
    if getterName and type(WRC.Meta[getterName]) == "function" then
        local ok, value = pcall(WRC.Meta[getterName])
        if ok then
            return parseColorPreference(value, fallback)
        end
    end

    return fallback
end

function NWODiceServerCommands.SendDiceResult(args)
    local diceType = args.diceType or "Unknown"
    local color = getDiceResultColor(diceType)
    local messageArgs = { color = color }
    local message = args.message
    
    NWODiceUtils.addLineInChat(message, messageArgs)
    
    local player = getPlayer()
    if player and args.result then
        local x = math.floor(player:getX())
        local y = math.floor(player:getY())
        local z = math.floor(player:getZ())
        
        local modifiers = args.result.modifiers or 0
        
        local logEntry = "[" .. player:getUsername() .. "][" .. 
                        player:getDescriptor():getForename() .. "][" .. 
                        player:getDescriptor():getSurname() .. "][DiceRoll][" .. 
                        x .. "," .. y .. "," .. z .. "] " ..
                        "Type: " .. diceType .. 
                        ", Base: " .. (args.result.baseRoll or "Unknown") .. 
                        ", Modifiers: " .. modifiers .. 
                        ", Total: " .. (args.result.totalResult or "Unknown")
        
        if args.result.isCritical then
            logEntry = logEntry .. ", Critical: true"
        end
        if args.result.isCriticalFail then
            logEntry = logEntry .. ", CriticalFail: true"
        end
        if args.result.criticalType then
            logEntry = logEntry .. ", CriticalType: " .. tostring(args.result.criticalType)
        end
        if args.result.criticalOverride then
            logEntry = logEntry .. ", CriticalOverride: " .. tostring(args.result.criticalOverride)
        end
        if args.result.criticalSource then
            logEntry = logEntry .. ", CriticalSource: " .. tostring(args.result.criticalSource)
        end
        if args.result.damage then
            logEntry = logEntry .. ", Damage: " .. args.result.damage
        end
        if args.result.injury then
            logEntry = logEntry .. ", Injury: " .. args.result.injury
        end
        if args.result.outcome then
            logEntry = logEntry .. ", Outcome: " .. args.result.outcome
        end
        
        ISLogSystem.sendLog(player, "DiceRolls", logEntry)
    end
    
    if diceType == "Initiative" then
        local username = args.username
        local displayName = args.displayName or args.username or "Unknown"
        if username and WRC and WRC.Meta and WRC.Meta.GetName then
            local rpName = WRC.Meta.GetName(username)
            if rpName and rpName ~= "" then
                displayName = rpName
            end
        end
        local entry = {
            name = displayName,
            username = username,
            initiative = tonumber(args.result.totalResult) or 0
        }

        local instance = ISNWODicePanelUI.instance
        if instance then
            table.insert(instance.initiativeTracker, entry)
            instance:updateInitiativeTracker()
        else
            appendInitiativeToPersistentState(entry)
        end
    end
end

function NWODiceServerCommands.SendMessage(args)
    local messageArgs = {
        color = { r = 1, g = 0, b = 0 }
    }
    local message = args.message
    NWODiceUtils.addLineInChat(message, messageArgs)
end

function NWODiceServerCommands.ReceiveNearbyPlayerHP(args)
    local instance = ISNWODicePanelUI and ISNWODicePanelUI.instance or nil
    if not instance or not instance.updateNearbyPlayerHPEntry then
        return
    end

    instance:updateNearbyPlayerHPEntry(args)
end

function NWODiceServerCommands.ReceiveAdminTrackerState(args)
    local instance = ISNWODicePanelUI and ISNWODicePanelUI.instance or nil
    if not instance or not instance.applyAdminTrackerStateFromServer then
        return
    end

    instance:applyAdminTrackerStateFromServer(args)
end

local function OnServerCommand(module, command, args)
    if module == 'NWODice' then
        local handler = NWODiceServerCommands[command]
        if handler then
            handler(args)
        end
    end
end

Events.OnServerCommand.Add(OnServerCommand)
