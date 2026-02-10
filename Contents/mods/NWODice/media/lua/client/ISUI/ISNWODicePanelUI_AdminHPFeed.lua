local function normalizeUsername(value)
    return tostring(value or ""):gsub("^%s*(.-)%s*$", "%1"):lower()
end

function ISNWODicePanelUI:getInitiativePlayerUsernameLookup()
    local lookup = {}
    for _, entry in ipairs(self.initiativeTracker or {}) do
        if type(entry) == "table" then
            local username = normalizeUsername(entry.username)
            if username ~= "" then
                lookup[username] = true
            end
        end
    end
    return lookup
end

function ISNWODicePanelUI:clearNearbyHPFeed()
    self.adminNearbyHPEntries = {}
    self:refreshNearbyHPFeedList()
end

function ISNWODicePanelUI:requestNearbyPlayerHPSnapshot()
    if not self:isAdminUser() then
        return
    end
    sendClientCommand("NWODice", "RequestNearbyPlayersHP", {})
end

function ISNWODicePanelUI:updateNearbyPlayerHPEntry(args)
    if not args then
        return
    end

    self.adminNearbyHPEntries = self.adminNearbyHPEntries or {}
    local key = args.username or tostring(args.onlineID or "")
    if key == "" then
        return
    end

    local entry = self.adminNearbyHPEntries[key] or {}
    entry.onlineID = tonumber(args.onlineID) or entry.onlineID
    entry.username = args.username or entry.username or key
    entry.displayName = args.displayName or entry.displayName or entry.username
    entry.healthPoints = tonumber(args.healthPoints) or entry.healthPoints
    entry.armourPoints = tonumber(args.armourPoints) or entry.armourPoints
    entry.armourType = args.armourType or entry.armourType or "No Armour"
    entry.updatedAt = tonumber(args.updatedAt) or getTimestampMs()
    self.adminNearbyHPEntries[key] = entry
    self:syncTrackedPlayerFromNearbyEntry(entry)

    self:refreshNearbyHPFeedList()
end

function ISNWODicePanelUI:refreshNearbyHPFeedList()
    if not self.adminNearbyHPList then
        return
    end

    local initiativeLookup = self:getInitiativePlayerUsernameLookup()
    local hasInitiativePlayers = false
    for _ in pairs(initiativeLookup) do
        hasInitiativePlayers = true
        break
    end

    local selectedEntry = self:getSelectedNearbyPlayerEntry()
    local selectedUsername = selectedEntry and tostring(selectedEntry.username or "") or nil
    self.adminNearbyHPList:clear()
    local rows = {}
    for _, entry in pairs(self.adminNearbyHPEntries or {}) do
        local usernameKey = normalizeUsername(entry and entry.username)
        if hasInitiativePlayers and usernameKey ~= "" and initiativeLookup[usernameKey] then
            table.insert(rows, entry)
        end
    end

    table.sort(rows, function(a, b)
        local aName = tostring(a.displayName or a.username or "")
        local bName = tostring(b.displayName or b.username or "")
        return aName:lower() < bName:lower()
    end)

    local selectedIndex = nil
    for i, entry in ipairs(rows) do
        self:syncTrackedPlayerFromNearbyEntry(entry)
        local display = tostring(entry.displayName or entry.username or ("Player " .. tostring(i)))
        self.adminNearbyHPList:addItem(display, entry)
        if selectedUsername and tostring(entry.username or "") == selectedUsername then
            selectedIndex = i
        end
    end

    if selectedIndex then
        self.adminNearbyHPList.selected = selectedIndex
    end

    self:refreshPlayerStatusList()
    self:refreshTurnTakenTickBox()
end

function ISNWODicePanelUI:onRefreshNearbyHPButton()
    self:clearNearbyHPFeed()
    self:requestNearbyPlayerHPSnapshot()
end

function ISNWODicePanelUI.doDrawNearbyHPItem(self, y, item, alt)
    local entry = item.item or {}
    local displayName = tostring(entry.displayName or "Unknown")
    local username = tostring(entry.username or "")
    local name = displayName
    if username ~= "" then
        name = displayName .. " [" .. username .. "]"
    end

    local owner = self
    while owner and not owner.getTrackedStatusesText do
        owner = owner.parent
    end
    local turnTaken = owner and owner.isTrackedPlayerTurnTaken and owner:isTrackedPlayerTurnTaken(username) or false
    local statusesText = owner and owner.getTrackedStatusesText and owner:getTrackedStatusesText(username) or "None"

    local hpValue = tonumber(entry.healthPoints)
    local hpText = hpValue and ("HP: " .. tostring(hpValue)) or "HP: ?"
    local armourPoints = tonumber(entry.armourPoints)
    local armourType = tostring(entry.armourType or "No Armour")
    local armourText = armourPoints and ("ARM: " .. armourType .. " [" .. tostring(armourPoints) .. "]") or
        ("ARM: " .. armourType)
    local statusText = "FX: " .. statusesText
    local turnText = turnTaken and "[x]" or "[ ]"

    local borderR, borderG, borderB = 1, 1, 1
    if self.borderColor then
        borderR = self.borderColor.r or 1
        borderG = self.borderColor.g or 1
        borderB = self.borderColor.b or 1
    end

    self:drawRectBorder(0, y, self:getWidth(), self.itemheight - 1, 0.9, borderR, borderG, borderB)
    if self.selected == item.index then
        self:drawRect(0, y, self:getWidth(), self.itemheight - 1, 0.25, 0.2, 0.4, 0.7)
    end

    local topY = y + 2
    local bottomY = y + 16
    local turnColor = turnTaken and { r = 0.4, g = 1, b = 0.4 } or { r = 1, g = 1, b = 1 }

    self:drawText(turnText, 8, topY, turnColor.r, turnColor.g, turnColor.b, 0.95, self.font)
    self:drawText(name, 32, topY, 1, 1, 1, 0.95, self.font)
    self:drawText(armourText, 32, bottomY, 0.7, 0.85, 1.0, 0.95, self.font)
    self:drawText(statusText, math.floor(self:getWidth() * 0.5), bottomY, 0.9, 0.9, 0.5, 0.95, self.font)

    local hpX = self:getWidth() - 10 - getTextManager():MeasureStringX(self.font, hpText)
    self:drawText(hpText, hpX, topY, 1, 0.8, 0.2, 0.95, self.font)

    return y + self.itemheight
end
