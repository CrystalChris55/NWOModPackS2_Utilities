-- TileEditorMain.lua
-- Main UI panel and entry point for the Tile Editor system

require "ISUI/ISCollapsableWindow"
require "ISUI/ISTextBox"
require "ISUI/ISContextMenu"
require "GravyUI_WL"

-- Load all TileEditor modules
require "WAT/TileEditor/TileEditorUtils"
require "WAT/TileEditor/TileEditorPalette"
require "WAT/TileEditor/TileEditorSelection"
require "WAT/TileEditor/TileEditorActions"
require "WAT/TileEditor/TileEditorUndo"
require "WAT/TileEditor/TileEditorBulk"
require "WAT/TileEditor/TileEditorPicker"
require "WAT/TileEditor/TileEditorReplacement"
require "WAT/TileEditor/Overrides"
require "ISUI/ISTabPanel"

TileEditorMain = ISCollapsableWindow:derive("TileEditorMain")
TileEditorMain.instance = nil

-- ============================================================================
-- Tooltip for World Select
-- ============================================================================
TileEditorMain.Tooltip = ISUIElement:derive("TileEditorTooltip")

function TileEditorMain.Tooltip:new()
    local o = ISUIElement:new(0, 0, 0, 0)
    setmetatable(o, self)
    self.__index = self
    o:setAlwaysOnTop(true)
    return o
end

function TileEditorMain.Tooltip:prerender()
    local main = TileEditorMain.instance
    if not main or not main.worldSelectModeActive then
        self:removeFromUIManager()
        return
    end

    local text = ""
    if main.selectableItems and #main.selectableItems > 0 then
        local index = main.worldSelectObjectIndex
        if index > #main.selectableItems then index = 1 end
        local item = main.selectableItems[index]
        if item then
             text = item.desc
             if #main.selectableItems > 1 then
                 text = text .. " (" .. index .. "/" .. #main.selectableItems .. ")"
             end
        end
    end

    if text == "" then
        self:setWidth(0)
        self:setHeight(0)
        return
    end

    local font = UIFont.Small
    local width = getTextManager():MeasureStringX(font, text)
    local height = getTextManager():getFontHeight(font)
    local padding = 4
    
    self:setWidth(width + padding * 2)
    self:setHeight(height + padding * 2)
    
    local mx = getMouseX()
    local my = getMouseY()
    
    local screenWidth = getCore():getScreenWidth()
    local screenHeight = getCore():getScreenHeight()
    
    local x = mx + 20
    local y = my + 10
    
    if x + self.width > screenWidth then
        x = mx - self.width - 10
    end
    if y + self.height > screenHeight then
        y = my - self.height - 10
    end
    
    self:setX(x)
    self:setY(y)
    
    self:drawRect(0, 0, self.width, self.height, 0.8, 0.0, 0.0, 0.0)
    self:drawRectBorder(0, 0, self.width, self.height, 0.5, 1, 1, 1)
    self:drawText(text, padding, padding, 1, 1, 1, 1, font)
end

-- ============================================================================
-- Display / Constructor
-- ============================================================================

function TileEditorMain:display()
    if TileEditorMain.instance then
        TileEditorMain.instance:close()
    end
    
    local scale = getTextManager():MeasureStringY(UIFont.Small, "X") / 12
    local width = 700 * scale
    local height = 600 * scale
    local x = getCore():getScreenWidth() / 2 - width / 2
    local y = getCore():getScreenHeight() / 2 - height / 2
    
    local o = ISCollapsableWindow:new(x, y, width, height)
    setmetatable(o, self)
    self.__index = self
    o.scale = scale
    o:initialise()
    o:addToUIManager()
    TileEditorMain.instance = o
    return o
end

-- ============================================================================
-- Initialization
-- ============================================================================

function TileEditorMain:initialise()
    ISCollapsableWindow.initialise(self)
    
    self.title = "Tile Editor"
    self:setResizable(false)
    self.moveWithMouse = true
    self.paletteHeight = 160
    
    -- Initialize subsystems
    self.palette = TileEditorPalette:new(0, 0, 100, 100)
    self.selection = TileEditorSelection:new()
    self.actions = TileEditorActions:new()
    self.undoManager = TileEditorUndo:new()
    
    -- Current state
    self.mode = "single"  -- "single", "random", or "cycle"
    self.partialPercent = 50
    self.thickness = 1  -- Thickness for ring/box selections
    self.selectionModeActive = false  -- Track if we're in selection mode
    self.cycleIndex = 1  -- Track current position in cycle mode
    
    -- World Select Mode
    self.worldSelectModeActive = false
    self.worldSelectObjectIndex = 1
    self.worldSelectSquare = nil
    self.highlightedObject = nil
    self.selectableItems = {}
