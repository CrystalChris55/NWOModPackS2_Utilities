local CoopMapSpawnSelect_clickNext = CoopMapSpawnSelect.clickNext;
local ISPostDeathUI_render = ISPostDeathUI.render;
local ISPostDeathUI_onRespawn = ISPostDeathUI.onRespawn;
local ISPostDeathUI_prerender = ISPostDeathUI.prerender;

local function getRespawnRegions(player)
    local regions = {}

    local coords = getFixedSpawnRegion();
    if (SandboxVars.Respawn.AllowFixedSpawnRegion and coords and (coords.x ~= nil) and (coords.y ~= nil) and (coords.z ~= nil)) then
        table.insert(regions, {
            name = "Fixed Spawn", dir = "", worldimage = nil, respawn = true,
            region = { points = { unemployed = { { posX = coords.x, posY = coords.y, posZ = coords.z, worldX = 0, worldY = 0 }}}},
            desc = "X: "..math.floor(coords.x)..", Y: "..math.floor(coords.y)..", Z: "..math.floor(coords.z)
        });
    end

    local coords = getSafehouseSpawnRegion(player);
    if (SandboxVars.Respawn.AllowSafehouseSpawnRegion and coords and (coords.x ~= nil) and (coords.y ~= nil) and (coords.z ~= nil)) then
        table.insert(regions, {
            name = "Safehouse", dir = "", worldimage = nil, respawn = true,
            region = { points = { unemployed = { { posX = coords.x, posY = coords.y, posZ = coords.z, worldX = 0, worldY = 0 }}}},
            desc = "X: "..math.floor(coords.x)..", Y: "..math.floor(coords.y)..", Z: "..math.floor(coords.z)
        });
    end

    local coords = getPlayerRespawn(player);
    if (SandboxVars.Respawn.AllowSpawnpointRegion and coords and (coords.x ~= nil) and (coords.y ~= nil) and (coords.z ~= nil)) then
        table.insert(regions, {
            name = "Respawn", dir = "", worldimage = nil, respawn = true,
            region = { points = { unemployed = { { posX = coords.x, posY = coords.y, posZ = coords.z, worldX = 0, worldY = 0 }}}},
            desc = "X: "..math.floor(coords.x)..", Y: "..math.floor(coords.y)..", Z: "..math.floor(coords.z)
        });
    end

    return regions;
end

function ISPostDeathUI:createChildren(...)
    local button = {};
    local buttonWid = 250;
    local buttonHgt = 40;
    local buttonGapY = 12;
    local buttonX = 0;
    local buttonY = 0;
    local totalHgt = (buttonHgt * 5) + (buttonGapY * 4);
    local warningWidth = getTextManager():MeasureStringX(UIFont.Small, getText("IGUI_Respawn_DeathUI_Warning")) + 20;
    if (warningWidth < buttonWid) then warningWidth = buttonWid; end 

    self:setWidth(buttonWid);
    self:setHeight(totalHgt);
    self:setX(self.screenX + (self.screenWidth - buttonWid) / 2);
    self:setY(self.screenY + (self.screenHeight - 40 - totalHgt));

    button = ISButton:new(buttonX - ((warningWidth - buttonWid)/2), buttonY - (buttonHgt + buttonGapY), warningWidth, buttonHgt, getText("IGUI_Respawn_DeathUI_Warning"));
    self:configButton(button);
    button.borderColor = { r = 1, g = 0, b = 0, a = 1 };
    self:addChild(button);
    self.buttonWarning = button;

    local button = ISButton:new(buttonX, buttonY, buttonWid, buttonHgt, getText("IGUI_Respawn_DeathUI_Respawn"), self, self.onTrueRespawn);
    self:configButton(button);
    self:addChild(button);
    self.buttonTrueRespawn = button;
    buttonY = buttonY + buttonHgt + buttonGapY;

    local button = ISButton:new(buttonX, buttonY, buttonWid, buttonHgt, getText("IGUI_PostDeath_Respawn"), self, self.onRespawn);
    self:configButton(button);
    self:addChild(button);
    self.buttonRespawn = button;
    buttonY = buttonY + buttonHgt + buttonGapY;

    button = ISButton:new(buttonX, buttonY, buttonWid, buttonHgt, getText("IGUI_PostDeath_Exit"), self, self.onExit);
    self:configButton(button);
    self:addChild(button);
    self.buttonExit = button;
    buttonY = buttonY + buttonHgt + buttonGapY;

    button = ISButton:new(buttonX, buttonY, buttonWid, buttonHgt, getText("IGUI_PostDeath_Quit"), self, self.onQuitToDesktop);
    self:configButton(button);
    self:addChild(button);
    self.buttonQuit = button;
end

function ISPostDeathUI:prerender(...)
    ISPostDeathUI_prerender(self, ...);

    local allowRespawn = getCore():getGameMode() ~= "Tutorial";
    if isClient() and getServerOptions():getBoolean("DropOffWhiteListAfterDeath") then allowRespawn = false; end

    self.buttonTrueRespawn:setVisible(self.waitOver and allowRespawn);
    self.buttonWarning:setVisible(self.waitOver and allowRespawn);
end

