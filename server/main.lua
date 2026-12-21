-- gi0rgi0_livery, server side.
-- The server owns the timer. For each showcased vehicle it keeps a replicated state bag
-- { step = n, interval = s }; clients turn the step into a livery. Idle cost is one wake-up a second.

local STATE_KEY = 'gi0rgi0_livery'

local active = {}      -- [entity] = { interval, nextAt, step, starter, display }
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

local function start(entity, interval, starter, display)
    if active[entity] then stop(entity) end
    active[entity] = {
        interval = interval,
        nextAt = GetGameTimer() + interval * 1000,
        step = 0,
        starter = starter,
        display = display or false,
        seatWasEmpty = false, -- the person who starts it may be sitting in the driver's seat
    }
    if not display then commandCount = commandCount + 1 end
    Entity(entity).state:set(STATE_KEY, { step = 0, interval = interval }, true)
end

-- Permanent display vehicles -------------------------------------------------

local function spawnDisplay(index)
    local cfg = Config.DisplayVehicles[index]
    if type(cfg) ~= 'table' or not cfg.model or not cfg.coords then
        print(('[gi0rgi0_livery] Display vehicle #%d needs a model and coords; skipped.'):format(index))
        return
    end
    local c = cfg.coords
    local entity = CreateVehicleServerSetter(joaat(cfg.model), cfg.type or 'automobile', c.x, c.y, c.z, c.w or 0.0)
    local waited = 0
    while not DoesEntityExist(entity) and waited < 50 do
        Wait(100)
        waited = waited + 1
    end
    if not DoesEntityExist(entity) then
        print(('[gi0rgi0_livery] Could not create display vehicle #%d (%s). Is OneSync on and the model name right?'):format(index, cfg.model))
        return
    end
    if SetEntityOrphanMode then SetEntityOrphanMode(entity, 2) end -- keep it when no player is near
    if cfg.plate then SetVehicleNumberPlateText(entity, tostring(cfg.plate):sub(1, 8)) end
    if cfg.locked ~= false then SetVehicleDoorsLocked(entity, 2) end
    if cfg.frozen ~= false then FreezeEntityPosition(entity, true) end
    displays[index] = entity
    if Config.Debug then
        print(('[gi0rgi0_livery] display #%d created: entity %d, netId %d, %s at %.1f %.1f %.1f'):format(
            index, entity, NetworkGetNetworkIdFromEntity(entity), cfg.model, c.x, c.y, c.z))
    end
    start(entity, clamp(cfg.interval), 0, true)
end

local function isDisplay(entity)
    local data = active[entity]
    return data ~= nil and data.display
end

-- Command ---------------------------------------------------------------------

RegisterCommand(Config.Command, function(src, args)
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
end, not Config.AllowEveryone)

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

-- Timer -----------------------------------------------------------------------

CreateThread(function()
    if #Config.DisplayVehicles > 0 then
        if GetConvar('onesync', 'off') == 'off' then
            print('[gi0rgi0_livery] OneSync is off, so display vehicles cannot be created. The command still works.')
        else
            for index = 1, #Config.DisplayVehicles do spawnDisplay(index) end
        end
    end

    while true do
        if next(active) == nil and next(displays) == nil then
            Wait(1000)
        else
            Wait(250)
            local now = GetGameTimer()
            for entity, data in pairs(active) do
                if not DoesEntityExist(entity) then
                    active[entity] = nil
                    if not data.display then commandCount = commandCount - 1 end
                elseif now >= data.nextAt then
                    data.step = data.step + 1
                    data.nextAt = now + data.interval * 1000
                    Entity(entity).state:set(STATE_KEY, { step = data.step, interval = data.interval }, true)
                end
                -- Stop once somebody gets into the driver's seat after it has been empty.
                if active[entity] and not data.display and Config.StopWhenDriven then
                    if GetPedInVehicleSeat(entity, -1) == 0 then
                        data.seatWasEmpty = true
                    elseif data.seatWasEmpty then
                        stop(entity)
                    end
                end
            end
            -- Bring back a display vehicle that was deleted.
            local missing = {}
            for index, entity in pairs(displays) do
                if not DoesEntityExist(entity) then
                    missing[#missing + 1] = index
                    if Config.Debug then
                        print(('[gi0rgi0_livery] display #%d entity %d no longer exists on the server; creating it again'):format(index, entity))
                    end
                end
            end
            for _, index in ipairs(missing) do
                displays[index] = nil
                spawnDisplay(index)
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for entity in pairs(active) do
        if DoesEntityExist(entity) then Entity(entity).state:set(STATE_KEY, nil, true) end
    end
    for _, entity in pairs(displays) do
        if DoesEntityExist(entity) then DeleteEntity(entity) end
    end
end)
