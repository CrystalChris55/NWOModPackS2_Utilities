-- local GLOBAL_KEY = "StarterKitGiven"

-- Events.OnInitGlobalModData.Add(function()
--     ModData.getOrCreate(GLOBAL_KEY)
-- end)

-- local function giveStarterPack(slot, player)
--     if not player then return end

--     local success, d = pcall(function() return player:getDescriptor() end)
--     if not success or not d then return end

--     local uid = player:getUsername()
--     if not uid or uid == "" then
--         uid = (d:getForename() or "Unknown") .. "_" .. (d:getSurname() or "Player")
--     end

--     local global = ModData.getOrCreate(GLOBAL_KEY)
--     if global[uid] then return end

--     local label = (d:getForename() or "Unknown") .. " " .. (d:getSurname() or "Player") .. "'s ID"
--     local passport = InventoryItemFactory.CreateItem("Base.IdentificationCard")
--     passport:setName(label)
--     passport:setCustomName(true)
--     player:getInventory():AddItem(passport)

--     local cash = (ZombRand(20) + 1) + (ZombRand(20) + 1)
--     player:getInventory():AddItems("DLM.1Dollar", cash)

--     global[uid] = true
--     ModData.transmit(GLOBAL_KEY)
-- end


-- Events.OnCreatePlayer.Add(giveStarterPack)