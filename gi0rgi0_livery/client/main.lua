-- gi0rgi0_livery, client side.
-- Does nothing until a showcased vehicle's state changes; then sets that vehicle's livery.

local STATE_KEY = 'gi0rgi0_livery'
local LIVERY_MOD = 48 -- mod slot used by vehicles whose liveries are tuning parts

local original = {} -- [entity] = { livery = n, mod = n } as it was before cycling

-- Returns 'livery' or 'mod' and how many choices the vehicle has, or nil when there is nothing to cycle.
local function liveryInfo(vehicle)
    local count = GetVehicleLiveryCount(vehicle)
    if count and count > 1 then return 'livery', count end
    SetVehicleModKit(vehicle, 0)
    local mods = GetNumVehicleMods(vehicle, LIVERY_MOD)
    if mods and mods > 1 then return 'mod', mods end
    return nil, 0
end

-- What the vehicle wore before. A player who comes later has never seen it, so the server tells him.
local function remember(vehicle, before)
    original[vehicle] = before or original[vehicle] or {
        livery = GetVehicleLivery(vehicle),
        mod = GetVehicleMod(vehicle, LIVERY_MOD),
    }
    return original[vehicle]
end

local function apply(vehicle, step, before)
    local kind, count = liveryInfo(vehicle)
    if not kind then return end
    remember(vehicle, before)
    -- Every player near the vehicle sets the same livery from the same step, so they always agree.
    if kind == 'livery' then
        SetVehicleLivery(vehicle, step % count)
    else
        SetVehicleMod(vehicle, LIVERY_MOD, step % count, false)
    end
    if Config.Debug then
        print(('[gi0rgi0_livery] netId %s | model %s | type %s | choices %d | step %d | set %d | now livery %s, mod48 %s, liveryCount %s, mod48Count %s'):format(
            tostring(NetworkGetNetworkIdFromEntity(vehicle)), GetDisplayNameFromVehicleModel(GetEntityModel(vehicle)), kind, count, step, step % count,
            tostring(GetVehicleLivery(vehicle)), tostring(GetVehicleMod(vehicle, LIVERY_MOD)),
            tostring(GetVehicleLiveryCount(vehicle)), tostring(GetNumVehicleMods(vehicle, LIVERY_MOD))))
    end
end

local function restore(vehicle)
    local before = original[vehicle]
    original[vehicle] = nil
    if not before or not Config.RestoreOnStop or not DoesEntityExist(vehicle) then return end
    -- Only the player whose game controls the vehicle puts it back; the game then shows it to the others.
    if not NetworkHasControlOfEntity(vehicle) then return end
    local kind = liveryInfo(vehicle)
    if kind == 'livery' then
        SetVehicleLivery(vehicle, before.livery)
    elseif kind == 'mod' then
        SetVehicleMod(vehicle, LIVERY_MOD, before.mod, false)
    end
end

-- The state can arrive a moment before the vehicle exists on this client, so wait briefly for it.
local function entityFromBag(bagName)
    for _ = 1, 50 do
        local entity = GetEntityFromStateBagName(bagName)
        if entity ~= 0 and DoesEntityExist(entity) then return entity end
        Wait(100)
    end
    return 0
end

AddStateBagChangeHandler(STATE_KEY, nil, function(bagName, _, value)
    CreateThread(function()
        local vehicle = entityFromBag(bagName)
        if vehicle == 0 or GetEntityType(vehicle) ~= 2 then return end
        if value == nil then
            restore(vehicle)
        elseif type(value) == 'table' and type(value.step) == 'number' then
            apply(vehicle, value.step, value.before)
        end
    end)
end)

-- Sent only to the player who ran the command.
RegisterNetEvent('gi0rgi0_livery:started', function(netId, interval)
    local vehicle = 0
    for _ = 1, 20 do
        if NetworkDoesNetworkIdExist(netId) then
            vehicle = NetworkGetEntityFromNetworkId(netId)
            if vehicle ~= 0 then break end
        end
        Wait(100)
    end
    if vehicle == 0 then return end
    local kind = liveryInfo(vehicle)
    if not kind then
        TriggerServerEvent('gi0rgi0_livery:noLiveries', netId)
        return
    end
    local before = remember(vehicle)
    TriggerServerEvent('gi0rgi0_livery:before', netId, before.livery, before.mod)
    TriggerEvent('chat:addMessage', { args = { 'Livery', Config.Text.started:format(interval) } })
end)

-- Forget vehicles that no longer exist, so the table cannot grow for ever.
CreateThread(function()
    while true do
        Wait(60000)
        for vehicle in pairs(original) do
            if not DoesEntityExist(vehicle) then original[vehicle] = nil end
        end
    end
end)
