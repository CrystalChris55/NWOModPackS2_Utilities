local NWODiceClientCommands = {}

local function getPlayersWithinRadius(originPlayer, radius)
    local nearbyPlayers = {}

    local radiusSq = radius * radius
    local x, y = originPlayer:getX() + 0.5, originPlayer:getY() + 0.5

    for i = 0, getOnlinePlayers():size() - 1 do
        local otherPlayer = getOnlinePlayers():get(i)

        if not otherPlayer:isDead() then
            local distSq = otherPlayer:DistToSquared(x, y)
            if distSq <= radiusSq then
                table.insert(nearbyPlayers, otherPlayer)
            end
        end
    end

    return nearbyPlayers
end

function NWODiceClientCommands.SendDiceResult(args)
    local character = getPlayerByOnlineID(args.onlineID)
    if not character then return end

    local modifiers = args.result.modifiers or 0
    local modifierString = (modifiers >= 0) and ("+ " .. modifiers) or ("- " .. math.abs(modifiers))
    local baseAndMod = args.result.baseRoll .. " " .. modifierString

    local message = character:getDescriptor():getForename() .. " Rolled " .. args.diceType .. ", " .. baseAndMod ..
        " = " .. args.result.totalResult .. "!"

    -- Add Critical Hit (if present)
    if args.result.isCritical then
        message = message .. " Critical Hit!"
    end

    -- Add Damage (if present)
    if args.result.damage then
        message = message .. " Dealt " .. args.result.damage .. " damage"
    end

    if args.result.injury then
        message = message .. " " .. args.result.injury
    end

    args.message = message

    -- Attach username for Initiative rolls
    if args.diceType == "Initiative" then
        args.username = character:getDescriptor():getForename()
    end

    -- Send to nearby players
    local nearbyPlayers = getPlayersWithinRadius(character, 50)
    for _, p in ipairs(nearbyPlayers) do
        sendServerCommand(p, "NWODice", "SendDiceResult", args)
    end
end

function NWODiceClientCommands.SendMessage(args)
    local character = getPlayerByOnlineID(args.onlineID)
    if not character then return end

    -- Send to nearby players
    local nearbyPlayers = getPlayersWithinRadius(character, 50)
    for _, p in ipairs(nearbyPlayers) do
        sendServerCommand(p, "NWODice", "SendMessage", args)
    end
end

local function OnClientCommand(module, command, player, args)
    if module == 'NWODice' then
        NWODiceClientCommands[command](args)
    end
end

Events.OnClientCommand.Add(OnClientCommand)
