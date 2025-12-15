local function clamp(v, lo, hi) if v < lo then return lo elseif v > hi then return hi else return v end end

function OnEat_PeyotaOneShot(food, character, _percent)
    local stats = character:getStats()
    local body  = character:getBodyDamage()
    local md    = character:getModData()
    local now   = getGameTime():getWorldAgeHours()
    local cooldownHours = 6

    md.NWO_Peyota = md.NWO_Peyota or { dose = 0, last = -1 }
    if md.NWO_Peyota.last < 0 or (now - md.NWO_Peyota.last) > cooldownHours then
        md.NWO_Peyota.dose = 0
    end
    md.NWO_Peyota.dose = md.NWO_Peyota.dose + 1
    md.NWO_Peyota.last = now

    stats:setDrunkenness(100)
    stats:setPanic(0)
    stats:setStress(0) 
    stats:setFatigue(0)
    body:setUnhappynessLevel( clamp(body:getUnhappynessLevel() - 80, 0, 100) )

    -- Second dose within cooldown: nausea = 50
    if md.NWO_Peyota.dose >= 2 then
        body:setFoodSicknessLevel( math.max( body:getFoodSicknessLevel(), 50 ) )
    end
end
