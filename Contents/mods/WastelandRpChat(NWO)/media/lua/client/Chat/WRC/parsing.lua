if not isClient() then return end -- only in MP
WRC = WRC or {}
WRC.Parsing = WRC.Parsing or {}

--- @param message string
--- @return table|nil
function WRC.Parsing.ParseMessage(message)
    local parsedMessage = {}
    local type = "say"
    local chatModifier = nil
    local language = nil
    local parts = {}
    local playerUsername = nil
    local pos = nil
    local fromRecorder = false
    local emote = false
    local onRadio = false
    local isNpc = false

    while true do
        local unMatch = message:match("^%[UN:([^%]]+)%]")
        local x,y,z = message:match("^%[POS:(%d+),(%d+),(%d+)%]")

        if unMatch then
            playerUsername = unMatch
            message = message:sub(unMatch:len() + 6, message:len())
        elseif x and y and z then
            pos = {x = tonumber(x), y = tonumber(y), z = tonumber(z)}
            message = message:sub(x:len() + y:len() + z:len() + 9, message:len())
        elseif message:sub(1, 7) == "[radio]" then
            onRadio = true
            message = message:sub(8, message:len())
        elseif message:sub(1, 7) == "[emote]" then
            emote = true
            message = message:sub(8, message:len())
        elseif message:sub(1, 10) == "[Recorder]" then
            fromRecorder = true
            message = message:sub(11, message:len())
        elseif message:sub(1, 5) == "[npc]" then
            isNpc = true
            message = message:sub(6, message:len())
        else
            break
        end
    end

    if message:sub(1, 5) == "/roll" then
        local args = message:sub(7)

        local parts = WRC.SplitString(args)
        if #parts ~= 6 then
            return nil
        end

        local volume = parts[1]
        local numDice = tonumber(parts[2])
        local numSides = tonumber(parts[3])
        local bonus = tonumber(parts[4])
        local total = tonumber(parts[5])
        local rolls = parts[6]

        local message = "threw " .. numDice .. "d" .. numSides
        if bonus ~= "0" then
            message = message .. "+" .. bonus
        end
        message = message .. " and got " .. rolls .. " for a total of " .. total

        return {
            playerUsername = playerUsername,
            showName = true,
            chatType = volume,
            chatModifier = "roll",
            parts = {
                {
                    type = "roll",
                    text = message
                }
            }
        }
    end

    if message:contains("<") then
        message = message:gsub("<", "&lt;")
    end
    if message:contains("<") then
        message = message:gsub(">", "&gt;")
    end

    if message:sub(1,1) == "/" then
        local space = message:find(" ")
        if not space then
            return nil
        end
        local command = message:sub(1, space - 1)
        if WRC.ChatCommands[command] then
            type = WRC.ChatCommands[command].type
            chatModifier = WRC.ChatCommands[command].modifier
            language = WRC.ChatCommands[command].language
        else
            return nil
        end
        message = message:sub(command:len() + 2, message:len())
    end

    message = message:gsub("^%s*(.-)%s*$", "%1")

    if message == "" then
        return nil
    end

    if chatModifier then
        if WRC.ChatModifiers[chatModifier].singleLine then
            table.insert(parts, {type = WRC.ChatModifiers[chatModifier].type , text = message})
        else
            local currentPart = {type = WRC.ChatModifiers[chatModifier].type, text = ""}
            local inQuotes = false
            for i = 1, message:len() do
                local char = message:sub(i, i)
                if char == "'" then
                    if i < message:len() and message:sub(i + 1, i + 1) == "'" then
                        char = "\""
                        i = i + 1
                    end
                end
                if char == "\"" then
                    inQuotes = not inQuotes
                    table.insert(parts, currentPart)
                    currentPart = {type = inQuotes and "text" or WRC.ChatModifiers[chatModifier].type, text = ""}
                else
                    currentPart.text = currentPart.text .. char
                end
            end
            if currentPart.text ~= "" then
                table.insert(parts, currentPart)
            end
        end
    else
        if message:sub(1,1) == "\"" and message:sub(message:len(), message:len()) == "\"" then
            message = message:sub(2, message:len() - 1)
        end

        table.insert(parts, {type = "emote", text = WRC.Parsing.DeterminePrefix(type, message) .. " "})
        table.insert(parts, {type = "text", text = message})
    end

    if #parts == 0 then
        return nil
    end

    parsedMessage.showName = not chatModifier or not WRC.ChatModifiers[chatModifier].hideName
    parsedMessage.chatType = type
    parsedMessage.parts = parts
    parsedMessage.language = language
    parsedMessage.playerUsername = playerUsername
    parsedMessage.chatModifier = chatModifier
    parsedMessage.pos = pos
    parsedMessage.fromRecorder = fromRecorder
    parsedMessage.isEmote = emote
    parsedMessage.onRadio = onRadio
    parsedMessage.isNpc = isNpc
    return parsedMessage
