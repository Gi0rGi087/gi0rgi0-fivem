-- The owner's settings out of config.lua, as the script uses them. What cannot be right is named in the console of the server, one line for each mistake. Until it is
-- changed the careful value counts: nobody gets a right by mistake, and nothing that is kept is thrown away.

Settings = { wrong = {} }                              -- wrong = the lines for the console

local function complain(text, ...) Settings.wrong[#Settings.wrong + 1] = text:format(...) end
local function written(value) return type(value) == 'string' and ("'%s'"):format(value) or tostring(value) end

-- Lua reads "2,5" as two values and keeps the 2. Only the text of the file tells that somebody meant two and a half.
local commas = {}
if IsDuplicityVersion() then                           -- on the server
    for line in (LoadResourceFile(GetCurrentResourceName(), 'config.lua') or ''):gmatch('[^\r\n]+') do
        local name, whole, rest = line:match('^%s*Config%.(%w+)%s*=%s*(%-?%d+),(%d+)')
        if name then
            commas[name] = true
            complain('Config.%s = %s,%s: write the number with a point, %s.%s. Lua reads only the %s.', name, whole, rest, whole, rest, whole)
        end
    end
end

-- A number between two others. careful = what counts if it is none, after = what this value means
local function number(name, otherwise, least, most, careful, after)
    local value = Config[name]
    if value == nil then return otherwise end
    local n, what = tonumber(value), nil
    if not n then n, what = careful or otherwise, 'is no number'
    elseif n < least then n, what = least, 'is too small'
    elseif not (n <= most) then n, what = most, 'is too large' end
    if what and not commas[name] then complain('Config.%s = %s %s. It counts as %g%s.', name, written(value), what, n, after or '') end
    return n
end

-- true or false. Lua takes every word in quotation marks for true, also 'false'. careful = what counts then. Without it the word itself does.
local NO = { no = true, off = true, ['false'] = true, ['0'] = true }
local function switch(name, otherwise, careful)
    local value = Config[name]
    if value == nil then return otherwise end
    if type(value) == 'boolean' then return value end
    if careful == nil then careful = not NO[tostring(value):lower()] end
    complain('Config.%s = %s: write true or false, without quotation marks. It counts as %s.', name, written(value), tostring(careful))
    return careful
end

Settings.everyone = switch('Everyone', false, false)
Settings.ownCar = switch('OwnCar', true, false)
Settings.keep = switch('Keep', true)
Settings.perCar = math.floor(number('PerCar', 8, 1, 40))
Settings.forget = number('Forget', 90, 0, 36500, 0, ', so nothing is forgotten')
Settings.distance = number('Distance', 120, 10, 400) + 0.0
Settings.limits = { smallest = number('Smallest', .08, .03, 2) }                        -- metres along the longer side
Settings.limits.largest = number('Largest', math.max(3, Settings.limits.smallest), Settings.limits.smallest, 8)

-- [name in small letters] = lowest grade. { mechanic = 0 }, { 'mechanic', 'tuner' } or 'mechanic'. true = from the lowest grade on, false = not this one
Settings.jobs = {}
do
    local jobs = Config.Jobs or {}
    if type(jobs) == 'string' then jobs = { jobs } end
    if type(jobs) ~= 'table' then
        complain('Config.Jobs = %s is no list of jobs, for example { mechanic = 0 }. No job counts.', written(jobs))
        jobs = {}
    end
    for name, grade in pairs(jobs) do
        if type(name) == 'number' then name, grade = grade, 0 end
        local lowest = grade == true and 0 or tonumber(grade)
        if type(name) ~= 'string' then complain('Config.Jobs: %s is no name of a job. It does not count.', written(name))
        elseif lowest then Settings.jobs[name:lower()] = lowest
        elseif grade then complain('Config.Jobs: the grade of %s is %s and has to be a number, for example %s = 0. This job does not count.', name, written(grade), name) end
    end
end

-- '' = none
do
    local command = Config.Command == nil and 'stickers' or Config.Command or ''
    local word = type(command) == 'string' and command:gsub('^/', '') or nil
    if not word or word:find('%s') then
        complain('Config.Command = %s has to be one word. It counts as \'stickers\'.', written(command))
        word = 'stickers'
    end
    Settings.command = word
end
local function word(name, what)
    local value = Config[name] or ''
    if type(value) == 'string' then return value end
    complain('Config.%s = %s is no %s. There is none.', name, written(value), what)
    return ''
end
Settings.key, Settings.item = word('Key', "key, for example 'F9'"), word('Item', "item, for example 'stickers'")

-- [number of the game] = true
Settings.leaveFree = {}
do
    local list = Config.LeaveFree or {}
    if tonumber(list) then list = { list } end
    if type(list) ~= 'table' then
        complain('Config.LeaveFree = %s is no list of numbers, for example { 10000, 10001 }. It does not count.', written(list))
        list = {}
    end
    for _, n in pairs(list) do
        if tonumber(n) then Settings.leaveFree[math.floor(tonumber(n))] = true else complain('Config.LeaveFree: %s is no number. It does not count.', written(n)) end
    end
end

-- 'de', and also 'de-DE'. Nothing: texts.lua does not have it.
local function known(code)
    code = tostring(code):lower()
    if Texts[code] then return code end
    local short = code:match('^(%l%l)[-_]')
    return Texts[short or ''] and short or nil
end
-- The language of the server. 'auto' = the one of txAdmin, as it is at this moment
local function auto() return Config.Language == nil or tostring(Config.Language):lower() == 'auto' end
function Settings.language()
    if not auto() then return known(Config.Language) or 'en' end
    return GetConvar('txAdmin-version', '') ~= '' and known(GetConvar('txAdmin-locale', 'en')) or 'en'
end
if not auto() and not known(Config.Language) then complain('Config.Language = %s: texts.lua has no such language. It counts as \'en\'.', written(Config.Language)) end