end

function TileEditorMain:createChildren()
    ISCollapsableWindow.createChildren(self)
    
    -- Calculate heights
    local th = self:titleBarHeight()
    local paletteHeight = self.paletteHeight * self.scale
    local bodyHeight = self.height - paletteHeight - th
    
    -- Build Palette UI (Top)
    local paletteNode = GravyUI.Node(self.width, paletteHeight, self):pad(2, th, 2, 0)
    self:buildPaletteUI(paletteNode)
    
    -- Build Tab Panel (Bottom)
    self.tabPanel = ISTabPanel:new(0, paletteHeight, self.width, bodyHeight)
    self.tabPanel:initialise()
    self.tabPanel.borderColor = {r=0, g=0, b=0, a=0}
    self.tabPanel.target = self
    self:addChild(self.tabPanel)

    self.noneView = ISPanel:new(0, 0, 0, 0)
    self.noneView:initialise()
    self.tabPanel:addView("None", self.noneView)  -- Empty view for no editor
    
    self.pickerEditor = TileEditorPicker:new(0, 0, self.tabPanel.width, self.tabPanel.height - self.tabPanel.tabHeight, self)
    self.pickerEditor:setHeight(self.pickerEditor.preferredHeight)
    self.pickerEditor:initialise()
    self.tabPanel:addView("Picker", self.pickerEditor)

    self.bulkEditor = TileEditorBulk:new(0, 0, self.tabPanel.width, self.tabPanel.height - self.tabPanel.tabHeight, self)
    self.bulkEditor:setHeight(self.bulkEditor.preferredHeight)
    self.bulkEditor:initialise()
    self.tabPanel:addView("Bulk", self.bulkEditor)
    
    self.replacementEditor = TileEditorReplacement:new(0, 0, self.tabPanel.width, self.tabPanel.height - self.tabPanel.tabHeight, self)
    self.replacementEditor:setHeight(self.replacementEditor.preferredHeight)
    self.replacementEditor:initialise()
    self.tabPanel:addView("Replace", self.replacementEditor)
    
    -- Hook into tab switching
    local originalActivateView = self.tabPanel.activateView
    self.tabPanel.activateView = function(panel, viewName)
        if originalActivateView then originalActivateView(panel, viewName) end
        if self.onTabActivated then self:onTabActivated(viewName) end
    end
    
    -- Trigger initial resize for the default tab
    if self.tabPanel.activeView then
        self:onTabActivated(self.tabPanel.activeView.name)
    end
end

function TileEditorMain:onTabActivated(viewName)
    local view = nil
    if viewName == "Picker" then view = self.pickerEditor
    elseif viewName == "Bulk" then view = self.bulkEditor
    elseif viewName == "Replace" then view = self.replacementEditor
    elseif viewName == "None" then view = self.noneView
    end
    
    if view then
        local paletteHeight = self.paletteHeight * self.scale
        local tabHeight = self.tabPanel.tabHeight or 20
        
        local newBodyHeight = view.height + tabHeight
        local newTotalHeight = paletteHeight + newBodyHeight
        
        self:setHeight(newTotalHeight)
        self.tabPanel:setHeight(newBodyHeight)
    end
end

-- ============================================================================
-- UI Building Methods
-- ============================================================================

function TileEditorMain:buildPaletteUI(node)
    local label, buttons, content = node:rows({20, 25, 1.0}, 2)
    self.statusLabel = label:makeLabel("", UIFont.Small, {r=1,g=1,b=1,a=1}, "left")
    
    -- Save/Load buttons
    local saveBtn, loadBtn, clearBtn, worldSelectBtn, undoBtn = buttons:cols(5, 5)
    
    self.savePaletteBtn = saveBtn:makeButton("Save", self, self.onSavePalette)
    self.savePaletteBtn.tooltip = "Save current palette to disk"
    
    self.loadPaletteBtn = loadBtn:makeButton("Load", self, self.onLoadPalette)
    self.loadPaletteBtn.tooltip = "Load a saved palette from disk"
    
    self.clearPaletteBtn = clearBtn:makeButton("Clear", self, self.onClearPalette)
    self.clearPaletteBtn.tooltip = "Clear all tiles from current palette"

    self.worldSelectBtn = worldSelectBtn:makeButton("World Select", self, self.onWorldSelect)
    self.worldSelectBtn.tooltip = "Select a tile from the world to add to palette"

    self.undoBtn = undoBtn:makeButton("Undo (0)", self, self.onUndo)
    self.undoBtn.tooltip = "Undo the last action"
    self.undoBtn:setEnable(false)
    
    -- Palette display panel takes full width
    self.palettePanel = TileEditorPalette:new(
        content.left, content.top,
        content.width, content.height
    )
    self.palettePanel:initialise()
    self:addChild(self.palettePanel)
