local DEFAULT_ADMIN_STATUS_EFFECTS = {
    "Prone",
    "Focus",
    "Brace"
}

local function trim(value)
    return tostring(value or ""):gsub("^%s*(.-)%s*$", "%1")
end

local function truncateToWidth(font, text, maxWidth)
    local safe = tostring(text or "")
    if safe == "" then
        return safe
    end

    local tm = getTextManager and getTextManager() or nil
    if not tm or not tm.MeasureStringX then
        return safe
    end

    if tm:MeasureStringX(font, safe) <= maxWidth then
        return safe
    end

    local ellipsis = "..."
    local out = safe
    while #out > 1 and tm:MeasureStringX(font, out .. ellipsis) > maxWidth do
        out = out:sub(1, #out - 1)
    end
    return out .. ellipsis
end

local function cloneArray(values)
    local out = {}
    if type(values) ~= "table" then
        return out
    end
    for _, value in ipairs(values) do
        table.insert(out, tostring(value))
    end
    return out
end

local function clonePlayerStates(source)
    local out = {}
    if type(source) ~= "table" then
        return out
    end

    for username, state in pairs(source) do
        if type(state) == "table" then
            local statuses = {}
            if type(state.statuses) == "table" then
                for _, status in ipairs(state.statuses) do
                    table.insert(statuses, tostring(status))
                end
            end

            out[tostring(username)] = {
                username = tostring(state.username or username),
                displayName = tostring(state.displayName or state.username or username),
                turnTaken = state.turnTaken == true,
                statuses = statuses
            }
        end
    end

    return out
end

function ISNWODicePanelUI:getDefaultAdminStatusEffects()
    return cloneArray(DEFAULT_ADMIN_STATUS_EFFECTS)
end

function ISNWODicePanelUI:copyAdminStatusEffects(source)
    local effects = cloneArray(source)
    if #effects == 0 then
        effects = self:getDefaultAdminStatusEffects()
    end
    return effects
end

function ISNWODicePanelUI:copyAdminTrackerPlayers(source)
    return clonePlayerStates(source)
end

function ISNWODicePanelUI:ensureAdminTrackerState()
    self.adminRoundCount = tonumber(self.adminRoundCount) or 1
    self.adminStatusEffects = self:copyAdminStatusEffects(self.adminStatusEffects)
    self.adminTrackerPlayers = self:copyAdminTrackerPlayers(self.adminTrackerPlayers)
end

function ISNWODicePanelUI:getAdminTrackerSyncPayload()
    self:ensureAdminTrackerState()
    return {
        adminRoundCount = tonumber(self.adminRoundCount) or 1,
        adminStatusEffects = self:copyAdminStatusEffects(self.adminStatusEffects),
        adminTrackerPlayers = self:copyAdminTrackerPlayers(self.adminTrackerPlayers)
    }
end

function ISNWODicePanelUI:syncAdminTrackerStateToServer()
    if self.isApplyingRemoteAdminTrackerState then
        return
    end
    if not self.isAdminUser or not self:isAdminUser() then
        return
    end

    sendClientCommand("NWODice", "UpdateAdminTrackerState", self:getAdminTrackerSyncPayload())
end

function ISNWODicePanelUI:requestAdminTrackerSnapshot()
    if not self.isAdminUser or not self:isAdminUser() then
        return
    end
    sendClientCommand("NWODice", "RequestAdminTrackerState", {})
end

function ISNWODicePanelUI:applyAdminTrackerStateFromServer(args)
    if type(args) ~= "table" then
        return
    end

    self.isApplyingRemoteAdminTrackerState = true
    self.adminRoundCount = tonumber(args.adminRoundCount) or 1
    self.adminStatusEffects = self:copyAdminStatusEffects(args.adminStatusEffects)
    self.adminTrackerPlayers = self:copyAdminTrackerPlayers(args.adminTrackerPlayers)
    self:ensureAdminTrackerState()

    for _, entry in pairs(self.adminNearbyHPEntries or {}) do
        self:syncTrackedPlayerFromNearbyEntry(entry)
    end

    self:updateRoundLabel()
    self:refreshAvailableStatusList()
    self:refreshNearbyHPFeedList()
    self:refreshPlayerStatusList()
    self:refreshTurnTakenTickBox()
    self:savePanelState()
    self.isApplyingRemoteAdminTrackerState = false
end

function ISNWODicePanelUI:normalizeStatusEffectName(status)
    return trim(status)
end

function ISNWODicePanelUI:getTrackedPlayer(username)
    username = trim(username)
    if username == "" then
        return nil
    end

    self:ensureAdminTrackerState()
    local state = self.adminTrackerPlayers[username]
    if not state then
        state = {
            username = username,
            displayName = username,
            turnTaken = false,
            statuses = {}
        }
        self.adminTrackerPlayers[username] = state
    end

    if type(state.statuses) ~= "table" then
        state.statuses = {}
    end
    if state.turnTaken == nil then
        state.turnTaken = false
    end

    local normalizedUsername = trim(state.username)
    if normalizedUsername == "" then
        normalizedUsername = username
    end
    state.username = normalizedUsername

    local normalizedDisplay = trim(state.displayName)
    if normalizedDisplay == "" then
        normalizedDisplay = state.username
    end
    state.displayName = normalizedDisplay

    return state
end

function ISNWODicePanelUI:syncTrackedPlayerFromNearbyEntry(entry)
    if not entry then
        return nil
    end

    local username = trim(entry.username)
    if username == "" then
        return nil
    end

    local tracked = self:getTrackedPlayer(username)
    if not tracked then
        return nil
    end

    tracked.displayName = trim(entry.displayName) ~= "" and tostring(entry.displayName) or tracked.displayName
    tracked.username = username
    return tracked
end

function ISNWODicePanelUI:isTrackedPlayerTurnTaken(username)
    local tracked = self:getTrackedPlayer(username)
    return tracked and tracked.turnTaken == true
end

function ISNWODicePanelUI:setTrackedPlayerTurnTaken(username, isTaken)
    local tracked = self:getTrackedPlayer(username)
    if not tracked then
        return false
    end

    tracked.turnTaken = isTaken == true
    self:refreshNearbyHPFeedList()
    self:refreshTurnTakenTickBox()
    self:savePanelState()
    self:syncAdminTrackerStateToServer()
    return true
end

function ISNWODicePanelUI:toggleTrackedPlayerTurnTaken(username)
    return self:setTrackedPlayerTurnTaken(username, not self:isTrackedPlayerTurnTaken(username))
end

function ISNWODicePanelUI:getTrackedStatusesText(username)
    local tracked = self:getTrackedPlayer(username)
    if not tracked or type(tracked.statuses) ~= "table" or #tracked.statuses == 0 then
        return "None"
    end
    return table.concat(tracked.statuses, ", ")
end

function ISNWODicePanelUI:hasStatusEffectOption(effect)
    local normalized = self:normalizeStatusEffectName(effect)
    if normalized == "" then
        return false
    end

    for _, existing in ipairs(self.adminStatusEffects or {}) do
        if existing:lower() == normalized:lower() then
            return true
        end
    end
    return false
end

function ISNWODicePanelUI:addStatusEffectOption(effect)
    local normalized = self:normalizeStatusEffectName(effect)
    if normalized == "" then
        return false
    end

    self:ensureAdminTrackerState()
    if self:hasStatusEffectOption(normalized) then
        return false
    end

    table.insert(self.adminStatusEffects, normalized)
    self:refreshAvailableStatusList()
    self:savePanelState()
    self:syncAdminTrackerStateToServer()
    return true
end

function ISNWODicePanelUI:applyStatusEffectToPlayer(username, effect)
    local normalized = self:normalizeStatusEffectName(effect)
    local tracked = self:getTrackedPlayer(username)
    if not tracked or normalized == "" then
        return false
    end

    if not self:hasStatusEffectOption(normalized) then
        self:addStatusEffectOption(normalized)
    end

    for _, existing in ipairs(tracked.statuses) do
        if existing:lower() == normalized:lower() then
            return false
        end
    end

    table.insert(tracked.statuses, normalized)
    self:refreshNearbyHPFeedList()
    self:refreshPlayerStatusList()
    self:savePanelState()
    self:syncAdminTrackerStateToServer()
    return true
end

function ISNWODicePanelUI:removeStatusEffectFromPlayer(username, effect)
    local normalized = self:normalizeStatusEffectName(effect)
    local tracked = self:getTrackedPlayer(username)
    if not tracked or normalized == "" then
        return false
    end

    local removed = false
    for i = #tracked.statuses, 1, -1 do
        if tostring(tracked.statuses[i]):lower() == normalized:lower() then
            table.remove(tracked.statuses, i)
            removed = true
            break
        end
    end

    if removed then
        self:refreshNearbyHPFeedList()
        self:refreshPlayerStatusList()
        self:savePanelState()
        self:syncAdminTrackerStateToServer()
    end

    return removed
end

function ISNWODicePanelUI:updateRoundLabel()
    if self.adminRoundLabel and self.adminRoundLabel.setName then
        self.adminRoundLabel:setName("Round: " .. tostring(self.adminRoundCount or 1))
        if self.adminRoundLabelBaseX and self.adminRoundLabel.setX then
            self.adminRoundLabel:setX(self.adminRoundLabelBaseX)
        end
    end
end

function ISNWODicePanelUI:onEndRoundClicked()
    self:ensureAdminTrackerState()
    self.adminRoundCount = (tonumber(self.adminRoundCount) or 1) + 1

    for _, tracked in pairs(self.adminTrackerPlayers or {}) do
        tracked.turnTaken = false
    end

    self:updateRoundLabel()
    self:refreshNearbyHPFeedList()
    self:refreshPlayerStatusList()
    self:refreshTurnTakenTickBox()
    self:savePanelState()
    self:syncAdminTrackerStateToServer()
end

function ISNWODicePanelUI:onResetRoundClicked()
    self:ensureAdminTrackerState()
    self.adminRoundCount = 1
    self:updateRoundLabel()
    self:savePanelState()
    self:syncAdminTrackerStateToServer()
end

function ISNWODicePanelUI:getSelectedNearbyPlayerEntry()
    if not self.adminNearbyHPList then
        return nil
    end
    local index = self.adminNearbyHPList.selected
    local row = index and self.adminNearbyHPList.items and self.adminNearbyHPList.items[index] or nil
    return row and row.item or nil
end

function ISNWODicePanelUI:getSelectedAvailableStatus()
    if not self.adminAvailableStatusList then
        return nil
    end
    local index = self.adminAvailableStatusList.selected
    local row = index and self.adminAvailableStatusList.items and self.adminAvailableStatusList.items[index] or nil
    return row and row.item and row.item.status or nil
end

function ISNWODicePanelUI:getSelectedPlayerStatus()
    if not self.adminPlayerStatusesList then
        return nil
    end
    local index = self.adminPlayerStatusesList.selected
    local row = index and self.adminPlayerStatusesList.items and self.adminPlayerStatusesList.items[index] or nil
    return row and row.item and row.item.status or nil
end

function ISNWODicePanelUI:onAdminNearbyPlayerSelected()
    self:refreshPlayerStatusList()
    self:refreshTurnTakenTickBox()
end

function ISNWODicePanelUI:refreshTurnTakenTickBox()
    if not self.adminTurnTakenTickBox then
        return
    end

    local selected = self:getSelectedNearbyPlayerEntry()
    local isTaken = selected and self:isTrackedPlayerTurnTaken(selected.username) or false
    self.adminTurnTakenTickBox.selected[1] = isTaken

    if self.adminTurnTakenTickBox.setEnable then
        self.adminTurnTakenTickBox:setEnable(selected ~= nil)
    end
end

function ISNWODicePanelUI:onTrackedTurnTakenToggle()
    local selected = self:getSelectedNearbyPlayerEntry()
    if not selected then
        self:refreshTurnTakenTickBox()
        return
    end

    local isTaken = self.adminTurnTakenTickBox and self.adminTurnTakenTickBox.selected and
        self.adminTurnTakenTickBox.selected[1] == true
    self:setTrackedPlayerTurnTaken(selected.username, isTaken)
end

function ISNWODicePanelUI.doDrawStatusEffectItem(self, y, item, alt)
    local borderR, borderG, borderB = 1, 1, 1
    if self.borderColor then
        borderR = self.borderColor.r or 1
        borderG = self.borderColor.g or 1
        borderB = self.borderColor.b or 1
    end

    self:drawRectBorder(0, y, self:getWidth(), self.itemheight - 1, 0.85, borderR, borderG, borderB)
    if self.selected == item.index then
        self:drawRect(0, y, self:getWidth(), self.itemheight - 1, 0.22, 0.2, 0.4, 0.7)
    end

    local rawText = ""
    if item and item.item and item.item.status then
        rawText = tostring(item.item.status)
    elseif item and item.text then
        rawText = tostring(item.text)
    end

    local text = truncateToWidth(self.font, rawText, self:getWidth() - 14)
    self:drawText(text, 7, y + 2, 1, 1, 1, 0.95, self.font)
    return y + self.itemheight
end

function ISNWODicePanelUI:refreshAvailableStatusList()
    if self.adminAvailableStatusHeader and self.adminAvailableStatusHeader.setName then
        local headerMaxW = self.adminStatusTrackerPanel and (self.adminStatusTrackerPanel.width - 16) or 240
        local header = truncateToWidth(UIFont.Small, "Available Effects", headerMaxW)
        self.adminAvailableStatusHeader:setName(header)
        if self.adminAvailableStatusHeaderBaseX and self.adminAvailableStatusHeader.setX then
            self.adminAvailableStatusHeader:setX(self.adminAvailableStatusHeaderBaseX)
        end
    end

    if not self.adminAvailableStatusList then
        return
    end

    local previouslySelected = self:getSelectedAvailableStatus()
    local selectedIndex = nil

    self.adminAvailableStatusList:clear()
    for i, effect in ipairs(self.adminStatusEffects or {}) do
        self.adminAvailableStatusList:addItem(effect, { status = effect })
        if previouslySelected and tostring(effect):lower() == tostring(previouslySelected):lower() then
            selectedIndex = i
        end
    end

    if selectedIndex then
        self.adminAvailableStatusList.selected = selectedIndex
    end
end

function ISNWODicePanelUI:refreshPlayerStatusList()
    if not self.adminPlayerStatusesList then
        return
    end

    local previouslySelected = self:getSelectedPlayerStatus()
    local selectedIndex = nil

    self.adminPlayerStatusesList:clear()
    local selected = self:getSelectedNearbyPlayerEntry()
    if not selected then
        if self.adminPlayerStatusesHeader and self.adminPlayerStatusesHeader.setName then
            local headerMaxW = self.adminStatusTrackerPanel and (self.adminStatusTrackerPanel.width - 16) or 240
            local header = truncateToWidth(UIFont.Small, "Selected Player Effects", headerMaxW)
            self.adminPlayerStatusesHeader:setName(header)
            if self.adminPlayerStatusesHeaderBaseX and self.adminPlayerStatusesHeader.setX then
                self.adminPlayerStatusesHeader:setX(self.adminPlayerStatusesHeaderBaseX)
            end
        end
        return
    end

    local tracked = self:getTrackedPlayer(selected.username)
    if self.adminPlayerStatusesHeader and self.adminPlayerStatusesHeader.setName then
        local headerMaxW = self.adminStatusTrackerPanel and (self.adminStatusTrackerPanel.width - 16) or 240
        local header = "Current Effects: " .. tostring(selected.displayName or selected.username or "Player")
        header = truncateToWidth(UIFont.Small, header, headerMaxW)
        self.adminPlayerStatusesHeader:setName(header)
        if self.adminPlayerStatusesHeaderBaseX and self.adminPlayerStatusesHeader.setX then
            self.adminPlayerStatusesHeader:setX(self.adminPlayerStatusesHeaderBaseX)
        end
    end

    for i, status in ipairs(tracked and tracked.statuses or {}) do
        self.adminPlayerStatusesList:addItem(status, { status = status, username = selected.username })
        if previouslySelected and tostring(status):lower() == tostring(previouslySelected):lower() then
            selectedIndex = i
        end
    end

    if selectedIndex then
        self.adminPlayerStatusesList.selected = selectedIndex
    end
end

function ISNWODicePanelUI:onAddStatusToSelectedPlayer()
    local selectedPlayer = self:getSelectedNearbyPlayerEntry()
    local selectedStatus = self:getSelectedAvailableStatus()
    if not selectedPlayer or not selectedStatus then
        return
    end
    self:applyStatusEffectToPlayer(selectedPlayer.username, selectedStatus)
end

function ISNWODicePanelUI:onRemoveStatusFromSelectedPlayer()
    local selectedPlayer = self:getSelectedNearbyPlayerEntry()
    local selectedStatus = self:getSelectedPlayerStatus()
    if not selectedPlayer or not selectedStatus then
        return
    end
    self:removeStatusEffectFromPlayer(selectedPlayer.username, selectedStatus)
end
