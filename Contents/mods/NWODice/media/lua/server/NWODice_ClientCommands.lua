-- NWODice_ClientCommands.lua
local NWODiceClientCommands = {}
local PLAYER_HP_SYNC_RADIUS = 65
local DICE_ROLL_BROADCAST_RADIUS = 65
local INITIATIVE_ROLL_BROADCAST_RADIUS = 65
NWODiceClientCommands.playerHPStateByOnlineID = NWODiceClientCommands.playerHPStateByOnlineID or {}
local DEFAULT_ADMIN_STATUS_EFFECTS = {
    "Prone",
    "Focus",
    "Brace"
}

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

local function isAdminPlayer(player)
    if not player or not player.getAccessLevel then
        return false
    end
    return player:getAccessLevel() == "Admin"
end

local function nowMs()
    if getTimestampMs then
        return getTimestampMs()
    end
    return os.time() * 1000
end

local function cloneStringArray(values, fallback)
    local out = {}
    if type(values) == "table" then
        for _, value in ipairs(values) do
            local normalized = trim(value)
            if normalized ~= "" then
                table.insert(out, normalized)
            end
        end
    end

    if #out == 0 and type(fallback) == "table" then
        for _, value in ipairs(fallback) do
            table.insert(out, tostring(value))
        end
    end

    return out
end

local function cloneTrackerPlayers(source)
    local out = {}
    if type(source) ~= "table" then
        return out
    end

    for username, state in pairs(source) do
        local normalizedUsername = trim(username)
        if normalizedUsername ~= "" and type(state) == "table" then
            local displayName = trim(state.displayName)
            if displayName == "" then
                displayName = normalizedUsername
            end
            out[normalizedUsername] = {
                username = normalizedUsername,
                displayName = displayName,
                turnTaken = state.turnTaken == true,
                statuses = cloneStringArray(state.statuses, nil)
            }
        end
    end

    return out
end

local function sanitizeAdminTrackerState(raw)
    raw = type(raw) == "table" and raw or {}
    return {
        adminRoundCount = math.max(1, math.floor(tonumber(raw.adminRoundCount) or 1)),
        adminStatusEffects = cloneStringArray(raw.adminStatusEffects, DEFAULT_ADMIN_STATUS_EFFECTS),
        adminTrackerPlayers = cloneTrackerPlayers(raw.adminTrackerPlayers)
    }
end

local function copyAdminTrackerState(state)
    return sanitizeAdminTrackerState(state)
end

NWODiceClientCommands.adminTrackerState = sanitizeAdminTrackerState(NWODiceClientCommands.adminTrackerState)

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

    local broadcastRadius = DICE_ROLL_BROADCAST_RADIUS
    if args.diceType == "Initiative" then
        broadcastRadius = INITIATIVE_ROLL_BROADCAST_RADIUS
    end

    local nearbyPlayers = getPlayersWithinRadius(character, broadcastRadius)
    for _, p in ipairs(nearbyPlayers) do
        sendServerCommand(p, "NWODice", "SendDiceResult", args)
    end
end

function NWODiceClientCommands.SendMessage(args)
    local character = getPlayerByOnlineID(args.onlineID)
    if not character then return end

    local nearbyPlayers = getPlayersWithinRadius(character, DICE_ROLL_BROADCAST_RADIUS)
    for _, p in ipairs(nearbyPlayers) do
        sendServerCommand(p, "NWODice", "SendMessage", args)
    end
end

function NWODiceClientCommands.UpdatePlayerHealthState(args, sender)
    if not sender then return end

    local hp = tonumber(args and args.healthPoints)
    if not hp then
        return
    end
    local armourPoints = tonumber(args and args.armourPoints)
    local armourType = trim(args and args.armourType or "")
    if armourType == "" then
        armourType = "No Armour"
    end

    local onlineID = sender:getOnlineID()
    local entry = {
        onlineID = onlineID,
        username = sender:getUsername(),
        displayName = sender:getDescriptor():getForename(),
        healthPoints = math.floor(hp),
        armourPoints = armourPoints and math.floor(armourPoints) or 0,
        armourType = armourType,
        updatedAt = nowMs()
    }
    NWODiceClientCommands.playerHPStateByOnlineID[onlineID] = entry

    local nearbyPlayers = getPlayersWithinRadius(sender, PLAYER_HP_SYNC_RADIUS)
    for _, p in ipairs(nearbyPlayers) do
        if isAdminPlayer(p) then
            sendServerCommand(p, "NWODice", "ReceiveNearbyPlayerHP", entry)
        end
    end
end

function NWODiceClientCommands.RequestNearbyPlayersHP(args, sender)
    if not sender or not isAdminPlayer(sender) then
        return
    end

    local nearbyPlayers = getPlayersWithinRadius(sender, PLAYER_HP_SYNC_RADIUS)
    for _, nearbyPlayer in ipairs(nearbyPlayers) do
        local onlineID = nearbyPlayer:getOnlineID()
        local entry = NWODiceClientCommands.playerHPStateByOnlineID[onlineID]

        if not entry then
            local modData = nearbyPlayer:getModData()
            local state = modData and modData.NWODicePanelState or nil
            local hp = state and tonumber(state.healthPoints) or nil
            local armourPoints = state and tonumber(state.armourPoints) or nil
            local armourType = state and tostring(state.armourType or "No Armour") or "No Armour"
            if hp or armourPoints then
                entry = {
                    onlineID = onlineID,
                    username = nearbyPlayer:getUsername(),
                    displayName = nearbyPlayer:getDescriptor():getForename(),
                    healthPoints = hp and math.floor(hp) or nil,
                    armourPoints = armourPoints and math.floor(armourPoints) or 0,
                    armourType = armourType,
                    updatedAt = nowMs()
                }
                NWODiceClientCommands.playerHPStateByOnlineID[onlineID] = entry
            end
        end

        if entry then
            sendServerCommand(sender, "NWODice", "ReceiveNearbyPlayerHP", entry)
        end
    end
end

function NWODiceClientCommands.RequestAdminTrackerState(args, sender)
    if not sender or not isAdminPlayer(sender) then
        return
    end

    NWODiceClientCommands.adminTrackerState = sanitizeAdminTrackerState(NWODiceClientCommands.adminTrackerState)
    sendServerCommand(sender, "NWODice", "ReceiveAdminTrackerState",
        copyAdminTrackerState(NWODiceClientCommands.adminTrackerState))
end

function NWODiceClientCommands.UpdateAdminTrackerState(args, sender)
    if not sender or not isAdminPlayer(sender) then
        return
    end

    NWODiceClientCommands.adminTrackerState = sanitizeAdminTrackerState(args)
    local payload = copyAdminTrackerState(NWODiceClientCommands.adminTrackerState)

    local nearbyPlayers = getPlayersWithinRadius(sender, PLAYER_HP_SYNC_RADIUS)
    for _, p in ipairs(nearbyPlayers) do
        if isAdminPlayer(p) then
            sendServerCommand(p, "NWODice", "ReceiveAdminTrackerState", payload)
        end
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

    local nearbyPlayers = getPlayersWithinRadius(sender, INITIATIVE_ROLL_BROADCAST_RADIUS)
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
