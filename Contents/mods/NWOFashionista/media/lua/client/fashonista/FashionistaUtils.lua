function coach_findStringInTable(tab, val)
    local s = val:lower()
    for _, kw in ipairs(tab) do
        if string.find(s, kw:lower(), 1, true) then -- plain = true
            return true
        end
    end
    return false
end
