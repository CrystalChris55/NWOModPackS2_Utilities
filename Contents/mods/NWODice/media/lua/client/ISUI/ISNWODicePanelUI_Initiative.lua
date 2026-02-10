function ISNWODicePanelUI:getInitiativeDisplayName(entry)
    if not entry then return "Unknown" end
    if entry.username and WRC and WRC.Meta and WRC.Meta.GetName then
        local rpName = WRC.Meta.GetName(entry.username)
        if rpName and rpName ~= "" then
            return rpName
        end
    end
    return entry.name or entry.username or "Unknown"
end

function ISNWODicePanelUI:getInitiativeNameColor(entry)
    if entry and entry.username and WRC and WRC.Meta and WRC.Meta.GetNameColorRGB then
        local c = WRC.Meta.GetNameColorRGB(entry.username)
        if c then
            return c
        end
    end
    return { r = 1, g = 1, b = 1 }
end

function ISNWODicePanelUI:createInitiativeTrackerPanel()
    local trackerX = self.initiativeBorder.x
    local trackerY = self.initiativeTrackerTopY or (self.initiativeButton:getBottom() + 10)
    local trackerWidth = self.initiativeBorder.width
    local trackerHeight = self.initiativeBorder.y + self.initiativeBorder.height - trackerY

    self.initiativeTrackerPanel = ISScrollingListBox:new(trackerX, trackerY, trackerWidth, trackerHeight)
    self.initiativeTrackerPanel:initialise()
    self.initiativeTrackerPanel:instantiate()
    self.initiativeTrackerPanel.itemheight = 20
    self.initiativeTrackerPanel.font = UIFont.Small
    self.initiativeTrackerPanel.drawBorder = true
    self.initiativeTrackerPanel.doDrawItem = ISNWODicePanelUI.doDrawInitiativeItem
    local originalPrerender = self.initiativeTrackerPanel.prerender
    self.initiativeTrackerPanel.prerender = function(listbox)
        ISUIElement.setStencilRect(listbox, 0, 0, listbox.width, listbox.height)
        if originalPrerender then
            originalPrerender(listbox)
        end
    end
    local originalRender = self.initiativeTrackerPanel.render
    self.initiativeTrackerPanel.render = function(listbox)
        if originalRender then
            originalRender(listbox)
        end
        ISUIElement.clearStencilRect(listbox)
    end
    self:addDiceTabControl(self.initiativeTrackerPanel)
end

function ISNWODicePanelUI.doDrawInitiativeItem(self, y, item, alt)
    local borderR, borderG, borderB = 1, 1, 1
    if self.borderColor then
        borderR = self.borderColor.r or 1
        borderG = self.borderColor.g or 1
        borderB = self.borderColor.b or 1
    end

    self:drawRectBorder(0, y, self:getWidth(), self.itemheight - 1, 0.9, borderR, borderG, borderB)

    if self.selected == item.index then
        self:drawRect(0, y, self:getWidth(), self.itemheight - 1, 0.3, 0.7, 0.35, 0.15)
    end

    local owner = self.parent
    if owner and not owner.getInitiativeDisplayName and owner.parent and owner.parent.getInitiativeDisplayName then
        owner = owner.parent
    end
    local entry = item.item or {}
    local rankText = tostring(entry.rank or item.index or "?") .. " - "
    local nameText = owner and owner.getInitiativeDisplayName and owner:getInitiativeDisplayName(entry) or (entry.name or "Unknown")
    local scoreText = ": " .. tostring(entry.initiative or 0)

    local x = 8
    local yText = y + 2
    self:drawText(rankText, x, yText, 1, 1, 1, 0.95, self.font)

    x = x + getTextManager():MeasureStringX(self.font, rankText)
    local nameColor = owner and owner.getInitiativeNameColor and owner:getInitiativeNameColor(entry) or { r = 1, g = 1, b = 1 }
    self:drawText(nameText, x, yText, nameColor.r or 1, nameColor.g or 1, nameColor.b or 1, 0.95, self.font)

    x = x + getTextManager():MeasureStringX(self.font, nameText)
    self:drawText(scoreText, x, yText, 1, 1, 1, 0.95, self.font)

    return y + self.itemheight
end

function ISNWODicePanelUI:updateInitiativeTracker()
    local tracker = {}
    for _, entry in ipairs(self.initiativeTracker) do
        if type(entry) == "table" then
            local username = entry.username
            local displayName = entry.name or username or "Unknown"
            if username and WRC and WRC.Meta and WRC.Meta.GetName then
                local rpName = WRC.Meta.GetName(username)
                if rpName and rpName ~= "" then
                    displayName = rpName
                end
            end
            table.insert(tracker, {
                name = displayName,
                username = username,
                initiative = tonumber(entry.initiative) or 0
            })
        end
    end

    table.sort(tracker, function(a, b)
        return a.initiative > b.initiative
    end)

    self.initiativeTrackerSorted = tracker
    self:drawInitiativeTracker()
    if self.refreshNearbyHPFeedList then
        self:refreshNearbyHPFeedList()
    end
    self:savePanelState()
end

function ISNWODicePanelUI:drawInitiativeTracker()
    if not self.initiativeTrackerSorted or not self.initiativeTrackerPanel then return end

    self.initiativeTrackerPanel:clear()

    for i, entry in ipairs(self.initiativeTrackerSorted) do
        local row = {
            rank = i,
            name = entry.name,
            username = entry.username,
            initiative = entry.initiative
        }
        self.initiativeTrackerPanel:addItem(tostring(i), row)
    end
end
