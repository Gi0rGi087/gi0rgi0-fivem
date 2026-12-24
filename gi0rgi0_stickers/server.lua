-- The server keeps all stickers and decides everything. A player's game only asks, and whatever it sends is looked at again here.
-- The stickers belong to the car as it drives around. Those on players' cars are also kept with the number plate, in the small store that every resource has.

local ME = GetCurrentResourceName()
local REACH, STANDS = 12.0, 1.0                        -- metres from the player to the middle of the car (a bus is long); metres per second: below that a car stands
local LOOK = 2000                                      -- milliseconds between two looks whether a car that has stickers in the store has come out of its garage
local AT_ONCE = 2                                      -- so many stickers come with one click: this side, and the other one
local LEAVES, RESTS = 20.0, 15 * 60000                 -- metres and milliseconds: whoever is so far from the car, or does nothing for so long, has to open it again

local cars = {}                                        -- [network number] = { car, plate, raw, model, list, last = number of the last sticker, kept = goes into the store }
local stored, looking = {}, false                      -- [plate][model] = { seen = day, list }: what the store has. Does the loop run that looks for these cars?
local plates = {}                                      -- [car] = the plate it had when we last looked
local last, work = {}, {}                              -- for each player: when he did what, and the car on which he may work right now: { net, car, till }

-- Players ------------------------------------------------------------------------------------------------------------------------

local function say(player, event, ...) TriggerClientEvent('gi0rgi0_stickers:' .. event, player, ...) end

-- Has he done this within so many milliseconds? If not, it counts from now on.
local function again(player, what, wait)
    local his, now = last[player] or {}, GetGameTimer()
    if his[what] and now - his[what] < wait then return true end
    his[what], last[player] = now, his
    return false
end

-- Without colours and line breaks: neither a name nor a number plate must be able to write lines of its own into the console.
local function plain(text) return (text:gsub('[%c%^]', '')) end
local function nameOf(player) return plain(GetPlayerName(player) or '?') end

-- What a player's game says. Events that another script on the server makes up do not count, and what we cannot read does nothing.
local function listen(event, fn)
    RegisterNetEvent('gi0rgi0_stickers:' .. event, function(...)
        local player = tonumber(source)
        if not player or player <= 0 then return end
        local ok, problem = pcall(fn, player, ...)
        if not ok and not again(player, 'broken', 60000) then
            print(('Something from the game of %s (%d) could not be read: %s'):format(nameOf(player), player, problem))
        end
    end)
end

-- 'staff', 'all' (may work on every car) or nothing. An admin who may use every command also has "command.stickersstaff".
local function rights(player)
    if IsPlayerAceAllowed(player, 'stickers.staff') or IsPlayerAceAllowed(player, 'command.stickersstaff') then return 'staff' end
    if Settings.everyone or IsPlayerAceAllowed(player, 'stickers.use') then return 'all' end
    local job, grade = Bridge.job(player)
    local lowest = job and Settings.jobs[job:lower()]
    return lowest and (tonumber(grade) or 0) >= lowest and 'all' or nil
end

-- Cars ---------------------------------------------------------------------------------------------------------------------------

-- The number plate without the spaces around it, and as the game says it.
local function plateOf(car)
    local raw = GetVehicleNumberPlateText(car) or ''
    return raw:gsub('^%s+', ''):gsub('%s+$', ''):upper(), raw
end

-- The car with this network number, or nothing. The server cuts a number to 16 bits, so 65547 would be car 11 as well, with a second list that nobody can take off.
local function carOf(net)
    if math.type(net) ~= 'integer' or net <= 0 then return end
    local car = NetworkGetEntityFromNetworkId(net)
    if not car or car == 0 or not DoesEntityExist(car) or NetworkGetNetworkIdFromEntity(car) ~= net then return end
    if GetEntityType(car) ~= 2 or GetVehicleType(car) == 'train' then return end
    return car
end

local function apart(a, b)
    local one, two = GetEntityCoords(a), GetEntityCoords(b)
    return math.sqrt((one.x - two.x) ^ 2 + (one.y - two.y) ^ 2 + (one.z - two.z) ^ 2)
