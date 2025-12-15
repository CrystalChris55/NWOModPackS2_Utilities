-- TileEditorActions.lua
-- Fill, Clear, and Partial Fill logic for the Tile Editor system

require "ISMoveableSpriteProps"

TileEditorActions = {}

-- ============================================================================
-- Constructor
-- ============================================================================

function TileEditorActions:new()
    local o = {}
    setmetatable(o, self)
    self.__index = self
    return o
end

-- ============================================================================
-- State Capture
-- ============================================================================

--- Captures the current state of a square for undo purposes
-- @param square IsoGridSquare
-- @param floorsOnly If true, only capture floor tiles
-- @return Array of tile data
function TileEditorActions:captureSquareState(square, floorsOnly)
    if not square then
        return {}
    end
    
    local state = {}
    local objects = square:getObjects()
    
    for i = 0, objects:size() - 1 do
        local obj = objects:get(i)
        if instanceof(obj, "IsoObject") and not instanceof(obj, "IsoMovingObject") then
            local isFloor = obj:isFloor()
            
            if not floorsOnly or isFloor then
                local sprite = obj:getSprite()
                if sprite then
                    table.insert(state, {
                        spriteName = sprite:getName(),
                        isFloor = isFloor
                    })
                end
            end
        end
    end
    
    return state
end

-- ============================================================================
-- Tile Placement
-- ============================================================================
local dummyItem
--- Places a tile on a square
-- @param square IsoGridSquare
-- @param spriteName Sprite name to place
-- @return boolean Success
function TileEditorActions:placeTile(square, spriteName)
    if not square or not spriteName then
        return false
    end
    
    -- Check if sprite is valid
    local sprite = getSprite(spriteName)
    if not sprite then
        TileEditorUtils.error("Invalid sprite:", spriteName)
        return false
    end

    if not dummyItem then
        dummyItem = InventoryItemFactory.CreateItem("Base.Plank")
    end
    
    -- Place using ISMoveableSpriteProps to ensure consistency with cursor tool
    if dummyItem then
        local isoSprite = IsoObject.new(square, spriteName)
        local spriteProps = ISMoveableSpriteProps.new(isoSprite:getSprite())
        spriteProps.rawWeight = 10
        spriteProps:placeMoveableInternal(square, dummyItem, spriteName)
    end
    
    return true
end

-- ============================================================================
-- Clear Actions
-- ============================================================================

--- Clears all floor tiles in the selection
-- @param selection TileEditorSelection instance
-- @param undoManager TileEditorUndo instance
-- @return number Number of tiles cleared
function TileEditorActions:clearFloor(selection, undoManager)
    local changes = {}
    local tiles = selection:getAffectedTiles()
    local clearedCount = 0
    
    for _, pos in ipairs(tiles) do
        local square = getCell():getGridSquare(pos.x, pos.y, pos.z)
        if square then
            local previousState = self:captureSquareState(square, true) -- floors only
            
            if #previousState > 0 then
                local objects = square:getObjects()
                
                -- Iterate backwards when removing
                for i = objects:size(), 1, -1 do
                    local obj = objects:get(i - 1)
                    if instanceof(obj, "IsoObject") and 
                       not instanceof(obj, "IsoMovingObject") and
                       obj:isFloor() then
                        square:transmitRemoveItemFromSquare(obj)
                        clearedCount = clearedCount + 1
                    end
                end
                
                table.insert(changes, {
                    x = pos.x,
                    y = pos.y,
                    z = pos.z,
                    previousState = previousState,
                    newState = {}
                })
            end
        end
    end
    
    if #changes > 0 then
        undoManager:pushOperation("clear_floor", changes)
    end
    
    TileEditorUtils.debug("Cleared", clearedCount, "floor tiles")
    return clearedCount
end

--- Clears all non-floor tiles in the selection
-- @param selection TileEditorSelection instance
-- @param undoManager TileEditorUndo instance
-- @return number Number of tiles cleared
function TileEditorActions:clearOther(selection, undoManager)
    local changes = {}
    local tiles = selection:getAffectedTiles()
    local clearedCount = 0
    
    for _, pos in ipairs(tiles) do
        local square = getCell():getGridSquare(pos.x, pos.y, pos.z)
        if square then
            local previousState = self:captureSquareState(square, false) -- non-floors
            
            -- Get non-floor objects
            local nonFloorObjects = {}
            local objects = square:getObjects()
            for i = 0, objects:size() - 1 do
                local obj = objects:get(i)
                if instanceof(obj, "IsoObject") and 
                   not instanceof(obj, "IsoMovingObject") and
                   not obj:isFloor() then
                    table.insert(nonFloorObjects, obj)
                end
            end
            
            if #nonFloorObjects > 0 then
                -- Remove non-floor objects
                for _, obj in ipairs(nonFloorObjects) do
                    square:transmitRemoveItemFromSquare(obj)
                    clearedCount = clearedCount + 1
                end
                
                table.insert(changes, {
                    x = pos.x,
                    y = pos.y,
                    z = pos.z,
                    previousState = previousState,
                    newState = {}
                })
            end
        end
    end
    
    if #changes > 0 then
        undoManager:pushOperation("clear_other", changes)
    end
    
    TileEditorUtils.debug("Cleared", clearedCount, "non-floor tiles")
    return clearedCount
