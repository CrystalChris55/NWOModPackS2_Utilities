if not isClient() then return end -- only in MP

require "WL_Utils"

WRC = WRC or {}
WRC.Meta = WRC.Meta or {}

WRC.GlobalState = WRC.GlobalState or {}
WRC.Meta.DisableOverride = false
WRC.Meta.LastChat = nil
WRC.Meta.ChatPreferences = WRC.Meta.ChatPreferences or {
    SayColor = WRC.ChatColors["text"],
    EmoteColor = WRC.ChatColors["emote"],
    DoColor = WRC.ChatColors["environment"],
    OocColor = WRC.ChatColors["ooc"],
    HighlightColor = WRC.ChatColors["highlight"],
    SlashHighlightColor = WRC.ChatColors["highlightslash"],
    AsteriskHighlightColor = WRC.ChatColors["highlightasterisk"],
    DoubleAsteriskHighlightColor = WRC.ChatColors["highlightdoubleasterisk"],
    WhisperVolumeColor = WRC.ChatColors["volumeprefixes"]["whisper"],
    LowVolumeColor = WRC.ChatColors["volumeprefixes"]["low"],
    SayVolumeColor = WRC.ChatColors["volumeprefixes"]["say"],
    LoudVolumeColor = WRC.ChatColors["volumeprefixes"]["loud"],
    ShoutVolumeColor = WRC.ChatColors["volumeprefixes"]["shout"],
    DiceMeleeAttackColor = "<RGB:0,0.75,0.75>",
    DiceMeleeDefenseColor = "<RGB:0,0.75,0.75>",
    DiceRangedAttackColor = "<RGB:0,0.75,0.75>",
    DiceRangedDefenseColor = "<RGB:0,0.75,0.75>",
    DiceSkillColor = "<RGB:1,1,1>",
    DicePerceptionColor = "<RGB:1,1,0>",
    DiceHidingColor = "<RGB:0.4,0.4,0.4>",
    DiceResolveColor = "<RGB:0.6,0.6,1>",
    DiceRobustnessColor = "<RGB:0.6,0.2,0.2>",
    UnreadTabTextColor = {r = 0, g = 0, b = 0},
    UnreadTabBackgroundColor = {r = 1, g = 0, b = 0},
    UnreadTabBlinking = true,
    OverheadTypingIndicator = true,
    ChatNotificationSoundEnabled = false,
    ChatNotificationRareSoundEnabled = true,
    ChatNotificationSound = "chatreceive",
    FocusNotificationSoundEnabled = false,
    FocusNotificationSound = "chatreceive",
    RadioNotificationSoundEnabled = false,
    ChatNotificationVolumePercent = 100,
    InvertStatus = false,
    SaveLastChat = false,
}

local function changeModifer(modifer, enable)
    local args = {}
    if enable then
        args[1] = "enable"
    else
        args[1] = "disable"
    end
    args[2] = modifer
    sendClientCommand(getPlayer(), "WRC", "SetModifier", args)
end

local function getModifier(username, modifier)
    if not WRC.PlayerModifiers[username] then return false end
    if not WRC.PlayerModifiers[username][modifier] then return false end
    return true
end

local function writeChatPrefs()
    local file = getFileWriter("WRC_ChatPreferences.txt", true, false)
    if not file then return end
    for k, v in pairs(WRC.Meta.ChatPreferences) do
        if type(v) == "boolean" then
            v = tostring(v)
        elseif type(v) == "table" and v.r ~= nil and v.g ~= nil and v.b ~= nil then
            v = v.r .. "," .. v.g .. "," .. v.b
        elseif type(v) == "number" then
            v = tostring(v)
        elseif type(v) == "string" then
            -- do nothing
        else
            print("WRC: Unknown type for chat preference " .. k .. ": " .. type(v))
            v = ""
        end
        file:write(k .. "=" .. v .. "\n")
    end
    file:close()
end

local function writeChatPref(preference, value)
    WRC.Meta.ChatPreferences[preference] = value
    writeChatPrefs()
end

local function getChatPref(preference)
    return WRC.Meta.ChatPreferences[preference]
end

local function getGlobalState(key)
    return WRC.GlobalState[key]
end

local function setGlobalState(key, value)
    WRC.GlobalState[key] = value
    sendClientCommand(getPlayer(), "WRC", "SetGlobalState", {key, value})
end

local function readChatPrefs()
    local file = getFileReader("WRC_ChatPreferences.txt", false)
    if not file then return end
    local line = file:readLine()
    while line do
        local split = string.split(line, "=")
        if #split == 2 then
            local val = split[2]
            if val == "true" then
                val = true
            elseif val == "false" then
                val = false
            else
                local r, g, b = val:match("^(%d+%.?%d*),(%d+%.?%d*),(%d+%.?%d*)$")
                if r and g and b then
                    local rgb = string.split(val, ",")
                    val = {r = tonumber(rgb[1]), g = tonumber(rgb[2]), b = tonumber(rgb[3])}
                elseif val:match("^%d+$") then
                    val = tonumber(val)
                end
            end
            WRC.Meta.ChatPreferences[split[1]] = val
        end
        line = file:readLine()
    end
    file:close()
end

function WRC.Meta.GetKnownLanguages()
    local md = getPlayer():getModData()
    local numKnown = md["WRC_NumKnownLanguages"] or 0
    if numKnown == 0 then
        md["WRC_NumKnownLanguages"] = 1
        if getPlayer():HasTrait("Deaf") then
            md["WRC_KnownLanguage1"] = "asl"
            return {"asl"}
        else
            md["WRC_KnownLanguage1"] = "en"
            return {"en"}
        end
    end
    local languages = {}
    for i=1, numKnown do
        table.insert(languages, md["WRC_KnownLanguage" .. i])
    end
    return languages
