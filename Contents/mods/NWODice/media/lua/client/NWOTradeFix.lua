-- Relabel "Trade with ..." to use forename instead of display/username
local function relabelTradeWith(player, context, worldobjects, test)
    for _, opt in ipairs(context.options) do
        -- Vanilla: context:addOption(..., ISWorldObjectContextMenu.onTrade, playerObj, clickedPlayer)
        if opt.onSelect == ISWorldObjectContextMenu.onTrade
                and opt.param2 and instanceof(opt.param2, "IsoPlayer") then
            local other = opt.param2
            local desc = other.getDescriptor and other:getDescriptor() or nil
            local name = (desc and desc:getForename())
                      or (other.getForename and other:getForename())
                      or "??"
            if not name or name == "" then name = "??" end

            -- rename the entry
            opt.name = getText("ContextMenu_Trade", name)

            -- if vanilla added the "get closer" tooltip, keep it consistent too
            if opt.toolTip and opt.toolTip.description then
                opt.toolTip.description = getText("ContextMenu_GetCloserToTrade", name)
            end
        end
    end

    -- recalc width after relabel
    local w = context.calcWidth and context:calcWidth() or nil
    if w then
        if context.setWidth then context:setWidth(w) else context.width = w end
    end
end

Events.OnFillWorldObjectContextMenu.Add(relabelTradeWith)
