require('ISUI/ISPanel')
require('ISUI/ISButton')
require('ISUI/ISComboBox')
require('ISUI/ISLabel')
require('ISUI/ISScrollingListBox')
require('WL_Utils')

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
local languages_text = "Languages"

local dropdown_label_height = 15
local dropdown_label_y = dropdown_label_height

local dropdown_offset_y = 5
local dropdown_y = dropdown_label_y + dropdown_label_height
local dropdown_height = 19

local title_height = 10 -- width is scroll_width
local title_offset = 5
local title_y = dropdown_y + title_height + dropdown_height + title_offset

local scroll_height = height - title_y - dropdown_label_height - 50
local scroll_width = width - (content_margin_horizontal * 2)
local scroll_x = width / 2 - scroll_width
local scroll_y = title_y + title_height + title_offset

local buttons_y = scroll_y + scroll_height + title_offset
local buttons_height = dropdown_height + 20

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
        local descriptor_a = a:getDescriptor()
        local descriptor_b = b:getDescriptor()

        return descriptor_a:getForename() .. " " .. descriptor_a:getSurname() < descriptor_b:getForename() .. " " .. descriptor_b:getSurname()
    end)

    return result
end

function NWOAT_LanguageMenu:new()
    if not WRC.Override() then
        return
    end

    self.container = ISCollapsableWindow:new(200, 200, width, height)
    self.container:initialise()
    self.container:addToUIManager()
    self.container:setResizable(false)

    local languages_label_width = getTextManager():MeasureStringX(UIFont.Small, languages_text)
    local dropdown_label_width = getTextManager():MeasureStringX(UIFont.Small, players_dropdown_text)

    self.players_list_label = ISLabel:new(5, dropdown_label_y, dropdown_label_height, players_dropdown_text, 1, 1, 1, 1, UIFont.Small, true)
    self.players_list_dropdown = ISComboBox:new(5, dropdown_y, scroll_width, dropdown_height, self.container, function(target, combo, ...)
        self:onPlayerChanged(combo)
    end)

    self.players_list_dropdown:initialise()
    self.players_list_dropdown:instantiate()

    local players = getSortedPlayerNames()

    for _, player in ipairs(players) do
        local descriptor = player:getDescriptor()
        local player_text = descriptor:getForename() .. " " .. descriptor:getSurname() .. " (" .. player:getUsername() .. ")"
        self.players_list_dropdown:addOptionWithData(player_text, player:getUsername())
    end

    self.languages_title = ISLabel:new(content_margin_horizontal + languages_label_width, scroll_y - 15, 15, languages_text, 1, 1, 1, 1)
    self.languages_title:initialise()
    self.languages_title:instantiate()

    self.languages_scroll_box = ISScrollingListBox:new(content_margin_horizontal, scroll_y, scroll_width, scroll_height)
    self.languages_scroll_box:initialise()
    self.languages_scroll_box:instantiate()
    self.languages_scroll_box.font = UIFont.NewSmall
    self.languages_scroll_box.drawBorder = true
    self.languages_scroll_box.itemheight = 30
    self.languages_scroll_box.onmousedown = function(_, item)
        if item == nil then return end
        self:onLanguageSelected(item)
    end

    -- Override prerender to apply stencil clipping
    local originalPrerender = self.languages_scroll_box.prerender
    self.languages_scroll_box.prerender = function(listbox)
        ISUIElement.setStencilRect(listbox, 0, 0, listbox.width, listbox.height)
        if originalPrerender then
            originalPrerender(listbox)
        end
    end

    -- Override render to apply stencil clipping
    local originalRender = self.languages_scroll_box.render
    self.languages_scroll_box.render = function(listbox)
        if originalRender then
            originalRender(listbox)
        end
        ISUIElement.clearStencilRect(listbox)
    end

    self.add_language = ISButton:new(5, buttons_y, scroll_width / 2 - 5, buttons_height, "Add Language", self.container, function(target, button, ...)
        self:onLanguageButtonClicked(true)
    end)

    self.remove_language = ISButton:new(scroll_width / 2 + 5, buttons_y, scroll_width / 2, buttons_height, "Remove Language", self.container, function(target, button, ...)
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

    self:onPlayerSelected(getPlayer())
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

    self.languages_scroll_box:clear()
    
    for _, data in ipairs(languages) do
        self.languages_scroll_box:addItem(data.display_name, data.code)
    end
end

function NWOAT_LanguageMenu:onPlayerSelected(playerObj)
    if playerObj == nil then
        return
    end

    self.__player = playerObj
    self:populateLanguages()
end

function NWOAT_LanguageMenu:onPlayerUnselected()
    self.__player = nil
end

function NWOAT_LanguageMenu:onLanguageSelected(item)
    self.__language = item
end

function NWOAT_LanguageMenu:onLanguageButtonClicked(is_adding)
    local addOrRemovePrefix = is_adding and "Add" or "Remove"
    local command = addOrRemovePrefix .. "KnownLanguage"

    if self.__player == nil or self.__language == nil then
        return
    end

    local username = self.__player:getUsername()
    local descriptor = self.__player:getDescriptor()
    local language = self.__language
    local language_data = WRC.Languages[language]
    local args = { username, language }

    if username == nil then
        return
    end

    local display_name = descriptor and (descriptor:getForename() .. " " .. descriptor:getSurname()) or "Unknown" .. " (" .. player:getUsername() .. ")"

    if display_name == nil then
        return
    end

    sendClientCommand(getPlayer(), "WRC", command, args)
    WL_Utils.addInfoToChat("Player " .. display_name .. " had " .. language_data.name .. " (" .. language .. ")" .. " " .. (is_adding and "added." or "removed."), nil)
end

function NWOAT_LanguageMenu:onPlayerChanged(combo)
    local selected = combo.selected

    if selected == nil then
        self:onPlayerUnselected()
        return
    end

    local username = combo:getOptionData(selected)
    local playerObj = getPlayerFromUsername(username)

    self:onPlayerSelected(playerObj)
end