end

function WRC.Parsing.GetOriginalMessage(parsedMessage)
    local messageParts = {}
    if parsedMessage.playerUsername then
        table.insert(messageParts, "[UN:" .. parsedMessage.playerUsername .. "]")
    end
    if parsedMessage.pos then
        table.insert(messageParts, "[POS:" .. parsedMessage.pos.x .. "," .. parsedMessage.pos.y .. "," .. parsedMessage.pos.z .. "]")
    end
    if parsedMessage.onRadio then
        table.insert(messageParts, "[radio]")
    end
    if parsedMessage.isEmote then
        table.insert(messageParts, "[emote]")
    end
    if parsedMessage.fromRecorder then
        table.insert(messageParts, "[Recorder]")
    end
    if parsedMessage.isNpc then
        table.insert(messageParts, "[npc]")
    end
    for key, command in pairs(WRC.ChatCommands) do
        if command.type == parsedMessage.chatType and command.modifier == parsedMessage.chatModifier and command.language == parsedMessage.language then
            table.insert(messageParts, key)
            break
        end
    end
    table.insert(messageParts, " ")
    if not parsedMessage.chatModifier then
        table.insert(messageParts, parsedMessage.parts[2].text)
    else
        for _, part in ipairs(parsedMessage.parts) do
            if part.type == "text" then
                table.insert(messageParts, "\"" .. part.text .. "\"" .. " ")
            else
                table.insert(messageParts, part.text .. " ")
            end
        end
    end
    return table.concat(messageParts)
end

function WRC.Parsing.GetTextConvertedToOoc(parsedMessage)
    return "/ooc" .. WRC.ChatTypes[parsedMessage.chatType].command[1] .. " " .. parsedMessage.parts[2].text
end

function WRC.Parsing.PrependPlayerData(player, message)
    local x = tostring(math.floor(player:getX()))
    local y = tostring(math.floor(player:getY()))
    local z = tostring(math.floor(player:getZ()))
    return "[UN:" .. player:getUsername() .. "][POS:" .. x .. "," .. y .. "," .. z .. "]" .. message
end

function WRC.Parsing.GetRandomWordsFromMessage(message, percentChancePerWord)
    local words = {}
    local word = ""
    message = message .. " "
    for i=1, message:len() do
        local char = message:sub(i, i)
        if char == " " then
            if ZombRand(100) < percentChancePerWord then
                table.insert(words, word)
            end
            word = ""
        else
            word = word .. char
        end
    end
    return words
end

function WRC.Parsing.AdjustForDeaf(parsedMessage)
    if WRC.Meta.CanSpeak("asl") and parsedMessage.language == "asl" then
        return
    end
    for _, part in ipairs(parsedMessage.parts) do
        if part.type == "text" then
            local newText = ""
            for c in part.text:gmatch(".") do
                if c == " " or c == "." or c == "," or c == "!" or c == "?" or c == ";" or c == ":" then
                    newText = newText .. c
                else
                    newText = newText .. "-"
                end
            end
            part.text = newText
        end
    end
end

WRC.Parsing.HoH_BottomRange = 0.35
WRC.Parsing.HoH_MaxFail = 0.8
function WRC.Parsing.AdjustForHardOfHearing(parsedMessage, rangeRatio)
    if rangeRatio < WRC.Parsing.HoH_BottomRange then
        return
    end
    if WRC.Meta.CanSpeak("asl") and parsedMessage.language == "asl" then
        return
    end
    local failChance = (rangeRatio - WRC.Parsing.HoH_BottomRange) / (1 - WRC.Parsing.HoH_BottomRange) * WRC.Parsing.HoH_MaxFail * 100
    for _, part in ipairs(parsedMessage.parts) do
        if part.type == "text" then
            local newText = ""
            for c in part.text:gmatch(".") do
                if ZombRand(100) > failChance or c == " " or c == "." or c == "," or c == "!" or c == "?" or c == ";" or c == ":" then
                    newText = newText .. c
                else
                    newText = newText .. "-"
                end
            end
            part.text = newText
        end
    end
