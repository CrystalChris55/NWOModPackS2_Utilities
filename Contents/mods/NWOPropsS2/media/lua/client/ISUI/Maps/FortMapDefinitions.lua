require 'Maps/ISMapDefinitions'

local MINZ, MAXZ = 0, 24
local PaperX, PaperY = 10, 10

local function overlayPNG(mapUI, x, y, scale, layerName, tex, alpha)
    local texture = getTexture(tex); if not texture then return end
    local mapAPI  = mapUI.javaObject:getAPIv1()
    local style   = mapAPI:getStyleAPI()
    local layer   = style:newTextureLayer(layerName)
    layer:setMinZoom(MINZ)
    layer:addFill(MINZ, 255, 255, 255, (alpha or 1) * 255)
    layer:addTexture(MINZ, tex)
    layer:setBoundsInSquares(x, y,
        x + texture:getWidth()  * scale,
        y + texture:getHeight() * scale)
end

LootMaps.Init.FortMap = function(mapUI)
    local mapAPI = mapUI.javaObject:getAPIv1()
    MapUtils.initDirectoryMapData(mapUI, 'media/maps/Muldraugh, KY')
    MapUtils.initDefaultStyleV1(mapUI)

    local tex   = getTexture('media/ui/LootableMaps/FortMap.png')
    local w, h  = tex:getWidth(), tex:getHeight()
    local scale = 1.0

    mapAPI:setBoundsInSquares(PaperX, PaperY,
        PaperX + w * scale,
        PaperY + h * scale)

    overlayPNG(mapUI, PaperX, PaperY, scale,
        'lootMapPNG',
        'media/ui/LootableMaps/FortMap.png',
        1.0)
end
