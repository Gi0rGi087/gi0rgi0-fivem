-- /trapped test: a crashed car with a person of the game at the wheel, a few steps ahead. So staff can try everything alone. It goes away by itself.

Try = {}

local CAR, PEOPLE = 'asea', { 'a_m_y_business_01', 'a_f_y_business_01' }
local AHEAD, STAYS = 7.0, 25000                        -- metres before him; milliseconds that both stay when it is over
local NEAR = 15.0                                      -- metres: whoever has gone farther than that while the car was loading does not get it
local mine                                             -- { car, ped, net }

local function clear(it)
    for _, entity in ipairs({ it.ped, it.car }) do
        if DoesEntityExist(entity) then
            SetEntityAsMissionEntity(entity, true, true)
            DeleteEntity(entity)
        end
    end
    if mine == it then mine = nil end
end

local function model(name)
    local hash, ends = joaat(name), GetGameTimer() + 8000
    RequestModel(hash)
    while not HasModelLoaded(hash) and GetGameTimer() < ends do Wait(0) end
    return HasModelLoaded(hash) and hash or nil
end

RegisterNetEvent('gi0rgi0_rescue:try', function(asleep)
    if mine then clear(mine) end
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then return Rescue.say('not_now') end
    local at = GetOffsetFromEntityInWorldCoords(ped, 0.0, AHEAD, 0.0)
    local floor, me = Where.ground(at.x, at.y, at.z + 1.0), GetEntityCoords(ped)
    if not floor or math.abs(floor + 1.0 - me.z) > 1.5 or not Where.free(me, vector3(at.x, at.y, me.z), ped) then return Rescue.say('no_room') end
    local car, who = model(CAR), model(PEOPLE[math.random(#PEOPLE)])
    if not car or not who or #(GetEntityCoords(PlayerPedId()) - me) > NEAR then return Rescue.say('no_room') end                   -- he has gone while they were loading
    local it = { asleep = asleep }
    it.car = CreateVehicle(car, at.x, at.y, floor + .5, GetEntityHeading(ped) - 90.0, true, false)
    SetVehicleOnGroundProperly(it.car)
    SetVehicleDamage(it.car, 0.0, 2.2, .3, 900.0, 900.0, true)                                              -- the front is dented
    it.ped = CreatePedInsideVehicle(it.car, 4, who, -1, true, false)
    SetBlockingOfNonTemporaryEvents(it.ped, true)
    SetModelAsNoLongerNeeded(car) SetModelAsNoLongerNeeded(who)
    mine = it
    if asleep then
        RequestAnimDict('veh@low@front_ps@idle_duck')
        local ends = GetGameTimer() + 2000
        while not HasAnimDictLoaded('veh@low@front_ps@idle_duck') and GetGameTimer() < ends do Wait(0) end
        if DoesEntityExist(it.ped) then TaskPlayAnim(it.ped, 'veh@low@front_ps@idle_duck', 'sit', 8.0, -8.0, -1, 1, 0.0, false, false, false) end
        RemoveAnimDict('veh@low@front_ps@idle_duck')
    end
    -- The server has to know both first. A crash at 100 km/h leaves the windows whole, and this dent does not: it breaks them a few pictures late, so they are put back until then.
    local ends = GetGameTimer() + 700
    repeat
        Wait(0)
        if mine ~= it then return end
        if not DoesEntityExist(it.car) then return Rescue.say('no_car', Config.Command) end                  -- an anticheat has taken it away
        for window = 0, 1 do if not IsVehicleWindowIntact(it.car, window) then FixVehicleWindow(it.car, window) end end
    until GetGameTimer() >= ends
    it.net = NetworkGetNetworkIdFromEntity(it.car)
    TriggerServerEvent('gi0rgi0_rescue:tried', it.net, asleep)
    SetTimeout(200000, function() if mine == it then clear(it) end end)                                     -- whatever has happened to it
end)

function Try.over(scene)
    local it = mine
    if it and scene.net == it.net then SetTimeout(STAYS, function() clear(it) end) end
end

AddEventHandler('onResourceStop', function(name) if name == GetCurrentResourceName() and mine then clear(mine) end end)
