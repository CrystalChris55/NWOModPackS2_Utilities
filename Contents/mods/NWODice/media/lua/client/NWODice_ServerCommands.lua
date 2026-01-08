local NWODiceServerCommands = {}
local NWODiceUtils = require("NWODice_Utils")

function NWODiceServerCommands.SendDiceResult(args)
    local diceType = args.diceType or "Unknown"
    
    local typeColorMap = {
        ["Initiative"]     = { r = 1, g = 0.5, b = 0 },
        ["Melee Attack"]   = { r = 0, g = 0.75,  b = 0.75 },
        ["Melee Defence"]  = { r = 0, g = 0.75,  b = 0.75 },
        ["Ranged Attack"]  = { r = 0, g = 0.75,  b = 0.75 },
        ["Throwable Attack"] = { r = 0, g = 0.75,  b = 0.75 },
        ["Ranged Defense"] = { r = 0, g = 0.75,  b = 0.75 },
        ["Hiding"]         = { r = 0.4, g = 0.4, b = 0.4 },
        ["Perception"]     = { r = 1, g = 1,   b = 0 },
        ["Nimble"]         = { r = 1, g = 1, b = 1 },
        ["Strength"]       = { r = 1, g = 1, b = 1 },
        ["Fitness"]        = { r = 1, g = 1, b = 1 },
        ["Skill"]          = { r = 1, g = 1, b = 1 },
        ["Robustness"]     = { r = 0.6, g = 0.2, b = 0.2 },
        ["Resolve"]        = { r = 0.6, g = 0.6, b = 1 },
        ["Injury"]         = { r = 1, g = 0.25, b = 0.25 },
        ["Normal DIS"]     = { r = 1, g = 0, b = 0 },
        ["Medium DIS"]     = { r = 1, g = 0, b = 0 },
        ["Death Zone DIS"] = { r = 1, g = 0, b = 0 }
    }
    
    local color = typeColorMap[diceType] or { r = 1, g = 1, b = 1 }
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
        local instance = ISNWODicePanelUI.instance
        if instance then
            local entry = { name = args.username, initiative = args.result.totalResult }
            table.insert(instance.initiativeTracker, entry)
            instance:updateInitiativeTracker()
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

local function OnServerCommand(module, command, args)
    if module == 'NWODice' then
        NWODiceServerCommands[command](args)
    end
end

Events.OnServerCommand.Add(OnServerCommand)