-- What the owner has written in config.lua, made usable. The server and every game read it here and come to the same. Whoever writes '5' or 'true' is understood. What
-- nobody can use gets a value that works, and in doubt nobody may change a price. The server console has a line for each mistake.

Settings = {}

local SERVER = IsDuplicityVersion()
function Settings.say(text, ...) if SERVER then print(('^3' .. text .. '^7'):format(...)) end end
local say = Settings.say

-- A quote or a bracket is missing: FiveM says where, leaves the whole file out and goes on with the next one.
if type(Config) ~= 'table' then
    say('config.lua cannot be read, so nothing of it counts. Further up the console says in which line the mistake is.')
    Config = {}
end
if type(Texts) ~= 'table' or type(Texts.en) ~= 'table' then
    say('texts.lua cannot be read, or the English texts (Texts.en) are gone. They take the place of every line that another language does not have.')
    Texts = type(Texts) == 'table' and Texts or {}
    Texts.en = {}
end

local BOOLEAN = { ['true'] = true, ['false'] = false }
local function said(name) return BOOLEAN[tostring(Config[name]):lower()] end                               -- nil: neither of the two
local function shown(value) return type(value) == 'table' and 'a list' or ('"%s"'):format(tostring(value)) end
local function wrong(name, what, now) say('config.lua: Config.%s cannot be %s, it has to be %s. Until then it is %s.', name, shown(Config[name]), what, now) end

-- "0,7" is no mistake for Lua: it reads two numbers and drops the second. So the server looks at the text of the file: does it have more numbers than settings?
local comma = {}                                       -- [setting] = there is one too many
local text = SERVER and LoadResourceFile(GetCurrentResourceName(), 'config.lua') or ''
text = text:gsub('%-%-%[(=*)%[.-%]%1%]', ''):gsub('%-%-[^\n]*', '')                                         -- not in the comments
for names, numbers in text:gmatch('(Config%.[%w%s.,]-)%s*=%s*(%d[%d%s.,]*)') do
    local function count(list) return select(2, list:gsub(',', '')) end
    for name in names:gmatch('Config%.(%w+)') do comma[name] = count(numbers) > count(names) end
end

-- One number: as it is if it fits, otherwise the usual one.
local function number(name, usual, least, most)
    local value = tonumber(Config[name])
    local fits = value ~= nil and value >= least and value <= most                                          -- 0/0 fits nowhere
    local now = fits and value or usual
    if comma[name] then
        say('config.lua: Config.%s: a number needs a point and no comma, like 0.7. Until then it is %s.', name, now)
    elseif Config[name] ~= nil and not fits then
        wrong(name, ('a number from %s to %s'):format(least, most), now)
    end
    Config[name] = now
end
number('Night', .6, .2, 1)

local digits = tonumber(Config.Decimals)
digits = digits and digits == digits and math.floor(math.max(0, math.min(3, digits))) or 2
if Config.Decimals ~= nil and digits ~= tonumber(Config.Decimals) then wrong('Decimals', 'a whole number from 0 to 3', digits) end
Config.Decimals = digits

-- How far a price may go. The normal one always lies in between.
local least, most = tonumber(Config.Least or .7), tonumber(Config.Most or 1.5)
if least and most and least > most then least, most = most, least end
local far = least and most and least >= 0 and least <= 1 and most >= 1
if comma.Least or comma.Most then
    say('config.lua: Config.Least, Config.Most: a number needs a point and no comma. Until then they are 0.7 and 1.5.')
elseif not far then
    say('config.lua: Config.Least, Config.Most cannot be %s and %s. The first is a number from 0 to 1, the second one from 1 on: so many times the normal price. Until then they are 0.7 and 1.5.', shown(Config.Least), shown(Config.Most))
end
if comma.Least or comma.Most or not far then least, most = .7, 1.5 end
Config.Least, Config.Most = least, most

-- Prices that move by themselves: false, or { every = minutes, step = share }
local market = Config.Market
if said('Market') ~= nil or market == nil then market = said('Market') and {} end
if market and type(market) ~= 'table' then
    wrong('Market', 'false or a list like { every = 30, step = 0.04 }', 'false, and the prices stay')
    market = nil
end
if market then
    local pointless = type(market[1]) == 'number'      -- { every = 30, step = 0,04 }: the 04 has no name
    if pointless then say('config.lua: Config.Market: a number needs a point and no comma, like step = 0.04. Until then the usual ones count.') end
    local function part(name, usual, fits, what)
        local value = tonumber(market[name])
        if value and fits(value) then return value end
        if market[name] ~= nil and not pointless then say('config.lua: Config.Market: %s cannot be %s, it has to be %s. Until then it is %s.', name, shown(market[name]), what, usual) end
        return usual
    end
    market = { every = part('every', 30, function(n) return n >= 1 and n < 1e6 end, 'a number of minutes, 1 or more'),
        step = part('step', .04, function(n) return n > 0 and n <= 1 end, 'a number above 0 and up to 1, and 0.04 is 4 percent') }
end
Config.Market = market or false

if Config.Ready ~= nil and said('Ready') == nil then wrong('Ready', 'true or false', 'true') end
Config.Ready = said('Ready') ~= false
if Config.Target ~= nil and Config.Target ~= 'auto' and said('Target') == nil then wrong('Target', "'auto' or false", "'auto'") end
Config.Target = said('Target') ~= false and 'auto'

-- The petrol script: 'auto', false = there is none, or the name of one
local petrol = Config.Petrol
if petrol == nil or said('Petrol') ~= nil then
    petrol = said('Petrol') ~= false and 'auto'
elseif type(petrol) ~= 'string' or not petrol:find('%S') then
    wrong('Petrol', "'auto', false or the name of a script", "'auto'")
    petrol = 'auto'