end

function WRC.Meta.AddLanguageTo(username, language)
    local args = {}
    args[1] = username
    args[2] = language
    sendClientCommand(getPlayer(), "WRC", "AddKnownLanguage", args)
end

function WRC.Meta.RemoveLanguageFrom(username, language)
    local args = {}
    args[1] = username
    args[2] = language
    sendClientCommand(getPlayer(), "WRC", "RemoveKnownLanguage", args)
end

local function writeLanguages(languages)
    local md = getPlayer():getModData()
    local numKnown = #languages
    if numKnown == 0 then
        numKnown = 1
        if getPlayer():HasTrait("Deaf") then
            md["WRC_KnownLanguage1"] = "asl"
            return
        else
            md["WRC_KnownLanguage1"] = "en"
            return
        end
    end
    md["WRC_NumKnownLanguages"] = numKnown
    for i=1, numKnown do
        md["WRC_KnownLanguage" .. i] = languages[i]
    end
end

function WRC.Meta.AddKnownLanguage(language)
    local languages = WRC.Meta.GetKnownLanguages()
    for i=1, #languages do
        if languages[i] == language then
            return
        end
    end
    table.insert(languages, language)
    writeLanguages(languages)
end

function WRC.Meta.RemoveKnownLanguage(language)
    local md = getPlayer():getModData()
    local known = WRC.Meta.GetKnownLanguages()
    local toKeep = {}
    for i=1, #known do
        if known[i] ~= language then
            table.insert(toKeep, known[i])
        end
    end
    writeLanguages(toKeep)
end

function WRC.Meta.CanSpeak(language)
    if WRC.Override() then return true end
    local known = WRC.Meta.GetKnownLanguages()
    for i=1, #known do
        if known[i] == language then
            return true
        end
    end
    return false
end

function WRC.Meta.CanUnderstand(language)
    if WRC.Override() then return true end
    local known = WRC.Meta.GetKnownLanguages()
    for _, l in ipairs(known) do
        if l == language then
            return true
        end
        local wrcLang = WRC.Languages[l]
        if wrcLang.canFullyUnderstand then
            for _, ll in ipairs(wrcLang.canFullyUnderstand) do
                if ll == language then
                    return true
                end
            end
        end
    end
    return false
end

function WRC.Meta.CanPartiallyUnderstand(language)
    if WRC.Override() then return true end
    local known = WRC.Meta.GetKnownLanguages()
    for _, l in ipairs(known) do
        local wrcLang = WRC.Languages[l]
        if wrcLang.canPartiallyUnderstand then
            for _, l in ipairs(wrcLang.canPartiallyUnderstand) do
                if l == language then
                    return true
                end
            end
        end
    end
    return false
end

function WRC.Meta.GetCurrentLanguage(username)
    if WRC.PlayerLanguages and WRC.PlayerLanguages[username] then
        return WRC.PlayerLanguages[username]
    end
    if getPlayer():getUsername() == username then
        local known = WRC.Meta.GetKnownLanguages()
        if #known > 0 then
            WRC.Meta.SetCurrentLanguage(known[1])
            return known[1]
        end
    end
    return "en"
end

function WRC.Meta.SetCurrentLanguage(language)
    local args = {}
    args[1] = language
    sendClientCommand(getPlayer(), "WRC", "SetPlayerLanguage", args)
end

function WRC.Meta.IsInRange(myPlayer, chattingPlayer, xyRange, zRange)
    if WRC.Override() then return true end
    xyRange = xyRange + 0.99
    if myPlayer:getDistanceSq(chattingPlayer) > xyRange * xyRange or math.abs(myPlayer:getZ() - chattingPlayer:getZ()) > zRange then
        return false
    end
    return true
end

function WRC.Meta.IsInPosRange(myPlayer, pos, xyRange, zRange)
    if WRC.Override() then return true end
    xyRange = xyRange + 0.99
    local xDist = myPlayer:getX() - pos.x
    local yDist = myPlayer:getY() - pos.y
    local zDist = math.abs(myPlayer:getZ() - pos.z)
    local xyDistSq = xDist * xDist + yDist * yDist
    if xyDistSq > xyRange * xyRange or zDist > zRange then
        return false
    end
    return true
end

function WRC.Meta.GetStatus(username)
    local status = nil
    if WRC.PlayerStatus and WRC.PlayerStatus[username] then
        status = WRC.PlayerStatus[username]
    end
    return status
end

function WRC.Meta.SetStatus(status)
    local args = {}
    args[1] = status
    sendClientCommand(getPlayer(), "WRC", "SetPlayerStatus", args)
end

function WRC.Meta.GetInvertedStatus(username)
    local inverted = false
    if WRC.InvertStatus and WRC.InvertStatus[username] then
        inverted = WRC.InvertStatus[username]
    end
    return inverted
end

function WRC.Meta.InvertStatus(inverted)
    local args = {}
    args[1] = inverted
    sendClientCommand(getPlayer(), "WRC", "InvertStatus", args)
end

function WRC.Meta.GetInjured(username)
    local injured = nil
    if WRC.InjuredAbove and WRC.InjuredAbove[username] then
        injured = WRC.InjuredAbove[username]
    end
    return injured
end