function ISPostDeathUI:render(...)
    local seconds = (self.timeOfDeath + SandboxVars.Respawn.RespawnCooldown + 4) - getTimestamp();
    self.buttonTrueRespawn:setTitle(getText("IGUI_Respawn_DeathUI_Respawn") .. ((seconds > 0) and (" "..seconds.."") or ""));
    self.buttonTrueRespawn:setEnable(seconds <= 0);
    ISPostDeathUI_render(self, ...);

    -- Save player for later
    self.player = getSpecificPlayer(self.playerIndex);

    -- If auto respawn then press respawn button
    if ((seconds <= 0) and isAutoRespawn(self.player) and (not self.buttonTrueRespawn.AutoRespawn)) then
        local activate = self.buttonTrueRespawn.sounds["activate"];
        self.buttonTrueRespawn.sounds["activate"] = nil;
        self.buttonTrueRespawn:forceClick();
        self.buttonTrueRespawn.sounds["activate"] = activate;
    end
end

-- This is a button "NEW CHARACTER" on death screen
function ISPostDeathUI:onRespawn(...)
    self.buttonTrueRespawn.AutoRespawn = true;
    ISPostDeathUI_onRespawn(self, ...);
end

-- When "RESPAWN" button is clicked on death screen
function ISPostDeathUI:onTrueRespawn(...)
    self.buttonTrueRespawn.AutoRespawn = true;
    ISPostDeathUI_onRespawn(self, ...);

    -- Rename "NEXT" button to "RESPAWN"
    local CCC = CoopCharacterCreation.instance;
    if (not CCC) then return end;
    CCC.mapSpawnSelect.nextButton:setTitle(getText("IGUI_Respawn_CCC_Respawn"));

    -- Get player regions and remove other regions if AllowOtherRegions disabled in settings
    local regions = getRespawnRegions(self.player);
    if ((#regions > 0) and (not SandboxVars.Respawn.AllowOtherRegions)) then CCC.mapSpawnSelect.listbox:clear(); end

    -- Add respawn regions
    for _, item in pairs(regions) do
        CCC.mapSpawnSelect.listbox:insertItem(0, item.name, item);
    end

    -- Skip selection screen and spawn player instantly if there is 1 choice
    if ((#regions == 1) and (not SandboxVars.Respawn.AllowOtherRegions)) then
        CCC.mapSpawnSelect.listbox.selected = 1;
        CCC.mapSpawnSelect.nextButton:setSound("activate", nil);
        CCC.mapSpawnSelect.nextButton:forceClick();
    end
end

-- This will run when "NEXT" ("RESPAWN") is pressed inside spawn selection
function CoopMapSpawnSelect:clickNext(...)
    -- Check if it is custom spawn selection made by respawn
    if (not CoopCharacterCreation.instance) then return end;
    local title = self.nextButton:getTitle();

    -- If we are creating new character then remove old data
    if (title ~= getText("IGUI_Respawn_CCC_Respawn")) then
        Respawn[CoopCharacterCreation.instance.playerIndex].Respawning = false;
        return CoopMapSpawnSelect_clickNext(self, ...)
    end;

    -- Get selected item
    local selected = self.listbox.items[self.listbox.selected].item;
    local self = CoopCharacterCreation.instance;
    Respawn[self.playerIndex].Respawning = true;
    Respawn[self.playerIndex].SelectedRegion = selected;
    print("[Keep Inventory & Respawn] CoopMapSpawnSelect:clickNext -> index: ", self.playerIndex, " | Respawning: ", Respawn[self.playerIndex].Respawning, " | Region: ", Respawn[self.playerIndex].SelectedRegion.name);

    -- Hide spawn selection screen
    self:removeFromUIManager();
    CoopCharacterCreation.setVisibleAllUI(true);
    CoopCharacterCreation.instance = nil;
    local player = getSpecificPlayer(self.playerIndex);

    -- Hide death menu screen
    if (ISPostDeathUI.instance[self.playerIndex]) then
        ISPostDeathUI.instance[self.playerIndex]:removeFromUIManager();
        ISPostDeathUI.instance[self.playerIndex] = nil;
    end

    -- If did not select respawn then update respawn location
    if (not selected.respawn) then removePlayerRespawn(player); end

    --Set region for respawn
    setRespawnRegion(player, selected.region);

    -- Spawn player for mouse & keyboard
    if (not self.joypadData) then
        setPlayerMouse(nil);
    else -- Spawn player for controller
        local controller = self.joypadData.controller;
        local joypadData = JoypadState.joypads[self.playerIndex+1];
        JoypadState.players[self.playerIndex+1] = joypadData;
        joypadData.player = self.playerIndex;
        joypadData:setController(controller);
        joypadData:setActive(true);
        local username = nil;

        if (isClient() and self.playerIndex > 0) then
            username = CoopUserName.instance:getUserName();
        end

        setPlayerJoypad(self.playerIndex, self.joypadIndex, nil, username);

        self.joypadData.focus = nil;
        self.joypadData.lastfocus = nil;
        self.joypadData.prevfocus = nil;
        self.joypadData.prevprevfocus = nil;
    end

    -- getSpecificPlayer(self.playerIndex) will be nil
    -- Because this game is again shit coded and when new player is created
    -- He is not added anywhere, only removed, and getPlayer() always returns player 0
    -- Which is seperate variable inside IsoPlayer class

    -- Resume pause, otherwise it will be paused in split-screen mode, and be a black screen
    setGameSpeed(1);
    getGameTime():setMultiplier(1);

    -- This will work only in MP, this will not work for split-screen
    -- There is issue where player data is not updated for other clients
    -- Idk how to trigger sync between server and clients
    if (self.playerIndex == getPlayer():getPlayerNum()) then
        Respawn[self.playerIndex].Respawning = false;
        respawnPlayer(getPlayer(), getPlayer():getPlayerNum());
    end
end