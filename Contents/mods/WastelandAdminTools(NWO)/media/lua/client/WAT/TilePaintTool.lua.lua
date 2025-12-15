WAT_TilePaintTool = {
    copiedTile = nil,
    isPainting = false,
    groundMarker = nil
}

function WAT_TilePaintTool.copyTileFromSquare(square)
    if not square then
        getPlayer():Say("No square found")
        return
    end
    
    local player = getPlayer()
    
    -- Debug: Show what we're looking at
    print("=== Copying Tile Debug ===")
    print("Square: " .. square:getX() .. "," .. square:getY() .. "," .. square:getZ())
    
    -- Get the floor tile first (most common use case)
    local floorSprite = square:getFloor()
    if floorSprite then
        local sprite = floorSprite:getSprite()
        if sprite then
            local spriteName = sprite:getName()
            print("Found floor sprite: " .. spriteName)
            WAT_TilePaintTool.copiedTile = {
                spriteName = spriteName,
                isFloor = true
            }
            player:Say("Copied Floor: " .. spriteName)
            WAT_TilePaintTool.enablePainting()
            return
        end
    end
    
    -- If no floor, try to get other objects
    local objects = square:getObjects()
    print("Total objects in square: " .. objects:size())
    
    if objects:size() > 0 then
        -- Try to find a non-floor object with a sprite
        for i = objects:size() - 1, 0, -1 do
            local object = objects:get(i)
            local sprite = object:getSprite()
            if sprite then
                local spriteName = sprite:getName()
                print("Object " .. i .. ": " .. spriteName .. " (isFloor: " .. tostring(object:isFloor()) .. ")")
                
                if not object:isFloor() then
                    WAT_TilePaintTool.copiedTile = {
                        spriteName = spriteName,
                        isFloor = false
                    }
                    player:Say("Copied Object: " .. spriteName)
                    WAT_TilePaintTool.enablePainting()
                    return
                end
            end
        end
    end
    
    player:Say("No valid tile found")
end

function WAT_TilePaintTool.enablePainting()
    WAT_TilePaintTool.isPainting = true
    
    -- Create visual marker
    if not WAT_TilePaintTool.groundMarker then
        local player = getPlayer()
        local square = player:getCurrentSquare()
        WAT_TilePaintTool.groundMarker = getWorldMarkers():addGridSquareMarker(
            square, 0.5, 1, 0.5, false, 1
        )
    end
    
    Events.OnTick.Add(WAT_TilePaintTool.onTick)
    Events.OnKeyPressed.Add(WAT_TilePaintTool.onKeyPressed)
end

function WAT_TilePaintTool.onKeyPressed(key)
    -- Cancel on X key (Keyboard.KEY_X = 45)
    if key == Keyboard.KEY_X or key == Keyboard.KEY_ESCAPE then
        WAT_TilePaintTool.cancelPainting()
    end
end

function WAT_TilePaintTool.onTick()
    if not WAT_TilePaintTool.isPainting then
        Events.OnTick.Remove(WAT_TilePaintTool.onTick)
        Events.OnKeyPressed.Remove(WAT_TilePaintTool.onKeyPressed)
        return
    end
    
    local player = getPlayer()
    local sx = getMouseX()
    local sy = getMouseY()
    local z = player:getZ()
    local x = screenToIsoX(0, sx, sy, z)
    local y = screenToIsoY(0, sx, sy, z)
    
    if WAT_TilePaintTool.groundMarker then
        WAT_TilePaintTool.groundMarker:setPos(math.floor(x), math.floor(y), z)
    end
    
    if isMouseButtonDown(0) then
        WAT_TilePaintTool.paintTile(math.floor(x), math.floor(y), z)
    end
end

function WAT_TilePaintTool.paintTile(x, y, z)
    if not WAT_TilePaintTool.copiedTile then return end
    
    local square = getCell():getGridSquare(x, y, z)
    if not square then
        if getWorld():isValidSquare(x, y, z) then
            square = getCell():createNewGridSquare(x, y, z, true)
        else
            return
        end
    end
    
    if not square then return end
    
    local data = WAT_TilePaintTool.copiedTile
    
    if data.isFloor then
        -- Remove existing floor first
        local existingFloor = square:getFloor()
        if existingFloor then
            square:transmitRemoveItemFromSquare(existingFloor)
        end
        -- Add new floor
        square:addFloor(data.spriteName)
    else
        -- Check if tile already exists at this exact position
        local objects = square:getObjects()
        local exists = false
        for i=0, objects:size() - 1 do
            local obj = objects:get(i)
            if obj:getSprite() and obj:getSprite():getName() == data.spriteName then
                exists = true
                break
            end
        end
        
        if not exists then
            local dummyItem = InventoryItemFactory.CreateItem("Base.Plank")
            local props = ISMoveableSpriteProps.new(IsoObject.new(square, data.spriteName):getSprite())
            props.rawWeight = 10
            props:placeMoveableInternal(square, dummyItem, data.spriteName)
        end
    end
end

function WAT_TilePaintTool.cancelPainting()
    WAT_TilePaintTool.isPainting = false
    
    if WAT_TilePaintTool.groundMarker then
        getWorldMarkers():removeGridSquareMarker(WAT_TilePaintTool.groundMarker)
        WAT_TilePaintTool.groundMarker = nil
    end
    
    Events.OnTick.Remove(WAT_TilePaintTool.onTick)
    Events.OnKeyPressed.Remove(WAT_TilePaintTool.onKeyPressed)
    
    getPlayer():Say("Paint mode cancelled")
end