require "TimedActions/ISBaseTimedAction"

ISNWOGritrootCataplasm = ISBaseTimedAction:derive("ISNWOGritrootCataplasm")

function ISNWOGritrootCataplasm:isValid()
    if ISHealthPanel.DidPatientMove(self.character, self.otherPlayer, self.patientX, self.patientY) then
        return false
    end
    local bp = self.bodyPart
    local injured = (bp:HasInjury() or bp:stitched() or bp:getSplintFactor() > 0) and not bp:bandaged()
    local free = bp:getPlantainFactor() == 0 and bp:getComfreyFactor() == 0 and bp:getGarlicFactor() == 0
    return injured and free and self.character:getInventory():contains(self.item)
end

function ISNWOGritrootCataplasm:waitToStart()
    if self.character == self.otherPlayer then return false end
    self.character:faceThisObject(self.otherPlayer)
    return self.character:shouldBeTurning()
end

function ISNWOGritrootCataplasm:update()
    if self.character ~= self.otherPlayer then
        self.character:faceThisObject(self.otherPlayer)
    end
    self.item:setJobDelta(self:getJobDelta())
    ISHealthPanel.setBodyPartActionForPlayer(
        self.otherPlayer, self.bodyPart, self,
        getText("IGUI_JobType_ApplyCataplasm"),
        { nwo_poultice = "gritroot" }
    )
end

function ISNWOGritrootCataplasm:start()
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

function ISNWOGritrootCataplasm:stop()
    ISHealthPanel.setBodyPartActionForPlayer(self.otherPlayer, self.bodyPart, nil, nil, nil)
    ISBaseTimedAction.stop(self)
    self.item:setJobDelta(0.0)
end

function ISNWOGritrootCataplasm:perform()
    ISBaseTimedAction.perform(self)
    self.item:setJobDelta(0.0)

    if self.character:HasTrait("Hemophobic") and self.bodyPart:getBleedingTime() > 0 then
        self.character:getStats():setPanic(self.character:getStats():getPanic() + 50)
    end

    local base = ZombRandFloat((self.doctorLevel + 1) * 0.6, (self.doctorLevel + 1) * 1.2) + 12
    self.bodyPart:setGarlicFactor(base)

    if self.bodyPart:isInfectedWound() then
        self.bodyPart:setWoundInfectionLevel(math.max(0, self.bodyPart:getWoundInfectionLevel() - 2))
    end

    self.character:getInventory():Remove(self.item)

    if isClient() then
        sendCataplasm(self.otherPlayer:getOnlineID(), self.bodyPart:getIndex(), 0, 0, base)
    end

    local md = self.otherPlayer:getModData()
    md.NWO_Poultice = md.NWO_Poultice or {}
    md.NWO_Poultice[self.bodyPart:getIndex()] = "gritroot"

    ISHealthPanel.setBodyPartActionForPlayer(self.otherPlayer, self.bodyPart, nil, nil, nil)
end

function ISNWOGritrootCataplasm:new(doctor, otherPlayer, item, bodyPart)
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
