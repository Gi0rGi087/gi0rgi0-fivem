-- What the server and all games have to agree on: the colours, how it flashes, how it sounds, the command, the keys and the arm. The players' games go by
-- this, and the server says so when something in config.lua cannot be.
Colours = { 'blue', 'red', 'amber', 'green', 'white' }

local known = {} for _, colour in ipairs(Colours) do known[colour] = true end
local function warn(text) if IsDuplicityVersion() then print(('^3config.lua: %s^7'):format(text)) end end             -- true on the server
local function shown(value) return type(value) == 'table' and 'a list' or ('"%s"'):format(tostring(value)) end

-- The flash: on, off, on, off ... in milliseconds ----------------------------------------------------------------------------------
local RHYTHMS = { single = { 220, 480 }, double = { 120, 90, 120, 370 }, triple = { 90, 80, 90, 80, 90, 370 } }

Rhythm = type(Config.Flash) == 'string' and RHYTHMS[Config.Flash:lower()] or type(Config.Flash) == 'table' and Config.Flash or {}

local round = 0                                        -- how long one round takes
for _, ms in ipairs(Rhythm) do round = type(ms) == 'number' and ms >= 20 and round + ms or -math.huge end
if #Rhythm % 2 == 1 or round < 100 then
    Rhythm = RHYTHMS.double
    if Config.Flash ~= nil then
        warn("Config.Flash cannot be like that, so it flashes double. Write 'single', 'double' or 'triple', or pairs of numbers, on and off, each 20 or more.")
    end
end

-- The sound: for each colour that has one its name, and the set that it comes from. 0 = the game's own ------------------------------
local SHORT = { wail = 'VEHICLES_HORNS_SIREN_1', yelp = 'VEHICLES_HORNS_SIREN_2', warning = 'VEHICLES_HORNS_POLICE_WARNING' }

Sounds = {}

local wrong = {}
local function no(what)
    what = shown(what)
    for _, one in ipairs(wrong) do if one == what then return end end
    wrong[#wrong + 1] = what
end

-- 'wail', or the whole name of a sound, or a name and its set. true = the usual one, and that one also stands in for a word that is none.
local function sound(value, colour)
    if type(value) == 'table' and type(value[1]) == 'string' then return { value[1], type(value[2]) == 'string' and value[2] or 0 } end
    local name = value == true and SHORT.wail or type(value) == 'string' and (SHORT[value:lower()] or value:find('_') and value)
    if not name then no(type(value) == 'table' and colour or value) end
    return { name or SHORT.wail, 0 }
end

local WORDS = { ['true'] = true, ['false'] = false }
local function meant(value)                            -- 'false' in quotation marks is false as well
    local word = WORDS[tostring(value):lower()]
    if word == nil then return value end
    return word
end

local wanted = meant(Config.Sound)
if wanted == true or type(wanted) == 'string' then wanted = { blue = wanted, red = wanted } end
for colour, value in pairs(type(wanted) == 'table' and wanted or {}) do
    if type(colour) == 'number' then colour, value = value, true end                                                  -- { 'blue', 'red' }
    value = meant(value)
    local name = type(colour) == 'string' and colour:lower()
    if not known[name] then no(colour) elseif value then Sounds[name] = sound(value, colour) end
end
if #wrong > 0 then
    warn(("Config.Sound: there is no %s. It gives colours a sound, for example { blue = 'wail', red = 'yelp' }: 'wail', 'yelp', 'warning', or the name of a sound of the game."):format(table.concat(wrong, ', ')))
end

-- The command, the keys and the arm ------------------------------------------------------------------------------------------------
-- One word, '' = none. A number is the key with that number. other = what counts if he has written nothing, or nothing that can be one.
local function word(value, other, mistake)
    if value == nil then return other end
    local text = (type(value) == 'string' or math.type(value) == 'integer') and tostring(value):gsub('^%s*/?', ''):gsub('%s+$', '') or value == false and ''
    if text and not text:find('%s') then return text end
    warn(mistake:format(shown(value)))
    return other
end

Command = word(Config.Command, 'roofsiren', 'Config.Command cannot be %s, a command is one word. Until then it is /roofsiren.')
-- Without the usual key: players keep the first one they get, and then they would never hear of the right one.
Key = word(Config.Key, '', "Config.Key cannot be %s. A key is one word, for example 'J' or 'PAGEUP'. Until then there is none.")
SoundKey = word(Config.SoundKey, '', "Config.SoundKey cannot be %s. A key is one word, for example 'U' or 'PAGEUP'. Until then there is none.")

local arm = Config.Arm == nil and 'true' or tostring(Config.Arm):lower()
Arm = arm ~= 'false'
if arm ~= 'true' and arm ~= 'false' then warn(('Config.Arm cannot be %s, only true or false. Until then it is true.'):format(shown(Config.Arm))) end
