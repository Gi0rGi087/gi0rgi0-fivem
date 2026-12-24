-- What the owner has written in config.lua, made usable. The server and every game read it here and come to the same. Whoever writes '5' or 'true' is understood,
-- and so is a list without its braces where it is clear what was meant. What nobody can use gets a value that works, and in doubt nobody gets a right.
-- The server console has a line for each mistake, also for those in texts.lua.

Settings = {}

local function say(text, ...) if IsDuplicityVersion() then print(('^3' .. text .. '^7'):format(...)) end end                         -- true on the server
local function row(names) return table.concat(names, ', ', 1, #names - 1) .. ' and ' .. names[#names] end
local function quoted(words) return "'" .. table.concat(words, "', '") .. "'" end

local function wrong(name, what, now)
    local value = Config[name]
    say('config.lua: Config.%s cannot be %s, it has to be %s. Until then it is %s.', name, type(value) == 'table' and 'a list' or ('"%s"'):format(tostring(value)), what, now)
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
    local text = (type(value) == 'string' or name ~= 'Command' and math.type(value) == 'integer') and tostring(value):gsub('^%s*/?', ''):gsub('%s+$', '') or value == false and '' or value == nil and usual
    -- FiveM gives everybody the permission "command.<name>" for a command that is open to all. "command.roofsignstaff" is how server.lua knows an admin.
    if not text or text:find('%s') or text:lower() == 'roofsignstaff' then
        wrong(name, what, usual == '' and 'none' or usual)
        text = usual
    end
    Config[name] = text
end

local BOOLEAN = { ['true'] = true, ['false'] = false }
local function said(name) return BOOLEAN[tostring(Config[name]):lower()] end                               -- nil: neither of the two

word('Command', 'roofsign', 'one word, but not "roofsignstaff", or everybody would be staff')
word('Key', '', "the name of a key in one word, for example 'F10' or 'PAGEUP'")
word('LightKey', '', "the name of a key in one word, for example 'F10' or 'PAGEUP'")
if said('Remember') ~= nil then Config.Remember = said('Remember') and 30 or 0 end
number('Remember', 30, 'a number of days', 0)
number('Night', .5, 'a number from 0.2 to 1', .2, 1)
if Config.Everyone ~= nil and said('Everyone') == nil then wrong('Everyone', 'true or false', 'false, so only players with one of Config.Jobs may put signs on') end
Config.Everyone = said('Everyone') == true

-- Jobs as an owner may write them: 'police', { 'police', 'sheriff' } or { police = 2 }. Returns { [name in small letters] = lowest grade }
local function jobs(list, where)
    local out = {}
    for name, grade in pairs(type(list) == 'table' and list or { list or nil }) do
        if type(name) == 'number' then name, grade = grade, grade and true end                              -- { 'police', 'ambulance' }
        local lowest = grade == true and 0 or tonumber(grade)                                               -- true = every grade
        if type(name) == 'string' and not name:find(',') and lowest then
            out[name:lower()] = lowest
        elseif grade then                              -- false = not this one. A right that was meant for the boss must not go to all
            say('config.lua: there is a mistake in %s (%s), so nobody gets a right by it. Write the jobs like { police = 2, ambulance = 0 }, the lowest grade as a number.',
                where, type(name) == 'table' and 'a brace too many' or ('"%s"'):format(tostring(name)))
        end
    end
    return out
end
Config.Jobs = jobs(Config.Jobs, 'Config.Jobs')

-- The words that nobody may write, also in one text with commas, in a list within the list, or as names (fuck = true).
local words, other = {}, 0
local function add(value)
    if type(value) == 'table' then
        for name, one in pairs(value) do add(type(name) == 'string' and one == true and name or one) end
    elseif type(value) == 'string' and value:find('[,;\n]') then
        for one in value:gmatch('[^,;\n]+') do if one:find('%S') then words[#words + 1] = one:match('^%s*(.-)%s*$') end end
    elseif type(value) == 'string' or type(value) == 'number' then
        words[#words + 1] = value
    elseif value then
        other = other + 1
    end
end
if type(Config.BadWords) == 'table' or type(Config.BadWords) == 'string' then
    add(Config.BadWords)
    if type(Config.BadWords) == 'string' then say('config.lua: Config.BadWords is a text and no list. It is read as { %s }.', quoted(words)) end
    if other > 0 then say('config.lua: Config.BadWords: %s left out.', other == 1 and 'one entry is no text and is' or other .. ' entries are no texts and are') end
elseif Config.BadWords then
    say('config.lua: Config.BadWords is no list, so no word is forbidden.')
end
Config.BadWords = words

-- The words of some jobs, one line for each group: { 'police', 'sheriff', jobs = { 'police' } }
local rules, lines, bare = Config.OnlyFor, {}, {}                                                           -- bare: words that stand outside the braces of a line
for _, rule in ipairs(type(rules) == 'table' and rules or { rules or nil }) do
    if type(rule) == 'table' then
        if rule.jobs == nil then say('config.lua: Config.OnlyFor: the line with "%s" names no jobs, so only staff may write it.', tostring(rule[1])) end
        lines[#lines + 1] = rule
    else
        bare[#bare + 1] = tostring(rule)
    end
end
if #bare > 0 then
    bare.jobs = type(rules) == 'table' and rules.jobs or nil
    if bare.jobs then
        say('config.lua: Config.OnlyFor: the inner braces are missing. It is read as one line: { { %s, jobs = ... } }', quoted(bare))
    else
        say("config.lua: Config.OnlyFor: no jobs are named for %s, so only staff may write that. Write it like { { 'police', 'sheriff', jobs = { 'police' } } }", quoted(bare))
    end
    lines[#lines + 1] = bare
end
for _, rule in ipairs(lines) do rule.jobs = jobs(rule.jobs, 'Config.OnlyFor') end
Config.OnlyFor = lines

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
    say('config.lua: Config.Language: there are no texts for "%s". Write one of these: %s. Until then they are English.', tostring(Config.Language), quoted(codes))
end

-- "%s" and "%d" stand where a command or a number comes. Translation programs like to make "% s" out of them, or lose them.
for code, texts in pairs(Texts) do
    for key, gap in pairs({ line = '%d', cleared = '%d', tip = '%s', tip_off = '%s' }) do
        local text = texts[key]
        if text and not (type(text) == 'string' and text:find(gap, 1, true) and pcall(string.format, text, gap == '%s' and '' or 1)) then
            say('texts.lua: "%s" of \'%s\' has to have %s in it, written exactly like this. A command or a number comes there.', key, code, gap)
        end
    end
end

-- The ready signs, on the server ---------------------------------------------------------------------------------------------------

local WHY = { too_long = 'it is too long for the sign', empty = 'it is empty, or the sign does not have its letters' }
local TAKEN = { light = 'switches the light', off = 'takes a sign off', clear = 'takes signs off' }          -- words of the command itself

-- One of the owner's: is there something that he did not want?
local function check(name, value)
    local sign, why = Signs.own(name, value)
    name = type(name) == 'string' and name or sign and sign.name or tostring(name)
    local function about(text, ...) say('config.lua: Config.Signs: "%s" ' .. text, name, ...) end
    if not sign then return about('cannot be used, %s.', WHY[why]) end
    if Words.bad(sign.lines) then return about('cannot be used, it has one of Config.BadWords in it.') end
    if TAKEN[sign.name] and Config.Command ~= '' then about('is a word of the command: /%s %s %s. Give this sign another name.', Config.Command, sign.name, TAKEN[sign.name]) end
    local missing = Signs.missing(value)
    if missing ~= '' then about('has letters that the sign does not have: %s. It shows %s.', missing, table.concat(sign.lines, ' / ')) end
    if type(value) ~= 'table' then return end
    local function known(what, list, names, text)
        if what ~= nil and not (type(what) == 'string' and list[what:lower()]) then about('has ' .. text .. ' "%s". There are only %s.', tostring(what), row(names)) end
    end
    known(value.shape, Shapes, Signs.SHAPES, 'the shape')
    known(value.colour or value.color, Colours, Signs.COLOURS, 'the colour')
    known(value.letters, Colours, Signs.COLOURS, 'letters in')
end

-- All ready signs that can be put on, by their names: { [name] = sign }
function Settings.ready()
    if Config.Signs and type(Config.Signs) ~= 'table' then say("config.lua: Config.Signs is no list. Write it like this: Config.Signs = { burger = { 'BURGERS', '24 HOURS' } }") end
    for _, name in ipairs(Signs.names()) do check(name, Config.Signs[name]) end
    local out = {}
    for _, sign in ipairs(Signs.ready(Settings.language() or 'en', function(name, why, language)
        say('texts.lua: the ready sign "%s" of \'%s\' cannot be used, %s. The English words stand there instead.', name, language, WHY[why])
    end)) do
        if not out[sign.name] and not Words.bad(sign.lines) then out[sign.name] = sign end
    end
    return out
end
