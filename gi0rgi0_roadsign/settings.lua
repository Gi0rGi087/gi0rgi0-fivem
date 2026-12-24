-- What the owner has written in config.lua, made usable. The server and every game read it here and come to the same. Whoever writes '5' or 'true' is
-- understood. What nobody can use gets a value that works, and the server console says so, one line for each setting. The jobs stand in server.lua.

-- Lua reads "2,5" as two values and keeps the 2, without a word. Only the text of the file shows what was meant: [name of the setting] = '2,5'
local commas = {}
for line in (IsDuplicityVersion() and LoadResourceFile(GetCurrentResourceName(), 'config.lua') or ''):gmatch('[^\r\n]+') do      -- IsDuplicityVersion: true on the server
    local name, number = line:match('^%s*Config%.(%w+)%s*=%s*(%-?%d+,%d+)')
    if name then commas[name] = number end
end

local function wrong(name, what, now)
    local value = Config[name]
    if not IsDuplicityVersion() or commas[name] then return end                                            -- with a comma it has its own line, at the end
    print(('^3config.lua: Config.%s cannot be %s, it has to be %s. Until then it is %s.^7'):format(name, type(value) == 'table' and 'a list like this one' or ('"%s"'):format(tostring(value)), what, now))
end

local function number(name, usual, what, least, most)
    local value = tonumber(Config[name])
    local now = math.max(least, math.min(most or math.huge, value or usual))
    if Config[name] ~= nil and now ~= value then wrong(name, what, now) end
    Config[name] = now
end

-- One word, '' = none. It may be the number of a key.
local function word(name, usual, what)
    local value = Config[name]
    local text = (type(value) == 'string' or name == 'Key' and math.type(value) == 'integer') and tostring(value):gsub('^%s*/?', ''):gsub('%s+$', '') or value == false and '' or value == nil and usual
    -- FiveM gives everybody the permission "command.<name>" for a command that is open to all. "command.roadsignstaff" is how server.lua knows an admin.
    if not text or text:find('%s') or text:lower() == 'roadsignstaff' then
        wrong(name, what, usual == '' and 'none' or usual)
        text = usual
    end
    Config[name] = text
end

word('Command', 'roadsign', 'one word, but not "roadsignstaff", or everybody would be staff')
word('Key', '', "the name of a key in one word, for example 'F10' or 'PAGEUP'")
if Config.RemoveAfter == false then Config.RemoveAfter = 0 end
number('PerPlayer', 4, 'a number', 0)
number('Total', 60, 'a number', 0)
number('RemoveAfter', 30, 'a number of minutes', 0)
number('PageTime', 3, 'a number of seconds, 1 or more', 1)
number('Night', .5, 'a number from 0.2 to 1', .2, 1)

local BOOLEAN = { ['true'] = true, ['false'] = false }
local function said(name) return BOOLEAN[tostring(Config[name]):lower()] end                               -- nil: neither of the two

if Config.Everyone ~= nil and said('Everyone') == nil then wrong('Everyone', 'true or false', 'false') end
Config.Everyone = said('Everyone') == true

if Config.Tamper ~= nil and said('Tamper') == nil and (tonumber(Config.Tamper) or -1) < 0 then wrong('Tamper', 'a number of seconds, or false', 'false') end
Config.Tamper = said('Tamper') and 20 or math.max(0, tonumber(Config.Tamper) or 0)                         -- 0 = nobody may

if Config.Target ~= nil and Config.Target ~= 'auto' and said('Target') == nil then wrong('Target', "'auto' or false", "'auto'") end
Config.Target = said('Target') ~= false and 'auto'

local slow = Config.SlowTraffic
local strange = type(slow) ~= 'table'
for name, value in pairs(strange and {} or slow) do strange = strange or name ~= 'radius' and name ~= 'speed' or not tonumber(value) end
if slow == nil or said('SlowTraffic') ~= nil then
    Config.SlowTraffic = said('SlowTraffic') and {}
elseif strange then
    wrong('SlowTraffic', '{ radius = 45.0, speed = 30 }, or false', 'like that')
    Config.SlowTraffic = {}
end

-- The forbidden words, also in one text with commas, in a list within the list, or as names (fuck = true). In all these cases nothing at all was forbidden.
local words = {}
local function add(value)
    if type(value) == 'table' then
        for name, one in pairs(value) do add(type(name) == 'string' and one == true and name or one) end
    elseif type(value) == 'string' and value:find(',') then
        for one in value:gmatch('[^,]+') do words[#words + 1] = one:match('^%s*(.-)%s*$') end
    elseif value then
        words[#words + 1] = value
    end
end
if Config.BadWords == true then wrong('BadWords', "a list, for example { 'fuck', 'shit' }", 'empty') else add(Config.BadWords) end
Config.BadWords = words

for name, number in pairs(commas) do
    print(('^3config.lua: Config.%s cannot be "%s", it has to be written with a point: %s. Until then it is %s.^7'):format(name, number, (number:gsub(',', '.')), tostring(Config[name])))
end

-- An owner has not copied the English block of texts.lua but changed its two letters.
if not Texts.en and IsDuplicityVersion() then print('^3texts.lua: the English texts (Texts.en) are gone. They take the place of every line that another language does not have, so copy a block and do not change it.^7') end
Texts.en = Texts.en or {}
