-- TileEditorUndo.lua
-- Undo stack management for the Tile Editor system

require "ISMoveableSpriteProps"

TileEditorUndo = {}

-- ============================================================================
-- Constructor
-- ============================================================================

function TileEditorUndo:new()
    local o = {}
    setmetatable(o, self)
    self.__index = self
    
    o.stack = {}
    o.maxStackSize = 50
    
    return o
end

-- ============================================================================
-- Stack Management
-- ============================================================================

--- Pushes a new operation onto the undo stack
-- @param actionType Type of action (fill, clear_floor, clear_other, partial_fill)
-- @param changes Array of change records
function TileEditorUndo:pushOperation(actionType, changes)
    if not changes or #changes == 0 then
        TileEditorUtils.debug("No changes to push to undo stack")
        return
    end
    
    local operation = {
        action = actionType,
        timestamp = getTimestampMs(),
        changes = changes
    }
    
    table.insert(self.stack, operation)
    
    -- Limit stack size
    while #self.stack > self.maxStackSize do
        table.remove(self.stack, 1)
    end
    
    TileEditorUtils.debug("Pushed", actionType, "operation with", #changes, "changes to undo stack")
end

--- Performs an undo operation
-- @return boolean Success
function TileEditorUndo:undo()
    if #self.stack == 0 then
        TileEditorUtils.debug("Undo stack is empty")
        return false
    end
    
    local operation = table.remove(self.stack)
    
    TileEditorUtils.debug("Undoing", operation.action, "with", #operation.changes, "changes")
    
    for _, change in ipairs(operation.changes) do
        self:restoreSquare(change.x, change.y, change.z, change.previousState)
    end
    
    return true
end

--- Restores a square to its previous state
-- @param x World X coordinate
-- @param y World Y coordinate
-- @param z World Z coordinate
-- @param previousState Array of tile data
function TileEditorUndo:restoreSquare(x, y, z, previousState)
    local square = getCell():getGridSquare(x, y, z)
    
    if not square then
        TileEditorUtils.debug("Square doesn't exist at", x, y, z, "- skipping restore")
        return
    end
    
    -- Remove all current tiles
    local objects = square:getObjects()
    for i = objects:size(), 1, -1 do
        local obj = objects:get(i - 1)
        if instanceof(obj, "IsoObject") and not instanceof(obj, "IsoMovingObject") then
            square:transmitRemoveItemFromSquare(obj)
        end
    end
    
    -- Restore previous tiles
    for _, tileData in ipairs(previousState) do
        self:restoreTile(square, tileData)
    end
end

--- Restores a single tile to a square
-- @param square IsoGridSquare
-- @param tileData Tile data {spriteName, isFloor}
function TileEditorUndo:restoreTile(square, tileData)
    if not square or not tileData or not tileData.spriteName then
        return
    end
    
    local spriteName = tileData.spriteName
    local isFloor = tileData.isFloor
    
    -- Verify sprite still exists
    local sprite = getSprite(spriteName)
    if not sprite then
        TileEditorUtils.error("Cannot restore tile - sprite not found:", spriteName)
        return
    end
    
    if isFloor then
        -- Restore as floor tile
        square:addFloor(spriteName)
    else
        -- Restore as moveable object
        local dummyItem = InventoryItemFactory.CreateItem("Base.Plank")
        if dummyItem then
            local isoSprite = IsoObject.new(square, spriteName)
            local props = ISMoveableSpriteProps.new(isoSprite:getSprite())
            props.rawWeight = 10
            props:placeMoveableInternal(square, dummyItem, spriteName)
        end
    end
end

--- Clears the undo stack
function TileEditorUndo:clear()
    self.stack = {}
    TileEditorUtils.debug("Cleared undo stack")
end

--- Checks if undo is available
-- @return boolean
function TileEditorUndo:canUndo()
    return #self.stack > 0
end

--- Gets the current stack size
-- @return number
function TileEditorUndo:getStackSize()
    return #self.stack
end

--- Gets the maximum stack size
-- @return number
function TileEditorUndo:getMaxStackSize()
    return self.maxStackSize
end

--- Sets the maximum stack size
-- @param size New maximum size
function TileEditorUndo:setMaxStackSize(size)
    if size < 1 then
        TileEditorUtils.error("Invalid max stack size:", size)
        return
    end
    
    self.maxStackSize = size
    
    -- Trim stack if needed
    while #self.stack > self.maxStackSize do
        table.remove(self.stack, 1)
    end
    
    TileEditorUtils.debug("Set max stack size to", size)
end

--- Gets info about the last operation
-- @return string Description or nil
function TileEditorUndo:getLastOperationInfo()
    if #self.stack == 0 then
        return nil
    end
    
    local operation = self.stack[#self.stack]
    local actionName = operation.action:gsub("_", " "):gsub("^%l", string.upper)
    
    return string.format("%s (%d changes)", actionName, #operation.changes)
end

--- Gets the entire stack info
-- @return Array of operation descriptions
function TileEditorUndo:getStackInfo()
    local info = {}
    
    for i, operation in ipairs(self.stack) do
        local actionName = operation.action:gsub("_", " "):gsub("^%l", string.upper)
        table.insert(info, string.format("%d. %s (%d changes)", 
                                        i, actionName, #operation.changes))
    end
    
    return info
end

--- Peeks at the top operation without removing it
-- @return table Operation or nil
function TileEditorUndo:peek()
    if #self.stack == 0 then
        return nil
    end
    
    return self.stack[#self.stack]
end

--- Gets memory usage estimate
-- @return number Approximate bytes used
function TileEditorUndo:getMemoryUsage()
    local totalChanges = 0
    
    for _, operation in ipairs(self.stack) do
        totalChanges = totalChanges + #operation.changes
    end
    
    -- Rough estimate: each change is about 200 bytes
    -- (coordinates, sprite names, metadata)
    return totalChanges * 200
end

--- Optimizes the stack by removing old operations if memory is high
-- @param maxMemoryBytes Maximum memory to use (default: 10MB)
function TileEditorUndo:optimize(maxMemoryBytes)
    maxMemoryBytes = maxMemoryBytes or 10485760 -- 10MB default
    
    while self:getMemoryUsage() > maxMemoryBytes and #self.stack > 1 do
        table.remove(self.stack, 1)
        TileEditorUtils.debug("Removed old operation to optimize memory")
    end
end

return TileEditorUndo