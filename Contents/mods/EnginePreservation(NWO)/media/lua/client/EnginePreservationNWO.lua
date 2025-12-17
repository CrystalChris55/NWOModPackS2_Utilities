NWO_EngineKeeper = NWO_EngineKeeper or {}
NWO_EngineKeeper.ISVehicleMechanics_doMenuTooltip = ISVehicleMechanics.doMenuTooltip

function ISVehicleMechanics:doMenuTooltip(part, option, lua, name)
    NWO_EngineKeeper.ISVehicleMechanics_doMenuTooltip(self, part, option, lua, name)
    
    local playerObj = getSpecificPlayer(self.playerNum)
    local accessLevel = playerObj:getAccessLevel()
    local specificRights = isAdmin() or accessLevel and accessLevel ~= "None"
    local threshold = SandboxVars.NWO_EngineKeeper.EnginePartThreshold or 20
    
    if not specificRights and lua == "takeengineparts" and part:getCondition() >= threshold then
        if option.toolTip and option.toolTip.description then
            option.toolTip.description = option.toolTip.description .. " <RED> " .. 
                getText("Engine Above Condition Threshold -- Cannot Dismantle") .. " " .. threshold .. "%"
        end
        option.notAvailable = true
    end
end