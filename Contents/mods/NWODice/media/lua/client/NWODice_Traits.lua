local function updateBleeding(player)
    if not player or player:isDead() then return end
    if not player:HasTrait("NWODiceFastCoagulation") then return end

    ---@type BodyDamage
    local bodyDamage = player:getBodyDamage()
    local bodyParts = bodyDamage:getBodyParts()

    for i = 0, bodyParts:size() - 1 do
        local part = bodyParts:get(i)
        local bleedingTime = part:getBleedingTime()
        if bleedingTime > 0 then
            part:setBleedingTime(bleedingTime - SandboxVars.NWODice.FastCoagulationBleedingReduction)
        end
    end
end

local function CheckFastCoagulation(_, character)
    if not character or character:isDead() then return end
    if not character:HasTrait("NWODiceFastCoagulation") then return end

    Events.OnPlayerUpdate.Add(updateBleeding)
end

local function IncreaseMaxWeightBase(_, character)
    if not character or character:isDead() then return end
    if not character:HasTrait("NWODiceHeavyLifter") then return end

    local percentIncrease = SandboxVars.NWODice.HeavyLifterWeightIncrease or 0
    if percentIncrease <= 0 then return end

    local maxWeightBase = character:getMaxWeightBase()
    local multiplier = 1 + (percentIncrease / 100)
    local newWeight = math.floor(maxWeightBase * multiplier)

    character:setMaxWeightBase(newWeight)
end


Events.OnCreatePlayer.Add(CheckFastCoagulation)
Events.OnCreatePlayer.Add(IncreaseMaxWeightBase)