end

function WRC.Parsing.AdjustForUnknownLanguage(parsedMessage)
    local canPartiallyUnderstand = WRC.Meta.CanPartiallyUnderstand(parsedMessage.language)
    for i=1, #parsedMessage.parts do
        if parsedMessage.parts[i].type == "text" then
            local len = parsedMessage.parts[i].text:len()
            if parsedMessage.language == "asl" then
                if len > 100 then
                    parsedMessage.parts[i] = {
                        type = "emotemuted",
                        text = "a lot of ASL"
                    }
                elseif len > 50 then
                    parsedMessage.parts[i] = {
                        type = "emotemuted",
                        text = "some ASL"
                    }
                else
                    parsedMessage.parts[i] = {
                        type = "emotemuted",
                        text = "a little ASL"
                    }
                end
            else
                local understoodText
                if canPartiallyUnderstand then
                    local understoodWords = WRC.Parsing.GetRandomWordsFromMessage(parsedMessage.parts[i].text, 10)
                    if #understoodWords > 0 then
                        understoodText = " but you picked up: " .. table.concat(understoodWords, ", ")
                    end
                end
                if len > 100 then
                    parsedMessage.parts[i] = {
                        type = "textmuted",
                        text = "a lot of " .. WRC.Languages[parsedMessage.language].name
                    }
                elseif len > 50 then
                    parsedMessage.parts[i] = {
                        type = "textmuted",
                        text = "some " .. WRC.Languages[parsedMessage.language].name
                    }
                else
                    parsedMessage.parts[i] = {
                        type = "textmuted",
                        text = "a little " .. WRC.Languages[parsedMessage.language].name
                    }
                end
                if understoodText then
                    parsedMessage.parts[i].text = parsedMessage.parts[i].text .. understoodText
                end
            end
        end
    end
end

function WRC.Parsing.DeterminePrefix(chatType, line)
    local hasQuestion = line.find(line, "?") ~= nil
    local hasExclamation = line.find(line, "!") ~= nil
    if hasQuestion then
        return WRC.ChatTypes[chatType].questionPrefix
    elseif hasExclamation then
        return WRC.ChatTypes[chatType].exclamationPrefix
    else
        return WRC.ChatTypes[chatType].defaultPrefix
    end
end

function WRC.Parsing.GetSpecialStart(text)
    if text:sub(1, 3) == "'s " then return "'s " end
    if text:sub(1, 2) == ", " then return ", " end
    if text:sub(1, 2) == ": " then return ": " end
    return nil
end

function WRC.Parsing.GetInlineHighlightColor(markerType)
    if markerType == "slash" then
        return WRC.Meta.GetSlashHighlightColor()
    elseif markerType == "asterisk" then
        return WRC.Meta.GetAsteriskHighlightColor()
    elseif markerType == "doubleasterisk" then
        return WRC.Meta.GetDoubleAsteriskHighlightColor()
    end
    return WRC.Meta.GetHighlightColor()
end

function WRC.Parsing.ApplyHighlightToBracketedText(text, baseColor)
    local result = {}
    local i = 1
    local len = text:len()

    local function findSingleAsteriskEnd(startAt)
        local pos = startAt
        while pos <= len do
            local p = text:find("%*", pos)
            if not p then return nil end
            local prev = text:sub(p - 1, p - 1)
            local nextChar = text:sub(p + 1, p + 1)
            if prev ~= "*" and nextChar ~= "*" then
                return p
            end
            pos = p + 1
        end
        return nil
    end

    while i <= len do
        local markerType = nil
        local markerStartLen = 0
        local markerEndToken = nil
        local char = text:sub(i, i)
        local nextTwo = text:sub(i, i + 1)

        if char == "[" then
            markerType = "bracket"
            markerStartLen = 1
            markerEndToken = "]"
        elseif nextTwo == "**" then
            markerType = "doubleasterisk"
            markerStartLen = 2
            markerEndToken = "**"
        elseif char == "*" then
            markerType = "asterisk"
            markerStartLen = 1
            markerEndToken = "*"
        elseif char == "/" then
            markerType = "slash"
            markerStartLen = 1
            markerEndToken = "/"
        end

        if markerType then
            local contentStart = i + markerStartLen
            local endPos = nil

            if markerType == "bracket" then
                endPos = text:find("%]", contentStart)
            elseif markerType == "doubleasterisk" then
                endPos = text:find("%*%*", contentStart)
            elseif markerType == "asterisk" then
                endPos = findSingleAsteriskEnd(contentStart)
            elseif markerType == "slash" then
                endPos = text:find("/", contentStart, true)
            end

            if endPos and endPos >= contentStart then
                local endLen = markerEndToken:len()
                local fullSegment = text:sub(i, endPos + endLen - 1)
                local markerColor = WRC.Parsing.GetInlineHighlightColor(markerType)
                table.insert(result, markerColor .. WL_Utils.MagicSpace .. fullSegment .. WL_Utils.MagicSpace .. baseColor)
                i = endPos + endLen
            else
                table.insert(result, char)
                i = i + 1
            end
        else
            table.insert(result, char)
            i = i + 1
        end
    end

    return table.concat(result)