end

-- ============================================================================
-- Event Handlers
-- ============================================================================

-- Handlers moved to TileEditorBulk.lua

function TileEditorMain:onSavePalette()
    if self.palettePanel:isEmpty() then
        self.statusMessage = "Cannot save: palette is empty!"
        return
    end
    
    -- Prompt user for palette name
    local modal = ISTextBox:new(0, 0, 280, 180, "Enter palette name:", "", self, self.onSavePaletteConfirm)
    modal:initialise()
    modal:addToUIManager()
end

function TileEditorMain:onSavePaletteConfirm(button)
    if button.internal == "OK" then
        local text = button.parent.entry:getText()
        if text and text ~= "" then
            if self.palettePanel:savePalette(text) then
                self.statusMessage = "Palette saved: " .. text
            else
                self.statusMessage = "Failed to save palette"
            end
        end
    end
end

function TileEditorMain:onLoadPalette()
    -- Get list of saved palettes
    local paletteNames = TileEditorPalette.getSavedPaletteNames()
    
    if #paletteNames == 0 then
        self.statusMessage = "No saved palettes found"
        return
    end
    
    -- Create context menu with palette names
    local context = ISContextMenu.get(0, getMouseX() + 10, getMouseY() + 10)
    
    for _, name in ipairs(paletteNames) do
        local option = context:addOption(name, self, self.onLoadPaletteConfirm, name)
        
        -- Add delete submenu
        local subMenu = ISContextMenu:getNew(context)
        context:addSubMenu(option, subMenu)
        subMenu:addOption("Delete", self, self.onDeletePalette, name)
    end
end

function TileEditorMain:onLoadPaletteConfirm(paletteName)
    if self.palettePanel:loadPalette(paletteName) then
        self.statusMessage = "Loaded palette: " .. paletteName
    else
        self.statusMessage = "Failed to load palette: " .. paletteName
    end
end

function TileEditorMain:onDeletePalette(paletteName)
    if TileEditorPalette.deleteSavedPalette(paletteName) then
        self.statusMessage = "Deleted palette: " .. paletteName
    else
        self.statusMessage = "Failed to delete palette: " .. paletteName
    end
end

function TileEditorMain:onClearPalette()
    if self.palettePanel:isEmpty() then
        self.statusMessage = "Palette is already empty"
        return
    end
    
    self.palettePanel:clearPalette()
    self.statusMessage = "Palette cleared"
end

function TileEditorMain:onUndo()
    if self.undoManager:undo() then
        self.statusMessage = "Undo successful"
    else
        self.statusMessage = "Nothing to undo"
    end
end

function TileEditorMain:onWorldSelect()
    self.worldSelectModeActive = not self.worldSelectModeActive
    
    if self.worldSelectModeActive then
        self.worldSelectBtn.backgroundColor = {r=0.2, g=0.8, b=0.2, a=1.0}
        self.statusMessage = "World Select Mode: Hover over tiles, use [ and ] to cycle, Click to add."
        -- Disable other selection modes if necessary
        if self.selectionModeActive then
             self.selectionModeActive = false
             if self.bulkEditor then self.bulkEditor:updateSelectModeButton() end
        end
        
        if not self.tooltip then
            self.tooltip = TileEditorMain.Tooltip:new()
            self.tooltip:initialise()
        end
        self.tooltip:addToUIManager()
    else
        self.worldSelectBtn.backgroundColor = {r=0.0, g=0.0, b=0.0, a=1.0}
        self.statusMessage = "World Select Mode deactivated."
        self:clearWorldSelectHighlight()
        if self.tooltip then
            self.tooltip:removeFromUIManager()
        end
    end
end

function TileEditorMain:clearWorldSelectHighlight()
    if self.highlightedObject then
        self.highlightedObject:setHighlighted(false, false)
        self.highlightedObject = nil
    end
    self.worldSelectSquare = nil
