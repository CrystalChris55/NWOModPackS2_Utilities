require "recipecode"

function Recipe.OnCreate.Wallet(items, result, player)
    local success = ZombRand(0, 100)
    print(success)
	
    if success < 40 then
        return;
		
    elseif success >= 99 then
        player:getInventory():AddItem("DLM.100Dollar")
    elseif success >= 90 then
        player:getInventory():AddItem("DLM.50Dollar")
    elseif success >= 80 then
        player:getInventory():AddItem("DLM.20Dollar")
    elseif success >= 70 then
        player:getInventory():AddItem("DLM.10Dollar")
    elseif success >= 60 then
        player:getInventory():AddItem("DLM.5Dollar")
    elseif success >= 50 then
        player:getInventory():AddItem("DLM.2Dollar")
    elseif success >= 40 then
        player:getInventory():AddItem("DLM.1Dollar")
    end
end

function Recipe.GetItemTypes.Wallet(scriptItems)
    addExistingItemType(scriptItems, "Wallet")
    addExistingItemType(scriptItems, "Wallet2")
    addExistingItemType(scriptItems, "Wallet3")
    addExistingItemType(scriptItems, "Wallet4")
end