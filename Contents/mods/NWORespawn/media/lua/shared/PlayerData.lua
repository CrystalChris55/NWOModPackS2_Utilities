-- [-] Belts for some reason don't load in correct order
-- [-] Which causes attachment failure, and player need to put them back manually
-- [-] Basicly If you put Belt and then Holster add attachments and then respawn
-- [-] After respawn belt order will be different and attachments removed

-- [+] setWornItem will cause error if respawn with overweight invenotry > 50
-- [+] ItemContainer#Capacity is public simply modify it and then set back
-- [+] or use isUnlimitedCarry and setUnlimitedCarry

-- [?] and check if you die with overweight invenotry
-- [?] will items drop on the ground

-- [+] Primary and secondary items drop on MP
-- [+] This is cause client drops items and sends packet before event
-- [+] updateWhileDead()

-- [+] Corpse duplication, second player is seeing two corpses
-- [-] Some weird body part, Grab Base.Wound_*, client side error, probaly not even my error

if (Respawn == nil) then Respawn = {} end

-------------------------------------------------
-- WOUND FIX HELPER: strip Base.Wound_* overlays
-------------------------------------------------
local function stripWoundOverlays(player)
    local worn = player:getWornItems()
    for i = worn:size() - 1, 0, -1 do
        local wi = worn:get(i)
        local it = wi and wi:getItem()
        local ft = it and it:getFullType() or ""
        if ft:sub(1, 11) == "Base.Wound_" then
            player:getInventory():Remove(it)
            worn:remove(it)
        end
    end

    local attached = player:getAttachedItems()
    for i = attached:size() - 1, 0, -1 do
        local ai = attached:get(i)
        local it = ai and ai:getItem()
        local ft = it and it:getFullType() or ""
        if ft:sub(1, 11) == "Base.Wound_" then
            player:getInventory():Remove(it)
            attached:remove(it)
        end
    end

    player:resetModelNextFrame()
end


function savePlayer(player)
    local playerNum = player:getPlayerNum();
    if not Respawn[playerNum] then Respawn[playerNum] = {} end

    saveRespawnLocation(player);
    savePlayerLevels(player);
    savePlayerBoosts(player);
    savePlayerBooks(player);
    savePlayerMedia(player);
    savePlayerMultipliers(player);
    savePlayerInventory(player);
    savePlayerModel(player);
    savePlayerNutrition(player);
    savePlayerFitness(player);
    savePlayerStats(player);
    savePlayerFavoriteRecipes(player);

    Respawn[playerNum].Traits = player:getTraits();
    Respawn[playerNum].Profession = player:getDescriptor():getProfession();
    Respawn[playerNum].Recipes = player:getKnownRecipes();
    Respawn[playerNum].ZombieKills = player:getZombieKills();
    Respawn[playerNum].SurvivorKills = player:getSurvivorKills();
    Respawn[playerNum].HoursSurvived = player:getHoursSurvived();
    Respawn[playerNum].LevelUpMultiplier = player:getLevelUpMultiplier();
    Respawn[playerNum].ModData = player:getModData();
    Respawn[playerNum].AutoRespawn = isAutoRespawn(player);
end

function savePlayerLevels(player)
    local playerNum = player:getPlayerNum()
    Respawn[playerNum].Xp     = {}
    Respawn[playerNum].Levels = {}

    local perks = PerkFactory.PerkList
    for i = 0, perks:size() - 1 do
        local perk = perks:get(i)
        Respawn[playerNum].Levels[perk] = player:getPerkLevel(perk)
        local raw = player:getXp():getXP(perk) or 0
        Respawn[playerNum].Xp[perk] = math.floor(raw + 0.5)
    end
end


function savePlayerBoosts(player)
    local playerNum = player:getPlayerNum();
    Respawn[playerNum].Boosts = {};
    local perks = PerkFactory.PerkList;
    local boosts = player:getXp();

    for i = 0, perks:size() - 1 do
        local perk = perks:get(i);
        Respawn[playerNum].Boosts[perk] = boosts:getPerkBoost(perk);
    end
