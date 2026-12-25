-- The server keeps the signs and the prices and decides everything. A player's game only asks, and whatever it sends is looked at again here.
-- One rule stands above all: a sign never shows a price that the pumps do not charge.

local SIZES = { tall = true, small = true }
local REACH, APART, HERE = 16.0, 3.0, Prices.HERE      -- metres: from a player to the sign he works on, from one sign to the next, from a sign to the middle of its station

local stations, signs, number = {}, {}, 0              -- [id] = station, [id] = sign, and the last number of a sign that staff have put up
local given, told = {}, {}                             -- what is not the normal price. [station] = { [fuel] = price } set by hand, { [fuel] = { price, script } } said by another script
local moved, gone = {}, {}                             -- [station] = how far the market has moved it; its ready sign is packed up
local info = {}                                        -- what petrol.lua knows about the petrol script that runs
local last, takes = {}, {}                             -- for each player: when he did what, and what his vehicle takes
local KEPT = 'gi0rgi0_pricesign_told'                  -- a variable of the server: there `told` waits while this script restarts. A restart of the whole server empties it

local LEAST, MOST, MARKET, COMMAND, JOBS = Config.Least, Config.Most, Config.Market, Config.Command, Config.Jobs     -- as settings.lua has made them usable

-- Players ------------------------------------------------------------------------------------------------------------------------

local function say(player, event, ...) TriggerClientEvent('gi0rgi0_pricesign:' .. event, player, ...) end

-- Has he done this within so many milliseconds? If not, it counts from now on.
local function again(player, what, wait)
    local his, now = last[player] or {}, GetGameTimer()
    if his[what] and now - his[what] < wait then return true end
    his[what], last[player] = now, his
    return false
end

-- Without colours and line breaks: a name must not be able to write lines of its own into the console.
local function nameOf(player)
    return player == 0 and 'The server' or ('%s (%d)'):format((GetPlayerName(player) or '?'):gsub('[%c%^]', ''), player)
end

-- What a player's game says. Events that another script on the server makes up do not count. A changed game can send things that we cannot read, a function
-- in the place of a number for example: then nothing happens, and once a minute the console says whose game it was.
local function listen(event, fn)
    RegisterNetEvent('gi0rgi0_pricesign:' .. event, function(...)
        local player = tonumber(source)
        if not player or player <= 0 then return end
        local ok, problem = pcall(fn, player, ...)
        if not ok and not again(player, 'broken', 60000) then print(('Something from the game of %s could not be read: %s'):format(nameOf(player), problem)) end
    end)
end

local function whereIs(player)
    local ped = player ~= 0 and GetPlayerPed(player)
    return ped and ped ~= 0 and GetEntityCoords(ped) or nil
end
local function away(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2) end

-- 'staff', 'price' (may change prices) or nil. An admin who may use every command also has "command.pricesignstaff".
local function rights(player)
    if IsPlayerAceAllowed(player, 'pricesign.staff') or IsPlayerAceAllowed(player, 'command.pricesignstaff') then return 'staff' end
    if IsPlayerAceAllowed(player, 'pricesign.use') then return 'price' end
    if not next(JOBS) then return nil end
    local job, grade = Bridge.job(player)
    local lowest = job and JOBS[job:lower()]
    return lowest and (tonumber(grade) or 0) >= lowest and 'price' or nil
end

-- Stations and their prices -------------------------------------------------------------------------------------------------------

-- The nearest station, by its middle, or nothing.
local function near(at)
    local best, metres = nil, HERE
    for _, station in pairs(stations) do
        local far = away(station, at)
        if far < metres then best, metres = station, far end
    end
    return best, metres
end
-- The station whose pumps stand here. A sign can stand far from the middle of its station, and the pump beside it charges what this sign says.
local function pumps(at)
    local best, metres = near(at)
    for _, sign in pairs(signs) do
        local far = away(sign, at)
        if far < metres then best, metres = sign.station, far end
    end
    return best
