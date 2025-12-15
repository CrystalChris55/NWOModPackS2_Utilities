local okPD, PD = pcall(require, "Items/ProceduralDistributions")
local okSD, SD = pcall(require, "Items/SuburbsDistributions")

local VANILLA_SEED_ITEMS = {
  "Base.BroccoliSeed","Base.CabbageSeed","Base.CarrotSeed","Base.PotatoSeed",
  "Base.RadishSeed","Base.StrawberrySeed","Base.Strewberriesseed","Base.TomatoSeed"
}

local function zap(list, fullType)
    if type(list) ~= "table" then return end
    for i = #list, 1, -1 do
        if list[i] == fullType then
            table.remove(list, i)
            if list[i] and type(list[i])=="number" then table.remove(list, i) end
        end
    end
end

Events.OnInitWorld.Add(function()
    if okPD and type(PD) == "table" and type(PD.list) == "table" then
        for _, dist in pairs(PD.list) do
            local items = dist and dist.items
            if type(items) == "table" then
                for _, ft in ipairs(VANILLA_SEED_ITEMS) do zap(items, ft) end
            end
        end
    end
    if okSD and type(SD) == "table" then
        for _, room in pairs(SD) do
            if type(room) == "table" then
                for _, container in pairs(room) do
                    local items = container and container.items
                    if type(items) == "table" then
                        for _, ft in ipairs(VANILLA_SEED_ITEMS) do zap(items, ft) end
                    end
                end
            end
        end
    end
end)
