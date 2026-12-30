-- The server knows which street has banners and decides everything: who may hang them, and which pictures are on today. The game of an admin only finds the
-- lamp posts, and whatever it sends is looked at again here. A street that hangs is stored, so after a restart nobody has to look for lamps.

Banners = {
    streets = {}, most = 1,                            -- [number] = street, and how many there may be
    show = { set = 'auto', up = true },                -- the set that somebody has chosen, or 'auto' = by the date; and whether the banners hang at all
    today = 'own',                                     -- the set of this day
}

local streets, show, number = Banners.streets, Banners.show, 0                                              -- number: the last one that a street got
local seasons, untill = {}, nil                        -- the seasons of the config; the last day of the one that is on, as text
local last, asked = {}, {}                             -- for each player: when he did what, and whether he is choosing
local aside = {}                                       -- stored streets that this edition cannot use: they stay in the file as they are

local POSTS, NEAR, REACH = 200, 80.0, 400.0            -- posts of one street; metres to a post of the same street, metres to a street that he may hang
local MONTHS = { 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December' }
local SIDES, SHAPES = { both = true, road = true, walk = true }, { a = true, b = true }

-- The owner's settings, also when he has written them a little differently or left one out.
local function shown(value) return type(value) == 'table' and 'a list' or ('"%s"'):format(tostring(value)) end

-- Lua reads "5,5" as two values and keeps the 5, without a word. Only the text of the file shows what was meant.
for name, number in ('\n' .. (LoadResourceFile(GetCurrentResourceName(), 'config.lua') or '')):gmatch('\n%s*Config%.(%w+)%s*=%s*(%-?%d+,%d+)') do
    print(('^3Config.%s cannot be "%s", it has to be written with a point: %s.^7'):format(name, number, (number:gsub(',', '.'))))
end

-- One word, '' = none. FiveM gives everybody the permission "command.<name>" for a command that is open to all, and by "command.bannersstaff" we know an admin.
local COMMAND = type(Config.Command) == 'string' and Config.Command:gsub('^%s*/?', ''):gsub('%s+$', '') or Config.Command == false and ''
    or (Config.Command == nil or Config.Command == true) and 'banners'
if not COMMAND or COMMAND:find('%s') or COMMAND:lower() == 'bannersstaff' then
    print(('^3Config.Command cannot be %s, it has to be one word, but not "bannersstaff", or everybody would be staff. Now it is /banners.^7'):format(shown(Config.Command)))
    COMMAND = 'banners'
end
local SHIFT = math.floor((tonumber(Config.ClockShift) or 0) * 3600)
if Config.ClockShift ~= nil and not tonumber(Config.ClockShift) then print('^3Config.ClockShift has to be a number of hours, for example 2 or -5. Now it is 0.^7') end
local far = tonumber(Config.Distance == nil and 350 or Config.Distance)
if not far or far < 50 or far > 1000 then print(('^3Config.Distance has to be a number of metres, 50 to 1000. Now it is %d.^7'):format(math.max(50, math.min(1000, far or 350)))) end
local LENGTH = tonumber(Config.Length == nil and 300 or Config.Length)
if not LENGTH or LENGTH <= 0 or LENGTH > 600 then
    LENGTH = LENGTH and LENGTH > 600 and 600 or 300
    print(('^3Config.Length has to be a number of metres, 600 at most. Now it is %d.^7'):format(LENGTH))
end
local JOBS = {}                                                                                             -- [name in small letters] = lowest grade
for name, grade in pairs(type(Config.Jobs) == 'table' and Config.Jobs or { Config.Jobs or nil }) do
    if type(name) == 'number' then name, grade = grade, 0 end                                               -- { 'police', 'mayor' }
    local lowest = grade == true and 0 or tonumber(grade)                                                    -- true = every grade
    if type(name) == 'string' and lowest and not name:find(',') then
        JOBS[name:lower():match('^%s*(.-)%s*$')] = lowest
    elseif grade then                                  -- false = not this one
        print(('^3Config.Jobs: %s cannot be read. Write each job by itself, with its lowest grade as a number: { police = 4, mayor = 0 }. Now nobody may hang banners because of it.^7'):format(shown(name)))
    end
end

-- The language of the texts, or nothing if we have none for it. "pt-BR" is "pt".
local function language()
    local code = tostring(Config.Language or 'auto'):lower()
    if code == 'auto' then code = GetConvar('txAdmin-version', '') ~= '' and GetConvar('txAdmin-locale', 'en'):lower() or 'en' end
    local short = code:match('^(%a%a)[-_]')
    return Texts[code] and code or short and Texts[short] and short or nil
end
if not language() and tostring(Config.Language):lower() ~= 'auto' then
    local codes = {}
    for code in pairs(Texts) do codes[#codes + 1] = code end
    table.sort(codes)
    print(('^3Config.Language: there are no texts for %s. Write one of these: %s. Now they are English.^7'):format(shown(Config.Language), table.concat(codes, ', ')))
end

-- Players ------------------------------------------------------------------------------------------------------------------------

function Banners.say(player, event, ...) TriggerClientEvent('gi0rgi0_banners:' .. event, player, ...) end

local say = Banners.say

-- Has he done this within so many milliseconds? If not, it counts from now on.
local function again(player, what, wait)
    local his, now = last[player] or {}, GetGameTimer()
    if his[what] and now - his[what] < wait then return true end
    his[what], last[player] = now, his
    return false
end

-- Without colours and line breaks: a name must not be able to write lines of its own into the console.
function Banners.clean(text) return (Words.shown(text):gsub('[%c%^~<>]', '')) end

-- Who has done it, for the console: a player, the console itself or another script.
function Banners.who(player)
    if type(player) == 'string' then return player end
    return player == 0 and 'The console' or ('%s (%d)'):format(Banners.clean(GetPlayerName(player) or '?'), player)
end

-- What a player's game says. Events that another script on the server makes up do not count. A changed game can send things that we cannot read, a function
-- in the place of a text for example: then nothing happens, and once a minute the console says whose game it was.
function Banners.listen(event, fn)
    RegisterNetEvent('gi0rgi0_banners:' .. event, function(...)
        local player = tonumber(source)
        if not player or player <= 0 then return end
        local ok, problem = pcall(fn, player, ...)
        if not ok and not again(player, 'broken', 60000) then
            print(('Something from the game of %s could not be read: %s'):format(Banners.who(player), problem))
        end
    end)
end

-- By permission, not by job. An admin who may use every command also has "command.bannersstaff".
function Banners.staff(player)
    return player == 0 or (IsPlayerAceAllowed(player, 'banners.use') or IsPlayerAceAllowed(player, 'command.bannersstaff')) and true or false
end

local function may(player)
    if Banners.staff(player) then return true end
    local job, grade = Bridge.job(player)
    local lowest = job and JOBS[job:lower()]
    return lowest ~= nil and (tonumber(grade) or 0) >= lowest
end

-- Why he cannot do anything now, or nothing. what, wait: how often he may ask for it
function Banners.refuse(player, what, wait)
    if again(player, what or 'action', wait or 1000) then return 'quick' end
    if not may(player) then return 'no_right' end
    if Bridge.helpless(player) then return 'not_now' end
end

local listen, refuse, who = Banners.listen, Banners.refuse, Banners.who

-- Metres from this player to the nearest post of a street
function Banners.away(player, street)
    local ped = GetPlayerPed(player)
    if not ped or ped == 0 then return math.huge end
    local his, best = GetEntityCoords(ped), math.huge
    for _, lamp in ipairs(street.lamps) do best = math.min(best, (his.x - lamp[1]) ^ 2 + (his.y - lamp[2]) ^ 2) end
    return math.sqrt(best)
end

-- Streets ------------------------------------------------------------------------------------------------------------------------

-- By number, as a list of its own: whoever hears of a change may change something in the same moment.
function Banners.all()
    local out = {}
    for _, street in pairs(streets) do out[#out + 1] = street end
    table.sort(out, function(a, b) return a.id < b.id end)
    return out
end

-- A number between two others, rounded, or nothing. NaN is not equal to itself.
local function between(n, low, high, places)
    if type(n) ~= 'number' or n ~= n or n < low or n > high then return nil end
    return tonumber(('%.' .. places .. 'f'):format(n))
end

local function whole(n, low, high) return math.type(n) == 'integer' and n >= low and n <= high and n or nil end

-- One post, in the order of Street.LAMP
local function lampOf(data)
    if type(data) ~= 'table' then return nil end
    local far = 20000                                  -- metres; the map ends long before
    local lamp = {
        between(data[1], -far, far, 3), between(data[2], -far, far, 3), between(data[3], -far, far, 3), between(data[4], -far, far, 2),
        between(data[5], -.5, .5, 4), between(data[6], -.5, .5, 4), between(data[7], 0, 2, 3), between(data[8], 0, 30, 2), between(data[9], 0, 30, 2),
        whole(data[10], -2 ^ 31, 2 ^ 32), whole(data[11], 0, 3), whole(data[12], 1, 2),
    }
    for n = 1, #Street.LAMP do if lamp[n] == nil then return nil end end
    return lamp
end

-- Where he stood when he hung the street: from there its lamps can be looked for once more. Or nothing
local function placeOf(at)
    if type(at) ~= 'table' then return nil end
    local x, y, z = between(at.x, -20000, 20000, 2), between(at.y, -20000, 20000, 2), between(at.z, -20000, 20000, 2)
    return x and y and z and { x = x, y = y, z = z } or nil
end

-- A name as it may stand on the screen: 40 letters, no colours, none of the forbidden words. Cut first: to look through the 40,000 spaces of a changed game
-- would take the server seconds.
function Banners.name(text)
    text = Banners.clean(text:sub(1, 400)):match('^%s*(.-)%s*$')
    text = text:sub(1, (utf8.offset(text, 41) or #text + 1) - 1)
    return text ~= '' and not Words.bad(text) and text or '?'
end

-- A street out of what a game or the store says, or nil and what is wrong with it.
function Banners.make(data)
    if type(data) ~= 'table' or type(data.lamps) ~= 'table' or type(data.name) ~= 'string' then return nil, 'failed' end
    local street = {
        name = Banners.name(data.name), lamps = {}, every = whole(data.every, 1, 3), up = between(data.up, -3, 3, 2),
        sides = SIDES[data.sides] and data.sides, shape = SHAPES[data.shape] and data.shape, at = placeOf(data.at),
    }
    if not (street.every and street.up and street.sides and street.shape) then return nil, 'failed' end
    for _, lamp in pairs(data.lamps) do
        local read = lampOf(lamp)
        if not read or #street.lamps >= POSTS then return nil, 'failed' end
        street.lamps[#street.lamps + 1] = read
    end
    if #street.lamps == 0 or #Street.banners(street) == 0 then return nil, 'no_lamps' end
    return street
end

-- From the first post to the last one, as the crow flies
local function long(street)
    local far = 0
    for _, a in ipairs(street.lamps) do
        for _, b in ipairs(street.lamps) do far = math.max(far, (a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2) end
    end
    return math.sqrt(far)
end

-- The name of the set that belongs into this street now, and whether its banners hang.
function Banners.pick() return show.set == 'auto' and Banners.today or show.set end
function Banners.hangs() return show.up end
function Banners.files(_, set) return Sets.list[set] end

-- What a street is, for the store and for the games of the players.
function Banners.data(street)
    return { id = street.id, name = street.name, lamps = street.lamps, at = street.at, every = street.every, sides = street.sides, shape = street.shape, up = street.up }
end

-- For the games of the players. street.shows is what everybody has been told: only "told" and "refresh" change it, and both tell everybody.
local function forPlayers(street)
    local data = Banners.data(street)
    data.pictures, data.at = Banners.files(street, street.shows), nil
    return data
end

-- One event for scripts of the owner: what has happened, the street, the set that hangs there, and the player (0 = the date, the console or a script).
local function tell(what, street, player)
    TriggerEvent('gi0rgi0_banners:changed', what, street.name, Banners.pick(street), type(player) == 'number' and player or 0)
end

function Banners.save()
    local list = {}
    for n, street in ipairs(Banners.all()) do list[n] = Banners.data(street) end
    SetResourceKvp('streets', json.encode({ version = 1, number = number, streets = list, aside = #aside > 0 and aside or nil }))
end

-- Tells everybody about a street: 'hung', 'up', 'down' or 'gone'.
function Banners.told(street, what, player)
    street.shows = Banners.pick(street)
    say(-1, 'street', street.id, what ~= 'gone' and Banners.hangs(street) and forPlayers(street) or false, what)
    tell(what, street, player)
end

function Banners.remove(street, player)
    streets[street.id] = nil
    Banners.told(street, 'gone', player)
end

local function saveShow() SetResourceKvp('show', json.encode(show)) end

-- The switch for all of them. Who changes with it is told to everybody. but: this one is not, because more has changed there.
local function switch(up, player, but)
    local before = {}
    for id, street in pairs(streets) do before[id] = Banners.hangs(street) end
    show.up = up
    saveShow()
    for _, street in ipairs(Banners.all()) do
        if street ~= but and Banners.hangs(street) ~= before[street.id] then Banners.told(street, up and 'up' or 'down', player) end
    end
end

-- Does this street hang already? Then the new choice takes its place.
function Banners.find(street, player)
    for id, other in pairs(streets) do
        if other.name == street.name and Banners.away(player, other) < NEAR then return id end
    end
end

-- A new street, or one that hangs already with another choice. Returns why not, or nothing.
function Banners.add(street, player)
    street.id = street.id or Banners.find(street, player)
    if not street.id then
        for _, other in ipairs(Banners.all()) do
            if #Banners.all() >= Banners.most then Banners.remove(other, player) end
        end
        number = number + 1
        street.id = number
    end
    streets[street.id] = street
    if not show.up then switch(true, player, street) end
    Banners.told(street, 'hung', player)
    Banners.save()
    local all, posts = Street.banners(street)
    print(('%s has hung banners in %s: %d posts, %d banners.'):format(who(player), street.name, posts, #all))
end

-- Down for everybody, or up again. The streets stay known. Returns false if there is none.
function Banners.raise(up, player)
    if not next(streets) then return false end
    if show.up == up then return true end
    switch(up, player)
    print(('%s has %s.'):format(who(player), up and 'hung the banners up again' or 'taken the banners down'))
    return true
end

-- Something has changed: streets that show other pictures now get them. quiet: nobody has to hear of it, because something else follows.
function Banners.refresh(player, quiet)
    for _, street in ipairs(Banners.all()) do
        local set = Banners.pick(street)
        if set ~= street.shows then
            street.shows = set
            if Banners.hangs(street) and not quiet then
                say(-1, 'pictures', street.id, Banners.files(street, set))
                tell('pictures', street, player)
            end
        end
    end
end

-- Which pictures? 'auto' or the name of a set
function Banners.use(set, player, quiet)
    if show.set == set then return end
    show.set = set
    saveShow()
    print(('%s has set the pictures to %s.'):format(who(player), set == 'auto' and ('the date, today that is %s'):format(Banners.today) or set))
    Banners.refresh(player, quiet)
end

-- An admin has hung a street and chosen this set in his list.
function Banners.chosen(_, set, player) Banners.use(set, player, true) end

-- What is meant by "christmas", "Christmas" or "auto"? Or nothing.
function Banners.set(name)
    name = type(name) == 'string' and name:lower()
    return name and (name == 'auto' or Sets.list[name] and #Sets.list[name] > 0) and name or nil
end

-- The day ------------------------------------------------------------------------------------------------------------------------

local function words(year, month, day) return ('%d %s %d'):format(day, MONTHS[month], year) end

-- Year, month, day, hour and minute of now, by the clock that the owner wants
function Banners.now()
    local now, out = os.time() + SHIFT, {}
    for n, part in ipairs({ '%Y', '%m', '%d', '%H', '%M' }) do out[n] = tonumber(os.date(part, now)) end
    return table.unpack(out)
end

-- Which set belongs to this day? The players hear of it if it is another one. Returns the day as text.
local function look()
    local year, month, day = Banners.now()
    local name, y, m, d = Calendar.on(seasons, year, month, day)
    local before = Banners.today
    Banners.today, untill = name or 'own', name and words(y, m, d)
    if before ~= Banners.today and show.set == 'auto' then
        print(('From today on the banners show %s%s.'):format(name or 'your own pictures', untill and ', until ' .. untill or ''))
    end
    Banners.refresh(0)
    return words(year, month, day)
end

-- What players ask for -------------------------------------------------------------------------------------------------------------

-- His game has started: all streets. If the clock has changed something since the last look, everybody hears of it now, not only he.
listen('hello', function(player)
    if again(player, 'hello', 3000) then return end
    Banners.refresh(0)
    local list = {}
    for _, street in ipairs(Banners.all()) do if Banners.hangs(street) then list[#list + 1] = forPlayers(street) end end
    say(player, 'list', language() or 'en', list, COMMAND)
end)

-- He is choosing: his next "hang" is an answer. more: what it is about, id = this street changes
function Banners.asks(player, more) asked[player] = more end

-- He wants to choose: his game looks for the lamp posts. It gets the sets, and what was chosen the last time. more: something for his game besides that
function Banners.choose(player, more)
    if #Sets.names() == 1 and #Sets.list.own == 0 then return say(player, 'say', 'no_pictures') end
    Banners.asks(player, more or {})
    local before, near = nil, math.huge
    for _, street in ipairs(Banners.all()) do
        local metres = Banners.away(player, street)
        if not before or metres < near then before, near = street, metres end
    end
    say(player, 'choose', {
        more = more, set = more and more.set or show.set, today = Banners.today, sets = Sets.list, length = LENGTH, alone = Banners.most == 1,
        before = before and { id = before.id, name = before.name, every = before.every, sides = before.sides, shape = before.shape, up = before.up, set = before.set, near = near < NEAR } or nil,
    })
end

-- He has pressed Enter.
listen('hang', function(player, data)
    local function no(why) say(player, 'answer', 'hang', why) end
    local why = refuse(player, 'hang')
    if why then return no(why) end
    if not asked[player] then return no('failed') end
    local street, wrong = Banners.make(data)
    if not street then return no(wrong) end
    local set = Banners.set(data.set)
    if not set or street.lamps and long(street) > LENGTH + 60 then return no('failed') end
    if Banners.away(player, street) > REACH then return no('too_far') end
    if #Sets.list[set == 'auto' and Banners.today or set] == 0 then return no('no_pictures') end
    if asked[player].id then
        if not streets[asked[player].id] then return no('failed') end                                       -- somebody has taken it away in the meantime
        street.id = asked[player].id
    end
    Banners.chosen(street, set, player)
    local full = Banners.add(street, player)
    if not full then asked[player] = nil end
    no(full)                                           -- nothing: all is well
end)

AddEventHandler('playerDropped', function()
    local player = tonumber(source)
    last[player], asked[player] = nil, nil
end)

-- The command ---------------------------------------------------------------------------------------------------------------------

function Banners.open(player) Banners.choose(player) end                                                    -- the command alone

local function status()
    for _, street in ipairs(Banners.all()) do
        local all, posts = Street.banners(street)
        print(('%s: %d posts, %d banners, %s.'):format(street.name, posts, #all, Banners.hangs(street) and 'they show ' .. Banners.pick(street) or 'taken down'))
    end
    print(('Pictures: %s. %s set auto, %s set %s | %s off, %s on'):format(show.set == 'auto' and ('by the date, today %s'):format(Banners.today) or show.set,
        COMMAND, COMMAND, table.concat(Sets.names(), ' / '), COMMAND, COMMAND))
end

if COMMAND ~= '' then
    RegisterCommand(COMMAND, function(player, args)
        local function answer(key, value)
            if player ~= 0 then return say(player, 'say', key, value) end
            if key == 'nothing' then print('No banners hang yet. An admin has to stand in the street and type /' .. COMMAND .. '.') end
            if key == 'which_set' then print('These sets of pictures exist: ' .. value) end
        end
        local why = player ~= 0 and refuse(player)
        if why then return answer(why) end
        local word = (args[1] or ''):lower()
        if word == '' then
            if player == 0 then return status() end
            return Banners.open(player)
        elseif word == 'off' or word == 'on' then
            if not Banners.raise(word == 'on', player) then return answer('nothing', COMMAND) end
            return answer(word == 'on' and 'up_again' or 'down')
        end
        local set = Banners.set(word == 'set' and args[2] or word)                                                -- "banners christmas" means the same
        if not set then return answer('which_set', 'auto, ' .. table.concat(Sets.names(), ', ')) end
        Banners.use(set, player)
        if set == 'auto' then answer('now_auto', Banners.today) else answer('now_shows', set) end
    end, false)
end

-- For other scripts: README, "For your other scripts". --------------------------------------------------------------------------

function Banners.script() return ('The script %s'):format(GetInvokingResource() or GetCurrentResourceName()) end

exports('Set', function(name)
    Banners.start()
    local set = Banners.set(name)
    if not set then return false, 'no_set' end
    Banners.use(set, Banners.script())
    return true
end)

exports('Show', function(up)
    Banners.start()
    if not Banners.raise(up ~= false, Banners.script()) then return false, 'nothing' end
    return true
end)

exports('Get', function()
    Banners.start()
    local street = Banners.all()[1]
    local out = { set = show.set, shows = Banners.pick(street), hangs = street ~= nil and Banners.hangs(street) }
    if street then
        local all, posts = Street.banners(street)
        out.street, out.posts, out.banners = street.name, posts, #all
    end
    return out
end)

-- The start -----------------------------------------------------------------------------------------------------------------------

if not LoadResourceFile(GetCurrentResourceName(), 'stream/gi0_banners.ytyp') then
    print('^1The 3D objects are missing: there is nothing in the folder "stream". Take the ZIP from the Releases page, not the source code.^7')
end

-- An owner has not copied the English block of texts.lua but changed its two letters.
if not Texts.en or not Texts.en.title then
    print('^3texts.lua: the English texts (Texts.en) are gone. They take the place of every line that another language does not have, so copy a block and do not change it.^7')
end
Texts.en = Texts.en or {}

-- "%s" and "%d" stand where a name or a number comes. Translation programs like to make "% s" out of them.
local function gaps(text)
    local out = {}
    for sign in text:gmatch('%%.?') do out[#out + 1] = sign end
    return table.concat(out, ' ')
end
for code, list in pairs(Texts) do
    for key, text in pairs(list) do
        if Texts.en[key] and gaps(text) ~= gaps(Texts.en[key]) then
            print(("texts.lua: \"%s\" of '%s' has to have %s in it, where the name or the number comes."):format(key, code, gaps(Texts.en[key])))
        end
    end
end

-- What has been stored. A text that cannot be read is kept beside it, so that nothing is lost.
function Banners.stored(key)
    local text = GetResourceKvpString(key)
    if not text or text == '' then return {} end
    local ok, value = pcall(json.decode, text)
    if ok and type(value) == 'table' then return value end
    if not ok or value == nil then
        SetResourceKvp(key .. '_broken', text)
        print(('^3What was stored as "%s" could not be read. It is kept as "%s_broken".^7'):format(key, key))
    end
    return {}
end

-- Which of the stored streets are ours, and what stays aside? The other edition stores more about a street, for example "set". When an owner comes back from it,
-- all of its streets stay in the file, and the first one that can hang here does so until he hangs another one.
function Banners.mine(kept)                             -- the other edition also looks at the second value, what is stored as "show"
    local mine = {}
    for _, data in ipairs(type(kept.aside) == 'table' and kept.aside or {}) do aside[#aside + 1] = data end
    for _, data in ipairs(type(kept.streets) == 'table' and kept.streets or {}) do
        if type(data) == 'table' and data.set ~= nil then aside[#aside + 1] = data else mine[#mine + 1] = data end
    end
    for _, data in ipairs(aside) do
        if #mine == 0 and type(data) == 'table' and not data.off and Banners.make(data) then mine[1] = data end
    end
    return mine
end

-- When all files of the script are loaded: in the next moment, or with the first question of another script, if that comes earlier.
local started = false
function Banners.start()                               -- true if it has happened now
    if started then return end
    started = true
    local wrong
    seasons, wrong = Calendar.read(Config.Seasons)
    for _, line in ipairs(wrong) do print('^3' .. line .. '^7') end
    Sets.read(seasons)

    local kept, how = Banners.stored('streets'), Banners.stored('show')
    number = whole(kept.number, 0, 2 ^ 31) or 0
    for _, data in ipairs(Banners.mine(kept, how)) do
        local street = Banners.make(data)
        local id = street and whole(data.id, 1, 2 ^ 31)
        if id then
            street.id, streets[id] = id, street
            number = math.max(number, id)
        end
    end
    show.up = how.up ~= false
    show.set = Banners.set(how.set) or 'auto'

    Banners.today = Calendar.on(seasons, Banners.now()) or 'own'
    Banners.refresh(0, true)                           -- nobody is there yet: only the line below says it
    local text = look()
    print(('Today is %s, and the banners show %s%s.'):format(text, Banners.pick() == 'own' and 'your own pictures' or Banners.pick(),
        show.set ~= 'auto' and (', because somebody has set that (%s set auto = by the date)'):format(COMMAND) or untill and ', until ' .. untill or ''))
    return true
end

CreateThread(function()
    Banners.start()
    while true do
        Wait(60000)
        look()
    end
end)
