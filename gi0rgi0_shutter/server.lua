-- The server keeps all shutters and decides everything. A player's game only asks, and whatever it sends is looked at again here.
-- Who may use a shutter, its name and its opening hours stay on the server: only the panel of staff gets them.

local USE, PUT = 2.5, 25.0                             -- metres from a shutter: to use it, to put it up
local BODY, CAR = 2.5, 8.0                             -- metres from the opening: so far away the middle of somebody can be who is under it, and that of a car. A bus is twelve metres long
local LETTERS, NAME, GROUPS = 24, 32, 12               -- at most so many letters on it, in its name, and jobs that may use it
local DONE = { put = 'put up', change = 'changed', remove = 'took away' }

local shutters, number = {}, 0                         -- [number] = shutter, and the last number
local last = {}                                        -- for each player: when he did what
Shutters = {}                                          -- what hours.lua needs from here

-- The owner's settings, also when he has written them a little differently or left one out. A wrong one is named, and the usual one takes its place.
local function wrong(name, usual) print(('Config.%s has a value that means nothing here. It counts as %s.'):format(name, usual)) end

local TOTAL = math.floor(tonumber(Config.Total) or -1)
if TOTAL < 0 then
    if Config.Total ~= nil then wrong('Total', '100') end
    TOTAL = 100
end
local GIVEN = type(Config.Command) == 'string' and Config.Command:gsub('^%s*/?%s*', ''):gsub('%s+$', '') or ''
local COMMAND = GIVEN:gsub('%s', '')                   -- FiveM knows no command of two words
if COMMAND == '' then
    if Config.Command ~= nil then wrong('Command', "'shutter'") end          -- without it nobody could put one up
    COMMAND = 'shutter'
elseif COMMAND:lower() == 'shutterstaff' then        -- FiveM gives everybody the permission "command.<name>" for an open command, and isStaff() below asks for this one
    print(('Config.Command cannot be "%s": everybody would be staff then. It counts as \'shutter\'.'):format(COMMAND))
    COMMAND = 'shutter'
elseif COMMAND ~= GIVEN then
    print(("config.lua, Config.Command = '%s': a command is one word. It is /%s now."):format(Config.Command, COMMAND))
end
if Config.Target ~= nil and Config.Target ~= 'auto' and Config.Target ~= 'only' and type(Config.Target) ~= 'boolean' then wrong('Target', "'auto'") end

local LANGUAGE = tostring(Config.Language or 'auto'):lower():gsub('^(%a%a)[%-_]%a+$', '%1')         -- 'pt-BR' is 'pt'
if LANGUAGE ~= 'auto' and not Texts[LANGUAGE] then
    wrong('Language', "'en'")
    LANGUAGE = 'en'
end
local function language()
    if LANGUAGE ~= 'auto' then return LANGUAGE end
    local code = GetConvar('txAdmin-version', '') ~= '' and GetConvar('txAdmin-locale', 'en') or 'en'
    return Texts[code] and code or 'en'
end

-- Pictures ------------------------------------------------------------------------------------------------------------------------
-- The files in the folder "pictures". The server looks there once, when the script starts: a new file reaches the players only with the next start anyway.

local KINDS = { png = true, jpg = true, jpeg = true, webp = true, gif = true }
local OTHERS = { bmp = true, tif = true, tiff = true, tga = true, svg = true, psd = true, dds = true, avif = true, heic = true, ico = true }
-- FiveM looks for the file that stands in an address as it is written there, and a browser writes a space as %20. So only signs that stay as they are can be in a name.
local STRANGE = "[^%w%-_%.%+&,=@!~%$;%(%)']+"

local pictures, known = {}, {}                         -- the names for the panel, and the same as [name] = true

local function kind(name) return (name:match('%.(%w+)$') or ''):lower() end