end

-- Why he cannot reach this car at this moment, or nothing.
local function away(player, car)
    local ped = GetPlayerPed(player)
    if not ped or ped == 0 then return 'too_far' end
    if Bridge.helpless(player) then return 'not_now' end
    if apart(ped, car) > REACH then return 'too_far' end
end

-- Why he cannot put a sticker on it, or nothing.
local function unable(player, car)
    local why = away(player, car)
    if why then return why end
    if GetVehiclePedIsIn(GetPlayerPed(player), false) ~= 0 then return 'in_car' end
    if GetEntitySpeed(car) > STANDS then return 'moving' end
end

local function today() return os.time() // 86400 end

-- The store. A list belongs to a number plate and a model: another car with the same plate has one of its own and wipes nothing.
local function keyOf(plate, model) return ('kept:%d:%s'):format(model, plate) end
local function kept(plate, model) return stored[plate] and stored[plate][model] end
local function store(plate, model, its)                -- its = nothing: it goes out of the store
    if its then
        stored[plate] = stored[plate] or {}
        stored[plate][model] = its
        SetResourceKvpNoSync(keyOf(plate, model), json.encode(its))
    elseif kept(plate, model) then
        stored[plate][model] = nil
        if not next(stored[plate]) then stored[plate] = nil end
        DeleteResourceKvpNoSync(keyOf(plate, model))
    end
end

