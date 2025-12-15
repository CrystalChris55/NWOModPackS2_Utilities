require "TimedActions/ISBaseTimedAction"

ISNWOBarrelCactusCataplasm = ISBaseTimedAction:derive("ISNWOBarrelCactusCataplasm")

function ISNWOBarrelCactusCataplasm:isValid()
    if ISHealthPanel.DidPatientMove(self.character, self.otherPlayer, self.patientX, self.patientY) then
        return false
    end
    local bp = self.bodyPart
    local injured = (bp:HasInjury() or bp:stitched() or bp:getSplintFactor() > 0) and not bp:bandaged()
    local free = bp:getPlantainFactor() == 0 and bp:getComfreyFactor() == 0 and bp:getGarlicFactor() == 0
    return injured and free and self.character:getInventory():contains(self.item)
end

function ISNWOBarrelCactusCataplasm:waitToStart()
    if self.character == self.otherPlayer then return false end
    self.character:faceThisObject(self.otherPlayer)
    return self.character:shouldBeTurning()
end

function ISNWOBarrelCactusCataplasm:update()
    if self.character ~= self.otherPlayer then
        self.character:faceThisObject(self.otherPlayer)
    end
    self.item:setJobDelta(self:getJobDelta())
    ISHealthPanel.setBodyPartActionForPlayer(
        self.otherPlayer, self.bodyPart, self,
        getText("IGUI_JobType_ApplyCataplasm"),
        { nwo_poultice = "barrel" }
    )
end

function ISNWOBarrelCactusCataplasm:start()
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

function ISNWOBarrelCactusCataplasm:stop()
    ISHealthPanel.setBodyPartActionForPlayer(self.otherPlayer, self.bodyPart, nil, nil, nil)
    ISBaseTimedAction.stop(self)
    self.item:setJobDelta(0.0)
end

function ISNWOBarrelCactusCataplasm:perform()
    ISBaseTimedAction.perform(self)
    self.item:setJobDelta(0.0)

    if self.character:HasTrait("Hemophobic") and self.bodyPart:getBleedingTime() > 0 then
        self.character:getStats():setPanic(self.character:getStats():getPanic() + 50)
    end

    local power = ZombRandFloat((self.doctorLevel + 1) * 0.5, (self.doctorLevel + 1) * 1.0) + 10
    self.bodyPart:setComfreyFactor(power)

    self.character:getInventory():Remove(self.item)

    if isClient() then
        sendCataplasm(self.otherPlayer:getOnlineID(), self.bodyPart:getIndex(), 0, power, 0)
    end

    local md = self.otherPlayer:getModData()
    md.NWO_Poultice = md.NWO_Poultice or {}
    md.NWO_Poultice[self.bodyPart:getIndex()] = "barrel"

    ISHealthPanel.setBodyPartActionForPlayer(self.otherPlayer, self.bodyPart, nil, nil, nil)
end

function ISNWOBarrelCactusCataplasm:new(doctor, otherPlayer, item, bodyPart)
    local o = {}
    setmetatable(o, self); self.__index = self
    o.character = doctor
    o.otherPlayer = otherPlayer
    o.doctorLevel = doctor:getPerkLevel(Perks.Doctor)
    o.item = item
    o.bodyPart = bodyPart
    o.stopOnWalk = true
    o.stopOnRun = true
    o.patientX = otherPlayer:getX()
    o.patientY = otherPlayer:getY()
    o.maxTime = 120 - (o.doctorLevel * 4)
    if doctor:isTimedActionInstant() then o.maxTime = 1 end
    if doctor:getAccessLevel() ~= "None" then o.doctorLevel = 10 end
    return o
end
