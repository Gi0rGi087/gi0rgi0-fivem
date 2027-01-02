-- What the owner has written in config.lua, made usable. The server and every game read it here and come to the same. Whoever writes '90' or 'true' is understood, and so is
-- a job without braces. What nobody can use gets a value that works, and in doubt nobody gets a right. The server console has a line for each mistake, also for those in texts.lua.

Settings = {}

local function say(text, ...) if IsDuplicityVersion() then print(('^3' .. text .. '^7'):format(...)) end end                         -- true on the server
local function shown(value) return type(value) == 'table' and 'a list' or ('"%s"'):format(tostring(value)) end
local function wrong(name, what, now) say('config.lua: Config.%s cannot be %s, it has to be %s. Until then it is %s.', name, shown(Config[name]), what, tostring(now)) end

local function number(name, usual, what, least, most)
    local value = tonumber(Config[name])
    local now = math.max(least, math.min(most, value or usual))
    if value ~= value then now = usual end                                                                  -- NaN is not equal to itself
    if Config[name] ~= nil and now ~= value then wrong(name, what, now) end
    Config[name] = now
end
local BOOLEAN = { ['true'] = true, ['false'] = false }
local function yes(name, usual)
    local value = BOOLEAN[tostring(Config[name]):lower()]
    if value == nil then
        if Config[name] ~= nil then wrong(name, 'true or false', usual) end
        value = usual
    end
    Config[name] = value
end

yes('Crash', true)
yes('Chase', false)
yes('Everyone', Config.Everyone == nil)                -- left out: everybody. Written wrong: only the jobs
number('Speed', 90, 'a number of km/h from 40 to 300', 40, 300)
number('Pause', 20, 'a number of minutes', 0, 100000)
number('AloneAfter', 15, 'a number of seconds from 0 to 170', 0, 170)
number('FreeAfter', 45, 'a number of seconds from 0 to 170', 0, 170)
number('Unconscious', 45, 'a number of seconds from 0 to 900', 0, 900)

-- One word, '' = none.
local command = Config.Command
local text = type(command) == 'string' and command:gsub('^%s*/?', ''):gsub('%s+$', '') or command == false and '' or nil
-- FiveM gives everybody the permission "command.<name>" for a command that is open to all, and "command.trappedstaff" is how server.lua knows an admin.
if not text or text:find('%s') or text:lower() == 'trappedstaff' then
    if command ~= nil then wrong('Command', 'one word, but not "trappedstaff", or everybody would be staff', "'trapped'") end
    text = 'trapped'
end
Config.Command = text

local item = Config.Item
if type(item) == 'string' and item:find('%S') and not BOOLEAN[item:lower()] and item:lower() ~= 'false' then
    Config.Item = item:match('^%s*(.-)%s*$')
else
    if item ~= nil and item ~= '' and item ~= false and item ~= 'false' then wrong('Item', "the name of an item, for example 'emergency_hammer', or false", 'false') end
    Config.Item = false
end

-- Jobs as an owner may write them: 'police', { 'police', 'sheriff' } or { police = 2 }. Becomes { [name in small letters] = lowest grade }
local jobs, list = {}, Config.Jobs
for name, grade in pairs(type(list) == 'table' and list or { list or nil }) do
    if type(name) == 'number' then name, grade = grade, grade and true end                                  -- { 'police', 'ambulance' }
    local lowest = grade == true and 0 or tonumber(grade)                                                   -- true = every grade
    if type(name) == 'string' and not name:find(',') and lowest then
        jobs[name:lower():match('^%s*(.-)%s*$')] = lowest
    elseif grade then                                  -- false = not this one. A right that was meant for the boss must not go to all
        say('config.lua: there is a mistake in Config.Jobs (%s), so nobody gets a right by it. Write the jobs like { fire = 0, police = 2 }, the lowest grade as a number.', type(name) == 'table' and 'a brace too many' or shown(name))
    end
end
Config.Jobs = jobs

-- Where nobody is trapped: classes[number of a class] and models[hash of a model]
Settings.classes, Settings.models = {}, {}
local function never(value)
    if type(value) == 'table' then for _, one in pairs(value) do never(one) end return end
    local class = tonumber(value)
    if class and class % 1 == 0 and class >= 0 and class <= 22 then
        Settings.classes[math.floor(class)] = true
    elseif type(value) == 'string' and not class and value:find('%S') then
        for name in value:gmatch('[^,%s]+') do Settings.models[joaat(name:lower()) & 0xFFFFFFFF] = true end
    else
        say('config.lua: Config.NotIn: %s is neither a class (0 to 22) nor the name of a model.', shown(value))
    end
