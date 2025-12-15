--[[
---@diagnostic disable: duplicate-set-field

local NWODiceChat = {}

---METHODOLOGY
---1- Understand vanilla:
---Vanilla uses chat stream id 1 for say, 2 for yell, 3 for whisper, 4 for faction, 5 fpr safehouse, and 6 for general
---Vanill uses tab stream id 1 for chat stream id 1-6
---Vanilla uses chat stream 7 for admin chat, and tab stream 2 for admin chat
---Summary: Vanilla uses 7 chat streams and 2 tab streams

---2- We want to create a new chat stream:
---ISChat.allChatStreams[8] = {name = "Dice", command = "/dice ", shortCommand = "/d ", tabID = 3};

---3- We want to create a new tab stream and map it to our created chat stream:
---ISChat.defaultTabStream[3] = ISChat.allChatStreams[8];

---4- We want to actually trigger the code to add the new tab (Tab name, Tab ID - 1):
---ISChat.onTabAdded("Dice", 2)

---5- We want to trigger the code after adding the general tab. However, this will bug it out because it'll cause underlying
---confusion with the admin tab id, so we'll also need to re-map admin tab and stream to something else

--CONSTANTS
NWODiceChat.ADMIN_CHAT_STREAM = 7 --DO NOT CHANGE THIS. THIS IS BASED ON VANILLA CODE
NWODiceChat.ADMIN_TAB_ID = 7
NWODiceChat.DICE_CHAT_STREAM = #ISChat.allChatStreams + 1
NWODiceChat.DICE_TAB_ID = 90

local _ISChat_initialise = ISChat.initialise
local _ISChat_onTabAdded = ISChat.onTabAdded

-- 1) register "/dice " as soon as the chat UI initialises
function ISChat:initialise()
    _ISChat_initialise(self)

    --Re-map the the admin chat from tab 2 to tab 3
    --NOTE: In an ideal code, we'll need to dynamically adjust it to make it use the last available tab stream
    ISChat.allChatStreams[NWODiceChat.ADMIN_CHAT_STREAM].tabID = NWODiceChat.ADMIN_TAB_ID
    ISChat.defaultTabStream[NWODiceChat.ADMIN_TAB_ID] = ISChat.allChatStreams[NWODiceChat.ADMIN_CHAT_STREAM];

    --Insert the chat tab (We're using tab stream 2, which was actually admin tab, before it was re-mapped)
    ISChat.allChatStreams[NWODiceChat.DICE_CHAT_STREAM] = {
        name = "Dice",
        command = "/dice ",
        shortCommand = "/d ",
        tabID = NWODiceChat.DICE_TAB_ID
    };
    ISChat.defaultTabStream[NWODiceChat.DICE_TAB_ID] = ISChat.allChatStreams[NWODiceChat.DICE_CHAT_STREAM];
end

-- 2) inject the "Dice" tab immediately after the "General" tab
function ISChat.onTabAdded(title, tabID)
    if tabID == 0 then
        _ISChat_onTabAdded(title, tabID)                        --Add the General Tab
        _ISChat_onTabAdded("Dice", NWODiceChat.DICE_TAB_ID - 1) --Add the Dice Tab (tab id - 1)
    elseif tabID == 1 then
        _ISChat_onTabAdded(title, NWODiceChat.ADMIN_TAB_ID - 1)
    else
        _ISChat_onTabAdded(title, tabID)
    end
end

--Make sure chat for admin goes into the correct remapped index
_ISChat_addLineInChat = ISChat.addLineInChat
function ISChat.addLineInChat(chatMessage, tabID) -- 0 Index
    if tabID == 1 then
        tabID = NWODiceChat.ADMIN_TAB_ID - 1
    end

    _ISChat_addLineInChat(chatMessage, tabID)
end

-- 3) completely override the tab-switcher to catch any "unknown" tabIDs
function ISChat:onActivateView()
    if self.tabCnt > 1 then
        self.chatText = self.panel.activeView.view
    end
    for i, blinkedTab in ipairs(self.panel.blinkTabs) do
        if self.chatText.tabTitle and self.chatText.tabTitle == blinkedTab then
            table.remove(self.panel.blinkTabs, i)
            break
        end
    end
    for i, tab in ipairs(self.tabs) do
        if tab.tabTitle == self.chatText.tabTitle then
            if tab.tabTitle == "Admin chat" then
                self.currentTabID = NWODiceChat.ADMIN_TAB_ID
            elseif tab.tabTitle == "Dice" then
                self.currentTabID = NWODiceChat.DICE_TAB_ID
            else
                self.currentTabID = i
            end
            break
        end
    end
    if not self.chatText.tabTitle then
        self.currentTabID = 0
        return
    end
    if self.chatText.tabID == NWODiceChat.DICE_TAB_ID - 1 then
        focusOnTab(0)
    elseif self.chatText.tabID == NWODiceChat.ADMIN_TAB_ID - 1 then
        focusOnTab(1)
    else
        focusOnTab(self.chatText.tabID)
    end
end

return NWODiceChat
]] --
