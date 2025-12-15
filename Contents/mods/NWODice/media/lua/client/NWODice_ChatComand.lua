-- Define commands and their aliases
local commandAliases = {
    ["/dice"] = {},
}

-- Function to resolve command and its aliases
local function resolveCommand(cmd)
    for primary, aliases in pairs(commandAliases) do
        if cmd == primary or table.contains(aliases, cmd) then
            return primary
        end
    end
    return cmd
end

-- Function to check if a table contains a value
function table.contains(tbl, value)
    for _, v in ipairs(tbl) do
        if v == value then
            return true
        end
    end
    return false
end

local function onUseDiceCommand()
    if ISNWODicePanelUI.instance then
        ISNWODicePanelUI.instance:close()
    else
        local ui = ISNWODicePanelUI:new(0, 0, getPlayer());
        ui:initialise();
        ui:addToUIManager();
    end
end

local _SendCommandToServer = SendCommandToServer
function _G.SendCommandToServer(command)
    -- Split the command and parameters into a table
    local args = {}
    for word in string.gmatch(command, "%S+") do
        table.insert(args, word)
    end

    -- Identify the command and call the appropriate function
    local cmd = args[1]

    -- Resolve the command, including aliases
    cmd = resolveCommand(cmd)

    -- Handle commands
    if cmd == "/dice" then
        onUseDiceCommand()
    else
        -- If the command doesn't match any of the custom commands or aliases, send it to the server as usual
        _SendCommandToServer(command)
    end
end
