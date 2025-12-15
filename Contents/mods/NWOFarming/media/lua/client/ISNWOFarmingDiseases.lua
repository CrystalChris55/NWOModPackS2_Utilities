ISFarmingMenu.GardeningSprayVinegar = nil

local function predicateDrainableUsesInt(item, count)
    return item:getDrainableUsesInt() >= count
end

ISFarmingMenu.onVinegarCure = function(worldobjects, uses, sq, playerObj)
    if not ISFarmingMenu.walkToPlant(playerObj, sq) then
        return
    end
    ISWorldObjectContextMenu.equip(playerObj, playerObj:getPrimaryHandItem(), ISFarmingMenu.GardeningSprayVinegar, true)
    ISTimedActionQueue.add(ISCureMildewAction:new(playerObj, ISFarmingMenu.GardeningSprayVinegar, uses, CFarmingSystem.instance:getLuaObjectOnSquare(sq), 10 * (uses * 5)))
end

local function addVinegarSprayOption(playerNum, context, worldobjects, test)
    local playerObj = getSpecificPlayer(playerNum)
    if not playerObj then return end
    
    local playerInv = playerObj:getInventory()
    local handItem = playerObj:getPrimaryHandItem()
    
    local currentPlant = nil
    local sq = nil
    
    for i,v in ipairs(worldobjects) do
        local plant = CFarmingSystem.instance:getLuaObjectOnSquare(v:getSquare())
        if plant and plant.mildewLvl > 0 then
            currentPlant = plant
            sq = v:getSquare()
            break
        end
    end
    
    if not currentPlant then return end
    
    if not handItem or handItem:getType() ~= "GardeningSprayVinegar" or (handItem:getDrainableUsesInt() == 0) then
        ISFarmingMenu.GardeningSprayVinegar = playerInv:getFirstTypeEvalArgRecurse("GardeningSprayVinegar", predicateDrainableUsesInt, 1)
    else
        ISFarmingMenu.GardeningSprayVinegar = handItem
    end
    
    if not ISFarmingMenu.GardeningSprayVinegar then return end
    
    if test then return ISWorldObjectContextMenu.setTest() end
    
    local use = ISFarmingMenu.GardeningSprayVinegar:getDrainableUsesInt()
    if use <= 0 then return end
    
    local vinegarOption = context:addOption(getText("Treat Problem") .. " (" .. getText("Vinegar Spray") .. ")", worldobjects, nil)
    local subMenuVinegar = context:getNew(context)
    context:addSubMenu(vinegarOption, subMenuVinegar)
    
    if use > 10 then
        use = 10
    end
    
    local mildewLvl = 0
    for i=1, use do
        mildewLvl = i * 5
        subMenuVinegar:addOption(mildewLvl .. "", worldobjects, ISFarmingMenu.onVinegarCure, i, sq, playerObj)
    end
end

-- Hook into the context menu event AFTER vanilla farming menu runs
Events.OnFillWorldObjectContextMenu.Add(addVinegarSprayOption)