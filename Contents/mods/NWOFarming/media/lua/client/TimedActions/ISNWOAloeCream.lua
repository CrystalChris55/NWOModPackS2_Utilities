require "TimedActions/ISBaseTimedAction"

ISNWOAloeCream = ISBaseTimedAction:derive("ISNWOAloeCream")

function ISNWOAloeCream:isValid()
    if ISHealthPanel.DidPatientMove(self.character, self.otherPlayer, self.patientX, self.patientY) then
        return false
    end
    return self.character:getInventory():contains(self.item) and self.bodyPart:getBurnTime() > 0
end

function ISNWOAloeCream:waitToStart()
    if self.character == self.otherPlayer then return false end
    self.character:faceThisObject(self.otherPlayer)
    return self.character:shouldBeTurning()
end

function ISNWOAloeCream:update()
    if self.character ~= self.otherPlayer then
        self.character:faceThisObject(self.otherPlayer)
    end
    self.item:setJobDelta(self:getJobDelta())
    ISHealthPanel.setBodyPartActionForPlayer(self.otherPlayer, self.bodyPart, self, getText("IGUI_JobType_ApplyAloeCream"), { nwo_poultice = "aloeburn" })
end

function ISNWOAloeCream:start()
    self.item:setJobType(getText("IGUI_JobType_ApplyAloeCream"))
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

function ISNWOAloeCream:stop()
    ISHealthPanel.setBodyPartActionForPlayer(self.otherPlayer, self.bodyPart, nil, nil, nil)
    ISBaseTimedAction.stop(self)
    self.item:setJobDelta(0.0)
end

function ISNWOAloeCream:perform()
    ISBaseTimedAction.perform(self)
    self.item:setJobDelta(0.0)

    local burn = self.bodyPart:getBurnTime()
    local base = ZombRandFloat((self.doctorLevel + 1) * 0.6, (self.doctorLevel + 1) * 1.2) + 12
    local newBurn = math.max(0, burn - base)

    self.bodyPart:setBurnTime(newBurn)
    self.bodyPart:setNeedBurnWash(false)
    local pain = self.bodyPart:getAdditionalPain()
    if pain > 0 then self.bodyPart:setAdditionalPain(math.max(0, pain - 5)) end

    self.character:getInventory():Remove(self.item)

    local md = self.otherPlayer:getModData()
    md.NWO_Poultice = md.NWO_Poultice or {}
    md.NWO_Poultice[self.bodyPart:getIndex()] = "aloeburn"

    ISHealthPanel.setBodyPartActionForPlayer(self.otherPlayer, self.bodyPart, nil, nil, nil)
end

function ISNWOAloeCream:new(doctor, otherPlayer, item, bodyPart)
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
