-- gi0rgi0_livery, server side.
-- The server owns the timer. For each showcased vehicle it keeps a replicated state bag
-- { step = n, interval = s, before = what it wore }; clients turn the step into a livery. Idle cost is one wake-up a second.
-- FiveM answers with an error when a vehicle goes between two questions, so every vehicle is looked after for itself (pcall).

local STATE_KEY = 'gi0rgi0_livery'

local active = {}      -- [entity] = { interval, nextAt, step, starter, display, before }
local displays = {}    -- [index into Config.DisplayVehicles] = entity
local commandCount = 0

local function notify(src, key, ...)
    if not src or src <= 0 then return end
    local text = Config.Text[key] or key
    if select('#', ...) > 0 then text = text:format(...) end
    TriggerClientEvent('chat:addMessage', src, { args = { 'Livery', text } })
end

local function clamp(n)
    n = math.floor(tonumber(n) or Config.DefaultInterval)
    if n < Config.MinInterval then n = Config.MinInterval end
    if n > Config.MaxInterval then n = Config.MaxInterval end
    return n
end

local function stop(entity)
    local data = active[entity]
    if not data then return end
    active[entity] = nil
    if not data.display then commandCount = commandCount - 1 end
    if DoesEntityExist(entity) then
        Entity(entity).state:set(STATE_KEY, nil, true)
    end
end

local function send(entity, data)
    Entity(entity).state:set(STATE_KEY, { step = data.step, interval = data.interval, before = data.before }, true)
end

local function start(entity, interval, starter, display)
    local before = active[entity] and active[entity].before        -- it runs already and gets another time
    if active[entity] then stop(entity) end
    active[entity] = {
        interval = interval,
        nextAt = GetGameTimer() + interval * 1000,
        step = 0,
        starter = starter,
        display = display or false,
        before = before,
        seatWasEmpty = false, -- the person who starts it may be sitting in the driver's seat
    }
    if not display then commandCount = commandCount + 1 end
    send(entity, active[entity])
end

-- Permanent display vehicles -------------------------------------------------

local KINDS = { automobile = true, bike = true, boat = true, heli = true, plane = true, submarine = true, trailer = true, train = true }