end
if Config.NotIn then never(Config.NotIn) end
function Settings.never(model, class) return Settings.models[model & 0xFFFFFFFF] or Settings.classes[class] or false end

-- Cars that come to help when their siren is on: Settings.helps[hash of a model]
Settings.helps = {}
local function helper(value)
    if type(value) == 'table' then for _, one in pairs(value) do helper(one) end return end
    if type(value) == 'string' and value:find('%a') then
        for name in value:gmatch('[^,%s]+') do Settings.helps[joaat(name:lower()) & 0xFFFFFFFF] = true end
    else
        say('config.lua: Config.HelpCars: %s is not the name of a model.', shown(value))
    end
end
if Config.HelpCars == nil then Config.HelpCars = { 'ambulance', 'firetruk', 'lguard' } end
if Config.HelpCars then helper(Config.HelpCars) end

-- The places, each as { x, y, radius }
local places = {}
local function place(one)
    if type(one) ~= 'table' then return false end
    local x, y, radius = tonumber(one.x), tonumber(one.y), tonumber(one.radius or one.r)
    if not x or not y then return false end
    places[#places + 1] = { x = x, y = y, radius = radius or 100 }
    if not radius then say('config.lua: Config.NotHere: the place at %.0f, %.0f has no radius. It is 100 metres.', x, y) end
    return true
end
if type(Config.NotHere) == 'table' then
    if Config.NotHere.x then
        place(Config.NotHere)                          -- one place without the outer braces
    else
        for _, one in pairs(Config.NotHere) do
            if not place(one) then say('config.lua: Config.NotHere: %s is no place. Write it like this: { { x = 1130.0, y = 3180.0, radius = 400 } }', shown(one)) end
        end
    end
elseif Config.NotHere then
    wrong('NotHere', 'a list of places', 'empty')
end
Config.NotHere = places
function Settings.here(x, y)                           -- may somebody be trapped here?
    for _, one in ipairs(places) do if (x - one.x) ^ 2 + (y - one.y) ^ 2 <= one.radius ^ 2 then return false end end
    return true
end

-- The language of the texts, or nothing if there are none for it. "pt-BR" is "pt". Only the server knows it, players hear it from there.
function Settings.language()
    local code = tostring(Config.Language or 'auto'):lower()
    if code == 'auto' then code = GetConvar('txAdmin-version', '') ~= '' and GetConvar('txAdmin-locale', 'en'):lower() or 'en' end
    local short = code:match('^(%a%a)[-_]')
    return Texts[code] and code or Texts[short] and short or nil
end

if not Texts.en then say('texts.lua: the English texts (Texts.en) are gone. They take the place of every line that another language does not have, so copy a block and do not change it.') end
Texts.en = Texts.en or {}
if Config.Language and tostring(Config.Language):lower() ~= 'auto' and IsDuplicityVersion() and not Settings.language() then
    local codes = {}
    for code in pairs(Texts) do codes[#codes + 1] = code end
    table.sort(codes)
    say('config.lua: Config.Language: there are no texts for "%s". Write one of these: \'%s\'. Until then they are English.', tostring(Config.Language), table.concat(codes, "', '"))
end

-- "%d" and "%s" stand where a number or the command comes. Translation programs like to make "% d" out of them, or lose them.
for code, texts in pairs(Texts) do
    for key, gap in pairs({ free_in = '%d', usage = '%s', no_item = '%s', no_car = '%s' }) do
        local line = texts[key]
        if line and not (type(line) == 'string' and line:find(gap, 1, true) and pcall(string.format, line, gap == '%d' and 1 or '', '', '', '')) then
            say('texts.lua: "%s" of \'%s\' has to have %s in it, written exactly like this.', key, code, gap)
        end
    end
end

-- One text, in this language or in English. more = what comes into its gaps
function Settings.text(language, key, ...)
    local english = Texts.en[key]
    local line = (Texts[language] or {})[key] or english or key
    if select('#', ...) == 0 then return line end
    for _, try in ipairs({ line, english }) do
        local ok, done = pcall(string.format, try, ...)
        if ok then return done end
    end
    return line
end