function WRC.Meta.SetInjured(injured)
    local args = {}
    args[1] = injured
    sendClientCommand(getPlayer(), "WRC", "SetInjuredAbove", args)
end

function WRC.Meta.getLimpLeft(username)
    local leftLimp = nil
    if WRC.LimpLeft and WRC.LimpLeft[username] then
        leftLimp = WRC.LimpLeft[username]
    end
    return leftLimp
end

function WRC.Meta.setLimpLeft(leftLimp)
    local args = {}
    args[1] = leftLimp
    sendClientCommand(getPlayer(), "WRC", "LimpLeft", args)
end

function WRC.Meta.getLimpRight(username)
    local rightLimp = nil
    if WRC.LimpRight and WRC.LimpRight[username] then
        rightLimp = WRC.LimpRight[username]
    end
    return rightLimp
end

function WRC.Meta.setLimpRight(rightLimp)
    local args = {}
    args[1] = rightLimp
    sendClientCommand(getPlayer(), "WRC", "LimpRight", args)
end

function WRC.Meta.GetName(username)
    local name = username
    if WRC.PlayerNames and WRC.PlayerNames[username] then
        name = WRC.PlayerNames[username]
    end
	return name
end

function WRC.Meta.SetName(newName)
    local player = getPlayer()
    player:getDescriptor():setForename(newName)
    player:getDescriptor():setSurname("")
    sendPlayerStatsChange(player)
    local args = {}
    args[1] = newName
    sendClientCommand(player, "WRC", "SetPlayerName", args)
end

function WRC.Meta.GetNameColor(username)
    local c = WRC.ChatColors["playerDefault"]
    if WRC.PlayerColors and WRC.PlayerColors[username] then
        c = WRC.PlayerColors[username]
    end
    return "<RGB:" .. c.r .. "," .. c.g .. "," .. c.b .. ">"
end

function WRC.Meta.GetNameColorRGB(username)
    local c = WRC.ChatColors["playerDefault"]
    if WRC.PlayerColors and WRC.PlayerColors[username] then
        c = WRC.PlayerColors[username]
    end
    return c
end

function WRC.Meta.SetNameColor(r, g, b)
    local args = {}
    args[1] = r
    args[2] = g
    args[3] = b
    sendClientCommand(getPlayer(), "WRC", "SetPlayerColor", args)
end

function WRC.Meta.GetSayColor()
    return getChatPref("SayColor")
end

function WRC.Meta.SetSayColor(color)
    writeChatPref("SayColor", color)
end

function WRC.Meta.GetEmoteColor()
    return getChatPref("EmoteColor")
end

function WRC.Meta.SetEmoteColor(color)
    writeChatPref("EmoteColor", color)
end

function WRC.Meta.GetDoColor()
    return getChatPref("DoColor")
end

function WRC.Meta.SetDoColor(doColor)
    writeChatPref("DoColor", doColor)
end

function WRC.Meta.GetOocColor()
    return getChatPref("OocColor")
end

function WRC.Meta.SetOocColor(color)
    writeChatPref("OocColor", color)
end

function WRC.Meta.GetHighlightColor()
    return getChatPref("HighlightColor") or WRC.ChatColors["highlight"]
end

function WRC.Meta.SetHighlightColor(color)
    writeChatPref("HighlightColor", color)
end

function WRC.Meta.GetSlashHighlightColor()
    return getChatPref("SlashHighlightColor") or WRC.ChatColors["highlightslash"]
end

function WRC.Meta.SetSlashHighlightColor(color)
    writeChatPref("SlashHighlightColor", color)
end

function WRC.Meta.GetAsteriskHighlightColor()
    return getChatPref("AsteriskHighlightColor") or WRC.ChatColors["highlightasterisk"]
end

function WRC.Meta.SetAsteriskHighlightColor(color)
    writeChatPref("AsteriskHighlightColor", color)
end

function WRC.Meta.GetDoubleAsteriskHighlightColor()
    return getChatPref("DoubleAsteriskHighlightColor") or WRC.ChatColors["highlightdoubleasterisk"]
end

function WRC.Meta.SetDoubleAsteriskHighlightColor(color)
    writeChatPref("DoubleAsteriskHighlightColor", color)
end

function WRC.Meta.GetWhisperVolumeColor()
    return getChatPref("WhisperVolumeColor")
end

function WRC.Meta.SetWhisperVolumeColor(color)
    writeChatPref("WhisperVolumeColor", color)
end

function WRC.Meta.GetLowVolumeColor()
    return getChatPref("LowVolumeColor")
end

function WRC.Meta.SetLowVolumeColor(color)
    writeChatPref("LowVolumeColor", color)
end

function WRC.Meta.GetSayVolumeColor()
    return getChatPref("SayVolumeColor")
end

function WRC.Meta.SetSayVolumeColor(color)
    writeChatPref("SayVolumeColor", color)
end

function WRC.Meta.GetLoudVolumeColor()
    return getChatPref("LoudVolumeColor")
end

function WRC.Meta.SetLoudVolumeColor(color)
    writeChatPref("LoudVolumeColor", color)
end

function WRC.Meta.GetShoutVolumeColor()
    return getChatPref("ShoutVolumeColor")
end

function WRC.Meta.SetShoutVolumeColor(color)
    writeChatPref("ShoutVolumeColor", color)
end

function WRC.Meta.GetDiceMeleeAttackColor()
    return getChatPref("DiceMeleeAttackColor") or "<RGB:0,0.75,0.75>"
end

function WRC.Meta.SetDiceMeleeAttackColor(color)
    writeChatPref("DiceMeleeAttackColor", color)
