require "TimedActions/ISBaseTimedAction"

ISNWOSunblisterCataplasm = ISBaseTimedAction:derive("ISNWOSunblisterCataplasm")

function ISNWOSunblisterCataplasm:isValid()
    if ISHealthPanel.DidPatientMove(self.character, self.otherPlayer, self.bandagedPlayerX, self.bandagedPlayerY) then
        return false
    end
    return self.character:getInventory():contains(self.item)
end

function ISNWOSunblisterCataplasm:waitToStart()
    if self.character == self.otherPlayer then return false end
    self.character:faceThisObject(self.otherPlayer)
    return self.character:shouldBeTurning()
end

function ISNWOSunblisterCataplasm:update()
    if self.character ~= self.otherPlayer then
        self.character:faceThisObject(self.otherPlayer)
    end
    self.item:setJobDelta(self:getJobDelta())
    ISHealthPanel.setBodyPartActionForPlayer(self.otherPlayer, self.bodyPart, self, getText("IGUI_JobType_ApplyCataplasm"), { nwo_poultice = "sunblister" })
end

function ISNWOSunblisterCataplasm:start()
    self.item:setJobType(getText("IGUI_JobType_ApplyCataplasm"))
    self.item:setJobDelta(0.0)
    if self.character == self.otherPlayer then
        self:setActionAnim(CharacterActionAnims.Bandage)
        self:setAnimVariable("BandageType", ISHealthPanel.getBandageType(self.bodyPart))
        self.character:reportEvent("EventBandage")
    else
        self:setActionAnim("Loot")
        self.character:SetVariable("LootPosition", "Mid")
        self.character:reportEvent("EventLootItem")
    end
    self:setOverrideHandModels(nil, nil)
end

function ISNWOSunblisterCataplasm:stop()
    ISHealthPanel.setBodyPartActionForPlayer(self.otherPlayer, self.bodyPart, nil, nil, nil)
    ISBaseTimedAction.stop(self)
    self.item:setJobDelta(0.0)
end

function ISNWOSunblisterCataplasm:perform()
    ISBaseTimedAction.perform(self)
    self.item:setJobDelta(0.0)

    if self.character:HasTrait("Hemophobic") and self.bodyPart:getBleedingTime() > 0 then
        self.character:getStats():setPanic(self.character:getStats():getPanic() + 50)
    end

    local power = ZombRandFloat((self.doctorLevel + 1) * 0.5, (self.doctorLevel + 1) * 1.0) + 10
    self.bodyPart:setPlantainFactor(power)
    self.character:getInventory():Remove(self.item)

    if isClient() then
        sendCataplasm(self.otherPlayer:getOnlineID(), self.bodyPart:getIndex(), power, 0, 0)
    end

    local md = self.otherPlayer:getModData()
    md.NWO_Poultice = md.NWO_Poultice or {}
    md.NWO_Poultice[self.bodyPart:getIndex()] = "sunblister"

    ISHealthPanel.setBodyPartActionForPlayer(self.otherPlayer, self.bodyPart, nil, nil, nil)
end

function ISNWOSunblisterCataplasm:new(doctor, otherPlayer, item, bodyPart)
    local o = {}
    setmetatable(o, self); self.__index = self
    o.character = doctor
    o.otherPlayer = otherPlayer
    o.doctorLevel = doctor:getPerkLevel(Perks.Doctor)
    o.item = item
    o.bodyPart = bodyPart
    o.stopOnWalk = true
    o.stopOnRun = true
    o.bandagedPlayerX = otherPlayer:getX()
    o.bandagedPlayerY = otherPlayer:getY()
    o.maxTime = 120 - (o.doctorLevel * 4)
    if doctor:isTimedActionInstant() then o.maxTime = 1 end
    if doctor:getAccessLevel() ~= "None" then o.doctorLevel = 10 end
    return o
end
