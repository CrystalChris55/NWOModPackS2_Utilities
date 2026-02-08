-- NWODice_ClientCommands.lua
local NWODiceClientCommands = {}

local function trim(str)
    return tostring(str or ""):gsub("^%s*(.-)%s*$", "%1")
end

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

-- Placeholder framework for custom critical messages.
-- Keep values empty for now; intended for future expansion.
local criticalMessageFramework = {
    default = {
        success = "",
        fail = ""
    },
    byDiceType = {},
    byWeaponCategory = {}
}

local function getCustomCriticalMessage(result, diceType, criticalType)
    local custom = ""

    local typeCustom = criticalMessageFramework.byDiceType[diceType]
    if typeCustom and trim(typeCustom[criticalType]) ~= "" then
        custom = trim(typeCustom[criticalType])
    end

    if custom == "" and result and result.weaponCategory then
        local weaponCustom = criticalMessageFramework.byWeaponCategory[result.weaponCategory]
        if weaponCustom and trim(weaponCustom[criticalType]) ~= "" then
            custom = trim(weaponCustom[criticalType])
        end
    end

    if custom == "" and criticalMessageFramework.default and trim(criticalMessageFramework.default[criticalType]) ~= "" then
        custom = trim(criticalMessageFramework.default[criticalType])
    end

    return custom
end

local function buildCriticalMessage(diceType, result)
    if not result then
        return nil
    end

    local isCombatAttackOrDefense = (diceType == "Melee Attack" or diceType == "Ranged Attack" or
        diceType == "Melee Defence" or diceType == "Ranged Defense")

    if isCombatAttackOrDefense then
        if result.isCritical then
            if diceType == "Melee Defence" or diceType == "Ranged Defense" then
                return "Critical Defense! Perfect evasion!"
            elseif result.weaponCategory then
                local displayName = weaponCategoryDisplayNames[result.weaponCategory] or result.weaponCategory
                return "Critical Hit, " .. displayName .. "!"
            else
                return "Critical Hit!"
            end
        end
        return nil
    end

    if result.isCriticalFail then
        local message = "CRITICAL FAIL!"
        local customFail = getCustomCriticalMessage(result, diceType, "fail")
        if customFail ~= "" then
            message = message .. " " .. customFail
        end
        return message
    end

    if result.isCritical then
        local message = "CRITICAL SUCCESS!"

        local customSuccess = getCustomCriticalMessage(result, diceType, "success")
        if customSuccess ~= "" then
            message = message .. " " .. customSuccess
        end
        return message
    end

    return nil
end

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

    local criticalMessage = buildCriticalMessage(args.diceType, args.result)
    if criticalMessage then
        message = message .. " " .. criticalMessage
    end

    if args.result.injury then
        message = message .. " " .. args.result.injury
    end

    if args.result.outcome then
        message = message .. " " .. args.result.outcome
    end

    args.message = message

    if args.diceType == "Initiative" then
        args.username = character:getUsername()
        args.displayName = character:getDescriptor():getForename()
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

function NWODiceClientCommands.ManualInitiativeRoll(args, sender)
    if not sender then return end

    local accessLevel = sender.getAccessLevel and sender:getAccessLevel() or "None"
    if accessLevel ~= "Admin" then
        return
    end

    local label = trim(args and args.label or "")
    if label == "" then
        label = "NPC"
    end

    local modifierBonus = math.floor(tonumber(args and args.modifierBonus or 0) or 0)
    local roll1 = ZombRand(1, 7)
    local roll2 = ZombRand(1, 7)
    local baseRoll = roll1 + roll2
    local totalResult = baseRoll + modifierBonus
    local modifierString = modifierBonus >= 0 and ("+ " .. modifierBonus) or ("- " .. math.abs(modifierBonus))

    local payload = {
        diceType = "Initiative",
        isManualInitiative = true,
        displayName = label,
        result = {
            baseRoll = baseRoll,
            modifiers = modifierBonus,
            totalResult = totalResult
        },
        message = label .. " Rolled Initiative, " .. baseRoll .. " " .. modifierString .. " = " .. totalResult .. "!"
    }

    local nearbyPlayers = getPlayersWithinRadius(sender, 50)
    for _, p in ipairs(nearbyPlayers) do
        sendServerCommand(p, "NWODice", "SendDiceResult", payload)
    end
end

local function OnClientCommand(module, command, player, args)
    if module == 'NWODice' then
        local handler = NWODiceClientCommands[command]
        if handler then
            handler(args, player)
        end
    end
end

Events.OnClientCommand.Add(OnClientCommand)