end

function TileEditorMain:buildSelectableItemsList(sq)
    self.selectableItems = {}
    if not sq then return end
    
    local objects = sq:getObjects()
    for i=0, objects:size()-1 do
        local obj = objects:get(i)
        
        -- 1. Primary Sprite
        local sprite = obj:getSprite()
        if sprite and sprite:getName() then
            table.insert(self.selectableItems, {
                type = "primary",
                object = obj,
                spriteName = sprite:getName(),
                desc = sprite:getName()
            })
        end
        
        -- 2. Overlay Sprite
        local overlay = obj:getOverlaySprite()
        if overlay and overlay:getName() then
             table.insert(self.selectableItems, {
                type = "overlay",
                object = obj,
                spriteName = overlay:getName(),
                desc = "Overlay: " .. overlay:getName()
            })
        end
        
        -- 3. Attached Anim Sprites
        local attached = obj:getAttachedAnimSprite()
        if attached then
            for j=0, attached:size()-1 do
                local attachedSprite = attached:get(j):getParentSprite()
                if attachedSprite and attachedSprite:getName() then
                    table.insert(self.selectableItems, {
                        type = "attached",
                        object = obj,
                        spriteName = attachedSprite:getName(),
                        desc = "Attached: " .. attachedSprite:getName()
                    })
                end
            end
        end
    end
end

-- ============================================================================
-- Mouse Handling for Selection
-- ============================================================================

function TileEditorMain:onMouseDown(x, y)
    return ISCollapsableWindow.onMouseDown(self, x, y)
end

function TileEditorMain:onMouseUp(x, y)
    return ISCollapsableWindow.onMouseUp(self, x, y)
end

function TileEditorMain:onRightMouseDown(x, y)
    return ISCollapsableWindow.onRightMouseDown(self, x, y)
end


-- ============================================================================
-- Rendering
-- ============================================================================

function TileEditorMain:prerender()
    ISCollapsableWindow.prerender(self)
    if self.statusLabel then
        self.statusLabel:setText(self.statusMessage or "")
    end

    if self.undoBtn and self.undoManager then
        local count = self.undoManager:getStackSize()
        self.undoBtn.title = "Undo (" .. count .. ")"
        self.undoBtn:setEnable(count > 0)
    end
end

function TileEditorMain:render()
    ISCollapsableWindow.render(self)
end

-- ============================================================================
-- Cleanup
-- ============================================================================

function TileEditorMain:close()
    if self.selection then
        self.selection:cleanup()
    end
    
    self:clearWorldSelectHighlight()
    
    if self.tooltip then
        self.tooltip:removeFromUIManager()
    end
    
    ISCollapsableWindow.close(self)
    TileEditorMain.instance = nil
end

-- ============================================================================
-- Global Event Handlers
-- ============================================================================

-- Handle world clicks for selection
local function onMouseDown(x, y)
    if not TileEditorMain.instance then return end
    
    -- Handle World Select Mode
    if TileEditorMain.instance.worldSelectModeActive then
        local self = TileEditorMain.instance
        if self.selectableItems and #self.selectableItems > 0 then
             -- Ensure index is valid
             local index = self.worldSelectObjectIndex
             if index < 1 then index = 1 end
             if index > #self.selectableItems then index = #self.selectableItems end
             
             local item = self.selectableItems[index]
             if item and item.spriteName then
                 self.palettePanel:addTile(item.spriteName)
                 self.statusMessage = "Added " .. item.spriteName .. " to palette"
             end
        end
        return
    end

    -- Only allow selection if selection mode is active
    if not TileEditorMain.instance.selectionModeActive then return end
    
    local player = getPlayer()
    if not player then return end
    
    local z = player:getZ()
    local worldX, worldY = TileEditorUtils.screenToWorld(x, y, z)
    
    if worldX and worldY then
        TileEditorMain.instance.selection:startSelection(worldX, worldY, z)
    end
end

local function onRightMouseUp()
    if not TileEditorMain.instance then return end
    if TileEditorMain.instance.selection:isCurrentlySelecting() then
        TileEditorMain.instance.selection:cancelSelection()
        TileEditorMain.instance.statusMessage = "Selection cancelled."
    end
    if TileEditorMain.instance.worldSelectModeActive then
        TileEditorMain.instance.worldSelectModeActive = false
        TileEditorMain.instance.worldSelectBtn.backgroundColor = {r=0.0, g=0.0, b=0.0, a=1.0}
        TileEditorMain.instance.statusMessage = "World Select Mode deactivated."
        TileEditorMain.instance:clearWorldSelectHighlight()
        if TileEditorMain.instance.tooltip then
            TileEditorMain.instance.tooltip:removeFromUIManager()
        end
    end