local function add(name)
    if known[name] or not KINDS[kind(name)] and not OTHERS[kind(name)] then return end                       -- a text file, for example
    if name:find(STRANGE) then
        print(('^3pictures/%s: the game cannot load a name with a space, an accent or such a sign. Call the file %s.^7'):format(name, (name:gsub(STRANGE, '_'))))
    elseif OTHERS[kind(name)] then
        print(('^3pictures/%s: a shutter shows PNG, JPG, WebP and GIF files. Save the picture as one of them.^7'):format(name))
    else
        known[name], pictures[#pictures + 1] = true, name
    end
end

-- Is there such a picture? Only the names of the folder count, so no other folder can be reached this way. An old server cannot look into a folder, but it
-- can say whether a file is there.
local function hasPicture(name)
    if known[name] or io.readdir or name:find(STRANGE) or not KINDS[kind(name)] then return known[name] == true end
    if LoadResourceFile(GetCurrentResourceName(), 'pictures/' .. name) then add(name) end
    return known[name] == true
end

if io.readdir then
    local folder, names = io.readdir(GetResourcePath(GetCurrentResourceName()) .. '/pictures'), {}
    for name in folder and folder:lines() or function() end do names[#names + 1] = name end
    local function rank(name) return (name:find('^graffiti%d%.png$') and '1' or '2') .. name:lower() end      -- ours come first
    table.sort(names, function(a, b) return rank(a) < rank(b) end)
    for _, name in ipairs(names) do add(name) end
else
    print('This server cannot look into the folder "pictures", FXServer 12078 and newer can. So the panel offers only the two graffiti that come with the script.')
    for _, name in ipairs({ 'graffiti1.png', 'graffiti2.png' }) do hasPicture(name) end
end

-- Players ------------------------------------------------------------------------------------------------------------------------

local function say(player, event, ...) TriggerClientEvent('gi0rgi0_shutter:' .. event, player, ...) end

-- Has he done this within so many milliseconds? If not, it counts from now on.
local function again(player, what, wait)
    local his, now = last[player] or {}, GetGameTimer()
    if his[what] and now - his[what] < wait then return true end
    his[what], last[player] = now, his
    return false
end

-- Without colours and line breaks: a name must not be able to write lines of its own into the console.
local function plain(text) return (text:gsub('[%c%^]', '')) end
local function nameOf(player) return plain(GetPlayerName(player) or '?') end

-- What a player's game says. Events that another script on the server makes up do not count. A changed game can send things that we cannot read, a function
-- in the place of a text for example: then nothing happens, and once a minute the console says whose game it was.
local function listen(event, fn)
    RegisterNetEvent('gi0rgi0_shutter:' .. event, function(...)
        local player = tonumber(source)
        if not player or player <= 0 then return end
        local ok, problem = pcall(fn, player, ...)
        if not ok and not again(player, 'broken', 60000) then
            print(('Something from the game of %s (%d) could not be read: %s'):format(nameOf(player), player, problem))
        end
    end)
end

local function placeOf(player)
    local ped = GetPlayerPed(player)
    if not ped or ped == 0 then return nil end
    return GetEntityCoords(ped)
end

local function isNear(player, at, metres)
    local his = placeOf(player)
    return his ~= nil and (his.x - at.x) ^ 2 + (his.y - at.y) ^ 2 + (his.z - at.z) ^ 2 <= metres ^ 2
end

-- Does he stand at this shutter? Then: how many metres to the right of its middle and how many behind it, less than 0 = on the side of the picture.
local function standsAt(player, sh)
    local his = placeOf(player)
    if not his then return nil end
    local right, behind, up = Moves.seen(sh, his.x, his.y, his.z)
    if math.abs(right) > sh.wide / 2 + 1.0 or math.abs(behind) > USE or up < -.5 or up > sh.high + 1.0 then return nil end
    return right, behind
end

-- An admin who may use every command also has "command.shutterstaff".
local function isStaff(player) return IsPlayerAceAllowed(player, 'shutter.staff') or IsPlayerAceAllowed(player, 'command.shutterstaff') end

-- One of the jobs or gangs of this list, with the grade, or the permission of the same name: "shutter.police"
local function belongs(player, who)
    local his = {}
    for name, grade in pairs(Bridge.groups(player) or {}) do his[tostring(name):lower()] = tonumber(grade) or 0 end
    for _, group in ipairs(who) do
        if his[group.job] and his[group.job] >= group.grade or IsPlayerAceAllowed(player, 'shutter.' .. group.job) then return true end
    end
    return false
end

-- What he may do at a shutter: 'use', 'exit' (push it up from inside, when it is shut) or nothing.
local function may(player, sh)
    if sh.who == 'all' or isStaff(player) or type(sh.who) == 'table' and belongs(player, sh.who) then return 'use' end
    return sh.exit and 'exit' or nil
end

-- Shutters ------------------------------------------------------------------------------------------------------------------------

-- By number, as a list of its own: whoever hears of a change may put up or take away others in the same moment.
local function all()
    local out = {}
    for _, sh in pairs(shutters) do out[#out + 1] = sh end
    table.sort(out, function(a, b) return a.id < b.id end)
    return out
end
Shutters.all = all

local function forPlayers(sh)
    local move = sh.move
    local picture = sh.picture and hasPicture(sh.picture) and sh.picture or nil                             -- if the file has gone, nobody needs to look for it
    return { id = sh.id, x = sh.x, y = sh.y, z = sh.z, turn = sh.turn, wide = sh.wide, high = sh.high, colour = sh.colour, picture = picture, text = sh.text, shut = sh.shut,
        moving = move and { from = move.from, by = move.by, ms = GetGameTimer() - move.since } or nil }
end

-- A text without line breaks and double spaces, or nothing. false = too long.
local function text(value, most)
    if type(value) ~= 'string' then return nil end
    if #value > 400 then return false end
    if not utf8.len(value) then return nil end
    value = value:gsub('[%c%s]+', ' '):gsub('^ ', ''):gsub(' $', '')
    if value == '' then return nil end
    return utf8.len(value) <= most and value
end

local function whole(value, least, most) return math.type(value) and value == math.floor(value) and value >= least and value <= most and math.floor(value) or nil end

local function readWho(value)
    if value == 'all' or value == 'staff' then return value end
    if type(value) ~= 'table' or #value < 1 or #value > GROUPS then return nil end
    local out = {}
    for n, group in ipairs(value) do
        local job, grade = type(group) == 'table' and text(group.job, 32), type(group) == 'table' and whole(group.grade or 0, 0, 1000)
        if not job or not grade then return nil end
        out[n] = { job = job:lower(), grade = grade }
    end
    return out
end

local function readHours(value)
    if value == nil then return nil end
    local hours = type(value) == 'table' and { open = whole(value.open, 0, 1439), close = whole(value.close, 0, 1439), clock = value.clock }
    if not hours or not hours.open or not hours.close or hours.open == hours.close or hours.clock ~= 'game' and hours.clock ~= 'real' then return nil, 'hours' end
    return hours
end

-- A shutter out of what a game or the store says, or nil and what is wrong with it.
local function make(data)
    if type(data) ~= 'table' then return nil, 'failed' end
    local sh = {}
    for _, name in ipairs({ 'x', 'y', 'z', 'turn', 'wide', 'high' }) do
        local n = data[name]
        if type(n) ~= 'number' or n ~= n or n > 20000 or n < -20000 then return nil, 'failed' end      -- NaN is not equal to itself
        sh[name] = n + 0.0
    end
    sh.turn = sh.turn % 360
    if sh.wide < Moves.WIDE[1] - .001 or sh.wide > Moves.WIDE[2] + .001 or sh.high < Moves.HIGH[1] - .001 or sh.high > Moves.HIGH[2] + .001 then return nil, 'size' end
    local why
    sh.who = readWho(data.who)
    if not sh.who then return nil, 'who' end
    sh.hours, why = readHours(data.hours)
    if why then return nil, why end
    sh.exit = data.exit ~= false
    sh.text, sh.name = text(data.text, LETTERS), text(data.name, NAME)
    if sh.text == false or sh.name == false then return nil, 'too_long' end
    sh.colour = type(data.colour) == 'string' and #data.colour == 7 and data.colour:match('^#%x+$') and data.colour:lower() or nil
    sh.picture = text(data.picture, 80) or nil
    return sh
end

-- The shutter that this number or this name belongs to.
local function find(which)
    if math.type(which) == 'integer' then return shutters[which] end
    if type(which) ~= 'string' or which == '' then return nil end
    for _, sh in pairs(shutters) do
        if sh.name and sh.name:lower() == which:lower() then return sh end
    end
    return shutters[math.tointeger(tonumber(which) or 0)]
end

-- All shutters in the small store that every resource has. Whoever pulls one down does not wait for the disk: open or shut is written half a minute later,
-- and at the end.
local due = false
local function save()
    due = false
    local list = {}
    for n, sh in ipairs(all()) do
        local copy = forPlayers(sh)
        copy.moving, copy.picture, copy.who, copy.hours, copy.exit, copy.name = nil, sh.picture, sh.who, sh.hours, sh.exit, sh.name
        copy.inside = sh.inside                        -- hours.lua: is the shop open at this hour? So a restart in the middle of the day moves nothing
        if sh.pending then copy.inside = not sh.inside end                  -- the hour has come, but a car stands in the way: after a restart that is still news
        list[n] = copy
    end
    SetResourceKvp('shutters', json.encode({ number = number, list = list }))
end
local function saveLater()
    if due then return end
    due = true
    SetTimeout(30000, function() if due then save() end end)
end

-- One line in the console, and an event for scripts of the owner: number, what, player (who did it or stood under it, 0 = no player), name.
local function note(sh, what, player)
    if DONE[what] then
        local who = player ~= 0 and ('%s (%d)'):format(nameOf(player), player) or 'The console'
        print(('%s %s shutter %d%s'):format(who, DONE[what], sh.id, sh.name and (' "%s"'):format(plain(sh.name)) or ''))
    end
    TriggerEvent('gi0rgi0_shutter:changed', sh.id, what, player, sh.name or '')
end

-- It begins to move, for everybody. by = the player who pulls or pushes it, 0 = it moves by itself. hours = the opening hours want it so, or something stood in
-- their way. Whoever else moves it has the last word until the next hour comes: then the opening hours do not try it again.
local function move(sh, shut, by, hours)
    local now = GetGameTimer()
    if not hours then sh.pending = nil end
    local from = sh.move and Moves.at(sh.move.path, now - sh.move.since) or sh.shut and sh.high or 0.0
    local mine = { from = from, by = by, since = now, path = Moves.path(sh.high, shut, from, by ~= 0) }
    sh.shut, sh.move = shut, mine
    say(-1, 'move', sh.id, shut, from, by)
    saveLater()
    SetTimeout(Moves.time(mine.path), function()
        if sh.move ~= mine or shutters[sh.id] ~= sh then return end          -- it has turned round, or it is gone
        sh.move = nil
        note(sh, shut and 'shut' or 'open', by)
    end)
end
Shutters.move = move

local function remove(sh, player)
    shutters[sh.id] = nil
    say(-1, 'shutter', sh.id, false)
    save()
    note(sh, 'remove', player)
end

-- What players ask for -------------------------------------------------------------------------------------------------------------

-- His game has started: all shutters.
listen('hello', function(player)
    if again(player, 'hello', 3000) then return end
    local list = {}
    for n, sh in ipairs(all()) do list[n] = forPlayers(sh) end
    say(player, 'list', language(), list, COMMAND)
end)

-- He stands near these: what may he do there?
listen('near', function(player, ids)
    if type(ids) ~= 'table' or again(player, 'near', 400) then return end
    local out = {}
    for n = 1, 8 do
        local sh = shutters[ids[n]]
        local how = sh and may(player, sh)
        if how then out[#out + 1] = { id = sh.id, how = how } end
    end
    say(player, 'may', out)
end)

-- E at a shutter.
listen('use', function(player, id)
    if again(player, 'use', 500) then return end
    local function no(why) say(player, 'answer', 'use', why) end
    local sh = shutters[id]
    if not sh then return no('gone') end
    local right, behind = standsAt(player, sh)
    if not right then return no('too_far') end
    if Bridge.helpless(player) or GetVehiclePedIsIn(GetPlayerPed(player), false) ~= 0 then return no('not_now') end
    local how = may(player, sh)
    if how ~= 'use' and not (how == 'exit' and sh.shut and behind > 0) then return no('no_right') end
    if sh.move then return no('moving') end
    move(sh, not sh.shut, player)
end)

-- One of the games sees somebody or a car under a shutter that comes down: it goes up again. net = the number that he or the car has in all games and here.
-- The server does not see so exactly who stands how, but it knows where everything is, and looks itself whether that can be true. So it does not matter who says it.
-- Only of himself a player speaks alone: whoever pulls it down stands close to it too, and somebody else could name him.
listen('blocked', function(player, id, net)
    local sh = shutters[id]
    if not sh or not sh.move or not sh.shut or math.type(net) ~= 'integer' then return end
    local entity = NetworkGetEntityFromNetworkId(net)
    if entity == 0 or not DoesEntityExist(entity) then return end
    local who = IsPedAPlayer(entity) and NetworkGetEntityOwner(entity) or 0
    if who ~= 0 and who ~= player then return end
    local at, room = GetEntityCoords(entity), GetEntityType(entity) == 2 and CAR or BODY
    local right, behind, up = Moves.seen(sh, at.x, at.y, at.z)
    if math.abs(behind) > room or math.abs(right) > sh.wide / 2 + room or up < -2.0 or up > sh.high + 2.0 then return end
    move(sh, false, 0, true)
    note(sh, 'blocked', who)
end)

-- What only staff learn of a shutter: the panel shows it.
local function settings(sh) return { id = sh.id, name = sh.name, who = sh.who, hours = sh.hours, exit = sh.exit } end

-- The command: the settings of the shutter that he stands at, or a new one.
local function open(player)
    local function no(why) say(player, 'answer', 'open', why) end
    if not isStaff(player) then return no('no_right') end
    if Bridge.helpless(player) then return no('not_now') end
    local nearest, best = nil, math.huge
    for _, sh in pairs(shutters) do
        local right, behind = standsAt(player, sh)
        local metres = right and math.abs(behind) + math.max(0, math.abs(right) - sh.wide / 2)
        if metres and metres < best then nearest, best = sh, metres end
    end
    if not nearest and #all() >= TOTAL then return no('full') end
    say(player, 'open', nearest and settings(nearest) or {}, Bridge.jobs(), pictures)
end

-- What he wants to put up or to change, or nil: the reason has been told then. old = the one that he changes.
local function wanted(player, event, data, old)
    local function no(why) say(player, 'answer', event, why) end
    local sh, why = make(data)
    if not sh then return no(why) end
    if sh.picture and not hasPicture(sh.picture) then return no('no_file') end
    if not isNear(player, sh, PUT) then return no('too_far') end
    for _, other in pairs(shutters) do
        if other ~= old then
            if Moves.overlap(sh, other) then return no('taken') end
            if sh.name and other.name and sh.name:lower() == other.name:lower() then return no('name_taken') end
        end
    end
    return sh
end

-- Whoever is not staff gets no further than here.
local function allowed(player, event)
    local why = again(player, 'action', 1000) and 'quick' or not isStaff(player) and 'no_right' or Bridge.helpless(player) and 'not_now' or nil
    if why then say(player, 'answer', event, why) end
    return not why
end

listen('put', function(player, data)
    if not allowed(player, 'put') then return end
    if #all() >= TOTAL then return say(player, 'answer', 'put', 'full') end
    local sh = wanted(player, 'put', data)
    if not sh then return end
    number = number + 1
    sh.id, sh.shut, shutters[number] = number, false, sh
    say(-1, 'shutter', sh.id, forPlayers(sh))
    save()
    note(sh, 'put', player)
    say(player, 'answer', 'put')
    TriggerEvent('gi0rgi0_shutter:hours')
end)

listen('change', function(player, id, data)
    if not allowed(player, 'change') then return end
    local old = shutters[id]
    if not old then return say(player, 'answer', 'change', 'gone') end
    local sh = wanted(player, 'change', data, old)
    if not sh then return end
    local same = old.hours and sh.hours and old.hours.open == sh.hours.open and old.hours.close == sh.hours.close and old.hours.clock == sh.hours.clock
    sh.id, sh.shut, shutters[old.id] = old.id, old.shut, sh                    -- if it was on its way, it is there now
    if same then sh.inside, sh.pending = old.inside, old.pending end
    for _, staff in ipairs(GetPlayers()) do            -- one of them may have its panel open, and then it shows what is chosen now
        if isStaff(staff) then say(tonumber(staff), 'settings', settings(sh)) end
    end
    say(-1, 'shutter', sh.id, forPlayers(sh))
    save()
    note(sh, 'change', player)
    say(player, 'answer', 'change')
    TriggerEvent('gi0rgi0_shutter:hours')
end)

listen('remove', function(player, id)
    if not allowed(player, 'remove') then return end
    local sh = shutters[id]
    if not sh then return say(player, 'answer', 'remove', 'gone') end
    if not isNear(player, sh, PUT) then return say(player, 'answer', 'remove', 'too_far') end
    remove(sh, player)
    say(player, 'answer', 'remove')
end)

AddEventHandler('playerDropped', function() last[tonumber(source)] = nil end)

-- The command ---------------------------------------------------------------------------------------------------------------------

-- In the server console: all shutters, or take one away.
local function console(what, which)
    if what == 'remove' then
        local sh = shutters[math.tointeger(tonumber(which) or 0)]
        if sh then return remove(sh, 0) end
        return print(('There is no shutter %s.'):format(which or '?'))
    end
    local list = all()
    if #list == 0 then return print('No shutter hangs on this server.') end
    print(('%d %s on this server. %s remove <number> takes one away.'):format(#list, #list == 1 and 'shutter hangs' or 'shutters hang', COMMAND))
    for _, sh in ipairs(list) do
        print(('%d%s at %.1f, %.1f, %.1f, %s'):format(sh.id, sh.name and (' "%s"'):format(plain(sh.name)) or '', sh.x, sh.y, sh.z, sh.shut and 'shut' or 'open'))
    end
end

RegisterCommand(COMMAND, function(player, args)
    if player == 0 then console(args[1], args[2]) else open(player) end
end, false)

-- For other scripts: README, "For your other scripts". which = the number or the name of a shutter. Rights do not count here.
-- "No" is false and never nil: FiveM loses everything that an export returns after a nil, so nobody would hear the reason. -----------

local function wish(which, shut)
    local sh = find(which)
    if not sh then return false, 'gone' end
    if sh.shut ~= shut then move(sh, shut, 0) end
    return true
end
exports('Open', function(which) return wish(which, false) end)
exports('Close', function(which) return wish(which, true) end)

-- FiveM hands over a copy, so nobody can change ours.
local function forScripts(sh)
    local out = forPlayers(sh)
    out.moving, out.name, out.who, out.hours, out.exit = sh.move ~= nil, sh.name, sh.who, sh.hours, sh.exit
    return out
end
exports('Get', function(which)
    local sh = find(which)
    if not sh then return false, 'gone' end
    return forScripts(sh)
end)
exports('List', function()
    local out = {}
    for n, sh in ipairs(all()) do out[n] = forScripts(sh) end
    return out
end)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() and due then save() end
end)

-- The start -----------------------------------------------------------------------------------------------------------------------

if not LoadResourceFile(GetCurrentResourceName(), 'stream/gi0_shutter.ytyp') then
    print('^1The 3D objects are missing: there is nothing in the folder "stream". Take the ZIP from the Releases page, not the source code.^7')
end

-- "%.2f" stands where a number comes. Translation programs like to make "%. 2f" or "%,2f" out of it.
for code, words in pairs(Texts) do
    for key, text in pairs(words) do
        local gap = type(Texts.en[key]) == 'string' and Texts.en[key]:match('%%%.2f')
        if gap and not pcall(string.format, text, 1.0, 1.0) then
            print(("texts.lua: \"%s\" of '%s' has a mistake in its percent sign, it has to be %%.2f. Until then the English text is used."):format(key, code))
        end
    end
end

local stored = GetResourceKvpString('shutters')
if stored and stored ~= '' then
    local ok, data = pcall(json.decode, stored)
    local list, lost = ok and type(data) == 'table' and data.list, 0
    number = ok and type(data) == 'table' and whole(data.number, 0, 1000000000) or 0
    for _, entry in pairs(type(list) == 'table' and list or {}) do
        local sh, why = make(entry)
        local id = sh and whole(entry.id, 1, 1000000000)
        if id and not shutters[id] then
            sh.id, sh.shut, shutters[id], number = id, entry.shut == true, sh, math.max(number, id)
            if sh.hours and type(entry.inside) == 'boolean' then sh.inside = entry.inside end
            if sh.picture and not hasPicture(sh.picture) then print(('The picture "%s" of shutter %d is not in the folder "pictures" any more.'):format(plain(sh.picture), id)) end
        else
            lost = lost + 1
            print(('A stored shutter is left out: %s'):format(why or 'its number'))
        end
    end
    if type(list) ~= 'table' or lost > 0 then
        SetResourceKvp('shutters_broken', stored)      -- nothing is thrown away
        print(lost > 0 and ('%d stored shutters could not be read. The others hang.'):format(lost) or 'The stored shutters could not be read. The script starts without them.')
    end
end
