-- NWODice_ClientCommands.lua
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

local weaponCategoryDisplayNames = {
    ["LongBlunt"] = "Shove the target",
    ["ShortBlunt"] = "Target is stunned until the end of their next turn",
    ["Spear"] = "Target is Grappled and cannot free themselves until the end of your next turn",
    ["LongBlade"] = "Gain advantage on attack and defense rolls until the end of your next turn",
    ["ShortBlade"] = "Make an additional attack. This attack can also crit",
    ["Axe"] = "Increased crit damage",
    ["Unarmed"] = "Perform any Melee Crit Effect",
    ["Gun"] = "Gun? If you are seeing this, ping Chris",
    ["Crossbow"] = "Target is stuck, movement reduced to 0 until the bolt is removed (DC 10 STR Check made every target's turn)",
    ["Handgun"] = "Make an additional attack on the same target. This attack can also crit",
    ["Revolver"] = "Make an additional attack on another target. This attack can also crit",
    ["Shotgun"] = "2 Targets adjacent to the initial target must roll defense or take 4 damage",
    ["BoltActionRifle"] = "Increased crit damage",
    ["LeverAction"] = "Take turn with advantage at top of initiative next round",
    ["AssaultRifle"] = "Target is suppressed until the beginning of their next turn",
    ["LMG"] = "Perform any firearm crit effect. Expend half your ammunition to perform a second, and all to perform a 3rd. Effects can stack",
    ["Flamethrower"] = "3x9 area in front of the user must roll defense or take the same damage",
    ["SMG"] = "Make an additional attack. This attack can also crit"
}

function NWODiceClientCommands.SendDiceResult(args)
    local character = getPlayerByOnlineID(args.onlineID)
    if not character then return end

    local modifiers = args.result.modifiers or 0
    local modifierString = (modifiers >= 0) and ("+ " .. modifiers) or ("- " .. math.abs(modifiers))
    local baseAndMod = args.result.baseRoll .. " " .. modifierString

    local message = character:getDescriptor():getForename() .. " Rolled " .. args.diceType .. ", " .. baseAndMod ..
        " = " .. args.result.totalResult .. "!"

    if args.result.damage then
        message = message .. " Dealt " .. args.result.damage .. " damage."
    end

    if args.result.isCritical then
        if args.diceType == "Melee Defence" or args.diceType == "Ranged Defense" then
            message = message .. " Critical Defense! Perfect evasion!"
        elseif args.result.weaponCategory then
            local displayName = weaponCategoryDisplayNames[args.result.weaponCategory] or args.result.weaponCategory
            message = message .. " Critical Hit, " .. displayName .. "!"
        else
            message = message .. " Critical Hit!"
        end
    end

    if args.result.injury then
        message = message .. " " .. args.result.injury
    end

    if args.result.outcome then
        message = message .. " " .. args.result.outcome
    end

    args.message = message

    if args.diceType == "Initiative" then
        args.username = character:getDescriptor():getForename()
    end

    local nearbyPlayers = getPlayersWithinRadius(character, 50)
    for _, p in ipairs(nearbyPlayers) do
        sendServerCommand(p, "NWODice", "SendDiceResult", args)
    end
end

function NWODiceClientCommands.SendMessage(args)
    local character = getPlayerByOnlineID(args.onlineID)
    if not character then return end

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