end

local function onMouseMove(x, y)
    if not TileEditorMain.instance then return end

    -- Handle World Select Mode
    if TileEditorMain.instance.worldSelectModeActive then
        local self = TileEditorMain.instance
        local player = getPlayer()
        if not player then return end
        local z = player:getZ()
        local worldX, worldY = TileEditorUtils.screenToWorld(x, y, z)
        
        if worldX and worldY then
            local cell = getCell()
            local sq = cell:getGridSquare(worldX, worldY, z)
            
            -- If moved to new square, reset index and rebuild list
            if self.worldSelectSquare ~= sq then
                self:clearWorldSelectHighlight()
                self.worldSelectSquare = sq
                self:buildSelectableItemsList(sq)
                self.worldSelectObjectIndex = 1
            end
            
            if sq and self.selectableItems and #self.selectableItems > 0 then
                -- Wrap index
                if self.worldSelectObjectIndex > #self.selectableItems then self.worldSelectObjectIndex = 1 end
                if self.worldSelectObjectIndex < 1 then self.worldSelectObjectIndex = #self.selectableItems end
                
                local item = self.selectableItems[self.worldSelectObjectIndex]
                if item then
                    local obj = item.object
                    -- Highlight
                    if self.highlightedObject ~= obj then
                         if self.highlightedObject then
                             self.highlightedObject:setHighlighted(false, false)
                         end
                         obj:setHighlighted(true, false)
                         obj:setHighlightColor(0, 1, 0, 1) -- Green
                         self.highlightedObject = obj
                    end
                    self.statusMessage = "Selected: " .. item.desc .. " (" .. self.worldSelectObjectIndex .. "/" .. #self.selectableItems .. ") [ / ] to cycle"
                end
            else
                -- No items on square
                if self.highlightedObject then
                     self.highlightedObject:setHighlighted(false, false)
                     self.highlightedObject = nil
                end
                self.statusMessage = "World Select Mode: Hover over tiles..."
            end
        end
        return
    end

    if not TileEditorMain.instance.selection:isCurrentlySelecting() then return end
    
    local player = getPlayer()
    if not player then return end
    
    local z = player:getZ()
    local worldX, worldY = TileEditorUtils.screenToWorld(x, y, z)
    
    if worldX and worldY then
        TileEditorMain.instance.selection:updateSelection(worldX, worldY)
    end
end

local function onKeyPressed(key)
    local self = TileEditorMain.instance
    if not self or not self.worldSelectModeActive then return end
    
    if key == Keyboard.KEY_LBRACKET then -- [
        self.worldSelectObjectIndex = self.worldSelectObjectIndex - 1
        -- Force update highlight by calling onMouseMove with current mouse pos
        onMouseMove(getMouseX(), getMouseY())
    elseif key == Keyboard.KEY_RBRACKET then -- ]
        self.worldSelectObjectIndex = self.worldSelectObjectIndex + 1
        -- Force update highlight
        onMouseMove(getMouseX(), getMouseY())
    end
end

local function onMouseUp(x, y)
    if not TileEditorMain.instance then return end
    if not TileEditorMain.instance.selection:isCurrentlySelecting() then return end
    
    TileEditorMain.instance.selection:finishSelection()
    
    -- Deactivate selection mode after completing a selection
    if TileEditorMain.instance.selectionModeActive then
        TileEditorMain.instance.selectionModeActive = false
        -- Update UI in Bulk editor if it exists
        if TileEditorMain.instance.bulkEditor then
            TileEditorMain.instance.bulkEditor:updateSelectModeButton()
        end
        TileEditorMain.instance.statusMessage = "Selection completed. Selection mode deactivated."
        TileEditorUtils.debug("Selection mode auto-deactivated after selection")
    end
end

-- Register events
Events.OnMouseDown.Add(onMouseDown)
Events.OnRightMouseUp.Add(onRightMouseUp)
Events.OnPreFillWorldObjectContextMenu.Add(onRightMouseUp)
Events.OnMouseMove.Add(onMouseMove)
Events.OnMouseUp.Add(onMouseUp)
Events.OnKeyPressed.Add(onKeyPressed)

return TileEditorMain
