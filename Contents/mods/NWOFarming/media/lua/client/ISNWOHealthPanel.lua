local MODULE              = "NWOFarming"
local FULLTYPE_ASHCAP     = MODULE .. ".NWOAshCapPoultice"
local FULLTYPE_BARREL     = MODULE .. ".NWOBarrelCactusPoultice"
local FULLTYPE_GRITROOT   = MODULE .. ".NWOGritrootPoultice"
local FULLTYPE_MIX        = MODULE .. ".NWOMixPoultice"
local FULLTYPE_SUNBLISTER = MODULE .. ".NWOSunblisterPoultice"
local FULLTYPE_ALOE       = MODULE .. ".NWOAloaCream"

local function untreatedWound(bp)
    if not bp or bp:bandaged() then return false end
    return  bp:getBleedingTime()  > 0
        or  bp:getScratchTime()   > 0
        or  bp:getCutTime()       > 0
        or  bp:getBiteTime()      > 0
        or  bp:getDeepWoundTime() > 0
        or  bp:stitched()
        or  bp:haveGlassInjury()
        or  bp:getSplintFactor()  > 0
end

local function hasBurn(bp)
    return bp and bp:getBurnTime() > 0
end


local function collectItemsFor(player, fullType)
    local out, containers = {}, ISInventoryPaneContextMenu.getContainers(player)
    local seen, children = {}, {}
    for i = 1, containers:size() do
        local c = containers:get(i - 1); seen[c] = true; table.wipe(children)
        local items = c:getItems()
        for j = 1, items:size() do
            local it = items:get(j - 1)
            if it:IsInventoryContainer() then
                children[#children + 1] = it:getInventory()
            elseif it:getFullType() == fullType then
                out[#out + 1] = it
            end
        end
        for _, c2 in ipairs(children) do
            if not seen[c2] then
                seen[c2] = true
                local items2 = c2:getItems()
                for k = 1, items2:size() do
                    local it = items2:get(k - 1)
                    if not it:IsInventoryContainer() and it:getFullType() == fullType then
                        out[#out + 1] = it
                    end
                end
            end
        end
    end
    return out
end

local function noPoulticeActive(bp)
    return bp:getPlantainFactor() == 0 and bp:getComfreyFactor() == 0 and bp:getGarlicFactor() == 0
end

local function queueToInventory(doctor, item, panel, bodyPart, prev)
    if not item then return prev end
    local inv = doctor:getInventory()
    if item:getContainer() ~= inv then
        local act = ISInventoryTransferAction:new(doctor, item, item:getContainer(), inv)
        ISTimedActionQueue.addAfter(prev, act)
        panel.actions = panel.actions or {}; panel.actions[act] = bodyPart
        return act
    end
    return prev
end

local function enqueue(prev, action)
    if prev then
        ISTimedActionQueue.addAfter(prev, action)
    else
        ISTimedActionQueue.add(action)
    end
end


local defs = {
    {
        fullType  = FULLTYPE_ALOE,
        labelKey  = "ContextMenu_AloeCream",
        shouldShow= function(bp) return hasBurn(bp) end,
        ctor      = function(d,p,i,bp) return ISNWOAloeCream:new(d,p,i,bp) end,
    },
    {
        fullType  = FULLTYPE_ASHCAP,
        labelKey  = "ContextMenu_AshcapCataplasm",
        shouldShow= function(bp) return untreatedWound(bp) and noPoulticeActive(bp) end,
        ctor      = function(d,p,i,bp) return ISNWOAshcapCataplasm:new(d,p,i,bp) end,
    },
    {
        fullType  = FULLTYPE_BARREL,
        labelKey  = "ContextMenu_BarrelCactusCataplasm",
        shouldShow= function(bp) return untreatedWound(bp) and noPoulticeActive(bp) end,
        ctor      = function(d,p,i,bp) return ISNWOBarrelCactusCataplasm:new(d,p,i,bp) end,
    },
    {
        fullType  = FULLTYPE_GRITROOT,
        labelKey  = "ContextMenu_GritrootCataplasm",
        shouldShow= function(bp) return untreatedWound(bp) and noPoulticeActive(bp) end,
        ctor      = function(d,p,i,bp) return ISNWOGritrootCataplasm:new(d,p,i,bp) end,
    },
    {
        fullType  = FULLTYPE_MIX,
        labelKey  = "ContextMenu_TriHerbalCataplasm",
        shouldShow= function(bp) return untreatedWound(bp) and noPoulticeActive(bp) end,
        ctor      = function(d,p,i,bp) return ISNWOMixCataplasm:new(d,p,i,bp) end,
    },
    {
        fullType  = FULLTYPE_SUNBLISTER,
        labelKey  = "ContextMenu_SunblisterCataplasm",
        shouldShow= function(bp) return untreatedWound(bp) and noPoulticeActive(bp) end,
        ctor      = function(d,p,i,bp) return ISNWOSunblisterCataplasm:new(d,p,i,bp) end,
    },
}

local function addPoulticeMenu(context, panel, bp, doctor, patient, def)
    if not def.shouldShow(bp) then return end
    local items = collectItemsFor(doctor, def.fullType)
    if #items == 0 then return end

    if #items == 1 then
        context:addOption(getText(def.labelKey), nil, function()
            local prev = queueToInventory(doctor, items[1], panel, bp, nil)
            enqueue(prev, def.ctor(doctor, patient, items[1], bp))
        end)
    else
        local opt = context:addOption(getText(def.labelKey), nil)
        local sub = context:getNew(context); context:addSubMenu(opt, sub)
        for i = 1, #items do
            local it = items[i]
            sub:addOption(it:getName(), nil, function()
                local prev = queueToInventory(doctor, it, panel, bp, nil)
                enqueue(prev, def.ctor(doctor, patient, it, bp))
            end)
        end
    end
end

if not _G.NWO_HP_PATCHED then
    local vanilla = ISHealthPanel.doBodyPartContextMenu
    function ISHealthPanel:doBodyPartContextMenu(bodyPart, x, y)
        vanilla(self, bodyPart, x, y)

        if not bodyPart then return end
        local playerNum = self.otherPlayer and self.otherPlayer:getPlayerNum() or self.character:getPlayerNum()
        local context = getPlayerContextMenu(playerNum); if not context then return end
        local doctor  = self.otherPlayer or self.character
        local patient = self.character
        for _, def in ipairs(defs) do
            addPoulticeMenu(context, self, bodyPart, doctor, patient, def)
        end
    end

    _G.NWO_HP_PATCHED = true
end
