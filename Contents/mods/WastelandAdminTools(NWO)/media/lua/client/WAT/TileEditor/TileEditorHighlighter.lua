-- TileEditorHighlighter.lua
-- Lightweight highlighter specifically for tile editor to avoid ISChat conflicts

TileEditorHighlighter = {}

function TileEditorHighlighter:new()
    local o = {}
    setmetatable(o, self)
    self.__index = self
    o.highlightedSquares = {}
    o.color = {r = 0.2, g = 0.8, b = 0.2, a = 0.5}
    return o
end

function TileEditorHighlighter:setColor(r, g, b, a)
    self.color = {r = r, g = g, b = b, a = a or 0.5}
end

function TileEditorHighlighter:highlightSquares(tiles)
    self:clear()
    
    for _, tile in ipairs(tiles) do
        local sq = getCell():getGridSquare(tile.x, tile.y, tile.z)
        if sq then
            local objs = sq:getObjects()
            for i = 0, objs:size() - 1 do
                local obj = objs:get(i)
                if obj:isFloor() then
                    obj:setHighlighted(true, false)
                    obj:setHighlightColor(self.color.r, self.color.g, self.color.b, self.color.a)
                    table.insert(self.highlightedSquares, {square = sq, object = obj})
                end
            end
        end
    end
end

function TileEditorHighlighter:clear()
    for _, data in ipairs(self.highlightedSquares) do
        if data.object then
            pcall(function()
                data.object:setHighlighted(false, false)
            end)
        end
    end
    self.highlightedSquares = {}
end

return TileEditorHighlighter