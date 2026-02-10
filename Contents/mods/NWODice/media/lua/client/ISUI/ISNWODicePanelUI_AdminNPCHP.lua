local NWODiceUtils = require("NWODice_Utils")

local ADMIN_NPC_HP_MAX_ROWS = 9

function ISNWODicePanelUI:onSendNPCHealthUpdate(button, x, y)
    if not self:isAdminUser() then
        return
    end

    local row = button and button.nwoRowData or nil
    if not row and self.adminHPRows and #self.adminHPRows > 0 then
        row = self.adminHPRows[1]
    end
    if not row then
        return
    end

    local npcName = row.nameEntry and row.nameEntry:getText() or ""
    npcName = tostring(npcName or ""):gsub("^%s*(.-)%s*$", "%1")
    if npcName == "" then
        npcName = "NPC"
    end

    local hpValue = row.hpEntry and row.hpEntry:getText() or ""
    hpValue = tostring(hpValue or ""):gsub("^%s*(.-)%s*$", "%1")
    if hpValue == "" then
        NWODiceUtils.addLineInChat("Invalid HP value. Enter text or a number.", { color = { r = 1, g = 0.2, b = 0.2 } })
        return
    end

    local character = self.character or getPlayer()
    if not character then
        return
    end

    NWODiceUtils.sendMessage(character, npcName .. " is now at [" .. hpValue .. "] HP")
end

function ISNWODicePanelUI:layoutAdminNPCHealthRows()
    if not self.adminNPCHealthCard then
        return
    end

    local rowYStart = self.adminHPRowsStartY or 52
    local rowH = 22
    local rowGap = 6
    local padding = 8
    local hpWidth = 70
    local sendWidth = 72
    local removeWidth = 22
    local spacing = 6
    local nameWidth = self.adminNPCHealthCard.width - (padding * 2) - hpWidth - sendWidth - removeWidth - (spacing * 3)
    if nameWidth < 120 then
        nameWidth = 120
    end

    local nameX = padding
    local hpX = nameX + nameWidth + spacing
    local sendX = hpX + hpWidth + spacing
    local removeX = sendX + sendWidth + spacing

    if self.adminHPNameHeaderLabel then
        self.adminHPNameHeaderLabel:setX(nameX + (nameWidth - self.adminHPNameHeaderLabel.width) / 2)
    end
    if self.adminHPValueHeaderLabel then
        self.adminHPValueHeaderLabel:setX(hpX + (hpWidth - self.adminHPValueHeaderLabel.width) / 2)
    end

    for i, row in ipairs(self.adminHPRows or {}) do
        local rowY = rowYStart + (i - 1) * (rowH + rowGap)
        if row.nameEntry then
            row.nameEntry:setX(nameX)
            row.nameEntry:setY(rowY)
            row.nameEntry:setWidth(nameWidth)
            row.nameEntry:setHeight(rowH)
        end
        if row.hpEntry then
            row.hpEntry:setX(hpX)
            row.hpEntry:setY(rowY)
            row.hpEntry:setWidth(hpWidth)
            row.hpEntry:setHeight(rowH)
        end
        if row.sendButton then
            row.sendButton:setX(sendX)
            row.sendButton:setY(rowY)
            row.sendButton:setWidth(sendWidth)
            row.sendButton:setHeight(rowH)
        end
        if row.removeButton then
            row.removeButton:setX(removeX)
            row.removeButton:setY(rowY)
            row.removeButton:setWidth(removeWidth)
            row.removeButton:setHeight(rowH)
        end
    end
end

function ISNWODicePanelUI:updateAdminHPRowLimitState()
    if not self.adminHPAddRowButton then
        return
    end

    local rowCount = #(self.adminHPRows or {})
    local atLimit = rowCount >= ADMIN_NPC_HP_MAX_ROWS

    if self.adminHPAddRowButton.setEnable then
        self.adminHPAddRowButton:setEnable(not atLimit)
    end
    self.adminHPAddRowButton.tooltip = atLimit and
        ("Maximum of " .. ADMIN_NPC_HP_MAX_ROWS .. " NPC HP rows reached.") or
        "Add NPC HP row"
end