end

-- ============================================================================
-- Fill Actions
-- ============================================================================

--- Fills the selection with tiles from the palette
-- @param selection TileEditorSelection instance
-- @param palette TileEditorPalette instance
-- @param mode "single", "random", or "cycle"
-- @param undoManager TileEditorUndo instance
-- @param cycleIndex Current index for cycle mode (1-based)
-- @return number Number of tiles placed
function TileEditorActions:fill(selection, palette, mode, undoManager, cycleIndex)
    if palette:isEmpty() then
        TileEditorUtils.error("Palette is empty")
        return 0
    end
    
    local changes = {}
    local tiles = selection:getAffectedTiles()
    local placedCount = 0
    local currentCycleIndex = cycleIndex or 1
    local paletteSize = palette:getTileCount()
    
    for _, pos in ipairs(tiles) do
        local square = getCell():getGridSquare(pos.x, pos.y, pos.z)
        
        -- Create square if it doesn't exist
        if not square and TileEditorUtils.isValidSquare(pos.x, pos.y, pos.z) then
            square = getCell():createNewGridSquare(pos.x, pos.y, pos.z, true)
        end
        
        if square then
            local previousState = self:captureSquareState(square)
            local spriteName
            
            -- Select sprite based on mode
            if mode == "single" then
                spriteName = palette:getFirstTile()
            elseif mode == "random" then
                spriteName = palette:getRandomTile()
            elseif mode == "cycle" then
                spriteName = palette:getTile(currentCycleIndex)
                -- Advance to next tile in palette
                currentCycleIndex = (currentCycleIndex % paletteSize) + 1
            end
            
            if spriteName and self:placeTile(square, spriteName) then
                placedCount = placedCount + 1
                
                table.insert(changes, {
                    x = pos.x,
                    y = pos.y,
                    z = pos.z,
                    previousState = previousState,
                    newState = {{spriteName = spriteName, isFloor = true}}
                })
            end
        end
    end
    
    if #changes > 0 then
        undoManager:pushOperation("fill", changes)
    end
    
    TileEditorUtils.debug("Placed", placedCount, "tiles in", mode, "mode")
    return placedCount
end

