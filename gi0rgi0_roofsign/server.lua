-- The server knows which car has which sign and decides everything. A player's game only asks, and whatever it sends is looked at again here.
-- Where exactly the sign stands on the roof every game finds out for itself (roof.lua), so nobody can send a place that is wrong.

local LOOK, ROUND = 5000, 2000                         -- milliseconds between two looks at the cars, and at who sits at a wheel
local DONE = { put = 'put a sign on', write = 'changed the sign on', remove = 'took the sign off' }
local WAITING = 'gi0rgi0_roofsign'                     -- under this name the signs wait while the script is stopped

local signs, any, visiting = {}, false, false          -- [network number of the car] = sign, and whether somebody looks after them, and after the drivers
local last, looks, seen = {}, {}, {}                   -- for each player: when he did what, and how his last sign looked. For each car: the plate with which we have seen it

local COMMAND = Config.Command

-- Players ------------------------------------------------------------------------------------------------------------------------

-- An answer is what it is about, why not (false = done), and something that belongs to it. Never nil in the middle: nobody knows whether the rest arrives then.
local function say(player, event, ...) TriggerClientEvent('gi0rgi0_roofsign:' .. event, player, ...) end

-- Has he done this within so many milliseconds? If not, it counts from now on.
local function again(player, what, wait)
    local his, now = last[player] or {}, GetGameTimer()
    if his[what] and now - his[what] < wait then return true end
    his[what], last[player] = now, his
    return false
end

-- Without colours and line breaks: a name must not be able to write lines of its own into the console.
local function nameOf(player) return ((GetPlayerName(player) or '?'):gsub('[%c%^]', '')) end

-- What a player's game says. Events that another script on the server makes up do not count. A changed game can send things that we cannot read, a function
-- in the place of a text for example: then nothing happens, and once a minute the console says whose game it was.
local function listen(event, fn)
    RegisterNetEvent('gi0rgi0_roofsign:' .. event, function(...)
        local player = tonumber(source)
        if not player or player <= 0 then return end
        local ok, problem = pcall(fn, player, ...)
        if not ok and not again(player, 'broken', 60000) then
            print(('Something from the game of %s (%d) could not be read: %s'):format(nameOf(player), player, problem))
        end
    end)
end

-- Does he have one of these jobs, with a grade that is high enough?
local function hasJob(player, jobs)
    local job, grade = Bridge.job(player)
    local lowest = job and jobs[job:lower()]
    return lowest ~= nil and (tonumber(grade) or 0) >= lowest
end

-- 'staff', 'use' or nil. An admin who may use every command also has "command.roofsignstaff".
local function rights(player)
    if IsPlayerAceAllowed(player, 'roofsign.staff') or IsPlayerAceAllowed(player, 'command.roofsignstaff') then return 'staff' end
    if Config.Everyone or IsPlayerAceAllowed(player, 'roofsign.use') or hasJob(player, Config.Jobs) then return 'use' end
end

-- The car at whose wheel he sits, or nothing and why not.
local function carOf(player)
    local ped = GetPlayerPed(player)
    local car = ped and ped ~= 0 and GetVehiclePedIsIn(ped, false) or 0
    if car == 0 or GetPedInVehicleSeat(car, -1) ~= ped then return nil, 'no_seat' end
    if GetVehicleType(car) ~= 'automobile' then return nil, 'no_roof' end
    return car, NetworkGetNetworkIdFromEntity(car)
end

-- Signs --------------------------------------------------------------------------------------------------------------------------

local function forPlayers(sign) return { model = sign.model, shape = sign.shape, lines = sign.lines, colour = sign.colour, letters = sign.letters, light = sign.light } end
local function forScripts(sign) return { shape = sign.shape, lines = { sign.lines[1], sign.lines[2] }, colour = sign.colour, letters = sign.letters, light = sign.light } end

