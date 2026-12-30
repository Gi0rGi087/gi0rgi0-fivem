-- The server keeps the list of flash mobs and decides everything: who may start one, where and how often, how many dance, and which move comes with which bar. A
-- player's game only asks, and whatever it sends is looked at again here.

local REACH, JOIN, STRAY = 8.0, 25.0, 45.0             -- metres: from him to the place where he starts one, to one that he joins, and so far away he no longer belongs to it
local LEAD, SOON = 3000, 400                           -- milliseconds from "go" to the first beat, because the music has to be loaded; so early everybody has to hear of a change
local CLAP = 8000                                      -- so long they clap at the end before it is over
local LOOK = 1000                                      -- between two looks at those who dance
local STREET, HEIGHT = 70.0, 2.5                       -- metres: so far away a person of the street may be who is asked; so much higher or lower than the leader a place may be
local SHOT = 75.0                                      -- metres: whose game is so near may say that somebody has fired a shot beside them
local SEARCH = 15000                                   -- milliseconds that the game of a player may look for room
local MANY = 40                                        -- songs in one message to a game
local FIRST, AFTER, ALL = 800, 260, 10000              -- milliseconds: so long after the first beat the first one sets out who comes around the corner, so long after him the next one, and all of them within ALL

local mobs, number = {}, 0                             -- [number] = flash mob, and the last number
local last, paused, rested = {}, {}, {}                -- for each player: when he did what; [licence] = until when he waits; places where one has just been
local silent = {}                                      -- [number of a song] = the console has said that a game cannot play it
local worlds = {}                                      -- [player] = in which world (routing bucket) he is, as his game has heard it last. Nothing = the usual one, 0
local resource = GetCurrentResourceName()

-- The language of txAdmin or of the config (settings.lua)
local function language()
    local code = Config.Language
    if code == 'auto' then code = GetConvar('txAdmin-version', '') ~= '' and GetConvar('txAdmin-locale', 'en'):lower() or 'en' end
    return Texts[code] and code or Texts[code:sub(1, 2)] and code:sub(1, 2) or 'en'
end

-- Players ------------------------------------------------------------------------------------------------------------------------

local function say(player, event, ...) TriggerClientEvent('gi0rgi0_flashmob:' .. event, player, ...) end

-- Has he done this within so many milliseconds? If not, it counts from now on. abs: a clock that jumps back must lock nobody out.
local function again(player, what, wait)
    local his, now = last[player] or {}, GetGameTimer()
    if his[what] and math.abs(now - his[what]) < wait then return true end
    his[what], last[player] = now, his
    return false
end

local function licence(player) return GetPlayerIdentifierByType(player, 'license') or 'player:' .. player end

-- Without colours, line breaks and signs of the game: a name must not be able to write lines of its own into the console.
local function nameOf(player) return ((GetPlayerName(player) or '?'):gsub('%^%d', ''):gsub('[%c%^~]', '')) end

-- What a player's game says. Events that another script on the server makes up do not count. A changed game can send things that we cannot read, a function
-- in the place of a text for example: then nothing happens, and once a minute the console says whose game it was.
local function listen(event, fn)
    RegisterNetEvent('gi0rgi0_flashmob:' .. event, function(...)
        local player = tonumber(source)
        if not player or player <= 0 then return end
        local ok, problem = pcall(fn, player, ...)
        if not ok and not again(player, 'broken', 60000) then
            print(('Something from the game of %s (%d) could not be read: %s'):format(nameOf(player), player, problem))
        end
    end)
end

-- Where he stands, or nothing.
local function placeOf(player)
    local ped = GetPlayerPed(player)
    if not ped or ped == 0 then return nil end
    return GetEntityCoords(ped)