--- Fills a random percentage of tiles in the selection
-- @param selection TileEditorSelection instance
-- @param palette TileEditorPalette instance
-- @param mode "single", "random", or "cycle"
-- @param percentage Percentage of tiles to fill (0-100)
-- @param undoManager TileEditorUndo instance
-- @param cycleIndex Current index for cycle mode (1-based)
-- @return number Number of tiles placed
function TileEditorActions:partialFill(selection, palette, mode, percentage, undoManager, cycleIndex)
    if palette:isEmpty() then
        TileEditorUtils.error("Palette is empty")
        return 0
    end
    
    local changes = {}
    local allTiles = selection:getAffectedTiles()
    
    -- Calculate how many tiles to fill
    local numToFill = math.floor(#allTiles * (percentage / 100))
    if numToFill == 0 then
        TileEditorUtils.debug("Percentage too low, no tiles to fill")
        return 0
    end
    
    -- Fisher-Yates shuffle to randomize tile selection
    for i = #allTiles, 2, -1 do
        local j = ZombRand(i) + 1
        allTiles[i], allTiles[j] = allTiles[j], allTiles[i]
    end
    
    -- Take first numToFill tiles
    local tilesToFill = {}
    for i = 1, numToFill do
        table.insert(tilesToFill, allTiles[i])
    end
    
    local placedCount = 0
    local currentCycleIndex = cycleIndex or 1
    local paletteSize = palette:getTileCount()
    
    -- Fill selected tiles
    for _, pos in ipairs(tilesToFill) do
        local square = getCell():getGridSquare(pos.x, pos.y, pos.z)
        
        -- Create square if it doesn't exist
        if not square and TileEditorUtils.isValidSquare(pos.x, pos.y, pos.z) then
            square = getCell():createNewGridSquare(pos.x, pos.y, pos.z, true)
        end
        
        if square then
            local previousState = self:captureSquareState(square)
            local spriteName
            
            -- Select sprite based on mode
            if mode == "single" then
                spriteName = palette:getFirstTile()
            elseif mode == "random" then
                spriteName = palette:getRandomTile()
            elseif mode == "cycle" then
                spriteName = palette:getTile(currentCycleIndex)
                -- Advance to next tile in palette
                currentCycleIndex = (currentCycleIndex % paletteSize) + 1
            end
            
            if spriteName and self:placeTile(square, spriteName) then
                placedCount = placedCount + 1
                
                table.insert(changes, {
                    x = pos.x,
                    y = pos.y,
                    z = pos.z,
                    previousState = previousState,
                    newState = {{spriteName = spriteName, isFloor = true}}
                })
            end
        end
    end
    
    if #changes > 0 then
        undoManager:pushOperation("partial_fill", changes)
    end
    
    TileEditorUtils.debug("Placed", placedCount, "tiles (", percentage, "% of", #allTiles, ")")
    return placedCount
end

-- ============================================================================
-- Batch Processing (for large selections)
-- ============================================================================

--- Processes tiles in batches to prevent performance issues
-- @param tiles Array of tile positions
-- @param batchSize Number of tiles per batch
-- @param processFunc Function to process each batch
-- @param callback Function to call when complete
function TileEditorActions:processBatches(tiles, batchSize, processFunc, callback)
    local currentBatch = 1
    local totalBatches = math.ceil(#tiles / batchSize)
    
    local function processBatch()
        local startIdx = (currentBatch - 1) * batchSize + 1
        local endIdx = math.min(currentBatch * batchSize, #tiles)
        
        local batch = {}
        for i = startIdx, endIdx do
            table.insert(batch, tiles[i])
        end
        
        processFunc(batch)
        
        currentBatch = currentBatch + 1
        
        if currentBatch <= totalBatches then
            -- Schedule next batch
            Events.OnTick.Add(function()
                processBatch()
                Events.OnTick.Remove(processBatch)
            end)
        else
            -- All batches complete
            if callback then
                callback()
            end
        end
    end
    
    processBatch()
end

--- Replaces all instances of sourceTile with targetTile in the selection
-- @param selection TileEditorSelection instance
-- @param sourceTile string Sprite name to find
-- @param targetTile string Sprite name to replace with
-- @param undoManager TileEditorUndo instance
-- @return number Number of tiles replaced
function TileEditorActions:replace(selection, sourceTile, targetTile, undoManager)
    if not sourceTile or not targetTile then
        TileEditorUtils.error("Replace called with missing tiles")
        return 0
    end
    
    local changes = {}
    local tiles = selection:getAffectedTiles()
    local replacedCount = 0
    
    for _, pos in ipairs(tiles) do
        local square = getCell():getGridSquare(pos.x, pos.y, pos.z)
        if square then
            local previousState = self:captureSquareState(square)
            local squareChanged = false
            
            -- 1. Handle Floor Replacement
            local floor = square:getFloor()
            if floor and floor:getSprite() and floor:getSprite():getName() == sourceTile then
                square:addFloor(targetTile)
                squareChanged = true
                replacedCount = replacedCount + 1
            end
            
            -- 2. Handle Object Replacement
            -- We need to preserve the order of objects.
            -- Strategy: Capture all objects, clear square, re-add (replacing matches)
            
            local objects = square:getObjects()
            local currentObjects = {}
            local hasObjectMatch = false
            
            -- Copy objects to Lua table
            for i = 0, objects:size() - 1 do
                local obj = objects:get(i)
                table.insert(currentObjects, obj)
                
                -- Check for match (excluding floor which we handled/skipped)
                if not obj:isFloor() then
                    local sprite = obj:getSprite()
                    if sprite and sprite:getName() == sourceTile then
                        hasObjectMatch = true
                    end
                end
            end
            
            if hasObjectMatch then
                -- Clear all objects from square
                objects:clear()
                
                for _, obj in ipairs(currentObjects) do
                    if obj:isFloor() then
                        -- Add floor back (it might have been replaced already above, so 'obj' is the current floor)
                        objects:add(obj)
                    else
                        -- It's a non-floor object
                        local sprite = obj:getSprite()
                        if sprite and sprite:getName() == sourceTile then
                            -- Replace this object
                            self:placeTile(square, targetTile)
                            squareChanged = true
                            replacedCount = replacedCount + 1
                        else
                            -- Keep existing object
                            objects:add(obj)
                        end
                    end
                end
            end
            
            if squareChanged then
                table.insert(changes, {
                    x = pos.x,
                    y = pos.y,
                    z = pos.z,
                    previousState = previousState,
                    newState = self:captureSquareState(square)
                })
            end
        end
    end
    
    if #changes > 0 then
        undoManager:pushOperation("replace", changes)
    end
    
    TileEditorUtils.debug("Replaced", replacedCount, "tiles")
    return replacedCount
end

return TileEditorActions