end

function WRC.Meta.GetDiceMeleeDefenseColor()
    return getChatPref("DiceMeleeDefenseColor") or "<RGB:0,0.75,0.75>"
end

function WRC.Meta.SetDiceMeleeDefenseColor(color)
    writeChatPref("DiceMeleeDefenseColor", color)
end

function WRC.Meta.GetDiceRangedAttackColor()
    return getChatPref("DiceRangedAttackColor") or "<RGB:0,0.75,0.75>"
end

function WRC.Meta.SetDiceRangedAttackColor(color)
    writeChatPref("DiceRangedAttackColor", color)
end

function WRC.Meta.GetDiceRangedDefenseColor()
    return getChatPref("DiceRangedDefenseColor") or "<RGB:0,0.75,0.75>"
end

function WRC.Meta.SetDiceRangedDefenseColor(color)
    writeChatPref("DiceRangedDefenseColor", color)
end

function WRC.Meta.GetDiceSkillColor()
    return getChatPref("DiceSkillColor") or "<RGB:1,1,1>"
end

function WRC.Meta.SetDiceSkillColor(color)
    writeChatPref("DiceSkillColor", color)
end

function WRC.Meta.GetDicePerceptionColor()
    return getChatPref("DicePerceptionColor") or "<RGB:1,1,0>"
end

function WRC.Meta.SetDicePerceptionColor(color)
    writeChatPref("DicePerceptionColor", color)
end

function WRC.Meta.GetDiceHidingColor()
    return getChatPref("DiceHidingColor") or "<RGB:0.4,0.4,0.4>"
end

function WRC.Meta.SetDiceHidingColor(color)
    writeChatPref("DiceHidingColor", color)
end

function WRC.Meta.GetDiceResolveColor()
    return getChatPref("DiceResolveColor") or "<RGB:0.6,0.6,1>"
end

function WRC.Meta.SetDiceResolveColor(color)
    writeChatPref("DiceResolveColor", color)
end

function WRC.Meta.GetDiceRobustnessColor()
    return getChatPref("DiceRobustnessColor") or "<RGB:0.6,0.2,0.2>"
end

function WRC.Meta.SetDiceRobustnessColor(color)
    writeChatPref("DiceRobustnessColor", color)
end

function WRC.Meta.EnableSaveLastChat()
    writeChatPref("SaveLastChat", true)
end

function WRC.Meta.DisableSaveLastChat()
    writeChatPref("SaveLastChat", false)
end

function WRC.Meta.IsSaveLastChatEnabled()
    return getChatPref("SaveLastChat")
end

WRC.Meta.FocusedPersons = WRC.Meta.FocusedPersons or {}

local function getPlayerFromForename(forename)
    for i = 0, getOnlinePlayers():size() - 1 do
        local player = getOnlinePlayers():get(i)
        if player:getDescriptor():getForename() == forename then
            return player
        end
    end
    return nil
end

function WRC.Meta.FocusOn(forename)
    if not WRC.Meta.FocusedPersons then
        WRC.Meta.FocusedPersons = {}
    end
    if WRC.Meta.IsFocusedOn(forename) then return end
    table.insert(WRC.Meta.FocusedPersons, forename)
end

function WRC.Meta.UnfocusOn(forename)
    if not WRC.Meta.FocusedPersons then
        WRC.Meta.FocusedPersons = {}
    end
    local newFocused = {}
    for i=1, #WRC.Meta.FocusedPersons do
        if WRC.Meta.FocusedPersons[i] ~= forename then
            table.insert(newFocused, WRC.Meta.FocusedPersons[i])
        end
    end
    WRC.Meta.FocusedPersons = newFocused
end

function WRC.Meta.HasFocus()
    if not WRC.Meta.FocusedPersons then
        WRC.Meta.FocusedPersons = {}
    end
    return #WRC.Meta.FocusedPersons > 0
end

function WRC.Meta.IsFocusedOn(forename)
    if not WRC.Meta.FocusedPersons then
        WRC.Meta.FocusedPersons = {}
    end
    for i=1, #WRC.Meta.FocusedPersons do
        if WRC.Meta.FocusedPersons[i] == forename then
            return true
        end
    end
    return false
end

function WRC.Meta.InvitePrivate(forename)
    if not forename then return false end
    local target = getPlayerFromUsername(forename)
    if not target or target == getPlayer() then return false end
    if getPlayer():getDistanceSq(target) > 100 then return false end
    if WRC.Meta.PrivateWith then return false end
    sendClientCommand(getPlayer(), "WRC", "InvitePrivate", {forename})
    WL_Utils.addInfoToChat("You have invited " .. WRC.Meta.GetName(forename) .. " to a private chat.")
    return true
end

function WRC.Meta.OnPrivateInvite(otherUser)
    local w = 300
    local h = 200
    local x = getCore():getScreenWidth() / 2 - w / 2
    local y = getCore():getScreenHeight() / 2 - h / 2
    local othersName = WRC.Meta.GetName(otherUser)
    local dialog = ISModalDialog:new(x, y, w, h, "Start private chat with " .. othersName .. "?", true, otherUser, WRC.Meta.OnPrivateInviteResponse)
    dialog:initialise()
    dialog:addToUIManager()
end

