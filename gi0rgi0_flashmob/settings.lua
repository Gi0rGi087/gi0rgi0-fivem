-- What the owner has written in config.lua, made usable. The server and every game read it here and come to the same. Whoever writes 'true' or 'Jobs' is
-- understood. What cannot be used gets a value that works, and the server console says so: one line for each, with the name of the setting.

-- styles: in this order they stand in the menu. Their folders in "music" have the same names
Settings = { mistakes = {}, styles = { 'electro', 'house', 'rnb', 'disco', 'hiphop' } }

function Settings.wrong(text, ...) Settings.mistakes[#Settings.mistakes + 1] = text:format(...) end
function Settings.shown(value) return type(value) == 'table' and 'a list' or ('"%s"'):format(tostring(value)) end
local wrong, shown = Settings.wrong, Settings.shown

-- config.lua ----------------------------------------------------------------------------------------------------------------------

local function number(name, usual, least, most)
    local value = Config[name]
    local n = tonumber(value)
    if value == nil then return usual end
    if n and n >= least and n <= most then return n end
    local now = n and n == n and math.max(least, math.min(most, n)) or usual
    wrong('config.lua, Config.%s: %s is not possible, it has to be a number from %s to %s. Until then it is %s.', name, shown(value), least, most, now)
    return now
end

-- careful = what it is when nobody can read what he means.
local function switch(name, usual, careful)
    local value = Config[name]
    local word = tostring(value):lower()
    if value == nil then return usual end
    if word == 'true' or word == 'false' then return word == 'true' end
    wrong('config.lua, Config.%s: %s is not possible, there are only true and false. Until then it is %s.', name, shown(value), tostring(careful))
    return careful
end

-- One word, '' = none. usual = what counts if there is nothing, other = if it cannot be one.
local function word(name, what, usual, other)
    local value = Config[name]
    if value == false then return '' elseif value == nil or value == true then return usual end
    local text = (type(value) == 'string' or math.type(value) == 'integer') and tostring(value):gsub('^[%s/]+', ''):gsub('%s+$', '')
    if text and not text:find('%s') then return text end
    wrong('config.lua, Config.%s: %s cannot be a %s, it has to be one word. Until then %s.', name, shown(value), what, other == '' and 'there is none' or ('it is "%s"'):format(other))
    return other
end

-- 'auto', or two letters that stand in texts.lua. 'DE' and 'de-DE' are German.
local function language()
    local code = Config.Language == nil and 'auto' or tostring(Config.Language):lower()
    if code == 'auto' or Texts[code] or Texts[code:sub(1, 2)] then return code end
    wrong('config.lua, Config.Language: there is no %s in texts.lua. Until then it speaks English.', shown(Config.Language))
    return 'en'
end

-- { [name in small letters] = lowest grade }. Also 'police', { 'police', 'ambulance' }, true for every grade and false for "not this one".
local function jobs()
    local value, out, names = Config.Jobs, {}, {}
    if type(value) == 'string' then value = { value } end
    if type(value) ~= 'table' then
        if value then wrong('config.lua, Config.Jobs: %s is no list. Write it like { dj = 0, police = 2 }. Until then no job has a right.', shown(value)) end
        return out
    end
    for name in pairs(value) do names[#names + 1] = name end
    table.sort(names, function(a, b) return tostring(a) < tostring(b) end)
    for _, name in ipairs(names) do
        local grade = value[name]
        if type(name) == 'number' then name, grade = grade, 0 end
        if grade == true then grade = 0 end
        if type(name) ~= 'string' then
            wrong('config.lua, Config.Jobs: %s is no name of a job. Write it like { dj = 0, police = 2 }.', shown(name))
        elseif tonumber(grade) then
            out[name:lower()] = tonumber(grade)
        elseif grade then
            wrong('config.lua, Config.Jobs.%s: %s is no grade, a grade is a number. Until then this job has no right.', name, shown(grade))
        end
    end
    return out
end

-- Part of a table or of a vector of the game: by its number, or by its name.
local function part(value, n, name)
    local ok, found = pcall(function() return value[n] end)
    if not ok or found == nil then ok, found = pcall(function() return value[name] end) end
    return ok and tonumber(found) or nil
end

-- { { x =, y =, z =, metres = }, ... }. { 10.0, 20.0, 30.0, 50 }, { x =, y =, z =, radius = } and vector4(10.0, 20.0, 30.0, 50.0) are all right.
local function places(name)
    local value, out = Config[name], {}
    if value == nil or value == false then return out end
    if type(value) == 'table' and #value >= 3 and tonumber(value[1]) then value = { value } end                  -- a single one, without its second bracket
    if type(value) ~= 'table' then
        wrong('config.lua, Config.%s: %s is no list. Write it like { { 195.0, -934.0, 30.0, 80 } }. Until then it is empty.', name, shown(value))
        return out
    end
    for n, one in ipairs(value) do
        local x, y, z = part(one, 1, 'x'), part(one, 2, 'y'), part(one, 3, 'z')
        local metres = part(one, 4, 'w') or part(one, 'radius', 'metres')
        if not (x and y and z) then
            wrong('config.lua, Config.%s, place %d: it needs four numbers, for example { 195.0, -934.0, 30.0, 80 }. It is left out.', name, n)
        else
            if not metres or metres <= 0 then
                wrong('config.lua, Config.%s, place %d: the metres are missing, the fourth number. Until then it is 50.', name, n)
                metres = 50
            end
            out[#out + 1] = { x = x, y = y, z = z, metres = metres }
        end
    end
    return out
end

Config.Command = word('Command', 'command', 'flashmob', 'flashmob')
-- An open command gives everybody the permission "command.<its name>", and server.lua takes this one as the sign of an admin.
if Config.Command:lower() == 'flashmobstaff' then
    wrong('config.lua, Config.Command: %s is not possible: everybody may type the command, and whoever may type this one counts as staff. Until then it is "flashmob".', shown(Config.Command))
    Config.Command = 'flashmob'
end
Config.Key = word('Key', 'key', '', '')
Config.Language, Config.Jobs = language(), jobs()
Config.Everyone = switch('Everyone', true, false)      -- in doubt nobody gets a right that he should not have
Config.NotHere, Config.OnlyHere = places('NotHere'), places('OnlyHere')
Config.Minutes, Config.Pause, Config.Rest = number('Minutes', 3, .5, 30), number('Pause', 5, 0, 1440), number('Rest', 1, 0, 1440)
Config.Total, Config.Apart = math.floor(number('Total', 3, 0, 20)), number('Apart', 160, 20, 5000)
Config.Dancers = math.floor(number('Dancers', 40, 0, Plan.MOST))
Config.Extras, Config.Speaker, Config.Light = switch('Extras', true, true), switch('Speaker', true, true), switch('Light', true, true)
Config.Reach, Config.Volume = number('Reach', 70, 10, 300), number('Volume', 70, 0, 100)

-- Songs ---------------------------------------------------------------------------------------------------------------------------

-- The songs, in the order of the menu. The server fills this list (songs.lua) and sends it to every game (client.lua).
Tracks = {}

-- 'R&B', 'Hip-Hop', 'funk': which style is meant? By its id or by one of its other words.
function Settings.style(value)
    local text = type(value) == 'string' and value:lower():gsub('[%s_]', '')
    if not text then return nil end
    for id, style in pairs(Styles) do
        if text == id then return id end
        for _, other in ipairs(style.words) do if text == other then return id end end
    end
end

-- The styles that have a song, as words for the command.
function Settings.words()
    local out, there = {}, {}
    for _, track in ipairs(Tracks) do
        if not there[track.style] then there[track.style], out[#out + 1] = true, track.style end
    end
    return out
end

-- By number, by its style, by its own name or by that of its file. If a style has more than one song they take turns.
local turns = {}                                       -- { [style] = the number of the song that came last }
function Settings.track(value)
    if type(value) == 'number' then return Tracks[value] end
    if type(value) ~= 'string' then return nil end
    local text, style = value:lower(), Settings.style(value)
    if Tracks[tonumber(text)] then return Tracks[tonumber(text)] end
    local first, after
    for _, track in ipairs(Tracks) do
        if track.style == style then
            first = first or track
            if not after and track.n > (turns[style] or 0) then after = track end
        end
    end
    if first then
        turns[style] = (after or first).n
        return after or first
    end
    for _, track in ipairs(Tracks) do
        local file = track.file:lower():gsub('^.*/', '')
        if text == track.name:lower() or text == track.file:lower() or text == file or text == file:gsub('%.%w+$', '') then return track end
    end
end
