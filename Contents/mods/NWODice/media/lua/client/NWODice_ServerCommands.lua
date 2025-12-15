local NWODiceServerCommands = {}
local NWODiceUtils = require("NWODice_Utils")

function NWODiceServerCommands.SendDiceResult(args)
    local diceType = args.diceType or "Unknown"
    
    -- Map dice types to RGB colors
    local typeColorMap = {
        ["Initiative"]     = { r = 1, g = 0.5, b = 0 },
        ["Melee Attack"]   = { r = 0, g = 0.75,  b = 0.75 },
        ["Melee Defence"]  = { r = 0, g = 0.75,  b = 0.75 },
        ["Ranged Attack"]  = { r = 0, g = 0.75,  b = 0.75 },
        ["Ranged Defense"] = { r = 0, g = 0.75,  b = 0.75 },
        ["Hiding"]         = { r = 0.4, g = 0.4, b = 0.4 },
        ["Perception"]     = { r = 1, g = 1,   b = 0 },
        ["Skill"]          = { r = 1, g = 1, b = 1 }, -- White
        ["Robustness"]     = { r = 0.6, g = 0.2, b = 0.2 }, -- Brownish Red
        ["Resolve"]        = { r = 0.6, g = 0.6, b = 1 }, -- Lavender
        ["Injury"]         = { r = 1, g = 0.25, b = 0.25 } -- Bright Red
    }
    
    local color = typeColorMap[diceType] or { r = 1, g = 1, b = 1 } -- Default: white
    local messageArgs = { color = color }
    local message = args.message
    
    -- Add dice roll to chat
    NWODiceUtils.addLineInChat(message, messageArgs)
    
    -- LOG THE DICE ROLL
    local player = getPlayer()
    if player and args.result then
        local x = math.floor(player:getX())
        local y = math.floor(player:getY())
        local z = math.floor(player:getZ())
        
        local modifiers = args.result.modifiers or 0
        
        -- Create detailed log entry
        local logEntry = "[" .. player:getUsername() .. "][" .. 
                        player:getDescriptor():getForename() .. "][" .. 
                        player:getDescriptor():getSurname() .. "][DiceRoll][" .. 
                        x .. "," .. y .. "," .. z .. "] " ..
                        "Type: " .. diceType .. 
                        ", Base: " .. (args.result.baseRoll or "Unknown") .. 
                        ", Modifiers: " .. modifiers .. 
                        ", Total: " .. (args.result.totalResult or "Unknown")
        
        -- Add additional info if present
        if args.result.isCritical then
            logEntry = logEntry .. ", Critical: true"
        end
        if args.result.damage then
            logEntry = logEntry .. ", Damage: " .. args.result.damage
        end
        if args.result.injury then
            logEntry = logEntry .. ", Injury: " .. args.result.injury
        end
        
        -- Send to log system
        ISLogSystem.sendLog(player, "DiceRolls", logEntry)
    end
    
    -- Handle Initiative tracking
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