end

function savePlayerBooks(player)
    local playerNum = player:getPlayerNum();
    Respawn[playerNum].SkillBooks = {};
    local items = getAllItems();

    for i = 0, items:size()-1 do
        if (items:get(i):getTypeString() == "Literature") then
            local item = items:get(i):InstanceItem(items:get(i):getName());
            if (item ~= nil and item:IsLiterature() and item:getNumberOfPages() > 0) then
                Respawn[playerNum].SkillBooks[item:getFullType()] = player:getAlreadyReadPages(item:getFullType());
            end
        end
    end
end

function savePlayerMedia(player)
    local playerNum = player:getPlayerNum();
    Respawn[playerNum].Media = {};

    for _, media in pairs(RecMedia) do
        for _, line in pairs(media.lines or {}) do
            if (player:isKnownMediaLine(line.text)) then
                table.insert(Respawn[player:getPlayerNum()].Media, line.text);
            end;
        end
    end
end

function savePlayerMultipliers(player)
    local playerNum = player:getPlayerNum();
    Respawn[playerNum].Multipliers = {};
    local perks = PerkFactory.PerkList;

    for i = 0, perks:size()-1 do
        local perk = perks:get(i);
        Respawn[playerNum].Multipliers[perk] = player:getXp():getMultiplier(perk);
    end
end

function savePlayerInventory(player)
    local playerNum = player:getPlayerNum();
    Respawn[playerNum].Hotbar = player:getModData().hotbar;
    Respawn[playerNum].WornItems = {};
    local WornItems = player:getWornItems();

    for i = 0, WornItems:size()-1 do
        Respawn[playerNum].WornItems[i] = WornItems:get(i);
    end

    local AttachedItems = player:getAttachedItems();
    Respawn[playerNum].AttachedItems = {};
    
    for i = 0, AttachedItems:size()-1 do
        Respawn[playerNum].AttachedItems[i] = AttachedItems:get(i);
    end

    Respawn[playerNum].Items = player:getInventory():getItems():clone();
end

function saveRespawnLocation(player)
    local playerNum = player:getPlayerNum();
    local pModData = player:getModData();
    Respawn[playerNum].RespawnX = pModData.RespawnX;
    Respawn[playerNum].RespawnY = pModData.RespawnY;
    Respawn[playerNum].RespawnZ = pModData.RespawnZ;
end

function saveEquipItems(player)
    local playerNum = player:getPlayerNum();
    if not Respawn[playerNum] then Respawn[playerNum] = {} end

    if (SandboxVars.Respawn.DropHeavyItems) then
        player:dropHeavyItems();
    end

    Respawn[playerNum].PrimaryHandItem = player:getPrimaryHandItem();
    player:setPrimaryHandItem(nil);

    Respawn[playerNum].SecondaryHandItem = player:getSecondaryHandItem();
    player:setSecondaryHandItem(nil);
end

function savePlayerModel(player)
    local playerNum = player:getPlayerNum();
    Respawn[playerNum].Visual = {};
    Respawn[playerNum].Visual.SkinTexture = player:getVisual():getSkinTextureIndex();
    Respawn[playerNum].Visual.SkinTextureName = player:getVisual():getSkinTexture();
    Respawn[playerNum].Visual.NonAttachedHair = player:getVisual():getNonAttachedHair();
    Respawn[playerNum].Visual.BodyHair = player:getVisual():getBodyHairIndex();
    Respawn[playerNum].Visual.Outfit = player:getVisual():getOutfit();
    Respawn[playerNum].Visual.HairModel = player:getVisual():getHairModel();
    Respawn[playerNum].Visual.BeardModel = player:getVisual():getBeardModel();
    Respawn[playerNum].Visual.SkinColor = player:getVisual():getSkinColor();
    Respawn[playerNum].Visual.HairColor = player:getVisual():getHairColor();
    Respawn[playerNum].Visual.BeardColor = player:getVisual():getBeardColor();

    if (Respawn[playerNum].Visual.Outfit) then
        Respawn[playerNum].Visual.Outfit = Respawn[player:getPlayerNum()].Visual.Outfit:clone();
    end

    Respawn[playerNum].Descriptor = {};
    Respawn[playerNum].Descriptor.Age = player:getAge();
    Respawn[playerNum].Descriptor.Female = player:isFemale();
    Respawn[playerNum].Descriptor.Forename = player:getDescriptor():getForename();
    Respawn[playerNum].Descriptor.Surname = player:getDescriptor():getSurname();