end

function WRC.Parsing.GetChatTypeTextColor(chatType)
    if chatType == "whisper" then
        return WRC.Meta.GetWhisperVolumeColor()
    elseif chatType == "low" then
        return WRC.Meta.GetLowVolumeColor()
    elseif chatType == "loud" then
        return WRC.Meta.GetLoudVolumeColor()
    elseif chatType == "shout" then
        return WRC.Meta.GetShoutVolumeColor()
    end
    return WRC.Meta.GetSayColor()
end

function WRC.Parsing.FormatSpeechText(text, speechColor, emoteColor)
    if not text:find("\"") then
        local processedText = WRC.Parsing.ApplyHighlightToBracketedText(text, speechColor)
        return speechColor .. "\"" .. processedText .. "\"" .. WL_Utils.MagicSpace
    end

    local result = ""
    local inQuotes = false
    local current = ""

    local function flushCurrent()
        if current == "" then return end
        local color = inQuotes and speechColor or emoteColor
        local processedText = WRC.Parsing.ApplyHighlightToBracketedText(current, color)
        result = result .. color .. processedText
        current = ""
    end

    for i = 1, text:len() do
        local char = text:sub(i, i)
        if char == "\"" then
            flushCurrent()
            inQuotes = not inQuotes
            result = result .. speechColor .. "\""
        else
            current = current .. char
        end
    end

    flushCurrent()
    return result .. WL_Utils.MagicSpace
end

function WRC.Parsing.FormatPart(part, omitStart, chatType)
    local text = part.text
    if text and omitStart then
        text = text:sub(omitStart + 1, text:len())
    end
    if part.type == "text" then
        local speechColor = WRC.Parsing.GetChatTypeTextColor(chatType)
        local emoteColor = WRC.Meta.GetEmoteColor()
        return WRC.Parsing.FormatSpeechText(text, speechColor, emoteColor)
    elseif part.type == "textmuted" then
        return WRC.ChatColors[part.type] .. "\"" .. text .. "\"" .. WL_Utils.MagicSpace
    elseif part.type == "ooc" then
        local oocColor = WRC.Meta.GetOocColor()
        local processedText = WRC.Parsing.ApplyHighlightToBracketedText(text, oocColor)
        return oocColor .. "OOC " .. processedText .. WL_Utils.MagicSpace
    elseif part.type == "environment" then
        local doColor = WRC.Meta.GetDoColor()
        local processedText = WRC.Parsing.ApplyHighlightToBracketedText(text, doColor)
        return doColor .. " [ " .. processedText .. " ] " .. WL_Utils.MagicSpace
    elseif part.type == "emote" then
        local emoteColor = WRC.Meta.GetEmoteColor()
        local processedText = WRC.Parsing.ApplyHighlightToBracketedText(text, emoteColor)
        return emoteColor .. processedText .. WL_Utils.MagicSpace
    elseif part.type == "alert" then
        local alertColor = WRC.ChatColors["alert"]
        return alertColor .. text .. WL_Utils.MagicSpace
    elseif part.type == "roll" then
        local fontHeight = getTextManager():MeasureStringY(UIFont.NewSmall, "XXX")
        local imageTag = " <IMAGE:Item_Dice,".. fontHeight .. "," .. fontHeight .. ">"
        return WRC.ChatColors[part.type] .. imageTag .. text .. imageTag .. WL_Utils.MagicSpace
    else
        return WRC.ChatColors[part.type] .. text .. WL_Utils.MagicSpace
    end
end

