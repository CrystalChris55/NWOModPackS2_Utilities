require "ISMoveableSpriteProps"

local original_placeMoveableInternal = ISMoveableSpriteProps.placeMoveableInternal

function ISMoveableSpriteProps:placeMoveableInternal(_square, _item, _spriteName)
    -- Check if we should capture undo state
    -- We only want to do this for the Tile Cursor tool, as other tools (Bulk) handle their own undo
    
    local shouldCapture = false
    local drag = getCell():getDrag(0)
    
    -- Check if active drag is the Tile Cursor
    if drag and drag.isTileCursor then
        -- Check if Tile Editor is open
        if TileEditorMain and TileEditorMain.instance then
            shouldCapture = true
        end
    end
    
    if shouldCapture then
        local undoManager = TileEditorMain.instance.undoManager
        if undoManager then
            local previousState = {}
            local objects = _square:getObjects()
            
            -- Capture current state of the square
            for i = 0, objects:size() - 1 do
                local obj = objects:get(i)
                if instanceof(obj, "IsoObject") and not instanceof(obj, "IsoMovingObject") then
                    local sprite = obj:getSprite()
                    if sprite and sprite:getName() then
                        table.insert(previousState, {
                            spriteName = sprite:getName(),
                            isFloor = obj:isFloor()
                        })
                    end
                end
            end
            
            -- Create change record
            local change = {
                x = _square:getX(),
                y = _square:getY(),
                z = _square:getZ(),
                previousState = previousState,
                newState = {} -- We don't know the new state yet, but undo only needs previous
            }
            
            -- Push to undo stack
            -- We wrap it in a list because pushOperation expects a list of changes
            undoManager:pushOperation("place_tile_cursor", {change})
        end
    end

    -- Call original function
    return original_placeMoveableInternal(self, _square, _item, _spriteName)
end