function WRC.Meta.OnPrivateInviteResponse(otherUser, button)
    if button.internal == "YES" then
        WRC.Meta.StartPrivate(otherUser)
        ISChat.instance.panel:activateView("Private")
        WL_Utils.addInfoToChat("Private chat started with " .. WRC.Meta.GetName(otherUser) .. ".")
        sendClientCommand(getPlayer(), "WRC", "AcceptPrivateInvite", {otherUser})
    else
        sendClientCommand(getPlayer(), "WRC", "DeclinePrivateInvite", {otherUser})
    end
end

function WRC.Meta.StartPrivate(username)
    WRC.Meta.PrivatePartner = username
    WRC.Meta.ShowPrivateChat = true
end

function WRC.Meta.StopPrivate(skipSend)
    if not skipSend and WRC.Meta.PrivatePartner then
        sendClientCommand(getPlayer(), "WRC", "StopPrivate", {WRC.Meta.PrivatePartner})
    end
    WRC.Meta.PrivatePartner = nil
end

function WRC.Meta.ClosePrivate()
    ISChat.instance.panel:activateView("Private")
    ISChat.instance:onContextClear()
    WRC.Meta.ShowPrivateChat = false
    ISChat.instance.panel:activateView("General")
end

function WRC.Meta.HasPrivate(simple)
    if simple and WRC.Meta.ShowPrivateChat then return true end
    if not WRC.Meta.PrivatePartner then return false end
    local others = WRC.GetAllPlayersInRange(10, 0)
    if #others ~= 1 or others[1]:getUsername() ~= WRC.Meta.PrivatePartner then return false end
    return true
end

function WRC.Meta.EnableAdminHammer()
    if not WL_Utils.canModerate(getPlayer()) then return end
    changeModifer("adminHammer", true)
end

function WRC.Meta.DisableAdminHammer()
    changeModifer("adminHammer", false)
end

function WRC.Meta.HasAdminHammer(username)
    return getModifier(username, "adminHammer")
end

function WRC.Meta.EnableNpcTag()
    if not WL_Utils.canModerate(getPlayer()) then return end
    changeModifer("npcTag", true)
end

function WRC.Meta.DisableNpcTag()
    changeModifer("npcTag", false)
end

function WRC.Meta.HasNpcTag(username)
    return getModifier(username, "npcTag")
end

function WRC.Meta.EnableAfk()
    changeModifer("afk", true)
end

function WRC.Meta.DisableAfk()
    changeModifer("afk", false)
end

function WRC.Meta.IsAfk(username)
    return getModifier(username, "afk")
end

function WRC.Meta.EnableHairGrowth()
    changeModifer("hairGrowth", true)
end

function WRC.Meta.DisableHairGrowth()
    changeModifer("hairGrowth", false)
end

function WRC.Meta.IsHairGrowthEnabled(username)
    return getModifier(username, "hairGrowth")
end

function WRC.Meta.GetUnreadTabOptions()
    local textColor = getChatPref("UnreadTabTextColor")
    local backgroundColor = getChatPref("UnreadTabBackgroundColor")
    local blinking = getChatPref("UnreadTabBlinking")
    return textColor, backgroundColor, blinking
end

function WRC.Meta.SetUnreadTabTextColor(color)
    if not color or color == "" then
        writeChatPref("UnreadTabTextColor", nil)
        WL_Utils.addInfoToChat("Unread tab text color reset to default.")
        return
    end
    local colorVals = WRC.GetColor(color)
    if not colorVals then return end
    writeChatPref("UnreadTabTextColor", colorVals)
    WL_Utils.addInfoToChat("<RGB:" .. colorVals.r .. "," .. colorVals.g .. "," .. colorVals.b .. ">Unread tab text color updated.")
end

function WRC.Meta.SetUnreadTabBackgroundColor(color)
    if not color or color == "" then
        writeChatPref("UnreadTabBackgroundColor", nil)
        WL_Utils.addInfoToChat("Unread tab background color reset to default.")
        return
    end
    local colorVals = WRC.GetColor(color)
    if not colorVals then return end
    writeChatPref("UnreadTabBackgroundColor", colorVals)
    WL_Utils.addInfoToChat("<RGB:" .. colorVals.r .. "," .. colorVals.g .. "," .. colorVals.b .. ">Unread tab background color updated.")
end

function WRC.Meta.SetUnreadTabBlinking(blinking)
    writeChatPref("UnreadTabBlinking", blinking)
end

function WRC.Meta.GetOverheadTypingIndicator()
    return getChatPref("OverheadTypingIndicator")
end

function WRC.Meta.SetOverheadTypingIndicator(enabled)
    writeChatPref("OverheadTypingIndicator", enabled)
end

function WRC.Meta.IsChatNotificationSoundEnabled()
    return getChatPref("ChatNotificationSoundEnabled") == true
end

function WRC.Meta.SetChatNotificationSoundEnabled(enabled)
    writeChatPref("ChatNotificationSoundEnabled", enabled == true)
end

local notificationSoundOptions = {
    { id = "chatreceive", label = "chatreceive.ogg" },
    { id = "WC-Type-Writer", label = "WC-Type-Writer.ogg" },
}

local notificationSoundOptionLookup = {}
for _, option in ipairs(notificationSoundOptions) do
    notificationSoundOptionLookup[option.id] = true
end

local function normalizeNotificationSound(soundId)
    local value = tostring(soundId or "")
    if notificationSoundOptionLookup[value] then
        return value
    end
    return "chatreceive"
end

function WRC.Meta.GetNotificationSoundOptions()
    return notificationSoundOptions
end

function WRC.Meta.GetChatNotificationSound()
    return normalizeNotificationSound(getChatPref("ChatNotificationSound"))
end

