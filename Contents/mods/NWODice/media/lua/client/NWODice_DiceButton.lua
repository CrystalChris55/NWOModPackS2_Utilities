local function OnClickDice()
    if ISNWODicePanelUI.instance then
        ISNWODicePanelUI.instance:close()
    else
        local ui = ISNWODicePanelUI:new(0, 0, getPlayer());
        ui:initialise();
        ui:addToUIManager();
    end
end

local btnWid = 100
local btnHgt = 25
local f = 0.8

local _ISCharacterInfo_createChildren = ISCharacterInfo.createChildren
function ISCharacterInfo:createChildren(...)
    _ISCharacterInfo_createChildren(self, ...)



    self.diceButton = ISButton:new(self:getRight() - btnWid * f - 20, 0, btnWid * f, btnHgt, "Dice Panel", self,
        OnClickDice)
    self.diceButton:initialise()
    self.diceButton:instantiate()
    self.diceButton.backgroundColor = { r = 0.678, g = 0.917, b = 0.678, a = 1 }
    self.diceButton.backgroundColorMouseOver = { r = 0.598, g = 0.847, b = 0.598, a = 1 }
    self.diceButton.backgroundColorPressed = { r = 0.518, g = 0.777, b = 0.518, a = 1 }
    self.diceButton.borderColor = { r = 0.758, g = 0.967, b = 0.758, a = 1 }
    self.diceButton.textColor = { r = 0.2, g = 0.4, b = 0.2, a = 1 }
    self.diceButton.tooltip = "Dice Panel"
    self:addChild(self.diceButton)
end

function adjustpos(obj)
    local btnWid = 100
    local f = 0.8

    obj.diceButton:setX(obj:getRight() - btnWid * f - 20)
    obj.diceButton:setY(5)
end

local _ISCharacterInfo_render = ISCharacterInfo.render
function ISCharacterInfo:render(...)
    adjustpos(self)

    _ISCharacterInfo_render(self, ...)
end
