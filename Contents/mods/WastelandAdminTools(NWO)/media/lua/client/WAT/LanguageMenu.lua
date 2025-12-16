require('ISUI/ISPanel')
require('ISUI/ISButton')
require('ISUI/ISComboBox')
require('ISUI/ISLabel')
require('ISUI/ISScrollingListBox')
require "WL_Utils"

--@class NWOAT_LanguageMenu
NWOAT_LanguageMenu = NWOAT_LanguageMenu or {}

--@field IsoPlayer?
NWOAT_LanguageMenu.__player = getPlayer()

--@field string?
NWOAT_LanguageMenu.__language = nil

-- constants
local width, height = 350, 500

local content_margin_horizontal = 5
local content_margin_vertical = 5

local players_dropdown_text = "Players"

local dropdown_label_height = 30
local dropdown_label_y = 0

local dropdown_offset_y = 5
local dropdown_y = dropdown_label_y + dropdown_offset_y + dropdown_label_height
local dropdown_height = 25

local title_height = 10 -- width is scroll_width
local title_offset = 5
local title_y = dropdown_y + dropdown_height + title_offset

local scroll_height = height - title_y - content_margin_vertical - dropdown_label_height
local scroll_width = (width / 2) - content_margin_horizontal
local scroll_y = title_y + title_height + title_offset

local buttons_y = scroll_y + scroll_height + title_offset
local buttons_height = dropdown_height

--@returns IsoPlayer[]
local function getSortedPlayerNames()
    local players = getOnlinePlayers()
    local result = {}

    if not players then
        players = ArrayList.new()
    end

    for i = 0, players:size() - 1 do
        local targetPlayer = players:get(i)
        table.insert(result, targetPlayer)
    end

    table.sort(result, function(a, b)
        return a == getPlayer() or a:getName() > b:getName() -- local player is always first
    end)

    return players
end

function NWOAT_LanguageMenu:new()
    if not WRC.Override() then
        return
    end

    self.container = ISPanel:new(200, 200, width, height)
    self.container:initialise()
    self.container:addToUIManager()
    self.container:setVisible(true)

    local dropdown_label_width = getTextManager():MeasureStringX(UIFont.Small, players_dropdown_text)

    self.players_list_label = ISLabel:new(20, dropdown_label_y, dropdown_label_height, players_dropdown_text, 1, 1, 1, 1, UIFont.Small, true)
    self.players_list_dropdown = ISComboBox:new(25 + dropdown_label_width, dropdown_y, width - dropdown_y - dropdown_label_width, dropdown_height, self.container, function(target, combo, ...)
        self:onPlayerChanged()
    end)

    self.players_list_dropdown:initialise()
    self.players_list_dropdown:instantiate()

    local players = getSortedPlayerNames()

    for _, player in players do
        local player_text = player:getName() .. "(" .. player:getUsername() .. ")"
        self.players_list_dropdown:addOptionWithData(player_text, player:getUsername())

        if player == getPlayer() then
            local index = self.players_list_dropdown:getOptionCount() - 1
            self.players_list_dropdown:select(index)
        end
    end

    self.languages_title = ISLabel:new(0, 0, title_y, "Languages", 1, 1, 1, 1)
    self.languages_title:initialise()
    self.languages_title:instantiate()

    self.languages_scroll_box = ISScrollingListBox:new(0, scroll_y, scroll_width, scroll_height)
    self.languages_scroll_box:initialise()
    self.languages_scroll_box:instantiate()
    self.languages_scroll_box.font = UIFont.NewSmall
    self.languages_scroll_box.drawBorder = true
    self.languages_scroll_box.itemheight = 15
    self.languages_scroll_box.onmousedown = self.onLanguageSelected

    self.add_language = ISButton:new(0, buttons_y, scroll_width / 2 - 5, buttons_height, "Add Language", self.container, function(target, button, ...)
        self:onLanguageButtonClicked(true)
    end)

    self.remove_language = ISButton:new(scroll_width / 2 + 5, buttons_y, scroll_width / 2, buttons_height, "Add Language", self.container, function(target, button, ...)
        self:onLanguageButtonClicked(false)
    end)

    -- Player selection
    self.container:addChild(self.players_list_label)
    self.container:addChild(self.players_list_dropdown)

    -- Language selection
    self.container:addChild(self.languages_title)
    self.container:addChild(self.languages_scroll_box)

    -- Actions
    self.container:addChild(self.add_language)
    self.container:addChild(self.remove_language)
end

local function get_languages()
    local languages = {}

    for code, language in pairs(WRC.Languages) do
        local data = {
            display_name = language.name .. " (" .. code .. ")",
            code = code
        }

        table.insert(languages, data)
    end

    table.sort(languages, function (a,b) return a.code < b.code end)
    return languages
end

function NWOAT_LanguageMenu:populateLanguages()
    local languages = get_languages()
    local player = self.__player
    
    for _, data in ipairs(languages) do
        self.languages_scroll_box:addUniqueItem(data.display_name, data.code, "Add or remove language: " .. data.display_name)
    end
end

function NWOAT_LanguageMenu:onPlayerSelected(playerObj)
    if playerObj == nil then
        return
    end

    WL_Utils.addInfoToChat("Player selection changed: " .. playerObj:getName())

    self.__player = playerObj
    NWOAT_LanguageMenu:populateLanguages()
end

function NWOAT_LanguageMenu:onPlayerUnselected()
    self.__player = nil
end

function NWOAT_LanguageMenu:onLanguageSelected(item)
    self.__language = item
    WL_Utils.addInfoToChat("Language selection changed: " .. item)
end

function NWOAT_LanguageMenu:onLanguageButtonClicked(is_adding)
    if self.__player == nil or self.__language == nil then
        return
    end


end

function NWOAT_LanguageMenu:onPlayerChanged()
    if self.players_list_dropdown:getSelectedText() == nil then
        self:onPlayerUnselected()
        return
    end

    local selected = self.players_list_dropdown:getSelected()
    local username = self.players_list_dropdown:getOptionData(selected)
    local playerObj = getPlayerFromUsername(username)

    self:onPlayerSelected(playerObj)
end