-- Everybody hears of a change, and so do scripts of the owner: network number of the car, what, player (0 = a script or the server), the sign.
-- The console names whoever has written something.
local function tell(net, what, player)
    local sign = signs[net]
    say(-1, 'sign', net, sign and forPlayers(sign) or false, what, player)
    TriggerEvent('gi0rgi0_roofsign:changed', net, what, player, sign and forScripts(sign) or nil)
end

local function note(what, plate, who, lines)
    print((('%s %s %s%s'):format(who, DONE[what], plate or 'a car without a plate', lines and ': ' .. table.concat(lines, ' / ') or ''):gsub('%^', '')))
end

local function drop(net, what, player)
    signs[net] = nil
    tell(net, what, player)
end

local visit

-- The server knows this sign again by the plate of its car. If another car had to make room for it, that one keeps its sign, but only until the garage.
local function remember(sign)
    local gone = Memory.keep(sign.plate, sign.model, sign)
    if gone then
        for _, other in pairs(signs) do if other.plate == gone then other.keep = false end end
    end
    visit()
end

-- A script may write the plate of a car a moment after it has made it, or give it another one later. What the server remembers goes along.
local function follow(sign)
    if not DoesEntityExist(sign.car) then return end
    local plate = Memory.plate(sign.car)
    if plate == sign.plate then return end
    if sign.keep then Memory.forget(sign.plate) end
    sign.plate, seen[sign.car] = plate, plate or ''
    if sign.keep then remember(sign) end
end

-- A car can go between two calls, and then the natives of the server raise an error. That car has bad luck, but not the ones that come after it.
local function careful(fn, ...)
    local ok, answer = pcall(fn, ...)
    if ok then return answer end
    if not again(0, 'broken', 60000) then print('One car could not be looked at: ' .. tostring(answer)) end
end

-- Burnt out? With the explosion the health of the whole car is 0. That of its engine is then below 0 and falls for most of a minute, down to -4000. A car that
-- is only on fire has some health left, and one that no player has been near yet has 0 and 0.
local function burnt(car)
    local engine = GetVehicleEngineHealth(car)
    return engine <= -3999.0 or engine < 0 and GetEntityHealth(car) <= 0
end

local function lost(net, sign)
    if not DoesEntityExist(sign.car) or NetworkGetNetworkIdFromEntity(sign.car) ~= net or burnt(sign.car) then return true end
    follow(sign)
end

