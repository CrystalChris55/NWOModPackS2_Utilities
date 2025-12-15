local RequiredLevel = {
  AgavePlant         = 2,
  AloaPlant          = 0,
  AshCapPlant        = 8,
  BarrelCactusPlant  = 6,
  Cinderberry        = 8,
  Corn               = 6,
  CoyoteTobaccoPlant = 2,
  DesertPoppiesPlant = 6,
  GritrootPlant      = 8,
  HorsenettlePlant   = 0,
  JalapenoPlant      = 2,
  Melon              = 8,
  MesquitoPodsPlant  = 8,
  PepperPlant        = 4,
  PintoBeansPlant    = 2,
  PinyonPlant        = 8,
  BananaYucca        = 4,
  PeyotaCactus       = 6,
  PricklyPearPlant   = 2,
  Pumpkin            = 8,
  SiltberryPlant     = 6,
  SugarBeetPlant     = 4,
  SunblisterPlant    = 2,
  SunflowerPlant     = 2,
  ThornstalkPlant    = 2,
}

local function patchOnce()
  if not ISFarmingMenu or type(ISFarmingMenu.canPlow) ~= "function" then return end
  if ISFarmingMenu.__NWO_LevelPatched then return end

  local orig_canPlow = ISFarmingMenu.canPlow

  ISFarmingMenu.canPlow = function(seedAvailable, typeOfSeed, option)
    orig_canPlow(seedAvailable, typeOfSeed, option)

    local req = RequiredLevel[typeOfSeed]
    if not req then return end

    local player = getSpecificPlayer(0) or getPlayer()
    local cur = CFarmingSystem.instance and CFarmingSystem.instance:getXp(player) or 0
    local meets = cur >= req

    local tip = option.toolTip or ISToolTip:new()
    if not option.toolTip then
      tip:initialise()
      tip:setVisible(false)
      option.toolTip = tip
    end

    local rgb = meets and "" or "<RGB:1,0,0>"
    local desc = tip.description and tostring(tip.description) or ""
    local line = rgb .. getText("Farming_Tooltip_RequiredLevel") .. cur .. "/" .. req
    tip.description = (#desc > 0) and (desc .. " <LINE> " .. line) or line

    if not meets then
      option.onSelect = nil
      option.notAvailable = true
    end
  end

  ISFarmingMenu.__NWO_LevelPatched = true
end

Events.OnGameBoot.Add(patchOnce)
Events.OnGameStart.Add(patchOnce)
