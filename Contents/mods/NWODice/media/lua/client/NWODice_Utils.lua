local NWODiceUtils = {}
WRC = WRC or {}

function NWODiceUtils.getFitnessMultiplier(character)
    local fitnessLevel = character:getPerkLevel(Perks.Fitness)
    local hpModifiers = {
        [4] = -1,
        [6] = 0,
        [8] = 1,
        [10] = 2
    }

    return { HP = hpModifiers[fitnessLevel] or -1 }
end

function NWODiceUtils.getStrengthMultiplier(character)
    local strengthLevel = character:getPerkLevel(Perks.Strength)
    local meleeModifiers = {
        [4] = -1,
        [6] = 0,
        [8] = 1,
        [10] = 2
    }

    local modifier = meleeModifiers[strengthLevel]

    return { MATK = modifier or 0, MDEF = modifier or 0 }
end

function NWODiceUtils.sendRollResult(character, diceType, result)
    local args =
    {
        onlineID = character:getOnlineID(),
        diceType = diceType,
        result = result
    }
    sendClientCommand("NWODice", "SendDiceResult", args)
end

function NWODiceUtils.sendMessage(character, message)
    local args =
    {
        onlineID = character:getOnlineID(),
        message = message
    }
    sendClientCommand("NWODice", "SendMessage", args)
end

---Function to add a message in a player's chat
---@param message string
---@param args table {args.color = {r = 0, g = 0, b = 1}, args.serverAlert = false, args.serverAuthor = false, args.isLocal = true}
function NWODiceUtils.addLineInChat(message, args)
    local _Chat = ISChat.instance;
    local _TabID = 0;
    local _Tab;

    for i, tab in ipairs(_Chat.tabs) do
        if tab and tab.tabID == _TabID then
            _Tab = tab;
            break;
        end
    end

    local _FoundMessage = nil;
    for i, msg in ipairs(_Tab.chatMessages) do
        if (msg and not _FoundMessage) then
            _FoundMessage = msg;
        end;
    end

    local color = args.color or { r = 0, g = 0, b = 1 }
    local colorStr = "<RGB:" .. color.r .. "," .. color.g .. "," .. color.b .. ">"
    local message = colorStr .. message

    local _NewMsg = _FoundMessage:clone();
    _NewMsg:setText(message);
    _NewMsg:setServerAlert(args.serverAlert or false);
    _NewMsg:setServerAuthor(args.serverAuthor or false);
    _NewMsg:setLocal(args.isLocal or true);

    ISChat.instance.addLineInChat(_NewMsg, WRC.DiceTabId);
end;

return NWODiceUtils