end

function savePlayerNutrition(player)
    local playerNum = player:getPlayerNum();
    Respawn[playerNum].Nutrition = {};
    Respawn[playerNum].Nutrition.Calories = player:getNutrition():getCalories();
    Respawn[playerNum].Nutrition.Proteins = player:getNutrition():getProteins();
    Respawn[playerNum].Nutrition.Lipids = player:getNutrition():getLipids();
    Respawn[playerNum].Nutrition.Carbohydrates = player:getNutrition():getCarbohydrates();
    Respawn[playerNum].Nutrition.Weight = player:getNutrition():getWeight();
end

function savePlayerFitness(player)
    local playerNum = player:getPlayerNum();
    Respawn[playerNum].Fitness = {};
    Respawn[playerNum].Fitness.Regularity = player:getFitness():getRegularityMap();
    Respawn[playerNum].Fitness.Stiffness = {}
    local parts = player:getBodyDamage():getBodyParts();

    for i = 0, parts:size()-1 do
        Respawn[playerNum].Fitness.Stiffness[i] = parts:get(i):getStiffness();
    end
end

function savePlayerStats(player)
    local playerNum = player:getPlayerNum();
    Respawn[playerNum].Stats = {};
    Respawn[playerNum].Stats.Anger = player:getStats():getAnger();
    Respawn[playerNum].Stats.Boredom = player:getStats():getBoredom();
    Respawn[playerNum].Stats.Idleboredom = player:getStats():getIdleboredom();
    Respawn[playerNum].Stats.Morale = player:getStats():getMorale();
    Respawn[playerNum].Stats.Fatigue = player:getStats():getFatigue();
    Respawn[playerNum].Stats.Fitness = player:getStats():getFitness();
    Respawn[playerNum].Stats.Stress = player:getStats():getStress();
    Respawn[playerNum].Stats.StressFromCigarettes = player:getStats():getStressFromCigarettes();
    Respawn[playerNum].Stats.Fear = player:getStats():getFear();
    Respawn[playerNum].Stats.Panic = player:getStats():getPanic();
    Respawn[playerNum].Stats.Sanity = player:getStats():getSanity();
    Respawn[playerNum].Stats.Drunkenness = player:getStats():getDrunkenness();
end

function savePlayerFavoriteRecipes(player)
    local playerNum = player:getPlayerNum();
    local pModData = player:getModData();
    Respawn[playerNum].FavoriteRecipes = {}
    
    for k, v in pairs(pModData) do
        if (k:sub(0, 16) == "craftingFavorite") then
            Respawn[playerNum].FavoriteRecipes[k] = v;
        end
    end
end

-- Load player