function WRC.Meta.SetChatNotificationSound(soundId)
    writeChatPref("ChatNotificationSound", normalizeNotificationSound(soundId))
end

function WRC.Meta.IsChatNotificationRareSoundEnabled()
    local pref = getChatPref("ChatNotificationRareSoundEnabled")
    if pref == nil then return true end
    return pref == true
end

function WRC.Meta.SetChatNotificationRareSoundEnabled(enabled)
    writeChatPref("ChatNotificationRareSoundEnabled", enabled == true)
end

function WRC.Meta.IsFocusNotificationSoundEnabled()
    return getChatPref("FocusNotificationSoundEnabled") == true
end

function WRC.Meta.SetFocusNotificationSoundEnabled(enabled)
    writeChatPref("FocusNotificationSoundEnabled", enabled == true)
end

function WRC.Meta.GetFocusNotificationSound()
    return normalizeNotificationSound(getChatPref("FocusNotificationSound"))
end

function WRC.Meta.SetFocusNotificationSound(soundId)
    writeChatPref("FocusNotificationSound", normalizeNotificationSound(soundId))
end

function WRC.Meta.IsRadioNotificationSoundEnabled()
    return getChatPref("RadioNotificationSoundEnabled") == true
end

function WRC.Meta.SetRadioNotificationSoundEnabled(enabled)
    writeChatPref("RadioNotificationSoundEnabled", enabled == true)
end

function WRC.Meta.GetChatNotificationVolumePercent()
    local volume = getChatPref("ChatNotificationVolumePercent")
    if type(volume) ~= "number" then
        return 100
    end
    volume = math.floor(volume + 0.5)
    return math.max(0, math.min(100, volume))
end

function WRC.Meta.SetChatNotificationVolumePercent(volume)
    local value = tonumber(volume) or 100
    value = math.floor(value + 0.5)
    writeChatPref("ChatNotificationVolumePercent", math.max(0, math.min(100, value)))
end

function WRC.Meta.GetChatNotificationVolume()
    return WRC.Meta.GetChatNotificationVolumePercent() / 100
end

local radioSyncOption = nil
function WRC.Meta.GetRadioSync()
    return radioSyncOption
end

function WRC.Meta.SetRadioSync(channel)
    radioSyncOption = channel
end

function WRC.Meta.GetRadioJammer()
    return getGlobalState("radioJammer")
end

function WRC.Meta.SetRadioJammer(enabled)
    setGlobalState("radioJammer", enabled)
end

WRC.Meta.RegisteredActions = {}

function WRC.Meta.RegisterAction(actionName, actionFunc)
    table.insert(WRC.Meta.RegisteredActions, {
        name = actionName,
        func = actionFunc
    })
end

function WRC.Meta.CreateActionsContext(context, myPlayer, players)
    local actionsOption = context:addOptionOnTop("Actions", nil, nil)
    local actionsContext = context:getNew(context)
    context:addSubMenu(actionsOption, actionsContext)
    actionsContext:addOption("Go AFK", nil, WRC.Commands.GoAFK)
    
    local languageOption = actionsContext:addOption("Choose Language", nil, nil)
    local languageContext = actionsContext:getNew(actionsContext)
    actionsContext:addSubMenu(languageOption, languageContext)
    for _, language in ipairs(WRC.Meta.GetKnownLanguages()) do
        languageContext:addOption(WRC.Languages[language].name .. " (" .. language .. ")", language, WRC.Commands.SetLang)
    end
    
    local focusablePlayers = {}
    local unfocusablePlayers = {}
    local tradablePlayers = {}
    
    for i=0,players:size()-1 do
        local player = players:get(i)
        local forename = player:getDescriptor():getForename()
        
        if WRC.Meta.IsFocusedOn(forename) then
            table.insert(unfocusablePlayers, forename)
        else
            if WRC.CanSeePlayer(player) then
                table.insert(focusablePlayers, forename)
            end
        end
        if WRC.CanSeePlayer(player) then
            table.insert(tradablePlayers, player)
        end
    end
    
    table.sort(focusablePlayers)
    table.sort(unfocusablePlayers)
    table.sort(tradablePlayers, function (a,b) return myPlayer:getDistanceSq(a) < myPlayer:getDistanceSq(b) end)
    
    local focusOption = actionsContext:addOption("Focus On", nil, nil)
    if #focusablePlayers > 0 then
        table.sort(focusablePlayers)
        local focusContext = actionsContext:getNew(actionsContext)
        actionsContext:addSubMenu(focusOption, focusContext)
        for _, forename in ipairs(focusablePlayers) do
            focusContext:addOption(forename, '"' .. forename .. '"', WRC.Commands.Focus)
        end
        focusOption.notAvailable = false
    else
        focusOption.notAvailable = true
    end

    local unfocusOption = actionsContext:addOption("Unfocus From", nil, nil)
    if #unfocusablePlayers > 0 then
        table.sort(unfocusablePlayers)
        local unfocusContext = actionsContext:getNew(actionsContext)
        actionsContext:addSubMenu(unfocusOption, unfocusContext)
        for _, forename in ipairs(unfocusablePlayers) do
            unfocusContext:addOption(forename, '"' .. forename .. '"', WRC.Commands.Unfocus)
        end
        unfocusOption.notAvailable = false
    else
        unfocusOption.notAvailable = true
    end

    local tradingOption = actionsContext:addOption("Trade With", nil, nil)
    if #tradablePlayers > 0 then
        local tradingContext = context:getNew(context)
        context:addSubMenu(tradingOption, tradingContext)
        for _, player in ipairs(tradablePlayers) do
            local forename = player:getDescriptor():getForename()
            tradingContext:addOption(forename, '"' .. forename .. '"', WRC.Commands.Trade)
        end
        tradingOption.notAvailable = false
    else
        tradingOption.notAvailable = true
    end

    if WRC.Meta.HasPrivate(true) then
        actionsContext:addOption("Close Private Chat", nil, WRC.Commands.StopPrivateChat)
    else
        local privateablePlayers = WRC.GetAllPlayersInRange(5, 0)
        if #privateablePlayers == 1 then
            local forename = privateablePlayers[1]:getDescriptor():getForename()
            local username = privateablePlayers[1]:getUsername()
            actionsContext:addOption("Invite Private: " .. forename, username, WRC.Meta.InvitePrivate)
        end
    end

    for _, action in ipairs(WRC.Meta.RegisteredActions) do
        actionsContext:addOption(action.name, nil, action.func)
    end

    actionsContext:addOption("Show Help", nil, WRC.Commands.Help)
    actionsContext:addOption("List RP Chat Commands", nil, WRC.Commands.ListAllCommands)
