Fashionista_BanTypes = Fashionista_BanTypes or {
    ["TTRP_Valentina_Earring"] = true,
    ["TTRP_Valentina_Choker"] = true,
    ["NWOBunnyChoker"] = true,
    ["NWOBunnyLeash"] = true,
    ["NWOBunnyCollar"] = true,
    ["NWOBunnyEars"] = true,
    ["NWOBunnyMask"] = true,
    ["NwoBunnyTail"] = true,
    ["NWOBunnySuitBlack"] = true,
    ["NWOBunnySuitPink"] = true,
    ["Jacket_BlackVestWeb"] = true,
    ["Jacket_BlackVestWebOPEN"] = true,
    ["NwoTightsFishnets"] = true,
    ["NwoTightsFishnetsWhite"] = true,
    ["NwoStockingWhite"] = true,
    ["NwoStockingWhite2"] = true,
    ["NwoStocking"] = true,
    ["NwoGloves"] = true,
    ["NwoGlovesWhite"] = true,
    ["NwoGlovesWhite2"] = true,
    ["NwoGlovesWhite3"] = true,
    ["NwoUndies"] = true,
    ["NwoUndiesWhite"] = true,
    ["NwoBlackbra"] = true,
    ["NwoUndiesBlack"] = true,
    ["NwoBoots"] = true,
    ["NwoValentinaPiercing"] = true,
    ["NWOpleatedminiskirt"] = true,
    ["NWOSweaterCutOut"] = true,
    ["NWOStringTop"] = true,
    ["NWOPentagramTop"] = true,
    ["NWOSweaterTop"] = true,
    ["NWOBoundTop"] = true,
}

if not coach_findStringInTable then
    function coach_findStringInTable(tab, val)
        if not tab or not val then return false end
        local s = tostring(val):lower()
        for _, needle in ipairs(tab) do
            if string.find(s, tostring(needle):lower(), 1, true) then
                return true
            end
        end
        return false
    end
end

function Fashionista_FilterBanned(list)
    if not list or (#list == 0) then return list end
    local out = {}
    for _, e in ipairs(list) do
        local full  = e.id
        local short = full and full:match("([^%.]+)$") or full
        local banType = Fashionista_BanTypes
            and (Fashionista_BanTypes[full] or Fashionista_BanTypes[short])
        local banName = Fashionista_BanDisplayNames
            and coach_findStringInTable(Fashionista_BanDisplayNames, e.name)
        if not banType and not banName then
            table.insert(out, e)
        end
    end
    return out
end