local fontHeight = getTextManager():MeasureStringY(UIFont.NewSmall, "XXX")
function WRC.Parsing.FormatMessage(parsedMessage)
    local message = ""
    local hadText = false

    local specialStart
    if parsedMessage.playerUsername and parsedMessage.showName then
        specialStart = WRC.Parsing.GetSpecialStart(parsedMessage.parts[1].text)
        if parsedMessage.parts[1].type == "emote" and specialStart then
            message = WRC.Meta.GetNameColor(parsedMessage.playerUsername) .. WRC.Meta.GetName(parsedMessage.playerUsername) .. specialStart .. WL_Utils.MagicSpace
        else
            message = WRC.Meta.GetNameColor(parsedMessage.playerUsername) .. WRC.Meta.GetName(parsedMessage.playerUsername) .. WL_Utils.MagicSpace
        end
    end

    for i=1, #parsedMessage.parts do
        if parsedMessage.parts[i].type == "text" then
            local partText = parsedMessage.parts[i].text
            local firstLetter = partText:find("%a")
            if firstLetter then
                parsedMessage.parts[i].text = partText:sub(1, firstLetter - 1) ..
                    partText:sub(firstLetter, firstLetter):upper() ..
                    partText:sub(firstLetter + 1, partText:len())
            end
            break
        end
    end

    for i=#parsedMessage.parts, 1, -1 do
        if parsedMessage.parts[i].type == "text" then
            local lastChar = parsedMessage.parts[i].text:sub(parsedMessage.parts[i].text:len(), parsedMessage.parts[i].text:len())
            if lastChar ~= "." and lastChar ~= "!" and lastChar ~= "?" then
                parsedMessage.parts[i].text = parsedMessage.parts[i].text .. "."
            end
            break
        end
    end

    for n, part in ipairs(parsedMessage.parts) do
        if part.type == "text" or part.type == "textmuted" then
            hadText = true
        end
        if n == 1 and specialStart then
            message = message .. WRC.Parsing.FormatPart(part, specialStart:len(), parsedMessage.chatType)
        else
            message = message .. WRC.Parsing.FormatPart(part, nil, parsedMessage.chatType)
        end
    end

    if hadText then
        local language = parsedMessage.language or WRC.Meta.GetCurrentLanguage(parsedMessage.playerUsername)
        if language ~= "en" or not WRC.Meta.CanUnderstand(language) then
            message = WRC.ChatColors["langprefix"] .. "[" .. WRC.Languages[language].name .. "]" .. WL_Utils.MagicSpace .. message
        end
    end

    if parsedMessage.chatType and WRC.ChatTypes[parsedMessage.chatType] then
        local chatTypeColor = WRC.Parsing.GetChatTypeTextColor(parsedMessage.chatType)
        message = chatTypeColor .. "[" .. WRC.ChatTypes[parsedMessage.chatType].volumePrefix .. "]" .. WL_Utils.MagicSpace .. message
    end

    if parsedMessage.fromRecorder then
        message = WRC.ChatColors["info"] .. "[Recorder]" .. WL_Utils.MagicSpace .. message
    end

    if WRC.Meta.HasNpcTag(parsedMessage.playerUsername) or parsedMessage.isNpc then
        message = WRC.ChatColors["npctag"] .. "[NPC]" .. WL_Utils.MagicSpace .. message
    end

    if WRC.Meta.HasAdminHammer(parsedMessage.playerUsername) or parsedMessage.parts[1].type == "alert" then
        local showAdminMarker = true
        if WRC.Meta.IsAdminIconEnabled then
            showAdminMarker = WRC.Meta.IsAdminIconEnabled(parsedMessage.playerUsername)
        end
        if showAdminMarker then
            local iconTag = ""
            if WRC.Meta.GetAdminIconTag then
                iconTag = WRC.Meta.GetAdminIconTag(parsedMessage.playerUsername, fontHeight)
            else
                iconTag = " <IMAGE:Item_Hammer," .. fontHeight .. "," .. fontHeight .. ">"
            end
            message = WRC.ChatColors["admintag"] .. "[Admin]" .. iconTag .. WL_Utils.MagicSpace .. message
        end
    end

    if parsedMessage.radioFrequency and parsedMessage.radioFrequency > 0 then
        if parsedMessage.isOwnRadio then
            local freq = tostring(parsedMessage.radioFrequency/1000) .. " MHz"
            message = WRC.ChatColors["radiochannel"] .. "[" .. freq .. "]" .. WL_Utils.MagicSpace .. message
        else
            message = WRC.ChatColors["radiochannel"] .. "[Radio]" .. WL_Utils.MagicSpace .. message
        end
    end

    return message