end
local function far(a, x, y) return math.sqrt((a.x - x) ^ 2 + (a.y - y) ^ 2) end
local function worldOf(player) return GetPlayerRoutingBucket(player) end
local function isNear(player, at, metres)
    local his = placeOf(player)
    return his ~= nil and worldOf(player) == at.world and far(his, at.x, at.y) <= metres and math.abs(his.z - 1.0 - at.z) <= math.max(6.0, metres / 3)
end

-- A server can have several worlds in the same place, for example a flat for every player. Whoever is in another one sees and hears nothing of a flash mob in this
-- one. A game does not know in which it is, so it is told when that changes.
local function tellWorlds()
    for _, id in ipairs(GetPlayers()) do
        local player, world = tonumber(id), worldOf(id)
        if world ~= (worlds[player] or 0) then
            worlds[player] = world
            say(player, 'world', world)
        end
    end
end
local function driving(player) return GetVehiclePedIsIn(GetPlayerPed(player), false) ~= 0 end

-- 'staff', 'own' or nil. An admin who may use every command also has "command.flashmobstaff".
local function rights(player)
    if IsPlayerAceAllowed(player, 'flashmob.staff') or IsPlayerAceAllowed(player, 'command.flashmobstaff') then return 'staff' end
    if Config.Everyone or IsPlayerAceAllowed(player, 'flashmob.use') then return 'own' end
    local job, grade = Bridge.job(player)
    local lowest = job and Config.Jobs[job:lower()]
    return lowest and (tonumber(grade) or 0) >= lowest and 'own' or nil
end

-- Flash mobs --------------------------------------------------------------------------------------------------------------------

