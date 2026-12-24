-- What the owner has written in config.lua and layout.lua, made usable. The server and every game read it here and come to the same. Whoever writes 'true'
-- or 'Jobs' is understood. What cannot be used gets a value that works, and the server console says so: one line for each, with the name of the setting.

Settings = { mistakes = {} }

local function wrong(text, ...) Settings.mistakes[#Settings.mistakes + 1] = text:format(...) end
local function shown(value) return type(value) == 'table' and 'a list' or ('"%s"'):format(tostring(value)) end

-- config.lua ----------------------------------------------------------------------------------------------------------------------

local function number(name, usual, least, most)
    local value = Config[name]
    local n = tonumber(value)
    if value == nil then return usual end
    if n and n >= least and n <= most then return n end
    local now = n and math.max(least, math.min(most, n)) or usual
    wrong('config.lua, Config.%s: %s is not possible, it has to be a number from %s to %s. Until then it is %s.', name, shown(value), least, most, now)
    return now
end

local function switch(name, usual)
    local value = Config[name]
    local word = tostring(value):lower()
    if word == 'true' or word == 'false' then return word == 'true' end
    if value ~= nil then wrong('config.lua, Config.%s: %s is not possible, there are only true and false. Until then it is %s.', name, shown(value), tostring(usual)) end
    return usual
end

-- One of two words. careful = what it is as long as nobody can read what he means.
local function choice(name, usual, one, other, careful)
    local value = Config[name]
    if value == nil then return usual end
    local word = type(value) == 'string' and value:lower()
    if word == one or word == other then return word end
    wrong("config.lua, Config.%s: %s is not possible, there are only '%s' and '%s'. Until then it is '%s'.", name, shown(value), one, other, careful)
    return careful
end

local function command()
    local value = Config.Command
    if value == false then return '' elseif value == nil or value == true then return 'press' end
    local word = type(value) == 'string' and value:gsub('^[%s/]+', ''):gsub('%s+$', '')
    if word and not word:find('%s') then return word end
    wrong('config.lua, Config.Command: %s cannot be a command, it has to be one word. Until then it is "press".', shown(value))
    return 'press'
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
        if value then wrong('config.lua, Config.Jobs: %s is no list. Write it like { police = 0, ambulance = 2 }. Until then no job has a right.', shown(value)) end
        return out
    end
    for name in pairs(value) do names[#names + 1] = name end
    table.sort(names, function(a, b) return tostring(a) < tostring(b) end)
    for _, name in ipairs(names) do
        local grade = value[name]
        if type(name) == 'number' then name, grade = grade, 0 end
        if grade == true then grade = 0 end
        if type(name) ~= 'string' then
            wrong('config.lua, Config.Jobs: %s is no name of a job. Write it like { police = 0, ambulance = 2 }.', shown(name))
        elseif tonumber(grade) then
            out[name:lower()] = tonumber(grade)
        elseif grade then
            wrong('config.lua, Config.Jobs.%s: %s is no grade, a grade is a number. Until then this job has no right.', name, shown(grade))
        end
    end
    return out
end

Config.Command, Config.Language, Config.Jobs = command(), language(), jobs()
Config.Everyone, Config.Loudspeakers, Config.Names = switch('Everyone', false), switch('Loudspeakers', true), switch('Names', true)
Config.Speakers, Config.Size = choice('Speakers', 'everybody', 'everybody', 'jobs', 'jobs'), choice('Size', 'large', 'small', 'large', 'large')
Config.Reach, Config.Volume = number('Reach', 30, 0, 1000), number('Volume', 80, 5, 100)
Config.Rows, Config.Chairs = math.floor(number('Rows', 3, 0, 5)), math.floor(number('Chairs', 6, 2, 8))
Config.Total, Config.Hours = number('Total', 4, 0, 100), number('Hours', 3, 0, 1000)
do
    local word = tostring(Config.Target):lower()
    if Config.Target ~= nil and word ~= 'auto' and word ~= 'true' and word ~= 'false' then
        wrong("config.lua, Config.Target: %s is not possible, there are only 'auto' and false. Until then it is 'auto'.", shown(Config.Target))
    end
    Config.Target = word ~= 'false' and 'auto'
end

-- layout.lua ----------------------------------------------------------------------------------------------------------------------

local FAR = 50                                         -- metres from the lectern: what is farther away belongs to something else

local function place(value) return tonumber(value) and math.abs(tonumber(value)) <= FAR and tonumber(value) end

-- What is wrong with a line, or nothing.
local function mistake(line)
    if type(line) ~= 'table' or type(line[1]) ~= 'string' or line[1] == '' then return 'the name of the object is missing, it stands first and in quotation marks' end
    if not place(line[2]) or not (place(line[3]) or line[3] == 'back') then
        return ('"%s" needs two numbers behind its name: metres to the right and metres ahead, at most %d'):format(line[1], FAR)
    end
    if line[4] ~= nil and not tonumber(line[4]) and line[4] ~= 'lectern' then return ('%s is no turn for "%s". It is a number of degrees, or \'lectern\''):format(shown(line[4]), line[1]) end
end

Layout = type(Layout) == 'table' and Layout or {}
for _, size in ipairs({ 'small', 'large' }) do
    local good = {}
    for n, line in ipairs(type(Layout[size]) == 'table' and Layout[size] or {}) do
        local what = mistake(line)
        if what then
            wrong('layout.lua, Layout.%s, line %d: %s. It is left out.', size, n, what)
        else
            line[2], line[3], line[4] = tonumber(line[2]), tonumber(line[3]) or 'back', tonumber(line[4]) or line[4]
            good[#good + 1] = line
        end
    end
    if type(Layout[size]) ~= 'table' then wrong('layout.lua: there is no Layout.%s. Nobody can put up this size.', size) end
    Layout[size] = type(Layout[size]) == 'table' and good or nil
end
if not Layout[Config.Size] then Config.Size = Layout.large and 'large' or 'small' end

local usual = { first = -2.9, row = .95, chair = .58, aisle = 1.1, back = 1.5 }
Rows = type(Rows) == 'table' and Rows or {}
for _, name in ipairs({ 'first', 'row', 'chair', 'aisle', 'back' }) do
    if not place(Rows[name]) then wrong('layout.lua, Rows.%s: %s is no number of metres. Until then it is %s.', name, shown(Rows[name]), usual[name]) end
    Rows[name] = place(Rows[name]) or usual[name]
end
