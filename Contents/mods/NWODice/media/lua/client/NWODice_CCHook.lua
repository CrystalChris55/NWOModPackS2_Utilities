-- -- Save a reference to the original function.
-- local _drawXpBoostMap = CharacterCreationProfession.drawXpBoostMap

-- -- Redefine the function.
-- function CharacterCreationProfession:drawXpBoostMap(y, item, alt)
--     -- Call the original function to perform the vanilla drawing.
--     local newY = _drawXpBoostMap(self, y, item, alt)

--     -- Add the extra drawing code.
--     local hc = getCore():getGoodHighlitedColor()

--     -- Determine additional text based on the skill level.
--     local extraText = ""
--     if item.item.level == 1 then
--         extraText = "- Capped at 6"
--     elseif item.item.level == 2 then
--         extraText = "- Capped at 8"
--     elseif item.item.level >= 3 then
--         extraText = "- Capped at 10"
--     end

--     -- Calculate where to draw the extra text.
--     local textWid = getTextManager():MeasureStringX(UIFont.Small, item.text)
--     local extraX = 16 + textWid + 4 -- 16 is the original x offset and 4 is a gap.

--     -- Use the same vertical alignment as the original.
--     local dy = (self.itemheight - self.fontHgt) / 2

--     -- Draw the extra text.
--     self:drawText(extraText, extraX, y + dy, hc:getR(), hc:getG(), hc:getB(), 1, UIFont.Small)

--     -- Return the new y value from the original function.
--     return newY
-- end