end

-- In a fixed order, for the console and for other scripts.
local function sorted(things)
    local out = {}
    for _, thing in pairs(things) do out[#out + 1] = thing end
    table.sort(out, function(a, b) return a.order < b.order end)
    return out
end

-- May a price move or be changed? Not where the pumps have a price of their own and do not ask the sign. Why not: "from" = the signs show the prices of this script,
-- "locked" = we do not even know them. Only the script itself can say them then.
local function free() return not info.script or info.linked == true end
local function why() return info.strange and 'locked' or 'from', info.script end

local main = Prices.lines[1]                           -- the line that a petrol script with one price for everything stands on
for _, line in ipairs(Prices.lines) do if line.fuel == 'regular' then main = line end end

-- The price that the petrol script or the owner says, before anything moves it. Nothing: this station does not sell it.
local function normal(station, line)
    if info.stations and station.told then return station.told[line.fuel] end
    if info.prices then return info.prices[line.fuel] end
    if not info.one then return line.price end
    if line == main then return info.one end
    if line.fuel == 'electric' then return info.electric end
    if info.linked and line.fuel ~= 'kerosene' then return main.price and main.price > 0 and line.price and info.one * line.price / main.price or info.one end
end

local function priceOf(station, line)
    local price, mine, theirs = normal(station, line), given[station.id], told[station.id]
    if theirs and theirs[line.fuel] and (free() or info.strange) then return theirs[line.fuel].price end
    if mine and mine[line.fuel] and free() then return mine[line.fuel] end
    if price and free() and MARKET then price = price * (moved[station.id] or 1) end
    return price and Prices.round(math.min(price, 10 ^ 4 - 1)) or nil
end

-- Works out all prices again. Whatever is new goes to all players, and to the scripts that want to know. player: who has changed it, 0 = nobody.
local running = false                                  -- at the start nobody has to hear of it: every game asks for everything
local function update(player)
    local news = {}
    for id, station in pairs(stations) do
        local prices, same = {}, true
        for _, line in ipairs(Prices.lines) do
            prices[line.fuel] = priceOf(station, line)
            same = same and prices[line.fuel] == station.prices[line.fuel]
        end
        if not same then news[id], station.prices = prices, prices end
    end
    if running and next(news) then
        say(-1, 'prices', news)
        for id, prices in pairs(news) do TriggerEvent('gi0rgi0_pricesign:changed', id, prices, player or 0) end
    end
end

local function store(key, value) SetResourceKvp(key, json.encode(value)) end
local function filled(list)
    local out = {}
    for id, his in pairs(list) do if next(his) then out[id] = his end end
    return out
end
local function savePrices() store('prices', filled(given)) end

-- A price of this station that is not the normal one, set by hand, or said by a script: the last word counts, and when that script goes, what was set by hand before.
-- No price: the normal one again.
local function set(station, fuel, price, script)
    local mine, theirs = given[station.id] or {}, told[station.id] or {}
    given[station.id], told[station.id] = mine, theirs
    price = price and Prices.round(price) or nil
    theirs[fuel] = price and script and { price = price, script = script } or nil
    if not (price and script) then mine[fuel] = price end
end

-- Has this script told us prices?
local function hasTold(script)
    for _, his in pairs(told) do for _, it in pairs(his) do if it.script == script then return true end end end
    return false
end

local function lineOf(fuel)
    fuel = Prices.fuel(fuel)
    for _, line in ipairs(Prices.lines) do if line.fuel == fuel then return line end end
end

-- The petrol script has started, stopped or changed its prices.
local function read()
    info = Petrol.now
    for _, station in pairs(stations) do station.told = nil end
    for _, his in ipairs(info.stations or {}) do
        local station = near(his.at)
        if station then station.told = his.prices end
    end
    update()
end
local function look()
    Petrol.look(read, hasTold)
    read()
end

-- Signs --------------------------------------------------------------------------------------------------------------------------

local function signForPlayers(sign) return { id = sign.id, size = sign.size, x = sign.x, y = sign.y, z = sign.z, h = sign.h, station = sign.station.id, hides = sign.hides } end
local function stationForPlayers(station) return { id = station.id, x = station.x, y = station.y, z = station.z, prices = station.prices } end

local function saveSigns()
    local out = {}
    for _, sign in ipairs(sorted(signs)) do
        if not sign.ready then out[#out + 1] = { id = sign.id, size = sign.size, x = sign.x, y = sign.y, z = sign.z, h = sign.h, station = sign.station.id } end
    end
    SetResourceKvp('signs', #out > 0 and json.encode(out) or '[]')
    SetResourceKvp('number', tostring(number))
end

local function addStation(id, name, at, order)
    stations[id] = { id = id, name = name, x = at.x + 0.0, y = at.y + 0.0, z = at.z + 0.0, prices = {}, order = order }
    return stations[id]
end

-- A sign out of what a game or the store says, or nothing.
local function make(data)
    if type(data) ~= 'table' or not SIZES[data.size] then return nil end
    local sign = { size = data.size }
    for _, name in ipairs({ 'x', 'y', 'z', 'h' }) do
        local n = data[name]
        if type(n) ~= 'number' or n ~= n or n > 20000 or n < -20000 then return nil end      -- NaN is not equal to itself
        sign[name] = n + 0.0
    end
    sign.h = sign.h % 360
    return sign
end

-- It belongs to the station that it stands at. If there is none, it makes one of its own.
local function join(sign, id)
    local name = id or 'sign_' .. sign.id
    sign.station = near(sign) or stations[name] or addStation(name, 'Sign ' .. sign.id, sign, 1000 + sign.id)
    sign.order, signs[sign.id] = 2000 + sign.id, sign
end

local function ready(station, place)
    local id = 'ready_' .. station.id
    if gone[station.id] or not place or signs[id] then return end
    local sign = make({ size = place.size or 'tall', x = place.x, y = place.y, z = place.z, h = place.h })
    if not sign then return print(('stations.lua: the place of the sign of "%s" cannot be read.'):format(station.id)) end
    sign.id, sign.station, sign.ready, sign.order, sign.hides = id, station, true, station.order, type(place.hides) == 'string' and place.hides ~= '' and place.hides or nil
    signs[id] = sign
    return sign
end

local function remove(sign)
    local id, last = sign.station.id, sign.station.order > 1000
    signs[sign.id] = nil
    if sign.ready then gone[id] = true end
    for _, other in pairs(signs) do last = last and other.station ~= sign.station end
    say(-1, 'sign', sign.id, false, last and id or nil)
    if last then                                       -- a station that a sign has made goes with its last sign, also in the games of all players: their pumps ask there
        stations[id], given[id], told[id], moved[id] = nil, nil, nil, nil
        savePrices()
    end
end

-- What players ask for -------------------------------------------------------------------------------------------------------------

-- His game has started: everything.
listen('hello', function(player)
    if again(player, 'hello', 3000) then return end
    local all, places = {}, {}
    for n, sign in ipairs(sorted(signs)) do all[n] = signForPlayers(sign) end
    for n, station in ipairs(sorted(stations)) do places[n] = stationForPlayers(station) end
    say(player, 'list', Settings.language(), all, places)
end)

-- He stands near these signs: what may he do there?
listen('near', function(player, ids)
    if type(ids) ~= 'table' or again(player, 'near', 400) then return end
    local out, his = {}, rights(player)
    for n = 1, 8 do
        local sign = signs[ids[n]]
        if sign and his then out[#out + 1] = { id = sign.id, price = free(), pack = his == 'staff', from = not free() and info.script or nil, locked = info.strange ~= nil } end
    end
    say(player, 'may', out)
end)

-- The sign that he wants to work on, or nil. The reason has been told then.
local function wanted(player, id, event)
    local function no(why, more) say(player, 'answer', event, why, more) end
    if again(player, 'action', 700) then return no('quick') end
    local his, sign, at = rights(player), signs[id], whereIs(player)
    if not his or event == 'remove' and his ~= 'staff' then return no('no_right') end
    if not sign then return no('gone') end
    if Bridge.helpless(player) then return no('not_now') end
    if not at or away(at, sign) > REACH then return no('too_far') end
    if event ~= 'remove' and not free() then return no(why()) end
    return sign
end

-- How far he may go with each line of this station: { [fuel] = { least, most, normal } }
local function limits(station)
    local out = {}
    for _, line in ipairs(Prices.lines) do
        local price = normal(station, line)
        if price then out[line.fuel] = { Prices.round(price * LEAST), Prices.round(math.min(price * MOST, 9999)), Prices.round(price) } end
    end
    return out
end

listen('change', function(player, id)
    local sign = wanted(player, id, 'change')
    if sign then say(player, 'open', sign.id, limits(sign.station)) end
end)

listen('price', function(player, id, prices)
    local sign = wanted(player, id, 'price')
    if not sign then return end
    local words = {}
    for fuel, limit in pairs(limits(sign.station)) do
        local price, old = type(prices) == 'table' and Prices.number(prices[fuel]), sign.station.prices[fuel]
        if price then
            price = Prices.round(math.max(limit[1], math.min(limit[2], price)))
            local his, mine, theirs = price ~= limit[3] and price or nil, given[sign.station.id], told[sign.station.id]
            local was = mine and mine[fuel] or theirs and theirs[fuel]
            if price ~= old or his and not was then    -- it may have moved to this price by itself: from now on it stays there
                set(sign.station, fuel, his)
                words[#words + 1] = price == old and ('%s stays at %s'):format(fuel, Prices.text(price)) or ('%s %s -> %s'):format(fuel, Prices.text(old or price), Prices.text(price))
            end
        end
    end
    if #words > 0 then
        table.sort(words)
        savePrices()
        update(player)
        print(('%s changed the prices at %s: %s'):format(nameOf(player), sign.station.name, table.concat(words, ', ')))
    end
    say(player, 'answer', 'price')                     -- after the new prices: until then his sign shows what he has typed
end)

listen('put', function(player, data)
    local function no(why) say(player, 'answer', 'put', why) end
    if again(player, 'action', 700) then return no('quick') end
    if rights(player) ~= 'staff' then return no('no_right') end
    if Bridge.helpless(player) then return no('not_now') end
    local sign, at = make(data), whereIs(player)
    if not sign then return no('failed') end
    if not at or away(at, sign) > REACH then return no('too_far') end
    for _, other in pairs(signs) do if away(other, sign) < APART then return no('taken') end end
    number = number + 1
    sign.id = number
    join(sign)
    saveSigns()
    update(player)                                     -- a new station has its prices before anybody hears of it
    say(-1, 'sign', sign.id, signForPlayers(sign), stationForPlayers(sign.station))
    print(('%s put up a sign (%s) at %s.'):format(nameOf(player), sign.size, sign.station.name))
    no(nil)                                            -- nothing is wrong
end)

listen('remove', function(player, id)
    local sign = wanted(player, id, 'remove')
    if not sign then return end
    remove(sign)
    if sign.ready then store('gone', gone) else saveSigns() end
    print(('%s took away the sign at %s.'):format(nameOf(player), sign.station.name))
    say(player, 'answer', 'remove')
end)

-- What his vehicle takes. Only for petrol scripts whose server works out what he pays: exports.gi0rgi0_pricesign:Price(player)
listen('takes', function(player, fuel)
    takes[player] = Prices.fuel(fuel)
    say(player, 'takes', takes[player])
end)

AddEventHandler('playerDropped', function()
    local player = tonumber(source)
    if player then last[player], takes[player] = nil, nil end
end)

-- The command ---------------------------------------------------------------------------------------------------------------------

local ACTIONS = {}

local function tell(player, text) if player == 0 then print(text) else say(player, 'text', text) end end
-- He has changed something: that also goes into the console.
local function done(player, text)
    tell(player, text)
    if player ~= 0 then print(('%s: %s'):format(nameOf(player), text)) end
end

function ACTIONS.list(player)
    local count = 0
    for _ in pairs(signs) do count = count + 1 end
    local from = 'from ' .. (info.script or 'Config.Lines') .. (info.linked and ', whose pumps ask the signs' or '')
    if info.strange and not hasTold(info.script) then from = ('from Config.Lines, because we cannot read those of %s'):format(info.script) end
    local out = {}
    for _, station in ipairs(sorted(stations)) do
        local words = {}
        for _, it in ipairs(Prices.shown(station.prices)) do words[#words + 1] = it.line.fuel .. ' ' .. Prices.text(it.price) end
        out[#out + 1] = ('%s: %s'):format(station.id, #words > 0 and table.concat(words, ', ') or 'no price')
    end
    tell(player, ('%d signs, %d stations, prices %s.'):format(count, #out, from))
    if player == 0 then for _, line in ipairs(out) do print(line) end end
end

-- set regular 1.99, set regular 1.99 grove, set regular 1.99 all. No price: the normal one again.
function ACTIONS.set(player, fuel, price, id)
    local line, at = lineOf(fuel), whereIs(player)
    local number = price and Prices.number((price:gsub(',', '.')))         -- 1,99 is a price as well
    if price and not number then id = price end
    local where = id and stations[id] or not id and at and pumps(at) or nil
    if not line then return tell(player, 'set regular 1.99, and behind it the id of a station or all. For regular also plus, premium, diesel, electric or kerosene, if the signs have it.') end
    if not where and id ~= 'all' then return tell(player, 'Which station? Its id (the console lists them with the command alone), or all.') end
    if not free() then return tell(player, ('The pumps of %s do not ask the signs, so a price cannot be changed here. README, "Your petrol script".'):format(info.script)) end
    for _, station in pairs(where and { where } or stations) do set(station, line.fuel, number) end
    savePrices()
    update(player)
    done(player, ('%s at %s: %s'):format(line.fuel, where and where.name or 'every station', number and Prices.text(number) or 'the normal price again'))
end

-- Everything that somebody or another script has set, or that has moved by itself, goes back to the normal price.
function ACTIONS.reset(player)
    given, told, moved = {}, {}, {}
    savePrices()
    store('market', moved)
    update(player)
    done(player, 'All prices are the normal ones again.')
end

-- clear: the signs that staff have put up go, and those that were there from the start stand again. clear 50: every sign within 50 metres goes.
function ACTIONS.clear(player, metres)
    local reach, at, count = tonumber(metres), whereIs(player), 0
    if metres and not (reach and at) then return tell(player, 'clear, or in the game clear 50: every sign within 50 metres') end
    for _, sign in ipairs(sorted(signs)) do
        if reach and away(at, sign) <= reach or not reach and not sign.ready then
            remove(sign)
            count = count + 1
        end
    end
    if not reach then
        gone = {}
        for _, station in ipairs(sorted(stations)) do
            local sign = Config.Ready and ready(station, station.place)
            if sign then say(-1, 'sign', sign.id, signForPlayers(sign), stationForPlayers(station)) end
        end
    end
    store('gone', gone)
    saveSigns()
    update()
    print(('%s took away %d signs.'):format(nameOf(player), count))
    if player ~= 0 then say(player, 'answer', 'clear', 'cleared', count) end
end

if COMMAND ~= '' then
    RegisterCommand(COMMAND, function(player, args)
        local what = args[1] and tostring(args[1]):lower()
        if player ~= 0 and rights(player) ~= 'staff' then return say(player, 'answer', 'command', 'no_right') end
        if player ~= 0 and (not what or SIZES[what]) then
            if Bridge.helpless(player) then return say(player, 'answer', 'command', 'not_now') end
            return say(player, 'place', what or 'tall')
        end
        local action = ACTIONS[what or 'list']
        if action then return action(player, args[2], args[3], args[4]) end
        tell(player, ('%s: nothing or list, set, reset, clear. In the game also tall and small.'):format(COMMAND))
    end, false)
end

-- For other scripts: README, "For your other scripts". "No" is false and never nil: FiveM loses everything that an export returns after a nil, so nobody
-- would hear the reason. -----------------------------------------------------------------------------------------------------------

-- A vector3, a vector4 or a table with the same names: whatever has this part.
local function part(value, name)
    local ok, found = pcall(function() return value[name] end)
    return ok and type(found) == 'number' and found or nil
end
-- The id of a station, or any point near it.
local function find(where)
    if type(where) == 'string' or type(where) == 'number' then return stations[tostring(where)] end
    local x, y, z = part(where, 'x'), part(where, 'y'), part(where, 'z')
    return x and y and z and near({ x = x, y = y, z = z }) or nil
end

-- where: 'all', the id of a station or a point near it. No price: the normal one again.
exports('Set', function(where, fuel, price)
    local line, station, script = lineOf(fuel), where ~= 'all' and find(where) or nil, GetInvokingResource() or GetCurrentResourceName()
    if not line then return false, 'no_line' end
    if where ~= 'all' and not station then return false, 'no_station' end
    if price and not Prices.number(price) then return false, 'no_price' end
    if not free() and not info.strange then return false, 'from_' .. info.script end
    for _, it in pairs(station and { station } or stations) do set(it, line.fuel, price and Prices.number(price), script) end
    if not price then savePrices() end                 -- what was set by hand is gone as well
    update(0)
    if info.strange and script == info.script then Petrol.told(script) end
    return true
end)

-- For petrol scripts with prices of their own: { { coords = vector3(...), prices = { regular = 1.99, diesel = 1.75 } }, ... }. Returns how many stations we know.
exports('SetAll', function(list)
    if not free() and not info.strange then return false, 'from_' .. info.script end
    local count, script = 0, GetInvokingResource() or GetCurrentResourceName()
    for _, his in pairs(type(list) == 'table' and list or {}) do
        local station = type(his) == 'table' and (find(his.coords) or find(his.id))
        if station and type(his.prices) == 'table' then
            count = count + 1
            for fuel, price in pairs(his.prices) do
                local line = lineOf(fuel)
                if line and Prices.number(price) then set(station, line.fuel, Prices.number(price), script) end
            end
        end
    end
    update(0)
    if count > 0 and info.strange and script == info.script then Petrol.told(script) end
    return count
end)

exports('Get', function(where, fuel)
    local station, line = find(where), lineOf(fuel or main.fuel)
    return station and line and station.prices[line.fuel] or false
end)

exports('List', function()
    local out = {}
    for n, station in ipairs(sorted(stations)) do out[n] = { id = station.id, name = station.name, x = station.x, y = station.y, z = station.z, prices = station.prices } end
    return out
end)

-- What this player pays for a litre where he stands, for what his vehicle takes. false: there is no station.
exports('Price', function(player)
    local at = whereIs(tonumber(player) or 0)
    local station = at and pumps(at)
    return station and (station.prices[takes[tonumber(player)] or ''] or station.prices[main.fuel]) or false
end)

-- The prices that a script has set go with it. And a petrol script that starts or stops may be the one that all prices come from.
AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then return SetConvar(KEPT, json.encode(filled(told))) end      -- it is ours that stops. The others say their prices only once
    local any = false
    for _, his in pairs(told) do for fuel, it in pairs(his) do if it.script == name then his[fuel], any = nil, true end end end
    if Petrol.concerns(name) then SetTimeout(3000, look) elseif any then update(0) end        -- a restart takes less: the signs do not notice it
end)
AddEventHandler('onResourceStart', function(name)
    if Petrol.concerns(name) then SetTimeout(500, look) end
end)

-- The start -----------------------------------------------------------------------------------------------------------------------

if not LoadResourceFile(GetCurrentResourceName(), 'stream/gi0_price_tall.ydr') then
    print('^1The 3D objects are missing: there is nothing in the folder "stream". Take the ZIP from the Releases page, not the source code.^7')
end
Settings.check()

-- What we have stored. If it cannot be read, it is kept under another name, and we start without it.
local function stored(key)
    local text = GetResourceKvpString(key)
    if not text or text == '' then return {} end
    local ok, value = pcall(json.decode, text)
    if ok and type(value) == 'table' then return value end
    SetResourceKvp(key .. '_broken', text)
    print(('What was stored as "%s" could not be read. The script starts without it.'):format(key))
    return {}
end

for id, on in pairs(stored('gone')) do gone[id] = on == true or nil end
number = tonumber(GetResourceKvpString('number')) or 0
for n, his in ipairs(type(Stations) == 'table' and Stations or {}) do
    local fine = type(his) == 'table' and type(his.id) == 'string' and part(his, 'x') and part(his, 'y') and part(his, 'z')
    if not fine or stations[his.id] then
        print(('stations.lua: number %d is left out, it needs an id of its own, x, y and z.'):format(n))
    else
        local station = addStation(his.id, tostring(his.name or his.id), his, n)
        station.place = his.sign
        if Config.Ready then ready(station, his.sign) end
    end
end
local lost = 0
for _, data in pairs(stored('signs')) do
    local sign = make(data)
    if sign and math.type(data.id) == 'integer' and not signs[data.id] then
        sign.id, number = data.id, math.max(number, data.id)
        join(sign, type(data.station) == 'string' and data.station or nil)
    else
        lost = lost + 1
    end
end
if lost > 0 then
    SetResourceKvp('signs_broken', GetResourceKvpString('signs'))
    print(('%d stored signs could not be read. The others stand.'):format(lost))
end
for id, his in pairs(stored('prices')) do
    for fuel, price in pairs(stations[id] and type(his) == 'table' and his or {}) do
        if Prices.fuel(fuel) and Prices.number(price) then set(stations[id], fuel, Prices.number(price)) end
    end
end
-- What other scripts had said before we stopped, if they still run.
local fine, before = pcall(json.decode, GetConvar(KEPT, '[]'))
for id, his in pairs(fine and type(before) == 'table' and before or {}) do
    for fuel, it in pairs(stations[id] and type(his) == 'table' and his or {}) do
        local price = type(it) == 'table' and type(it.script) == 'string' and GetResourceState(it.script) == 'started' and Prices.number(it.price)
        if price and Prices.fuel(fuel) then set(stations[id], fuel, price, it.script) end
    end
end

-- Prices that move by themselves: a small step up or down, and a little back to the normal price every time. At the very first start every station
-- begins somewhere else, or all of them would show the same for half an hour.
if MARKET then
    for id, share in pairs(stored('market')) do moved[id] = stations[id] and tonumber(share) or nil end
    local function step(share, size) return math.max(LEAST, math.min(MOST, share + (math.random() * 2 - 1) * size + (1 - share) * .1)) end
    for id in pairs(stations) do moved[id] = moved[id] or step(1, 3 * MARKET.step) end
    CreateThread(function()
        while true do
            store('market', moved)
            Wait(math.floor(MARKET.every * 60000))
            for id in pairs(stations) do moved[id] = step(moved[id] or 1, MARKET.step) end
            update()
        end
    end)
end
look()
running = true