end
Config.Petrol = petrol and petrol:match('^%s*(.-)%s*$')

-- Jobs as an owner may write them: 'mechanic', { 'mechanic', 'police' } or { mechanic = 3 }. They become { [name in small letters] = lowest grade }.
local jobs = {}
for name, grade in pairs(type(Config.Jobs) == 'table' and Config.Jobs or { Config.Jobs or nil }) do
    if type(name) == 'number' then name, grade = grade, grade and true end
    local lowest = grade == true and 0 or tonumber(grade)                                                   -- true = every grade
    if type(name) == 'string' and not name:find(',') and lowest then
        jobs[name:lower():match('^%s*(.-)%s*$')] = lowest
    elseif grade then                                  -- false = not this one. A right that was meant for the boss must not go to all
        say('config.lua: Config.Jobs: %s has no lowest grade that is a number, so nobody gets a right by it. Write it like { mechanic = 3, police = 0 }.', shown(name))
    end
end
Config.Jobs = jobs

-- The command: one word, '' = none. FiveM gives everybody the permission "command.<name>" for a command that is open to all, and by "command.pricesignstaff" the server
-- knows an admin.
local command = Config.Command == nil and 'pricesign' or Config.Command == false and '' or Config.Command
command = type(command) == 'string' and command:gsub('^%s*/?', ''):gsub('%s+$', '') or nil
if not command or command:find('%s') or command:lower() == 'pricesignstaff' then
    wrong('Command', 'one word, but not "pricesignstaff", or everybody would be staff', '"pricesign"')
    command = 'pricesign'
end
Config.Command = command

-- What stands at the top
if Config.Name and type(Config.Name) ~= 'string' and type(Config.Name) ~= 'number' then
    wrong('Name', "a text, for example 'GROVE FUEL'", 'our picture')
    Config.Name = nil
end
Config.Name = Config.Name and tostring(Config.Name) or ''
local colour = Config.NameColour == nil and '3B1A6E' or tostring(Config.NameColour):match('^#?(%x%x%x%x%x%x)$')
if not colour then wrong('NameColour', "six digits as on web pages, for example 'A5121B'", "'3B1A6E'") end
Config.NameColour = colour or '3B1A6E'

-- The language of the texts. "pt-BR" is "pt". Only the server knows it, players hear it from there.
local function known(code)
    local short = code:match('^(%a%a)[-_]')
    return type(Texts[code]) == 'table' and code or short and type(Texts[short]) == 'table' and short or nil
end
function Settings.language()
    local code = tostring(Config.Language or 'auto'):lower()
    if code == 'auto' then code = GetConvar('txAdmin-version', '') ~= '' and GetConvar('txAdmin-locale', 'en'):lower() or 'en' end
    return known(code) or 'en'
end
if Config.Language and tostring(Config.Language):lower() ~= 'auto' and not known(tostring(Config.Language):lower()) then
    local codes = {}
    for code in pairs(Texts) do codes[#codes + 1] = tostring(code) end
    table.sort(codes)
    say("config.lua: Config.Language: there are no texts for %s. Write one of these: '%s'. Until then they are English.", shown(Config.Language), table.concat(codes, "', '"))
end

-- At the start of the server, when all files have been read ---------------------------------------------------------------------------

-- "%s" and "%d" stand where a name or a number comes. Translation programs like to make "% s" out of them.
local function gaps()
    for code, words in pairs(Texts) do
        for key, words_ in pairs(type(words) == 'table' and words or {}) do
            local gap = type(Texts.en[key]) == 'string' and Texts.en[key]:match('%%[sd]')
            if gap and not pcall(string.format, words_, gap == '%s' and '' or 1) then
                say("texts.lua: \"%s\" of '%s' has a mistake in its percent sign, it has to be %s. Until then the English text is used.", key, code, gap)
            end
        end
    end
end

-- Letters that the sign does not have are left out. The owner should not have to look for them.
local function letters(where, text, instead)
    local lost = {}
    for letter in tostring(text):gmatch(utf8.charpattern) do
        if letter:find('%S') and Print.clean(letter, true) == '' then lost[#lost + 1] = letter end
    end
    local left = Print.clean(text, true)
    if #lost > 0 then say('%s has letters that the sign does not have: %s. It shows %s.', where, table.concat(lost), left ~= '' and '"' .. left .. '"' or instead) end
end

function Settings.check()
    gaps()
    letters('config.lua: Config.Name', Config.Name, 'our picture')
    if type(Config.Unit) == 'string' then letters('config.lua: Config.Unit', Config.Unit, 'nothing there') end
    local code = Settings.language()
    for _, line in ipairs(Prices.lines) do
        if line.name then letters(('config.lua: Config.Lines: the name for %s'):format(line.fuel), line.name, 'the usual name') end
        if line.unit ~= tostring(Config.Unit) then letters(('config.lua: Config.Lines: the unit for %s'):format(line.fuel), line.unit, 'nothing there') end
        if not line.name and Texts[code][line.fuel] then letters(("texts.lua: \"%s\" of '%s'"):format(line.fuel, code), Texts[code][line.fuel], 'the English word') end
    end
    if not LoadResourceFile(GetCurrentResourceName(), 'pictures/gi0_head.png') then
        for _, file in ipairs({ 'pictures/gi0_head.jpg', 'pictures/gi0_head.jpeg', 'pictures/gi0_head.webp', 'pictures/gi0_head.png.png' }) do
            if LoadResourceFile(GetCurrentResourceName(), file) then say('%s: the game takes only a PNG here, and it has to be called pictures/gi0_head.png.', file) end
        end
    end
end
