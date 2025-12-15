-- Relabel "Trade with ..." to use forename instead of username
local function relabelTradeWith(playerNum, context, worldobjects)

    -- Walk the options after vanilla filled them
    for _, opt in ipairs(context.options) do
        -- Vanilla trade option calls ISTradingUI.onTrade with param1 = otherPlayer
        if opt.onSelect == ISTradingUI.onTrade and opt.param1 and instanceof(opt.param1, "IsoPlayer") then
            local other = opt.param1
            local name = other:getForename()
            if not name or name == "" then
                -- Fallback if forename is missing
                name = "??"
            end
            opt.name = getText("ContextMenu_Trade", name)
        end
    end

    -- Recalculate width since we changed labels
    context:setWidth(context:calcWidth())
end

Events.OnFillWorldObjectContextMenu.Add(relabelTradeWith)