-- By number, as a list of its own: whoever hears of a change may start or end others in the same moment.
local function all()
    local out = {}
    for _, mob in pairs(mobs) do out[#out + 1] = mob end
    table.sort(out, function(a, b) return a.id < b.id end)
    return out
end

local function count(list) local n = 0 for _ in pairs(list) do n = n + 1 end return n end

-- What every game needs to work out the rest (plan.lua).
local function forPlayers(mob)
    local out = { crew = {}, people = {} }
    for _, key in ipairs({ 'id', 'x', 'y', 'z', 'world', 'heading', 'zero', 'last', 'over', 'seed', 'spots', 'most', 'street', 'wanted', 'moves', 'player', 'host', 'more', 'rules' }) do out[key] = mob[key] end
    out.track = mob.track.n
    for n, one in pairs(mob.crew) do out.crew[#out.crew + 1] = { n, one } end                                    -- a list: what has gaps does not arrive as it was sent
    for player in pairs(mob.people) do out.people[#out.people + 1] = player end
    return out
end

local function forScripts(mob)
    return { id = mob.id, track = mob.track.file, name = mob.track.name, style = mob.track.style, x = mob.x, y = mob.y, z = mob.z, world = mob.world, heading = mob.heading,
        player = mob.player or 0,
        dancers = count(mob.crew), players = count(mob.people), seconds = math.max(0, math.floor((Plan.at(mob, mob.last) - GetGameTimer()) / 1000)), over = mob.over ~= nil }
end

-- A line for the owner. While a command of a player runs FiveM sends everything that is printed to that player and not to the console, so the line waits until it is over.
local function log(text, ...)
    local line = text:format(...)
    SetTimeout(0, function() print(line) end)
end

-- One line in the console, and an event for scripts of the owner: number, what, player (0 = a script or the server).
local function note(mob, what, player)
    local who = player ~= 0 and ('%s (%d)'):format(nameOf(player), player) or mob.script or 'The server'
    if what == 'start' then log('%s started flash mob %d at %.1f, %.1f, %.1f with "%s"', who, mob.id, mob.x, mob.y, mob.z, mob.track.name)
    elseif what == 'stop' then log('%s ended flash mob %d', who, mob.id) end
    TriggerEvent('gi0rgi0_flashmob:changed', mob.id, what, player)
end

-- He dances no more. told = nobody has to hear of it, because the whole thing goes.
local function leaves(mob, player, told)
    if not mob.people[player] then return end
    mob.people[player] = nil
    if not told then
        say(-1, 'dances', mob.id, player, false)
        note(mob, 'leave', player)
    end
end
local function whereHeDances(player) for _, mob in pairs(mobs) do if mob.people[player] then return mob end end end

-- It ends with the next bar or with this one, and they clap. how: 'stop', 'left', 'shot', 'over'
local function finish(mob, how, player, bar)
    if mobs[mob.id] ~= mob or mob.over then return end
    mob.over = how
    if how ~= 'over' then
        mob.last = math.min(mob.last, bar or Plan.next(mob, GetGameTimer() + SOON))
        say(-1, 'last', mob.id, mob.last, how)
    end
    -- One that he ends before the first beat does not count, because he has only changed his mind. Once a minute, so that nobody makes a game of it.
    local never = how == 'stop' and GetGameTimer() < mob.zero and player ~= 0 and player == mob.player and not again(player, 'never', 60000)
    if mob.by and Config.Pause > 0 and not never then paused[mob.by] = GetGameTimer() + Config.Pause * 60000 end
    if not mob.script and Config.Rest > 0 and not never then rested[#rested + 1] = { x = mob.x, y = mob.y, world = mob.world, ends = GetGameTimer() + Config.Rest * 60000 } end
    note(mob, how, player)
end

local function remove(mob)
    if mobs[mob.id] ~= mob then return end
    mobs[mob.id] = nil
    say(-1, 'mob', mob.id, false)
    TriggerEvent('gi0rgi0_flashmob:changed', mob.id, 'gone', 0)
end

-- One that a script has started has no leader. The game of the player who is nearest looks for room and asks the people of the street, as that of a leader does.
-- It gets SEARCH milliseconds for it, then somebody else has a try.
local function findHost(mob)
    if mob.host and GetGameTimer() - mob.since < SEARCH then return end
    local best, found = 60.0, nil
    for _, id in ipairs(GetPlayers()) do
        local player = tonumber(id)
        local his = worldOf(id) == mob.world and placeOf(player)
        if his and far(his, mob.x, mob.y) < best and not again(player, 'host' .. mob.id, SEARCH) then best, found = far(his, mob.x, mob.y), player end
    end
    mob.host, mob.since = found, GetGameTimer()
    if found then say(found, 'host', mob.id) end
end

local watching = false
local function watch()
    if watching then return end
    watching = true
    CreateThread(function()
        while next(mobs) do
            Wait(LOOK)
            tellWorlds()
            for _, mob in ipairs(all()) do
                local now, ends = GetGameTimer(), Plan.at(mob, mob.last)
                if now >= ends + (mob.last > 0 and CLAP or 0) then             -- ended before the first beat: nobody claps
                    remove(mob)
                elseif now >= ends then
                    finish(mob, 'over', 0)
                else
                    local there = {}
                    for player in pairs(mob.people) do there[#there + 1] = player end
                    for _, player in ipairs(there) do  -- one in a tick, because the framework hands over all that it knows about him every time
                        if mob.people[player] and (not isNear(player, mob, STRAY) or Bridge.helpless(player)) then leaves(mob, player) end
                        Wait(0)
                    end
                    if mob.player and not mob.over and not isNear(mob.player, mob, STRAY) then finish(mob, 'left', 0) end
                    if not mob.player and not mob.spots and mobs[mob.id] == mob then findHost(mob) end
                end
            end
        end
        watching = false
    end)
end

-- A number as the game can use it, or nothing. NaN is not equal to itself.
local function metres(value) return type(value) == 'number' and value == value and value < 20000 and value > -20000 and value + 0.0 or nil end

-- The places that a game has found: { { number of the place, metres higher than the leader }, ... }, the best first. Returns them, or nothing.
local function read(spots)
    if type(spots) ~= 'table' or #spots > Plan.MOST then return nil end
    local out, seen = {}, {}
    for i = 1, #spots do
        local n, up = spots[i][1], metres(spots[i][2])
        if math.type(n) ~= 'integer' or n < 1 or n > Plan.MOST or seen[n] or not up or math.abs(up) > HEIGHT then return nil end
        out[i], seen[n] = { n, math.floor(up * 100 + .5) / 100 }, true
    end
    return out
end

-- Who stands where: the first places are for the people of the street, whom the game of the leader asks, the rest is filled with others who come around the corner.
local function fill(mob, spots, street)
    mob.spots, mob.most = spots, math.min(mob.wanted, #spots)
    mob.street = math.max(0, math.min(mob.most, math.type(street) == 'integer' and street or 0))
    if not mob.extras then return end
    local from, after = math.max(GetGameTimer(), mob.zero) + FIRST, math.min(AFTER, ALL // math.max(1, mob.most - mob.street))
    for i = mob.street + 1, mob.most do mob.crew[spots[i][1]] = { since = from + (i - mob.street - 1) * after } end           -- one after the other
end
local function other(mob, n)                           -- somebody of ours for this place, from now on
    mob.asked[n], mob.crew[n] = nil, { since = GetGameTimer() }
    say(-1, 'crew', mob.id, n, mob.crew[n])
end

local function add(mob, player)
    number = number + 1
    mob.id, mob.crew, mob.people, mob.moves, mob.seed = number, {}, {}, {}, math.random(1, 1000000)
    mob.zero, mob.asked = GetGameTimer() + LEAD, {}
    mob.last = Plan.length(mob.track, mob.minutes or Config.Minutes)
    mobs[number] = mob
    if player ~= 0 then mob.people[player] = true end
    return mob
end
local function begin(mob, player)
    tellWorlds()
    say(-1, 'mob', mob.id, forPlayers(mob))
    note(mob, 'start', player)
    watch()
    return mob.id
end

local function inside(list, x, y, z)
    for _, place in ipairs(list) do if (place.x - x) ^ 2 + (place.y - y) ^ 2 + (place.z - z) ^ 2 <= place.metres ^ 2 then return true end end
    return false
end

-- Is there one so near that two songs would be heard at once?
local function another(x, y, world)
    for _, mob in pairs(mobs) do if mob.world == world and far(mob, x, y) < Config.Apart then return true end end
    return false
end

local function own(his) for _, mob in ipairs(all()) do if mob.by == his and not mob.over then return mob end end end

-- Why he cannot start one here and now: the name of a text and a number for it. Or nothing.
local function cannot(player)
    local how, now, his = rights(player), GetGameTimer(), placeOf(player)
    if not how then return 'no_right' end
    if #Tracks == 0 or not his then return 'failed' end
    if Bridge.helpless(player) then return 'not_now' end
    if driving(player) then return 'in_vehicle' end
    if how ~= 'staff' then
        local waits = paused[licence(player)]
        if waits and waits > now then return 'pause', math.ceil((waits - now) / 60000) end
        if inside(Config.NotHere, his.x, his.y, his.z) then return 'not_here' end
        if #Config.OnlyHere > 0 and not inside(Config.OnlyHere, his.x, his.y, his.z) then return 'only_there' end
    end
    if another(his.x, his.y, worldOf(player)) then return 'too_close' end
    if how ~= 'staff' then
        for n = #rested, 1, -1 do
            if rested[n].ends <= now then table.remove(rested, n) elseif rested[n].world == worldOf(player) and far(rested[n], his.x, his.y) < Config.Apart then return 'rest', math.ceil((rested[n].ends - now) / 60000) end
        end
    end
    if count(mobs) >= Config.Total then return 'limit', Config.Total end
end

-- What a file that stands behind this one in fxmanifest.lua can use. words: more words of the command, [word] = function(player, args). before: a function that is asked before one begins, more: what it says goes to every game (mob.more).
-- mob.rules = one with rules of its own: nobody joins or leads it as usual.
Server = { words = {}, mobs = mobs }

-- What players ask for -------------------------------------------------------------------------------------------------------------

-- His game has started: the language, the songs, and everything that is going on. If he danced somewhere, his game has forgotten it.
listen('hello', function(player)
    if again(player, 'hello', 3000) then return end
    local mob = whereHeDances(player)
    if mob then leaves(mob, player) end
    local list = {}
    for n, one in ipairs(all()) do list[n] = forPlayers(one) end
    worlds[player] = worldOf(player)
    for from = 1, #Tracks, MANY do
        local some = {}
        for n = from, math.min(from + MANY - 1, #Tracks) do some[#some + 1] = Songs.tell(Tracks[n]) end
        say(player, 'songs', from, some)
    end
    say(player, 'list', language(), #Tracks, list, worlds[player])
end)

-- His game wants to know what time it is here. It asks eight times and takes the quickest answer.
listen('clock', function(player, n)
    if math.type(n) == 'integer' and n >= 1 and n <= 8 and not again(player, 'clock' .. n, 2000) then say(player, 'clock', n, GetGameTimer()) end
end)

local function start(player, data)
    local why, value = cannot(player)
    if why then return say(player, 'no', why, value) end
    local track = type(data) == 'table' and math.type(data.track) == 'integer' and Tracks[data.track]
    if not track then return say(player, 'no', 'failed') end
    local mob = { track = track, x = metres(data.x), y = metres(data.y), z = metres(data.z), heading = metres(data.heading), world = worldOf(player) }
    local spots = read(data.spots)
    if not (mob.x and mob.y and mob.z and mob.heading and spots) then return say(player, 'no', 'failed') end
    if not isNear(player, mob, REACH) then return say(player, 'no', 'too_far') end
    if Server.before and Server.before(player, track, data) then return end
    mob.heading = mob.heading % 360
    local before = whereHeDances(player)
    if before then leaves(before, player) end
    mob.by, mob.player, mob.host = licence(player), player, player
    mob.wanted, mob.extras, mob.more = Config.Dancers, Config.Extras, Server.more and Server.more(player) or nil
    add(mob, player)
    fill(mob, spots, data.street)
    begin(mob, player)
end
listen('start', function(player, data)
    if again(player, 'start', 700) then return say(player, 'no', 'failed') end
    start(player, data)
end)

-- His game cannot play a song. The owner reads it here, once for each song: a game writes such things only where nobody looks.
listen('silent', function(player, n, gone)
    local track = Tracks[n]
    if not track or silent[n] or again(player, 'silent', 500) then return end
    silent[n] = true
    print(gone == true and ('^3music/%s has not reached the game of %s. Type "ensure %s" once more, then everybody gets it.^7'):format(track.file, nameOf(player), resource)
        or ('^3music/%s: the game of %s cannot play this file. It is damaged, put it there once more.^7'):format(track.file, nameOf(player)))
end)

-- The next move. He chooses which one, the server says with which bar everybody changes.
listen('move', function(player, id, move)
    local mob = mobs[id]
    if not mob or mob.player ~= player or mob.over or not mob.people[player] then return end
    if math.type(move) ~= 'integer' or not Styles[mob.track.style].moves[move] or again(player, 'move', 120) then return end
    local bar = Plan.next(mob, GetGameTimer() + SOON)
    if bar >= mob.last then return end
    local before = mob.moves[#mob.moves]
    if before and before[1] >= bar and before[2] == move then return end                       -- everybody knows
    if before and before[1] >= bar then mob.moves[#mob.moves] = { bar, move } else mob.moves[#mob.moves + 1] = { bar, move } end
    while #mob.moves > 3 do table.remove(mob.moves, 1) end
    say(-1, 'moves', id, mob.moves)
end)

listen('join', function(player, id)
    local mob = mobs[id]
    if not mob or mob.over or mob.rules then return say(player, 'no', 'gone') end
    if mob.people[player] then return end
    if again(player, 'join', 400) then return say(player, 'no', 'failed') end
    if Bridge.helpless(player) then return say(player, 'no', 'not_now') end
    if driving(player) then return say(player, 'no', 'in_vehicle') end
    if not isNear(player, mob, JOIN) then return say(player, 'no', 'too_far') end
    local before = whereHeDances(player)
    if before then leaves(before, player) end
    mob.people[player] = true
    say(-1, 'dances', id, player, true)
    note(mob, 'join', player)
end)

listen('leave', function(player)
    local mob = whereHeDances(player)
    if mob then leaves(mob, player) end
end)

-- The leader ends it himself with a key, or the game of somebody near has seen that a shot was fired beside them.
listen('stop', function(player, id, shot)
    local mob = mobs[id]
    if mob and (shot == true and isNear(player, mob, SHOT) or shot ~= true and mob.player == player) then finish(mob, shot == true and 'shot' or 'stop', player) end
end)

-- The people of the street -------------------------------------------------------------------------------------------------------

-- Somebody whom the game itself has sent out for a walk, on his own feet and near. Never a player, never somebody of another script. Returns his model.
local function passerBy(mob, net)
    if math.type(net) ~= 'integer' or net <= 0 then return nil end
    local entity = NetworkGetEntityFromNetworkId(net)
    if not entity or entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 1 or IsPedAPlayer(entity) then return nil end
    local kind = GetEntityPopulationType(entity)
    if kind < 1 or kind > 5 or GetVehiclePedIsIn(entity, false) ~= 0 then return nil end                      -- 6 and more: made by a script
    local at = GetEntityCoords(entity)
    return far(at, mob.x, mob.y) <= STREET and GetEntityRoutingBucket(entity) == mob.world and GetEntityModel(entity) or nil
end

local function isAsked(net) for _, mob in pairs(mobs) do for _, one in pairs(mob.asked) do if one.net == net then return true end end end return false end

-- His game wants to ask these people: { { number on the network, place }, ... }. It hears which ones it may ask.
listen('ask', function(player, id, list)
    local mob = mobs[id]
    if not mob or mob.host ~= player or mob.over or type(list) ~= 'table' or #list > Plan.MOST or again(player, 'ask', 500) then return end
    local free, out = {}, {}
    for i = 1, mob.street or 0 do free[mob.spots[i][1]] = true end
    for i = 1, #list do
        local net, n = list[i][1], list[i][2]
        if free[n] and not mob.asked[n] and not mob.crew[n] and not isAsked(net) then
            local model = passerBy(mob, net)
            if model then
                mob.asked[n], out[#out + 1] = { net = net, model = model }, { net, n }
            end
        end
    end
    say(player, 'may', id, out)
end)

-- What somebody wears: twelve parts and five things that he carries on him, each as two small numbers.
local function clothes(value)
    if type(value) ~= 'table' or #value ~= 34 then return nil end
    local out = {}
    for i = 1, 34 do
        local n = value[i]
        if math.type(n) ~= 'integer' or n < -1 or n > 255 then return nil end
        out[i] = n
    end
    return out
end

-- Somebody stands at his place and dances. From now on every game shows him by itself, so he is in step for everybody, and the server takes the one of the street away.
listen('came', function(player, id, n, wears)
    local mob = mobs[id]
    local his = mob and mob.asked[n]
    wears = clothes(wears)
    if not his or mob.host ~= player or mob.over or not wears then return end
    mob.asked[n] = nil
    mob.crew[n] = { model = his.model, wears = wears, net = his.net, since = GetGameTimer() }
    say(-1, 'crew', id, n, mob.crew[n])
    SetTimeout(2500, function()                        -- by then every game has put its own in his place
        local entity = NetworkGetEntityFromNetworkId(his.net)
        if entity and entity ~= 0 and DoesEntityExist(entity) and GetEntityType(entity) == 1 and not IsPedAPlayer(entity) and GetEntityModel(entity) == his.model then DeleteEntity(entity) end
        if mobs[id] == mob and mob.crew[n] then mob.crew[n].net = nil end
    end)
end)

-- Somebody does not come after all: he has run away, or a car stood in his way. Another one takes his place.
listen('lost', function(player, id, n)
    local mob = mobs[id]
    if not mob or mob.host ~= player or mob.over or mob.crew[n] then return end
    for i = 1, mob.street or 0 do
        if mob.spots[i][1] == n then
            mob.asked[n] = nil
            if mob.extras then other(mob, n) end
            return
        end
    end
end)

-- The place of one that a script has started: his game has looked at it.
listen('spots', function(player, id, spots, street)
    local mob = mobs[id]
    if not mob or mob.host ~= player or mob.spots then return end
    spots = read(spots)
    if not spots then mob.host = nil return end
    fill(mob, spots, mob.asks and street or 0)
    say(-1, 'mob', id, forPlayers(mob))
end)

AddEventHandler('playerDropped', function()
    local player = tonumber(source) or 0
    local where = whereHeDances(player)
    if where then leaves(where, player) end
    last[player], worlds[player] = nil, nil
    for _, mob in ipairs(all()) do
        if mob.player == player then
            finish(mob, 'left', 0)
            mob.player = nil
        end
        if mob.host == player then                     -- nobody goes on asking the people of the street: whoever moves them now lets them go, and others take their places
            local nets = {}
            for _, one in pairs(mob.asked) do nets[#nets + 1] = one.net end
            if #nets > 0 then say(-1, 'free', nets) end
            mob.host, mob.asked = nil, {}
            for i = 1, mob.street or 0 do
                local n = mob.spots[i][1]
                if not mob.crew[n] and mob.extras and not mob.over then other(mob, n) end
            end
        end
    end
end)

-- The command ---------------------------------------------------------------------------------------------------------------------

local function clear(player)
    local n = 0
    for _, mob in ipairs(all()) do if not mob.over then finish(mob, 'stop', player) n = n + 1 end end
    if player ~= 0 then say(player, 'no', 'cleared', n) end
end

-- The one beside him, for staff.
local function beside(player)
    local his, best, found = placeOf(player), STRAY, nil
    for _, mob in ipairs(all()) do if his and not mob.over and mob.world == worldOf(player) and far(his, mob.x, mob.y) < best then best, found = far(his, mob.x, mob.y), mob end end
    return found
end

Server.say, Server.listen, Server.again, Server.licence, Server.nameOf, Server.placeOf, Server.worldOf, Server.isNear, Server.far = say, listen, again, licence, nameOf, placeOf, worldOf, isNear, far
Server.rights, Server.cannot, Server.whereHeDances, Server.beside, Server.all, Server.silent, Server.log, Server.note = rights, cannot, whereHeDances, beside, all, silent, log, note
Server.start, Server.add, Server.fill, Server.begin, Server.leaves, Server.finish = start, add, fill, begin, leaves, finish

-- Every command gets an answer. There is no limit in time here, because FiveM itself takes only seven commands a second from one player.
local function command(player, args)
    local first = type(args[1]) == 'string' and args[1]:lower() or nil
    if Server.words[first] then return Server.words[first](player, args) end
    if player == 0 then
        if first == 'clear' then return clear(0) end
        for _, mob in ipairs(all()) do
            local now = forScripts(mob)
            print(('%d: "%s" at %.1f, %.1f, %.1f, %d people and %d players dance, %d seconds left'):format(mob.id, now.name, now.x, now.y, now.z, now.dancers, now.players, now.seconds))
        end
        return print(('%d flash mob%s on the server. %s clear = end all of them.%s'):format(#all(), #all() == 1 and '' or 's', Config.Command, Server.help or ''))
    end
    local how, his = rights(player), licence(player)
    if first == 'volume' then return say(player, 'volume', tonumber(args[2])) end
    if first == 'clear' then
        if how ~= 'staff' then return say(player, 'no', 'no_right') end
        return clear(player)
    end
    local mine = own(his)
    if first == 'stop' or mine and not first then
        mine = mine or how == 'staff' and beside(player)
        if not mine then return say(player, 'no', 'none') end
        return finish(mine, 'stop', player)
    end
    local track = first and Settings.track(table.concat(args, ' ')) or nil
    if first and not track then return say(player, 'no', 'usage', Config.Command, table.concat(Settings.words(), ', ')) end
    local why, value = cannot(player)
    if track then
        if why then return say(player, 'no', why, value) end
        return say(player, 'go', track.n)
    end
    say(player, 'menu', why or false, value)
end
Server.command = command
if Config.Command ~= '' then RegisterCommand(Config.Command, command, false) end

-- For other scripts: README, "For your other scripts". Rights, pauses, places and limits do not count here.
-- "No" is false and never nil: FiveM loses everything that an export returns after a nil, so nobody would hear the reason. -----------

local function part(value, name)                       -- a vector3, a vector4 or a table with the same names
    local ok, found = pcall(function() return value[name] end)
    if ok then return found end
end

-- at = vector4: where the tip of the crowd is and where they look. song = its number, its name, its file or a style. more = { dancers =, minutes =, street =, extras =,
-- world = }, all of it can be left out. Returns the number.
exports('Start', function(at, song, more)
    more = type(more) == 'table' and more or {}
    local track = song == nil and Tracks[1] or Settings.track(song)
    if not track then return false, 'no_song' end
    if not track.bpm then return false, 'no_beat' end
    local mob = { track = track, x = metres(part(at, 'x')), y = metres(part(at, 'y')), z = metres(part(at, 'z')), heading = metres(part(at, 'w') or part(at, 'heading') or 0.0) }
    if not (mob.x and mob.y and mob.z and mob.heading) then return false, 'failed' end
    mob.world = math.floor(tonumber(more.world) or 0)
    if another(mob.x, mob.y, mob.world) then return false, 'too_close' end
    mob.heading = mob.heading % 360
    mob.wanted = math.floor(math.max(0, math.min(Plan.MOST, tonumber(more.dancers) or Config.Dancers)))
    mob.minutes = tonumber(more.minutes) and math.max(.5, math.min(120, tonumber(more.minutes))) or nil
    mob.asks, mob.extras, mob.more = more.street ~= false, more.extras ~= false, Server.more and Server.more(0, more) or nil
    mob.script = GetInvokingResource() or resource
    add(mob, 0)
    return begin(mob, 0)
end)

exports('Stop', function(id)
    local mob = mobs[id]
    if not mob or mob.over then return false end
    finish(mob, 'stop', 0)
    return true
end)

exports('Get', function(id) return mobs[id] and forScripts(mobs[id]) or nil end)

exports('List', function()
    local out = {}
    for n, mob in ipairs(all()) do out[n] = forScripts(mob) end
    return out
end)

-- Those of a script go with it.
AddEventHandler('onResourceStop', function(name)
    if name == resource then return end
    for _, mob in ipairs(all()) do if mob.script == name then finish(mob, 'stop', 0) end end
end)

-- The start -----------------------------------------------------------------------------------------------------------------------

for _, text in ipairs(Settings.mistakes) do print('^3' .. text .. '^7') end
for _, text in ipairs(Songs.news) do print(text) end

-- "%s" and "%d" stand where a name or a number comes. Translation programs like to make "% s" out of them.
for code, words in pairs(Texts) do
    for key, text in pairs(words) do
        local gap = type(Texts.en[key]) == 'string' and Texts.en[key]:match('%%[sd]')
        if gap and not pcall(string.format, text, table.unpack(gap == '%s' and { '', '' } or { 1, 1 })) then
            print(("texts.lua: \"%s\" of '%s' has a mistake in its percent sign, it has to be %s. Until then the English text is used."):format(key, code, gap))
        end
    end
end