end

function WRC.Meta.CreateCharacterContext(context, myPlayer)
    local characterOption = context:insertOptionAfter("Actions", "Character", nil, nil)
    local characterContext = context:getNew(context)
    context:addSubMenu(characterOption, characterContext)

    characterContext:addOption("Set Name", nil, WRC.MakeShowDialogPrompt("Input your new name", WRC.Commands.SetName))

    characterContext:addOption("Grow Hair", nil, WRC.Commands.GrowHair)
    characterContext:addOption("Set Hair Color", nil, WRC.MakeColorDialogPrompt("Set Hair Color", WRC.Commands.SetHairColor))
    if not myPlayer:isFemale() then
        characterContext:addOption("Grow Beard", nil, WRC.Commands.GrowBeard)
        characterContext:addOption("Set Beard Color", nil, WRC.MakeColorDialogPrompt("Set Beard Color", WRC.Commands.SetBeardColor))
    end

    if WRC.Meta.IsHairGrowthEnabled(getPlayer():getUsername()) then
        characterContext:addOption("Disable Hair Growth", "off", WRC.Commands.HairGrowth)
    else
        characterContext:addOption("Enable Hair Growth", "on", WRC.Commands.HairGrowth)
    end

    if WRC.Buffs.IsAutoCleanEnabled() then
        characterContext:addOption("Disable Autoclean", false, WRC.Buffs.SetAutoCleanEnabled)
    else
        characterContext:addOption("Enable Autoclean", true, WRC.Buffs.SetAutoCleanEnabled)
    end

    local injureSelfOption = characterContext:addOption("Add Injury", nil, nil)
    local injureSelfContext = characterContext:getNew(characterContext)
    characterContext:addSubMenu(injureSelfOption, injureSelfContext)

    for _, bodyPartStr in ipairs(WRC.GetBodyParts()) do
        local bodyPart = BodyPartType.FromString(bodyPartStr)
        local bodyPartOption = injureSelfContext:addOption(BodyPartType.getDisplayName(bodyPart), nil, nil)
        local bodyPartContext = injureSelfContext:getNew(injureSelfContext)
        injureSelfContext:addSubMenu(bodyPartOption, bodyPartContext)

        for _, injury in ipairs(WRC.GetInjuries()) do
            bodyPartContext:addOption(injury, '"' .. bodyPartStr .. '" "' .. injury .. '"', WRC.Commands.Injure)
        end
    end

    if WRC.Meta.GetInjured(getPlayer():getUsername()) then
        characterContext:addOption("Disable Injured Tag", "off", WRC.Commands.InjuredAbove)
    else
        characterContext:addOption("Enable Injured Tag", "on", WRC.Commands.InjuredAbove)
    end

    local limpOption = characterContext:addOption("Toggle Limp", nil, nil)
    local limpMenu = characterContext:getNew(characterContext)
    characterContext:addSubMenu(limpOption, limpMenu)
    if WRC.Meta.getLimpLeft(getPlayer():getUsername()) then
        limpMenu:addOption("Disable Limp Left", "off", WRC.Commands.LimpLeft)
    else
        if getPlayer():isGodMod() then
            WL_ContextMenuUtils.missingRequirement(limpMenu, "Enable Limp Left", "You must disable God Mode first.")
        else
            if WRC.Meta.getLimpRight(getPlayer():getUsername()) then
                WL_ContextMenuUtils.missingRequirement(limpMenu, "Enable Limp Left", "You must disable Limp Right first.")
            else
                limpMenu:addOption("Enable Limp Left", "on", WRC.Commands.LimpLeft)
            end
        end
    end
    if WRC.Meta.getLimpRight(getPlayer():getUsername()) then
        limpMenu:addOption("Disable Limp Right", "off", WRC.Commands.LimpRight)
    else
        if getPlayer():isGodMod() then
            WL_ContextMenuUtils.missingRequirement(limpMenu, "Enable Limp Right", "You must disable God Mode first.")
        else
            if WRC.Meta.getLimpLeft(getPlayer():getUsername()) then
                WL_ContextMenuUtils.missingRequirement(limpMenu, "Enable Limp Right", "You must disable Limp Left first.")
            else
                limpMenu:addOption("Enable Limp Right", "on", WRC.Commands.LimpRight)
            end
        end
    end

    local respawnOption = characterContext:addOption("Respawn", nil, WRC.Commands.Respawn)
    if myPlayer:isDead() then
        respawnOption.notAvailable = true
    end
    local tt = ISToolTip:new()
    tt:initialise()
    tt:setName("Respawn")
    tt.description = "Will kill your character, deleting your body and all items."
    respawnOption.toolTip = tt