end

function WRC.Parsing.GetTextOnly(parsedMessage)
    local message = WRC.Meta.GetName(parsedMessage.playerUsername)
    for n, part in ipairs(parsedMessage.parts) do
        if n == 1 and part.type == "emote" and WRC.Parsing.GetSpecialStart(part.text) then
            message = message .. part.text
        elseif part.type == "textmuted" then
            message = message .. ' "Something you dont understand."'
        elseif part.type == "text" then
            message = message .. ' "' .. part.text .. '"'
        elseif part.type == "ooc" then
            message = message .. " (( " .. part.text .. " ))"
        elseif part.type == "environment" then
            message = message .. " [[ " .. part.text .. " ]]"
        else
            message = message .. " " .. part.text
        end
    end
    if message:contains("&lt;") then
        message = message:gsub("&lt;", "<")
    end
    if message:contains("&gt;") then
        message = message:gsub("&gt;", ">")
    end
    return message
end

function WRC.Parsing.GetLogText(parsedMessage)
    local message = ""
    if parsedMessage.radioFrequency and parsedMessage.radioFrequency > 0 then
        local freq = tostring(parsedMessage.radioFrequency/1000) .. " MHz"
        message = message .. "[" .. freq .. "] "
    end
    message = message .. "[" .. WRC.ChatTypes[parsedMessage.chatType].volumePrefix .. "] "
    message = message .. WRC.Parsing.GetTextOnly(parsedMessage)
    return message
end

local vowelReplacements = {
    e = {"a"},
    a = {"e", "o"},
    i = {"e"},
    o = {"a"},
    u = {"o"}
}

function getSlurredLetter(char, isWordStart, isWordEnd, strength)
    local vowels = "aeiou"
    local slurChance = ZombRand(1, 100)
    local chance = strength * 10

    if chance > 10 then
        if char:lower() == "s" and slurChance <= chance + 20 then
            return (char == "S") and "Sh" or "sh"
        end

        if char:lower() == "r" and slurChance <= chance then
            if slurChance % 2 == 0 then
                return "w"
            else
                return char:rep(ZombRand(2, 4))
            end
        end
    end

    if chance > 20 then
        if char:lower() == "l" and slurChance <= chance then
            return (slurChance % 2 == 0) and "w" or "r"
        end

        if char:lower() == "p" and slurChance <= chance then
            return (char == "P") and "B" or "b"
        end

        if char:lower() == "k" and slurChance <= chance then
            return (char == "K") and "G" or "g"
        end

        if char:lower() == "v" and slurChance <= chance then
            return (char == "V") and "B" or "b"
        end

        if char:lower() == "f" and slurChance <= chance then
            return (char == "F") and "V" or "v"
        end
    end

    if vowels:find(char:lower()) and slurChance <= chance then
        return char:rep(ZombRand(2, 4))
    end

    if chance > 30 and vowels:find(char:lower()) and slurChance <= chance + 30 then
        local replacements = vowelReplacements[char:lower()]
        if replacements then
            local replacement = replacements[ZombRand(1, #replacements + 1)]
            return (char == char:upper()) and replacement:upper() or replacement
        end
    end

    return char
end

function WRC.Parsing.MakeQuiet(text)
    if text:sub(1, 1) ~= "/" then
        return "/low " .. text
    end

    if text:sub(1, 3) == "/m " then
        return "/ml " .. text:sub(4)
    end

    if text:sub(1, 4) == "/me " then
        return "/mel " .. text:sub(5)
    end

    return text
end

function WRC.Parsing.SlurText(text, strength)
    local message = WRC.Parsing.ParseMessage(text)

    for _, part in ipairs(message.parts) do
        if part.type == "text" then
            local slurredText = {}
            local partText = part.text

            for i = 1, #partText do
                local char = partText:sub(i, i)
                local wordStart = (i == 1 or partText:sub(i - 1, i - 1) == " ")
                local wordEnd = (i == #partText or partText:sub(i + 1, i + 1) == " ")
                table.insert(slurredText, getSlurredLetter(char, wordStart, wordEnd, strength))
            end

            part.text = table.concat(slurredText)
        end
    end

    return WRC.Parsing.GetOriginalMessage(message)
end
