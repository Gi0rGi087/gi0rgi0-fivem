-- What the owner has written in config.lua, made usable for the server and for every player's game. '/kit', 'FR' and 'false' in quotation marks are
-- understood. What cannot be used gets the usual value, and the server console says so, one line for each. The kits themselves: server/main.lua.

local function warn(text, ...)
    if IsDuplicityVersion() then print(('[gi0rgi0_kits] ^3config.lua: %s^7'):format(text:format(...))) end       -- true on the server
end
local function shown(value) return type(value) == 'table' and 'a list' or type(value) == 'boolean' and tostring(value) or ('"%s"'):format(tostring(value)) end

-- One word for a command or a key. false and '' = none, true = the usual one.
local function word(list, path, usual, mistake)
    local name = path:match('%w+$')
    local value = list[name]
    if value == true and usual ~= '' then value = usual end
    local text = (type(value) == 'string' or math.type(value) == 'integer' and usual == '') and tostring(value):gsub('^%s*/?', ''):gsub('%s+$', '') or value == false and ''
    if not text or text:find('%s') then
        warn(mistake or 'Config.%s cannot be %s, a command is one word. Until then it is /%s.', path, shown(value), usual)
        text = usual
    end
    list[name] = text ~= '' and text
end

-- One of the words that there are for this setting, also in capitals. A line that is not there stays away.
local function choice(list, path, usual, ...)
    local name, words = path:match('%w+$'), {}
    if list[name] == nil then return end
    for _, one in ipairs({ ... }) do
        if tostring(list[name]):lower():gsub('%s+', '') == tostring(one) then list[name] = one return end
        words[#words + 1] = type(one) == 'string' and ("'%s'"):format(one) or tostring(one)
    end
    warn('Config.%s cannot be %s, only %s. Until then it is %s.', path, shown(list[name]), table.concat(words, ' or '), type(usual) == 'string' and ("'%s'"):format(usual) or tostring(usual))
    list[name] = usual
end

if Config.StaffCommand == nil then Config.StaffCommand = true end
if Config.ResetCommand == nil then Config.ResetCommand = true end                                           -- a config.lua of the free edition
word(Config, 'StaffCommand', 'givekit')
word(Config, 'ResetCommand', 'resetkit')
if Config.StarterCommand ~= nil then word(Config, 'StarterCommand', 'starterkit') end
if Config.LanguageCommand ~= nil then word(Config, 'LanguageCommand', 'kitslang') end
-- FiveM keeps one command for each name, with the rights of the first and the work of the last.
for _, pair in ipairs({ { 'StarterCommand', 'StaffCommand' }, { 'StarterCommand', 'ResetCommand' }, { 'ResetCommand', 'StaffCommand' } }) do
    local one, other = Config[pair[1]], Config[pair[2]]
    if one and other and one:lower() == other:lower() then
        warn('Config.%s and Config.%s are both "%s". Each command needs a name of its own, until then there is no Config.%s.', pair[1], pair[2], one, pair[1])
        Config[pair[1]] = false
    end
end

choice(Config, 'Debug', false, true, false)
choice(Config, 'PlayerLanguage', true, true, false)
choice(Config, 'ClaimPer', 'character', 'character', 'account')
choice(Config, 'ClaimWhileDead', false, true, false)
choice(Config, 'ClaimWhileHandcuffed', false, true, false)

-- 'FR' and 'fr-FR' are fr.
Config.Locale = Config.Locale or 'en'
if not Locales[Config.Locale] then
    local code, codes = tostring(Config.Locale):lower(), {}
    code = Locales[code] and code or code:match('^(%a%a)[-_]') or code
    for known in pairs(Locales) do codes[#codes + 1] = ("'%s'"):format(known) end
    table.sort(codes)
    if not Locales[code] then
        warn('Config.Locale: there is no language %s. There are: %s. Until then it is English.', shown(Config.Locale), table.concat(codes, ', '))
        code = 'en'
    end
    Config.Locale = code
end

-- "%s" is the place of a name or a number. Translation programs like to make "% s" out of it, or lose it. How often it stands in each text:
local PLACES = { claimed = 1, already_claimed = 1, cooldown = 2, no_room = 1, bad_item = 1, unknown_kit = 1, unknown_player = 1, gave_staff = 2, failed = 1, not_allowed = 1,
    dead = 1, handcuffed = 1, staff_only = 1, reset_done = 2, language_unknown = 2, menu_only_for = 1, menu_or_higher = 2, menu_grade = 1, menu_ready_in = 1, menu_every = 1,
    time_d = 1, time_h = 1, time_m = 1, time_s = 1 }
for code, texts in pairs(Locales) do
    for key, places in pairs(PLACES) do
        local text, sign = texts[key], key:find('^time_') and '%d' or '%s'
        if text and not (type(text) == 'string' and select(2, text:gsub('%%[sd]', '')) == places and pcall(string.format, text, 1, 1)) then
            if IsDuplicityVersion() then
                print(('[gi0rgi0_kits] ^3The text "%s" of the language \'%s\' has a mistake in a percent sign. It needs %s %s, written exactly like this: a name or a number comes there.%s^7')
                    :format(key, code, sign, places == 1 and 'once' or 'twice', code ~= 'en' and ' Until then the English text is used.' or ''))
            end
            if code ~= 'en' then texts[key] = nil end
        end
    end
end

if type(Config.Kits) ~= 'table' then
    warn('Config.Kits has to be a list of kits. Until then there are none.')
    Config.Kits = {}
end

-- The menu and its NPC, in the paid edition ---------------------------------------------------------------------------------------
local menu = type(Config.Menu) == 'table' and Config.Menu or {}
if menu.command ~= nil then word(menu, 'Menu.command', 'kits') end
-- Without the usual key: players keep the first one they get, and then they would never hear of the right one.
if menu.key ~= nil then word(menu, 'Menu.key', '', "Config.%s cannot be %s. A key is one word, for example 'F9' or 'PAGEUP'. Until then there is none.") end
choice(menu, 'Menu.position', 'left', 'left', 'center', 'right')
choice(menu, 'Menu.showLocked', true, true, false)
if menu.images == true then menu.images = 'auto' end

local npc = type(menu.npc) == 'table' and menu.npc or {}
choice(npc, 'Menu.npc.enabled', false, true, false)
if npc.target == true or npc.target == 'ox_target' or npc.target == 'qb-target' then npc.target = 'auto' end
choice(npc, 'Menu.npc.target', 'auto', 'auto', false)
if npc.enabled then
    local at = {}                                      -- vector4, vector3, { x = ..., y = ..., z = ..., h = ... }, or only the numbers
    for n, letter in ipairs({ 'x', 'y', 'z', 'w' }) do
        for _, key in ipairs({ letter, n, n == 4 and 'h' or nil }) do
            local ok, value = pcall(function() return npc.coords[key] end)
            at[letter] = at[letter] or ok and tonumber(value) or nil
        end
    end
    if not (at.x and at.y and at.z) then
        warn('Config.Menu.npc.coords has to be a place, for example vector4(215.8, -810.0, 30.7, 340.0). Until then there is no NPC.')
        npc.enabled = false
    end
    npc.coords = { x = at.x, y = at.y, z = at.z, w = at.w or 0.0 }

    if npc.distance and (tonumber(npc.distance) or 0) <= 0 then
        warn('Config.Menu.npc.distance cannot be %s, it has to be a number of metres. Until then it is 2.', shown(npc.distance))
        npc.distance = nil
    end
    npc.distance = tonumber(npc.distance or 2.0)
end