function ISNWODicePanelUI:addAdminNPCHealthRow(nameText, hpText)
    if not self.adminNPCHealthCard then
        return nil
    end

    self.adminHPRows = self.adminHPRows or {}
    if #self.adminHPRows >= ADMIN_NPC_HP_MAX_ROWS then
        self:updateAdminHPRowLimitState()
        return nil
    end
    local row = {}

    row.nameEntry = ISTextEntryBox:new(nameText or "", 0, 0, 120, 22)
    row.nameEntry:initialise()
    row.nameEntry:instantiate()
    if row.nameEntry.setPlaceholderText then
        row.nameEntry:setPlaceholderText("NPC Name")
    end
    self.adminNPCHealthCard:addChild(row.nameEntry)

    row.hpEntry = ISTextEntryBox:new(hpText or "", 0, 0, 70, 22)
    row.hpEntry:initialise()
    row.hpEntry:instantiate()
    if row.hpEntry.setPlaceholderText then
        row.hpEntry:setPlaceholderText("HP")
    end
    self.adminNPCHealthCard:addChild(row.hpEntry)

    row.sendButton = ISButton:new(0, 0, 72, 22, "Send", self, ISNWODicePanelUI.onSendNPCHealthUpdate)
    row.sendButton:initialise()
    row.sendButton:instantiate()
    row.sendButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    row.sendButton.tooltip = "Posts: NPC Name is now at [HP VALUE]"
    row.sendButton.nwoRowData = row
    self.adminNPCHealthCard:addChild(row.sendButton)

    row.removeButton = ISButton:new(0, 0, 22, 22, "x", self, ISNWODicePanelUI.onRemoveAdminNPCHealthRow)
    row.removeButton:initialise()
    row.removeButton:instantiate()
    row.removeButton.borderColor = { r = 1, g = 1, b = 1, a = 1 }
    row.removeButton.tooltip = "Remove this NPC row."
    row.removeButton.nwoRowData = row
    self.adminNPCHealthCard:addChild(row.removeButton)

    local submit = function()
        self:onSendNPCHealthUpdate(row.sendButton)
    end
    row.nameEntry.onCommandEntered = submit
    row.hpEntry.onCommandEntered = submit

    table.insert(self.adminHPRows, row)
    self:layoutAdminNPCHealthRows()
    self:updateAdminHPRowLimitState()
    return row
end

function ISNWODicePanelUI:clearAdminNPCHealthList(keepOneRow)
    if not self.adminNPCHealthCard then
        return
    end

    for _, row in ipairs(self.adminHPRows or {}) do
        if row.nameEntry then self.adminNPCHealthCard:removeChild(row.nameEntry) end
        if row.hpEntry then self.adminNPCHealthCard:removeChild(row.hpEntry) end
        if row.sendButton then self.adminNPCHealthCard:removeChild(row.sendButton) end
        if row.removeButton then self.adminNPCHealthCard:removeChild(row.removeButton) end
    end
    self.adminHPRows = {}

    if keepOneRow then
        self:addAdminNPCHealthRow("", "")
    end
    self:updateAdminHPRowLimitState()
end

function ISNWODicePanelUI:onAddAdminNPCHealthRow(button, x, y)
    if not self:isAdminUser() then
        return
    end
    local rowCount = #(self.adminHPRows or {})
    if rowCount >= ADMIN_NPC_HP_MAX_ROWS then
        self:updateAdminHPRowLimitState()
        return
    end
    self:addAdminNPCHealthRow("", "")
end

function ISNWODicePanelUI:onResetAdminNPCHealthList(button, x, y)
    if not self:isAdminUser() then
        return
    end
    self:clearAdminNPCHealthList(true)
end

function ISNWODicePanelUI:removeAdminNPCHealthRow(rowToRemove)
    if not rowToRemove then
        return
    end

    local rows = self.adminHPRows or {}
    local index = nil
    for i, row in ipairs(rows) do
        if row == rowToRemove then
            index = i
            break
        end
    end
    if not index then
        return
    end

    if rowToRemove.nameEntry then self.adminNPCHealthCard:removeChild(rowToRemove.nameEntry) end
    if rowToRemove.hpEntry then self.adminNPCHealthCard:removeChild(rowToRemove.hpEntry) end
    if rowToRemove.sendButton then self.adminNPCHealthCard:removeChild(rowToRemove.sendButton) end
    if rowToRemove.removeButton then self.adminNPCHealthCard:removeChild(rowToRemove.removeButton) end
    table.remove(rows, index)

    if #rows == 0 then
        self:addAdminNPCHealthRow("", "")
    else
        self:layoutAdminNPCHealthRows()
        self:updateAdminHPRowLimitState()
    end
end

function ISNWODicePanelUI:onConfirmRemoveAdminNPCHealthRow(button)
    if button and button.internal == "YES" then
        self:removeAdminNPCHealthRow(self.pendingAdminRemoveRow)
    end
    self.pendingAdminRemoveRow = nil
end

function ISNWODicePanelUI:onRemoveAdminNPCHealthRow(button, x, y)
    if not self:isAdminUser() then
        return
    end
    local rowToRemove = button and button.nwoRowData or nil
    if not rowToRemove then
        return
    end

    local npcName = rowToRemove.nameEntry and tostring(rowToRemove.nameEntry:getText() or ""):gsub("^%s*(.-)%s*$", "%1") or ""
    if npcName == "" then
        npcName = "this NPC row"
    end

    self.pendingAdminRemoveRow = rowToRemove
    local text = "Remove " .. npcName .. " from the NPC HP tracker?"
    local modal = ISModalDialog:new(0, 0, 420, 160, text, true, self, ISNWODicePanelUI.onConfirmRemoveAdminNPCHealthRow)
    modal:initialise()
    modal:addToUIManager()
end