-- While there are signs: a look now and then whether their cars are still there and whole.
local function watch()
    if any then return end
    any = true
    CreateThread(function()
        while next(signs) do
            Wait(LOOK)
            local gone = {}
            for net, sign in pairs(signs) do if careful(lost, net, sign) then gone[#gone + 1] = net end end
            for _, net in ipairs(gone) do if signs[net] then drop(net, 'gone', 0) end end
        end
        any = false
    end)
end

-- A sign onto this car, or another one in the place of the one that is there. keep = the server remembers it with the plate, as one of the cars of whoever has
-- written it. stored = it is there already, and nothing about it is new.
local function put(net, car, data, what, player, keep, stored)
    local now, plate = signs[net], Memory.plate(car)
    if now then follow(now) end
    local by = player ~= 0 and Memory.who(player) or data.by or now and now.by
    signs[net] = { car = car, model = GetEntityModel(car), plate = plate, keep = keep, by = by, shape = data.shape, lines = data.lines, colour = data.colour, letters = data.letters, light = data.light ~= false }
    seen[car] = plate or ''
    if keep and not stored then remember(signs[net]) end
    tell(net, what, player)
    watch()
end

local function remove(net, player)
    follow(signs[net])
    Memory.forget(signs[net].plate)
    drop(net, 'remove', player)
end

local function light(net, on, player)
    local sign = signs[net]
    follow(sign)
    sign.light = on
    if sign.keep then remember(sign) end
    tell(net, on and 'on' or 'off', player)
end

-- A car that goes takes its sign along: the game soon gives its number to another one. The server still knows its plate.
AddEventHandler('entityRemoved', function(entity)
    seen[entity] = nil
    for net, sign in pairs(signs) do
        if sign.car == entity then return drop(net, 'gone', 0) end
    end
end)

-- Has this car had a sign? Then it is back.
local function back(net, car)
    local plate = Memory.plate(car) or ''
    if signs[net] or seen[car] == plate then return end
    local sign = Memory.find(plate, GetEntityModel(car))
    if sign then put(net, car, sign, 'back', 0, true) end
    seen[car] = plate                                  -- a script may give a car its real plate a moment after it has made it: then we look once more
end

local function look(player)
    local car, net = carOf(player)
    if car then back(net, car) end
end

-- While the server remembers something: who sits at a wheel?
function visit()
    if visiting or not Memory.any() then return end
    visiting = true
    CreateThread(function()
        while Memory.any() do
            Wait(ROUND)
            for _, player in ipairs(GetPlayers()) do careful(look, tonumber(player)) end
        end
        visiting = false
    end)
end

-- What players ask for -------------------------------------------------------------------------------------------------------------

local ready = {}                                       -- [name] = sign, the owner's and ours in the language of the server

-- May he write this? Or why not.
local function allowed(player, how, lines)
    if Words.bad(lines) then return 'bad_word' end
    if how ~= 'staff' and Words.reserved(lines, function(jobs) return hasJob(player, jobs) end) then return 'only_job' end
end

-- He wants to write: the panel opens in his game if he may.
listen('open', function(player)
    if again(player, 'open', 400) then return say(player, 'answer', 'open', 'quick') end
    if not rights(player) then return say(player, 'answer', 'open', 'no_right') end
    local car, net = carOf(player)
    if not car then return say(player, 'answer', 'open', net) end
    if Bridge.helpless(player) then return say(player, 'answer', 'open', 'not_now') end
    back(net, car)
    say(player, 'answer', 'open', false, net)
end)

-- A sign out of the panel, or words that he has typed after the command: the name of a ready sign, or his own words.
listen('put', function(player, data)
    local function no(why, more) say(player, 'answer', 'put', why, more) end
    if again(player, 'action', 400) then return no('quick') end
    local how = rights(player)
    if not how then return no('no_right') end
    local car, net = carOf(player)
    if not car then return no(net) end
    if Bridge.helpless(player) then return no('not_now') end

    data = type(data) == 'table' and data or {}
    local now, sign, why, line = signs[net], nil, nil, nil
    if type(data.words) == 'string' then
        local words = data.words:sub(1, 400)
        sign = ready[words:gsub('%s+', ' '):match('^ ?(.-) ?$'):lower()]
        if not sign then sign, why, line = Signs.read({ lines = words }, now or looks[player]) end
        if sign and now and Signs.same(sign, now) then                       -- the same once more: off
            note('remove', now.plate, ('%s (%d)'):format(nameOf(player), player))
            remove(net, player)
            return no(false, 'off')
        end
    else
        sign, why, line = Signs.read(data)
    end
    if not sign then return no(why, line) end
    why = allowed(player, how, sign.lines)
    if why then return no(why) end

    looks[player] = { shape = sign.shape, colour = sign.colour, letters = sign.letters }
    local new = { shape = sign.shape, lines = sign.lines, colour = sign.colour, letters = sign.letters, light = now and now.light }
    if type(data.light) == 'boolean' then new.light = data.light end
    if now and Signs.same(new, now) then               -- only the light is different, or nothing at all: but now it is his sign
        follow(now)
        now.keep, now.by = true, Memory.who(player)
        remember(now)
        if new.light ~= now.light then light(net, new.light, player) end
    else
        note(now and 'write' or 'put', Memory.plate(car), ('%s (%d)'):format(nameOf(player), player), new.lines)
        put(net, car, new, now and 'write' or 'put', player, true)
    end
    no(false, now and 'write' or 'put')
end)

-- Whoever sits at the wheel may take the sign off and switch its light, whatever his job is: it is on his car.
local function his(player, event)
    if again(player, 'action', 250) then return say(player, 'answer', event, 'quick') end
    local car, net = carOf(player)
    if not car then return say(player, 'answer', event, net) end
    if Bridge.helpless(player) then return say(player, 'answer', event, 'not_now') end
    back(net, car)
    if not signs[net] then return say(player, 'answer', event, 'none') end
    return net
end

local function takeOff(player)
    local net = his(player, 'remove')
    if not net then return end
    note('remove', signs[net].plate, ('%s (%d)'):format(nameOf(player), player))
    remove(net, player)
    say(player, 'answer', 'remove')
end
listen('remove', takeOff)

listen('light', function(player)
    local net = his(player, 'light')
    if not net then return end
    light(net, not signs[net].light, player)
    say(player, 'answer', 'light')
end)

-- His game has started: the language, all signs, and whether he belongs to the staff.
listen('hello', function(player)
    if again(player, 'hello', 3000) then return end
    local list = {}
    for net, sign in pairs(signs) do
        local entry = forPlayers(sign)
        entry.net = net
        list[#list + 1] = entry
    end
    say(player, 'list', Settings.language() or 'en', list, rights(player) == 'staff')
end)

AddEventHandler('playerDropped', function()
    local player = tonumber(source) or 0
    last[player], looks[player] = nil, nil
end)

-- Staff ----------------------------------------------------------------------------------------------------------------------------

local function all()                                   -- by number, as a list of its own: whoever hears of a change may change others in the same moment
    local out = {}
    for net, sign in pairs(signs) do out[#out + 1] = { net = net, sign = sign } end
    table.sort(out, function(a, b) return a.net < b.net end)
    return out
end

local function clear(player, metres)
    local reach, ped, count = tonumber(metres), player ~= 0 and GetPlayerPed(player), 0
    if metres and not (reach and reach > 0 and reach < 100000 and ped and ped ~= 0) then return say(player, 'answer', 'clear', 'failed') end
    local from = metres and GetEntityCoords(ped)
    for _, it in ipairs(all()) do
        local at = from and DoesEntityExist(it.sign.car) and GetEntityCoords(it.sign.car)
        local near = not from or at and (at.x - from.x) ^ 2 + (at.y - from.y) ^ 2 + (at.z - from.z) ^ 2 <= reach ^ 2
        if near and signs[it.net] == it.sign then      -- a script that has heard of the last one may have taken this one off itself
            remove(it.net, player)
            count = count + 1
        end
    end
    print(('%s took away %d signs.'):format(player == 0 and 'The console' or ('%s (%d)'):format(nameOf(player), player), count))
    if player ~= 0 then say(player, 'answer', 'clear', 'cleared', count) end
end

-- Whoever does not belong to the staff means his own sign.
listen('clear', function(player, metres)
    if rights(player) ~= 'staff' then return takeOff(player) end
    if not again(player, 'action', 400) then clear(player, metres) end
end)

-- For the console of the server. In the game the command belongs to the player's own game (panel.lua).
local function console(player, args)
    if player ~= 0 then return end
    if args[1] == 'clear' and not args[2] then return clear(0) end
    local list = all()
    print(('%d signs on cars. "%s clear" takes all of them away.'):format(#list, COMMAND))
    for _, it in ipairs(list) do print(('  %s: %s%s'):format(it.sign.plate or 'without a plate', table.concat(it.sign.lines, ' / '), it.sign.light and '' or ' (light off)')) end
end
if COMMAND ~= '' then RegisterCommand(COMMAND, console, false) end

-- For other scripts on the server. car = the entity, as CreateVehicleServerSetter or GetVehiclePedIsIn give it. Rights do not count here, the check of the text does.
-- "No" is false and never nil: FiveM loses everything that an export returns after a nil, so nobody would hear the reason. ----------

local function known(car)
    if type(car) ~= 'number' or car == 0 or not DoesEntityExist(car) then return nil, 'no_car' end
    if GetVehicleType(car) ~= 'automobile' then return nil, 'no_roof' end
    return NetworkGetNetworkIdFromEntity(car)
end

-- Puts a sign on the roof, or changes the one that is there. words = the name of a ready sign, a text, or two lines { 'HOT', 'DOGS' }.
-- options: shape, colour, letters, light = false, remember = true (as if a player had put it there: the server knows it again by the plate).
exports('Put', function(car, words, options)
    local net, why = known(car)
    if not net then return false, why end
    options = type(options) == 'table' and options or {}
    local now, found = signs[net], type(words) == 'string' and ready[words:lower()]
    local sign, wrong = Signs.read({ lines = found and found.lines or words, shape = options.shape, colour = options.colour or options.color, letters = options.letters }, found or now)
    if not sign then return false, wrong end
    if Words.bad(sign.lines) then return false, 'bad_word' end
    if type(options.light) == 'boolean' then sign.light = options.light else sign.light = not now or now.light end
    local keep = options.remember == true or now and now.keep or Memory.knows(Memory.plate(car) or '')
    if now and Signs.same(sign, now) then
        follow(now)
        if keep and not now.keep then                  -- nothing changes on the roof, so nobody hears of it
            now.keep = true
            remember(now)
        end
        if sign.light ~= now.light then light(net, sign.light, 0) end
    else
        put(net, car, sign, now and 'write' or 'put', 0, keep)
    end
    return true
end)

-- Switches the light in the sign on or off.
exports('Light', function(car, on)
    local net = known(car)
    if not net or not signs[net] then return false end
    on = on ~= false
    if signs[net].light ~= on then light(net, on, 0) end
    return true
end)

exports('Remove', function(car)
    local net = known(car)
    if not net or not signs[net] then return false end
    remove(net, 0)
    return true
end)

-- { shape, lines, colour, letters, light } or nothing
exports('Get', function(car)
    local net = known(car)
    return net and signs[net] and forScripts(signs[net]) or nil
end)

-- The start -----------------------------------------------------------------------------------------------------------------------

if not LoadResourceFile(GetCurrentResourceName(), 'stream/gi0_roofsign_classic.ydr') then
    print('^1The 3D objects are missing: there is nothing in the folder "stream". Take the ZIP from the Releases page, not the source code.^7')
end

ready = Settings.ready()

Memory.open(function(entry)
    local sign = Signs.read(entry)
    return sign and not Words.bad(sign.lines) and sign or nil
end)
visit()

-- The script stops, and its cars drive on. Their signs wait in a place that belongs to the server: it is there as long as the server runs, and no player's
-- game can write into it.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() or not next(signs) then return end
    local list = {}
    for net, sign in pairs(signs) do
        if DoesEntityExist(sign.car) then
            local entry = forPlayers(sign)
            entry.net, entry.plate, entry.keep, entry.by = net, Memory.plate(sign.car) or '', sign.keep, sign.by
            list[#list + 1] = entry
        end
    end
    GlobalState:set(WAITING, list, false)
end)

-- The next start puts them back, if the car is still the same one.
local function resume()
    local list = GlobalState[WAITING]
    if list == nil then return end
    GlobalState:set(WAITING, nil, false)
    for _, entry in ipairs(type(list) == 'table' and list or {}) do
        local net = type(entry) == 'table' and tonumber(entry.net) or 0
        local car = NetworkGetEntityFromNetworkId(net)
        if not signs[net] and DoesEntityExist(car) and GetEntityModel(car) == entry.model and (Memory.plate(car) or '') == entry.plate then
            local sign = Signs.read(entry)
            if sign and not Words.bad(sign.lines) then
                sign.light, sign.by = entry.light, tonumber(entry.by)
                put(net, car, sign, 'back', 0, entry.keep, Memory.knows(entry.plate))
            end
        end
    end
end
resume()

CreateThread(function()
    Wait(500)
    resume()                                           -- where another script listens to that place, the server writes everything down a moment later
    if not Memory.any() then return end
    for _, car in ipairs(GetAllVehicles()) do          -- cars that have come while the script was stopped: those that we know get their signs back
        careful(function() if DoesEntityExist(car) and GetVehicleType(car) == 'automobile' then back(NetworkGetNetworkIdFromEntity(car), car) end end)
    end
end)