-- One line of Config.DisplayVehicles as people write it: { model, type, x, y, z, heading }, or what is wrong with it.
local function read(cfg)
    local hash = type(cfg) == 'table' and (math.type(cfg.model) == 'integer' and cfg.model or type(cfg.model) == 'string' and joaat(cfg.model))
    local found = { hash, hash and tostring(cfg.type or 'automobile'):lower() }
    for n, names in ipairs(hash and { { 'x' }, { 'y' }, { 'z' }, { 'w', 'h', 'heading' } } or {}) do
        names[#names + 1] = n
        for _, name in ipairs(names) do
            local ok, value = pcall(function() return cfg.coords[name] end)
            found[n + 2] = found[n + 2] or ok and tonumber(value) or nil
        end
    end
    if not found[5] or not found[3] or not found[4] then
        return nil, "it needs a model and coords, for example { model = 'sultanrs', coords = vector4(200.0, -930.0, 30.7, 150.0) }"
    end
    if not KINDS[found[2]] then return nil, ('type cannot be "%s", it has to be automobile, bike, boat, heli, plane, submarine, trailer or train'):format(tostring(cfg.type)) end
    found[6] = found[6] or tonumber(cfg.heading) or 0.0
    for n = 3, 6 do found[n] = found[n] + 0.0 end
    return found
end

local function spawnDisplay(index, cfg, found)
    local entity = CreateVehicleServerSetter(table.unpack(found, 1, 6))
    local waited = 0
    while not DoesEntityExist(entity) and waited < 50 do
        Wait(100)
        waited = waited + 1
    end
    if not DoesEntityExist(entity) then return end
    displays[index] = entity
    if SetEntityOrphanMode then SetEntityOrphanMode(entity, 2) end -- keep it when no player is near
    if cfg.plate then SetVehicleNumberPlateText(entity, tostring(cfg.plate):sub(1, 8)) end
    if tostring(cfg.locked) ~= 'false' then SetVehicleDoorsLocked(entity, 2) end
    if tostring(cfg.frozen) ~= 'false' then FreezeEntityPosition(entity, true) end
    if Config.Debug then
        print(('[gi0rgi0_livery] display #%d created: entity %d, netId %d, %s at %.1f %.1f %.1f'):format(
            index, entity, NetworkGetNetworkIdFromEntity(entity), cfg.model, found[3], found[4], found[5]))
    end
    start(entity, clamp(cfg.interval), 0, true)
end

-- Makes it, and makes it again when it was deleted. Each has a thread of its own, so one that does not come holds up no other.
local function keepDisplay(index, cfg)
    local found, problem = read(cfg)
    if not found then
        print(('^3config.lua: Config.DisplayVehicles, number %d: %s. It is left out.^7'):format(index, problem))
        return
    end
    if cfg.interval and not tonumber(cfg.interval) then
        print(('^3config.lua: Config.DisplayVehicles, number %d: interval has to be a number of seconds. Until then it is %d.^7'):format(index, clamp()))
    end
    local told = false
    while true do
        if not displays[index] or not DoesEntityExist(displays[index]) then
            if displays[index] and Config.Debug then
                print(('[gi0rgi0_livery] display #%d entity %d no longer exists on the server; creating it again'):format(index, displays[index]))
            end
            displays[index] = nil
            pcall(spawnDisplay, index, cfg, found)
            if not displays[index] then
                if not told then
                    print(('^3[gi0rgi0_livery] Could not create display vehicle #%d (%s). Is OneSync on and the model name right? It is tried again every minute.^7'):format(index, cfg.model))
                end
                told = true
                Wait(60000)
            end
        end
        Wait(1000)
    end
end

local function isDisplay(entity)
    local data = active[entity]
    return data ~= nil and data.display
end

-- Command ---------------------------------------------------------------------

local function liveryCommand(src, args)
    if src <= 0 then
        print('[gi0rgi0_livery] Use this command in the game, sitting in a vehicle.')
        return
    end
    local ped = GetPlayerPed(src)
    local vehicle = ped and ped ~= 0 and GetVehiclePedIsIn(ped, false) or 0
    if vehicle == 0 then return notify(src, 'not_in_car') end
    if isDisplay(vehicle) then return notify(src, 'is_display') end

    local arg = args[1] and tostring(args[1]):lower() or nil
    local running = active[vehicle] ~= nil

    if arg == 'stop' or (arg == nil and running) then
        if running then stop(vehicle) end
        return notify(src, 'stopped')
    end

    if not running and commandCount >= Config.MaxCommandVehicles then
        return notify(src, 'too_many')
    end

    local interval = clamp(arg)
    start(vehicle, interval, src, false)
    -- The client checks that the vehicle really has more than one livery and reports back.
    TriggerClientEvent('gi0rgi0_livery:started', src, NetworkGetNetworkIdFromEntity(vehicle), interval)
end
if Config.Command ~= '' then RegisterCommand(Config.Command, liveryCommand, not Config.AllowEveryone) end

-- The player who started a showcase tells us the vehicle has nothing to cycle.
RegisterNetEvent('gi0rgi0_livery:noLiveries', function(netId)
    local src = source
    if type(netId) ~= 'number' then return end
    local entity = NetworkGetEntityFromNetworkId(netId)
    local data = entity and active[entity]
    if not data or data.display or data.starter ~= src then return end
    stop(entity)
    notify(src, 'no_liveries')
end)

-- His game also tells what the vehicle wore. It goes along with every step: at the end it may be the game of somebody who came later that puts it back.
RegisterNetEvent('gi0rgi0_livery:before', function(netId, livery, mod)
    local data = type(netId) == 'number' and active[NetworkGetEntityFromNetworkId(netId)]
    if not data or data.starter ~= source or data.before then return end
    for _, n in ipairs({ livery or 'none', mod or 'none' }) do
        if math.type(n) ~= 'integer' or n < -1 or n > 255 then return end
    end
    data.before = { livery = livery, mod = mod }
    send(NetworkGetEntityFromNetworkId(netId), data)
end)

-- Timer -----------------------------------------------------------------------

local function turn(entity, data, now)
    if not DoesEntityExist(entity) then return stop(entity) end
    if now >= data.nextAt then
        data.step = data.step + 1
        data.nextAt = now + data.interval * 1000
        send(entity, data)
    end
    -- Stop once somebody gets into the driver's seat after it has been empty.
    if not data.display and Config.StopWhenDriven then
        if GetPedInVehicleSeat(entity, -1) == 0 then
            data.seatWasEmpty = true
        elseif data.seatWasEmpty then
            stop(entity)
        end
    end
end

CreateThread(function()
    local list = type(Config.DisplayVehicles) == 'table' and Config.DisplayVehicles or {}
    if list.model then list = { list } end             -- one vehicle, without the outer braces
    if #list > 0 and GetConvar('onesync', 'off') == 'off' then
        print('[gi0rgi0_livery] OneSync is off, so display vehicles cannot be created. The command still works.')
        list = {}
    end
    for index, cfg in ipairs(list) do
        CreateThread(function() keepDisplay(index, cfg) end)
    end

    while true do
        Wait(next(active) and 250 or 1000)
        local now = GetGameTimer()
        for entity, data in pairs(active) do pcall(turn, entity, data, now) end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for entity in pairs(active) do
        pcall(function() Entity(entity).state:set(STATE_KEY, nil, true) end)
    end
    for _, entity in pairs(displays) do pcall(DeleteEntity, entity) end
end)