function loadPlayer(player, playerNum)
    local playerNum = playerNum or player:getPlayerNum();
    clearInventory(player);

    if (SandboxVars.Respawn.KeepInventory) then
        loadPlayerInventory(player, playerNum);
    end

    if (SandboxVars.Respawn.KeepLevels) then
        loadPlayerLevels(player, playerNum);
    end

    if (SandboxVars.Respawn.KeepBooks) then
        loadPlayerBooks(player, playerNum);
        loadPlayerMultipliers(player, playerNum);
    end

    if (SandboxVars.Respawn.KeepRecipes) then
        loadPlayerRecipes(player, playerNum);
    end

    if (SandboxVars.Respawn.KeepFavoriteRecipes) then
        loadPlayerFavoriteRecipes(player, playerNum);
    end

    if (SandboxVars.Respawn.KeepVHS) then
        loadPlayerMedia(player, playerNum);
    end

    if (SandboxVars.Respawn.KeepNutrition) then
        loadPlayerNutrition(player, playerNum);
    end

    if (SandboxVars.Respawn.KeepFitness) then
        loadPlayerFitness(player, playerNum);
    end

    if (SandboxVars.Respawn.KeepStats) then
        loadPlayerStats(player, playerNum);
    end

    if (SandboxVars.Respawn.KeepKills) then
        player:setZombieKills(Respawn[playerNum].ZombieKills);
        player:setSurvivorKills(Respawn[playerNum].SurvivorKills);
    end

    if (SandboxVars.Respawn.KeepHoursSurvived) then
        player:setHoursSurvived(Respawn[playerNum].HoursSurvived);
    end

    if (SandboxVars.Respawn.KeepModData) then
        loadPlayerModData(player, playerNum);
    end

    if (not SandboxVars.Respawn.KeepWounds) then
        clearWounds(player);
    end

    loadPlayerModel(player, playerNum);
    loadPlayerBoosts(player, playerNum);
    loadPlayerTraits(player, playerNum);
    player:setLevelUpMultiplier(Respawn[playerNum].LevelUpMultiplier);
    setAutoRespawn(player, Respawn[playerNum].AutoRespawn);
    clearBandages(player);
end