-- Writes what has changed.
local function keep(entry)
    if entry.kept then store(entry.plate, entry.model, #entry.list > 0 and { seen = today(), list = entry.list } or nil) end
end

-- Everybody hears of a change, and so do scripts of the owner: network number of the car, what, player (0 = a script or the server), how many it has now.
local function tell(net, what, player)
    local entry = cars[net]
    if entry and #entry.list == 0 then cars[net], entry = nil, nil end
    say(-1, 'car', net, entry and entry.list or false, what, player)
    TriggerEvent('gi0rgi0_stickers:changed', net, what, player, entry and #entry.list or 0)
end

-- Out of the store onto the car. Returns what we know about it then, or nothing: the store has nothing for it.
local function dress(net, car, plate, raw)
    local model = GetEntityModel(car)
    local his = kept(plate, model)
    if not his then return end
    local entry = { car = car, plate = plate, raw = raw, model = model, list = {}, last = 0, kept = true }
    for _, data in ipairs(his.list) do
        local sticker = Sticker.read(data, Pictures.all, Settings.limits)    -- a picture that the owner has taken out of the folder is left out
        if sticker and #entry.list < Settings.perCar then
            entry.last = entry.last + 1
            sticker.id, entry.list[#entry.list + 1] = entry.last, sticker
        end
    end
    if #entry.list == 0 then return end
    cars[net] = entry
    if his.seen ~= today() then store(plate, model, { seen = today(), list = his.list }) end
    tell(net, 'back', 0)
    return entry
end

-- What we know about this car, made when it is needed for the first time. This may ask the database. Somebody can be faster than our look at the store: then
-- the car gets first what it had.
local function entryOf(net, car)
    if cars[net] then return cars[net] end
    local plate, raw = plateOf(car)
    if dress(net, car, plate, raw) then return cars[net] end
    local entry = { car = car, plate = plate, raw = raw, model = GetEntityModel(car), list = {}, last = 0 }
    entry.kept = Settings.keep and plate ~= '' and Bridge.owner(plate, raw) ~= false
    if cars[net] then return cars[net] end             -- somebody else was quicker while the database was thinking
    cars[net] = entry
    return entry
end

-- A car can go between two questions, and then the server raises an error. That car has bad luck, but not those that come after it.
local function careful(fn, ...)
    local ok, answer = pcall(fn, ...)
    if ok then return answer end
    if not again(0, 'broken', 60000) then print('One car could not be looked at: ' .. tostring(answer)) end
end

-- A garage first makes the car and then gives it its plate, so a car counts as new as long as its plate changes.
local function visit(car)
    local plate, raw = plateOf(car)
    if plates[car] == plate then return end
    local net = NetworkGetNetworkIdFromEntity(car)
    if not cars[net] then dress(net, car, plate, raw) end
    plates[car] = plate
end

-- While the store has cars: a look now and then whether one of them has appeared.
local function look()
    if looking then return end
    looking = true
    CreateThread(function()
        while next(stored) do
            for _, car in ipairs(GetAllVehicles()) do if DoesEntityExist(car) then careful(visit, car) end end
            Wait(LOOK)
        end
        looking = false
    end)
end

-- A car that goes takes its stickers along: the game soon gives its number to another one. What is in the store stays there.
AddEventHandler('entityRemoved', function(entity)
    plates[entity] = nil
    for net, entry in pairs(cars) do
        if entry.car == entity then
            cars[net] = nil
            return tell(net, 'gone', 0)
        end
    end
end)

-- Stickers -----------------------------------------------------------------------------------------------------------------------

local function note(player, what, entry)
    print(('%s (%d) %s the car %s'):format(nameOf(player), player, what, entry.plate ~= '' and plain(entry.plate) or 'without a plate'))
end

local function add(net, entry, list, player)
    for _, sticker in ipairs(list) do
        entry.last = entry.last + 1
        sticker.id, entry.list[#entry.list + 1] = entry.last, sticker
    end
    plates[entry.car] = entry.plate                    -- it has its stickers, we need not look for them
    keep(entry)
    tell(net, 'put', player)
    if next(stored) then look() end
end

local function clear(net, player)
    local entry = cars[net]
    if not entry then return 0 end
    local count = #entry.list
    entry.list = {}
    keep(entry)
    tell(net, 'clear', player)
    return count
end

-- What players ask for -------------------------------------------------------------------------------------------------------------

-- Why he may not touch this car, or nothing. This may ask the database, and that takes a moment.
local function forbidden(player, net, car)
    if rights(player) then return end
    if not Settings.ownCar then return 'no_right' end
    local plate, raw = plateOf(car)
    if not Bridge.owns(player, car, plate, raw) then return 'not_yours' end
    if carOf(net) ~= car then return 'no_car' end
end

-- His game says when he is done. One that has been changed does not, and a script of the owner may have let him in for money: so his right also ends by itself.
local watching = false
local function over(player, his)
    local ped = GetPlayerPed(player)
    return GetGameTimer() > his.till or not ped or ped == 0 or not DoesEntityExist(his.car) or apart(ped, his.car) > LEAVES
end
local function watch()
    if watching then return end
    watching = true
    CreateThread(function()
        while next(work) do
            for player, his in pairs(work) do if careful(over, player, his) then work[player] = nil end end
            Wait(LOOK)
        end
        watching = false
    end)
end

-- He stands at a car and wants to begin. free = a script of the owner says that he may.
local function begin(player, net, free)
    local car = carOf(net)
    if not car then return 'no_car' end
    if #Pictures.list == 0 then return 'broken' end
    local why = unable(player, car) or not free and forbidden(player, net, car)
    if why then return why end
    work[player] = { net = net, car = car, till = GetGameTimer() + RESTS }
    watch()
    say(player, 'open', net, Settings.perCar)
end

listen('open', function(player, net)
    if again(player, 'open', 500) then return end
    local why = begin(player, net)
    if why then say(player, 'line', why) end
end)

listen('close', function(player) work[player] = nil end)

-- The car on which he works, or nothing: then he has been told why not. net = the number that his game names.
local function at(player, net)
    if again(player, 'action', 250) then return end
    local his, car = work[player], carOf(net)
    if not car or not his or his.net ~= net or his.car ~= car then return say(player, 'line', 'no_car') end
    local why = unable(player, car)
    if why then return say(player, 'line', why) end
    his.till = GetGameTimer() + RESTS
    return car
end

listen('put', function(player, net, list)
    local car = at(player, net)
    if not car then return end
    local new = {}
    for n = 1, AT_ONCE do
        local data = type(list) == 'table' and list[n]
        if data then
            local sticker, why = Sticker.read(data, Pictures.all, Settings.limits)
            if not sticker then return say(player, 'line', why) end
            new[#new + 1] = sticker
        end
    end
    if #new == 0 then return say(player, 'line', 'failed') end
    local entry = entryOf(net, car)
    if carOf(net) ~= car or cars[net] ~= entry then return say(player, 'line', 'no_car') end
    if #entry.list + #new > Settings.perCar then return say(player, 'line', 'full', Settings.perCar) end
    add(net, entry, new, player)
    note(player, ('put %s on'):format(new[1].picture), entry)
end)

listen('take', function(player, net, id)
    if not at(player, net) then return end
    local entry = cars[net]
    for n, sticker in ipairs(entry and entry.list or {}) do
        if sticker.id == id then
            table.remove(entry.list, n)
            keep(entry)
            tell(net, 'take', player)
            return note(player, ('took %s off'):format(sticker.picture), entry)
        end
    end
end)

-- /stickers clear: everything off this car, for whoever may work on it.
listen('clear', function(player, net)
    if again(player, 'action', 250) then return end
    local car = carOf(net)
    if not car then return say(player, 'line', 'no_car') end
    local why = away(player, car) or forbidden(player, net, car)
    if why then return say(player, 'line', why) end
    local entry = cars[net]
    local count = clear(net, player)
    say(player, 'line', 'cleared', count)
    if count > 0 then note(player, ('took all %d stickers off'):format(count), entry) end
end)

-- His game has started: the language, the pictures, and all cars that have stickers.
listen('hello', function(player)
    if again(player, 'hello', 3000) then return end
    local list = {}
    for net, entry in pairs(cars) do if #entry.list > 0 then list[#list + 1] = { net = net, list = entry.list } end end
    say(player, 'list', Settings.language(), Pictures.list, list)
end)

AddEventHandler('playerDropped', function()
    local player = tonumber(source) or 0
    last[player], work[player] = nil, nil
end)

-- The console: how many, and take all stickers off a car, also when it is in its garage. Players use the command in client.lua, their game finds the car.
local function console(player, args)
    if player ~= 0 then return end
    local plate = table.concat(args, ' ', 2):upper()
    if args[1] == 'clear' and plate ~= '' then
        local found = false
        for net, entry in pairs(cars) do
            if entry.plate == plate then
                found = true
                clear(net, 0)
            end
        end
        for model in pairs(stored[plate] or {}) do
            found = true
            store(plate, model)
        end
        return print((found and 'The stickers of %s are gone.' or 'No car with the plate %s has stickers.'):format(plain(plate)))
    end
    local out, count = 0, 0
    for _ in pairs(cars) do out = out + 1 end
    for _, models in pairs(stored) do for _ in pairs(models) do count = count + 1 end end
    print(('%d cars with stickers are out, the stickers of %d are kept. %s clear <number plate> takes all stickers off a car.'):format(out, count, Settings.command))
end
if Settings.command ~= '' then RegisterCommand(Settings.command, console, true) end

if Settings.item ~= '' then
    local function register()
        if not Bridge.item(Settings.item, function(player) say(tonumber(player), 'look') end) then return false end
        return true
    end
    -- The framework may start after us, or once more: then it has forgotten the item.
    if not register() then print(('Config.Item: there is no Qbox, QBCore or ESX yet that could know the item "%s". It is tried again when one starts.'):format(Settings.item)) end
    AddEventHandler('onServerResourceStart', function(name)
        if name == 'qbx_core' or name == 'qb-core' or name == 'es_extended' then register() end
    end)
end

-- For other scripts on the server. car = the entity, as CreateVehicleServerSetter or GetVehiclePedIsIn give it. Rights do not count here. --------------------
-- "No" is false and never nil: FiveM loses everything that an export returns after a nil, so nobody would hear the reason.

local function known(car)
    if math.type(car) ~= 'integer' or car == 0 or not DoesEntityExist(car) or GetEntityType(car) ~= 2 then return false, 'no_car' end
    return NetworkGetNetworkIdFromEntity(car)
end

-- Lets a player work on this car, also when he may not do it otherwise: for a workshop, or after he has paid.
exports('Open', function(player, car)
    local net, why = known(car)
    if not net then return false, why end
    why = begin(tonumber(player) or 0, net, true)
    if why then return false, why end
    return true
end)

-- All stickers of a car, as a list that Set takes.
exports('Get', function(car)
    local net = known(car)
    local out = {}
    for n, sticker in ipairs(net and cars[net] and cars[net].list or {}) do
        out[n] = {}
        for key, value in pairs(sticker) do if key ~= 'id' then out[n][key] = value end end
    end
    return out
end)

-- Puts a whole set on a car in the place of what is there. It fits every car of the same model.
exports('Set', function(car, list)
    local net, why = known(car)
    if not net then return false, why end
    if type(list) ~= 'table' or #list > Settings.perCar then return false, 'full' end
    local new = {}
    for n, data in ipairs(list) do
        new[n], why = Sticker.read(data, Pictures.all, Settings.limits)
        if not new[n] then return false, why end
    end
    local entry = entryOf(net, car)
    entry.list = {}
    add(net, entry, new, 0)
    return true
end)

exports('Clear', function(car)
    local net = known(car)
    return net and clear(net, 0) > 0 or false
end)

-- A car gets another number plate for good: its stickers go along.
exports('NewPlate', function(old, new)
    old, new = tostring(old or ''):gsub('^%s+', ''):gsub('%s+$', ''):upper(), tostring(new or ''):gsub('^%s+', ''):gsub('%s+$', ''):upper()
    if old == '' or new == '' or old == new then return false end
    for _, entry in pairs(cars) do if entry.plate == old then entry.plate = new end end
    if not stored[old] then return false end
    for model, its in pairs(stored[old]) do
        store(new, model, its)
        store(old, model)
    end
    return true
end)

-- The start -----------------------------------------------------------------------------------------------------------------------

for _, text in ipairs(Settings.wrong) do print('^3' .. text .. '^7') end
Pictures.read(GetResourcePath(ME), function(text) print('^3' .. text .. '^7') end)
if #Pictures.list == 0 then
    print('^1There is no picture in the folder "pictures". Take the ZIP from the Releases page, or put PNG files there, then: refresh, ensure ' .. ME .. '^7')
else
    print(('%d pictures in %d folders, %.1f MB.'):format(#Pictures.list, Pictures.sets, Pictures.megabytes))
end

-- "%s" and "%d" stand where a name or a number comes. Translation programs like to make "% s" out of them.
for code, words in pairs(Texts) do
    for key, text in pairs(words) do
        local gap = type(Texts.en[key]) == 'string' and Texts.en[key]:match('%%[sd]')
        if gap and not pcall(string.format, text, gap == '%s' and '' or 1) then
            print(("texts.lua: \"%s\" of '%s' has a mistake in its percent sign, it has to be %s. Until then the English text is used."):format(key, code, gap))
        end
    end
end

-- The store at the start. What cannot be read is left as it is and named: nothing is thrown away.
if Settings.keep then
    local names, old, broken = {}, {}, 0
    local search = StartFindKvp('kept:')
    if search ~= -1 then
        local name = FindKvp(search)
        while name do
            names[#names + 1] = name
            name = FindKvp(search)
        end
        EndFindKvp(search)
    end
    for _, name in ipairs(names) do
        local model, plate = name:match('^kept:(%-?%d+):(.+)$')
        local ok, data = pcall(json.decode, GetResourceKvpString(name) or '')
        if model and ok and type(data) == 'table' and type(data.list) == 'table' then
            if Settings.forget > 0 and today() - (tonumber(data.seen) or 0) > Settings.forget then old[#old + 1] = name
            else
                stored[plate] = stored[plate] or {}
                stored[plate][math.tointeger(model)] = { seen = data.seen, list = data.list }
            end
        else
            broken = broken + 1
        end
    end
    for _, name in ipairs(old) do DeleteResourceKvpNoSync(name) end
    if broken > 0 then print(('^3The stickers of %d cars in the store cannot be read. The others are there.^7'):format(broken)) end
    if next(stored) then look() end
end

AddEventHandler('onResourceStop', function(name) if name == ME then FlushResourceKvp() end end)
