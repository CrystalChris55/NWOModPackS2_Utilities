-- get rid of boredom

local function OnPlayerUpdate(player)
    local bodyDamage = player:getBodyDamage()
    if bodyDamage:getBoredomLevel() > 0 then
        bodyDamage:setBoredomLevel(0)
    end
end

Events.OnPlayerUpdate.Add(OnPlayerUpdate)