function loadPlayerLevels(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();
    local multiplier = (SandboxVars.Respawn.ExperiencePercentage / 100);

    for perk, level in pairs(Respawn[playerNum].Levels or {}) do
        local perkLevel = player:getPerkLevel(perk);

        while (perkLevel > 0) do
            player:LoseLevel(perk);
            perkLevel = perkLevel-1;
        end

        player:getXp():setXPToLevel(perk, 0);
        player:getXp():AddXP(perk, Respawn[playerNum].Xp[perk] * multiplier, true, false, false);
    end
end

function loadPlayerBoosts(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();
    local prof = ProfessionFactory.getProfession(Respawn[playerNum].Profession);

    for perk, boost in pairs(Respawn[playerNum].Boosts or {}) do
        prof:addXPBoost(perk, boost);
    end

    player:getDescriptor():setProfessionSkills(prof);
    player:getDescriptor():setProfession(Respawn[playerNum].Profession);
end

function loadPlayerTraits(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();
    player:getTraits():clear();

    for i = 0, Respawn[playerNum].Traits:size()-1 do
        player:getTraits():add(Respawn[playerNum].Traits:get(i));
    end
end

function loadPlayerBooks(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();

    for book, pages in pairs(Respawn[playerNum].SkillBooks or {}) do
        player:setAlreadyReadPages(book, pages);
    end
end

function loadPlayerMultipliers(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();

    for perk, amount in pairs(Respawn[playerNum].Multipliers or {}) do
        player:getXp():addXpMultiplier(perk, amount, 0, 10);
    end
end

function loadPlayerRecipes(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();

    for i = 0, Respawn[playerNum].Recipes:size()-1 do
        player:learnRecipe(Respawn[playerNum].Recipes:get(i));
    end
end

function loadPlayerFavoriteRecipes(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();
    local pModData = player:getModData();
    
    for k, v in pairs(Respawn[playerNum].FavoriteRecipes) do
        pModData[k] = v;
    end
end

function loadPlayerMedia(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();

    for _, id in ipairs(Respawn[playerNum].Media or {}) do
        player:addKnownMediaLine(id);
    end
end

function loadPlayerInventory(player, playerNum)
    playerNum = playerNum or player:getPlayerNum()

    local wasUnlimited = player:isUnlimitedCarry()
    player:setUnlimitedCarry(true)

    -- Rebind old items to new container
    for i = 0, Respawn[playerNum].Items:size() - 1 do
        Respawn[playerNum].Items:get(i):setEquipParent(player)
        Respawn[playerNum].Items:get(i):setContainer(player:getInventory())
    end

    -- Set items
    player:getInventory():setItems(Respawn[playerNum].Items)

    -- Restore worn items
    for _, WornItem in pairs(Respawn[playerNum].WornItems or {}) do
        player:getWornItems():setItem(WornItem:getLocation(), WornItem:getItem())
    end

    -- Restore attached items
    for _, AttachedItem in pairs(Respawn[playerNum].AttachedItems or {}) do
        player:getAttachedItems():setItem(AttachedItem:getLocation(), AttachedItem:getItem())
    end

    -- Restore hotbar order
    if Respawn[playerNum].Hotbar ~= nil then
        player:getModData().hotbar = Respawn[playerNum].Hotbar
    end

    -- Hands
    player:setPrimaryHandItem(Respawn[playerNum].PrimaryHandItem)
    player:setSecondaryHandItem(Respawn[playerNum].SecondaryHandItem)

    -- Revert unlimited carry
    player:setUnlimitedCarry(wasUnlimited)

    -- Strip any lingering wound overlays
    stripWoundOverlays(player)

    if isClient() then
        triggerEvent("OnClothingUpdated", player)
    end
end


function loadRespawnLocation(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();
    local pModData = player:getModData();

    if (Respawn[playerNum].RespawnX ~= nil) then pModData.RespawnX = Respawn[playerNum].RespawnX; end
    if (Respawn[playerNum].RespawnY ~= nil) then pModData.RespawnY = Respawn[playerNum].RespawnY; end
    if (Respawn[playerNum].RespawnZ ~= nil) then pModData.RespawnZ = Respawn[playerNum].RespawnZ; end
end

function loadPlayerModel(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();

    if (Respawn[playerNum].Visual) then
        player:getVisual():setSkinTextureIndex(Respawn[playerNum].Visual.SkinTexture)
        player:getVisual():setSkinTextureName(Respawn[playerNum].Visual.SkinTextureName);
        player:getVisual():setNonAttachedHair(Respawn[playerNum].Visual.NonAttachedHair);
        player:getVisual():setBodyHairIndex(Respawn[playerNum].Visual.BodyHair);
        player:getVisual():setOutfit(Respawn[playerNum].Visual.Outfit);
        player:getVisual():setBeardModel(Respawn[playerNum].Visual.BeardModel);
        player:getVisual():setBeardColor(Respawn[playerNum].Visual.BeardColor);
        player:getVisual():setHairModel(Respawn[playerNum].Visual.HairModel);
        player:getVisual():setSkinColor(Respawn[playerNum].Visual.SkinColor);
        player:getVisual():setHairColor(Respawn[playerNum].Visual.HairColor);
    end

    if (Respawn[playerNum].Descriptor) then
        player:setAge(Respawn[playerNum].Descriptor.Age);
        player:setFemale(Respawn[playerNum].Descriptor.Female);
        player:getDescriptor():setFemale(Respawn[playerNum].Descriptor.Female);
        player:getDescriptor():setForename(Respawn[playerNum].Descriptor.Forename);
        player:getDescriptor():setSurname(Respawn[playerNum].Descriptor.Surname);
    end
end

function loadPlayerNutrition(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();
    player:getNutrition():setCalories(Respawn[playerNum].Nutrition.Calories);
    player:getNutrition():setProteins(Respawn[playerNum].Nutrition.Proteins);
    player:getNutrition():setLipids(Respawn[playerNum].Nutrition.Lipids);
    player:getNutrition():setCarbohydrates(Respawn[playerNum].Nutrition.Carbohydrates);
    player:getNutrition():setWeight(Respawn[playerNum].Nutrition.Weight);
end

function loadPlayerFitness(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();
    player:getFitness():setRegularityMap(Respawn[playerNum].Fitness.Regularity);

    local parts = player:getBodyDamage():getBodyParts();

    for i, _ in pairs(Respawn[playerNum].Fitness.Stiffness or {}) do
        parts:get(i):setStiffness(Respawn[playerNum].Fitness.Stiffness[i]);
    end
end

function loadPlayerStats(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();
    player:getStats():setAnger(Respawn[playerNum].Stats.Anger);
    player:getStats():setBoredom(Respawn[playerNum].Stats.Boredom);
    player:getStats():setIdleboredom(Respawn[playerNum].Stats.Idleboredom);
    player:getStats():setMorale(Respawn[playerNum].Stats.Morale);
    player:getStats():setFatigue(Respawn[playerNum].Stats.Fatigue);
    player:getStats():setFitness(Respawn[playerNum].Stats.Fitness);
    player:getStats():setStress(Respawn[playerNum].Stats.Stress);
    player:getStats():setStressFromCigarettes(Respawn[playerNum].Stats.StressFromCigarettes);
    player:getStats():setFear(Respawn[playerNum].Stats.Fear);
    player:getStats():setPanic(Respawn[playerNum].Stats.Panic);
    player:getStats():setSanity(Respawn[playerNum].Stats.Sanity);
    player:getStats():setDrunkenness(Respawn[playerNum].Stats.Drunkenness);
end

function loadPlayerModData(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();

    for key, value in pairs(Respawn[playerNum].ModData) do
        player:getModData()[key] = value;
    end
end

-- Other

function clearInventory(player)
    local isUnlimitedCarry = player:isUnlimitedCarry();
    player:setUnlimitedCarry(true);

    -- Need to unequip default equped items
    local WornItems = {};

    -- Remove item while looping will cause an error
    for i = 0, player:getWornItems():size()-1 do
        WornItems[i] = player:getWornItems():get(i):getItem();
    end

    -- Unequip worn items
    for i, WornItem in pairs(WornItems or {}) do
        player:removeWornItem(WornItem);
    end

    player:getWornItems():clear(); -- Worn items, like clothes and belt
    player:getAttachedItems():clear(); -- Attched items, like attached to belt
    player:setPrimaryHandItem(nil);
    player:setSecondaryHandItem(nil);

    local playerInventory = player:getInventory();
    playerInventory:getItems():clear();
    playerInventory:removeAllItems();
    player:setInventory(playerInventory);
    player:setUnlimitedCarry(isUnlimitedCarry);
    --player:update(); -- I have no clue if this does anything

    if (isClient()) then
        triggerEvent("OnClothingUpdated", player);
    end
end

function clearBandages(player)
    local items = player:getWornItems();
    local parts = player:getBodyDamage():getBodyParts();

    for i = items:size()-1, 0, -1 do
        if (items:get(i):getLocation() == "Bandage") then
            player:getInventory():Remove(items:get(i):getItem());
            items:remove(items:get(i):getItem());
        end
    end

    for i = 0, parts:size()-1 do
        parts:get(i):setBandaged(false, 0);
    end

    player:resetModelNextFrame();
end

function clearWounds(player)
    local parts = player:getBodyDamage():getBodyParts();

    for i = 0, parts:size()-1 do
        parts:get(i):SetBitten(true);
        parts:get(i):setScratched(true, true);
        parts:get(i):setCut(true, true);
    end

    player:getBodyDamage():setBodyPartsLastState();

    for i = 0, parts:size()-1 do
        parts:get(i):SetBitten(false);
        parts:get(i):setScratched(false, true);
        parts:get(i):setScratchTime(0);
        parts:get(i):setCut(false, true);
        parts:get(i):setCutTime(0);
        parts:get(i):setBiteTime(0);
        parts:get(i):SetBitten(false);
        parts:get(i):SetInfected(false);
        parts:get(i):setInfectedWound(false);
        parts:get(i):SetFakeInfected(false);
    end
end

function setPlayerRespawn(player)
    local pModData = player:getModData();
    pModData.RespawnX = player:getX();
    pModData.RespawnY = player:getY();
    pModData.RespawnZ = player:getZ();
end

function removePlayerRespawn(player)
    local pModData = player:getModData();
    pModData.RespawnX = nil;
    pModData.RespawnY = nil;
    pModData.RespawnZ = nil;
end

function getPlayerRespawn(player)
    local pModData = player:getModData();
    return { x = pModData.RespawnX, y = pModData.RespawnY, z = pModData.RespawnZ };
end

function setRespawnRegion(player, region)
    local spawn = region.points[player:getDescriptor():getProfession()];
    if (not spawn) then spawn = region.points["unemployed"] end

    if (spawn) then
        local randSpawnPoint = spawn[(ZombRand(#spawn) + 1)];
        getWorld():setLuaSpawnCellX(randSpawnPoint.worldX);
        getWorld():setLuaSpawnCellY(randSpawnPoint.worldY);
        getWorld():setLuaPosX(randSpawnPoint.posX);
        getWorld():setLuaPosY(randSpawnPoint.posY);
        getWorld():setLuaPosZ(randSpawnPoint.posZ or 0);

        player:setX(randSpawnPoint.posX);
        player:setY(randSpawnPoint.posY);
        player:setZ(randSpawnPoint.posZ or 0);
    end
end

function setAutoRespawn(player, bAutoRespawn)
    local pModData = player:getModData();
    pModData.AutoRespawn = bAutoRespawn;
end

function isAutoRespawn(player)
    local pModData = player:getModData();
    local bAutoRespawn = false;
    if (pModData.AutoRespawn ~= nil) then bAutoRespawn = pModData.AutoRespawn end
    return bAutoRespawn;
end

function setHealth(player, health)
    local parts = player:getBodyDamage():getBodyParts();
    local health = 80+(20*health/100);

    for i = 0, parts:size()-1 do
        parts:get(i):SetHealth(health);
    end
end

function respawnPlayer(player, playerNum)
    playerNum = playerNum or player:getPlayerNum();
    loadPlayer(player, playerNum);
    setHealth(player, SandboxVars.Respawn.HealthOnRespawn, playerNum);
    setPlayerRespawn(player);
end

function getSafehouseSpawnRegion(player, playerNum)
    if (not SandboxVars.Respawn.AllowSafehouseSpawnRegion) then return nil end
    if (not getServerOptions():getBoolean("SafehouseAllowRespawn")) then return nil end
    playerNum = playerNum or player:getPlayerNum();
    local username = getClientUsername()

    if (MainScreen.instance.inGame and (playerNum > 0)) then
        username = CoopUserName.instance:getUserName()
    end

    for i = 0, SafeHouse.getSafehouseList():size()-1 do
        local safe = SafeHouse.getSafehouseList():get(i);

        if (safe:isRespawnInSafehouse(username) and (safe:getPlayers():contains(username) or (safe:getOwner() == username))) then
            x = safe:getX() + (safe:getH() / 2);
            y = safe:getY() + (safe:getW() / 2);
            return { x = x, y = y, z = 0 };
        end
    end

    return nil;
end

function getFixedSpawnRegion()
    if (not SandboxVars.Respawn.AllowFixedSpawnRegion) then return nil end
    local spawnPoint = getServerOptions():getOption("SpawnPoint")
    if (not spawnPoint or #spawnPoint:split(",") ~= 3) then return nil end

    local x = tonumber(spawnPoint:split(",")[1])
    local y = tonumber(spawnPoint:split(",")[2])
    local z = tonumber(spawnPoint:split(",")[3])

    if (not x or not y or not z) then return nil end
    return { x = x, y = y, z = z };
end