end

function WRC.Meta.CreateChatSettingsContext(context)
    local chatSettingsOption = context:insertOptionAfter("Character", "RP Chat Settings", nil, nil)
    local chatSettingsContext = context:getNew(context)
    context:addSubMenu(chatSettingsOption, chatSettingsContext)

    local saveLast = WRC.Meta.IsSaveLastChatEnabled()
    chatSettingsContext:addOption((saveLast and "Disable" or "Enable") .. " Keep Last", not saveLast and "on" or "off", WRC.Commands.KeepLast)

    chatSettingsContext:addOption("Chat Colors/Sounds Menu", nil, WRC.Meta.OpenChatColorsSoundsMenu)

    local overheadTypingIndicator = WRC.Meta.GetOverheadTypingIndicator()
    chatSettingsContext:addOption((overheadTypingIndicator and "Disable" or "Enable") .. " Overhead Typing Indicator", not overheadTypingIndicator, WRC.Meta.SetOverheadTypingIndicator)

    if WRC.Meta.GetInvertedStatus(getPlayer():getUsername()) then
        chatSettingsContext:addOption("Disable Inverted Status", "off", WRC.Commands.InvertStatus)
    else
        chatSettingsContext:addOption("Enable Inverted Status", "on", WRC.Commands.InvertStatus)
    end
end

function WRC.Meta.OpenChatColorsSoundsMenu()
    require "NWOWCchatcolorsmenu"

    local width = 850
    local height = 945
    local x = (getCore():getScreenWidth() - width) / 2
    local y = (getCore():getScreenHeight() / 2) - height / 2

    local menu = ChatColorsMenu:new(x, y, width, height)
    menu:initialise()
    menu:addToUIManager()
end

function WRC.Meta.CreateAdminContext(context, myPlayer, players)
    local adminOption = context:insertOptionAfter("RP Chat Settings", "RP Chat Admin", nil, nil)
    local adminContext = context:getNew(context)
    context:addSubMenu(adminOption, adminContext)

    if WRC.Meta.HasAdminHammer(myPlayer:getUsername()) then
        adminContext:addOption("Disable Admin Hammer", "off", WRC.Commands.Hammer)
    else
        adminContext:addOption("Enable Admin Hammer", "on", WRC.Commands.Hammer)
    end

    if WRC.Meta.HasNpcTag(myPlayer:getUsername()) then
        adminContext:addOption("Disable NPC Tag", "off", WRC.Commands.NpcTag)
    else
        adminContext:addOption("Enable NPC Tag", "on", WRC.Commands.NpcTag)
    end

    if WRC.Meta.DisableOverride then
        adminContext:addOption("Enable Admin Chat Override", "on", WRC.Commands.Override)
    else
        adminContext:addOption("Disable Admin Chat Override", "off", WRC.Commands.Override)
    end

    if WRC.Meta.GetRadioJammer() then
        adminContext:addOption("Disable Radio Jammer", "off", WRC.Commands.RadioJammer)
    else
        adminContext:addOption("Enable Radio Jammer", "on", WRC.Commands.RadioJammer)
    end

    local usernames = {}
    for i=0,players:size()-1 do
        local username = players:get(i):getUsername()
        table.insert(usernames, {WRC.Meta.GetName(username) .. " (" .. username .. ")", username})
    end
    local languages = {}
    for code, language in pairs(WRC.Languages) do
        table.insert(languages, {language.name .. " (" .. code .. ")", code})
    end
    table.sort(usernames, function (a,b) return a[1] < b[1] end)
    table.sort(languages, function (a,b) return a[1] < b[1] end)

    adminContext:addOption("Language Manager", adminContext, function(args)
        NWOAT_LanguageMenu:new()
    end)

    local addLangOption = adminContext:addOption("Add Language", nil, nil)
    local addLangContext = adminContext:getNew(adminContext)
    adminContext:addSubMenu(addLangOption, addLangContext)
    for _,p in ipairs(usernames) do
        local userDisplayName = p[1]
        local username = p[2]
        local playerOption = addLangContext:addOption(userDisplayName, nil, nil)
        local playerContext = addLangContext:getNew(addLangContext)
        addLangContext:addSubMenu(playerOption, playerContext)
        for _, l in ipairs(languages) do
            local languageDisplayName = l[1]
            local code = l[2]
            playerContext:addOption(languageDisplayName, '"' .. username .. '" ' .. code, WRC.Commands.AddLang)
        end
    end
    local removeLangOption = adminContext:addOption("Remove Language", nil, nil)
    local removeLangContext = adminContext:getNew(adminContext)
    adminContext:addSubMenu(removeLangOption, removeLangContext)
    for _,p in ipairs(usernames) do
        local userDisplayName = p[1]
        local username = p[2]
        local playerOption = removeLangContext:addOption(userDisplayName, nil, nil)
        local playerContext = removeLangContext:getNew(removeLangContext)
        removeLangContext:addSubMenu(playerOption, playerContext)
        for _, l in ipairs(languages) do
            local languageDisplayName = l[1]
            local code = l[2]
            playerContext:addOption(languageDisplayName, '"' .. username .. '" ' .. code, WRC.Commands.RemoveLang)
        end
    end
end

Events.OnLoad.Add(function()
    readChatPrefs()
end)
