-- His own game notices that he has crashed. It compares pictures: the speed along the ground falls by Config.Speed within a fifth of a second, and the body of the car is hurt,
-- and the car has not been put somewhere else. What he loses by falling does not count, so a jump or a kerb is no crash.
-- Measured in the game on 27 December 2026 with ten kinds of blows: a container at 90 km/h costs 90 km/h and 42 of the 1,000 points of the body, the back of a car that stands costs
-- 94 km/h and 19 points at 140, a kerb at 140 costs 3 km/h and nothing. If a script stops the car, it costs no points.

Crash = {}

local SPAN, PICTURE, SLOW = 200, 50, 250               -- milliseconds that two pictures may lie apart, between two pictures, and while he is too slow for a crash
local HURT = Config.Speed / 6                          -- points that the body of the car has to lose
local JUMP = 10.0                                      -- metres from one picture to the next: more than that is a garage or a teleport
local LATER, LONGEST, STEADY = 1500, 6000, 500         -- milliseconds: so long after the blow we look whether he still sits there; ambulance scripts need longer to put him back
local SIREN = 100.0                                    -- metres
local EMERGENCY = 18                                   -- the class of police, fire service and ambulance

-- The cars with their siren on that are near, as numbers of the network, without those in Config.HelpCars and those in known. The server knows who drives them, and says whether he comes
-- to help. Only asked while somebody is trapped or has just crashed.
function Crash.sirens(at, known)
    local out = {}
    for _, car in ipairs(Config.Chase and {} or GetGamePool('CVehicle')) do
        if IsVehicleSirenOn(car) and GetVehicleClass(car) == EMERGENCY and not Settings.helps[GetEntityModel(car) & 0xFFFFFFFF] and #(GetEntityCoords(car) - at) <= SIREN and NetworkGetEntityIsNetworked(car) then
            local net = NetworkGetNetworkIdFromEntity(car)
            if not (known and known[net]) then out[#out + 1] = net end
        end
    end
    return out
end

-- Can somebody be trapped in this car at all? It has a door, its roof is closed (0, or 5 = stuck, but closed), and the owner has not left it out.
local function kind(car)
    if Settings.never(GetEntityModel(car), GetVehicleClass(car)) or not GetIsDoorValid(car, 0) then return false end
    if not IsVehicleAConvertible(car, false) then return true end
    local roof = GetConvertibleRoofState(car)
    return roof == 0 or roof == 5
end

local function flat(v) return math.sqrt(v.x * v.x + v.y * v.y) * 3.6 end
local function human(ped) return IsPedHuman(ped) == true or IsPedHuman(ped) == 1 end
Crash.human = human

-- The blow has come. The car must not blow up under him now. A moment later: does he still sit there? Whoever had no belt on has flown through the windscreen by then,
-- as his belt script wants it, and then there is nothing to do for us.
local function after(car)
    local engine = GetVehicleEngineHealth(car)
    Trapped.guard(car, true)
    local held = GetVehicleEngineHealth(car)
    local start, since = GetGameTimer(), nil
    while GetGameTimer() - start < LONGEST do
        Wait(100)
        local ped = PlayerPedId()
        if not DoesEntityExist(car) then break end
        if GetVehiclePedIsIn(ped, false) == car and GetPedInVehicleSeat(car, -1) == ped then
            since = since or GetGameTimer()
            if GetGameTimer() - start >= LATER and GetGameTimer() - since >= STEADY then
                if human(ped) then
                    TriggerServerEvent('gi0rgi0_rescue:crash', NetworkGetNetworkIdFromEntity(car), GetVehicleClass(car), Crash.sirens(GetEntityCoords(car)))
                    local asked = GetGameTimer()       -- the answer comes as a scene, or not at all
                    while not Trapped.on() and GetGameTimer() - asked < 2500 do Wait(50) end
                end
                break
            end
        else
            since = nil
            if GetGameTimer() - start >= LATER and not Out.helpless(ped, true) then break end
        end
    end
    Trapped.guard(car, false)
    -- Nobody is trapped: then its engine is as broken as the crash has made it, unless somebody has worked on it in the meantime or sits at its wheel by now.
    if not Trapped.on() and engine < held and DoesEntityExist(car) and NetworkHasControlOfEntity(car) and math.abs(GetVehicleEngineHealth(car) - held) < 1.0 then SetVehicleEngineHealth(car, engine) end
end

CreateThread(function()
    if not Config.Crash then return end
    local past, last = {}, nil                         -- the last pictures: { when, speed, body }; the car they are of
    while true do
        local ped = PlayerPedId()
        local car = GetVehiclePedIsIn(ped, false)
        if car == 0 or GetPedInVehicleSeat(car, -1) ~= ped or Trapped.on() or not kind(car) then
            past, last = {}, nil
            Wait(1000)
        else
            if car ~= last then past, last = {}, car end
            local now, at = GetGameTimer(), GetEntityCoords(car)
            local fast, body = flat(GetEntityVelocity(car)), GetVehicleBodyHealth(car)
            local before = past[#past]
            if before and #(at - before.at) > JUMP or IsEntityPositionFrozen(car) then past = {} end
            past[#past + 1] = { when = now, speed = fast, body = body, at = at }
            while past[2] and now - past[1].when > SPAN do table.remove(past, 1) end
            local top, whole = 0.0, 0.0
            for _, one in ipairs(past) do top, whole = math.max(top, one.speed), math.max(whole, one.body) end
            if top - fast >= Config.Speed and whole - body >= HURT then
                past, last = {}, nil
                after(car)
            end
            Wait(top > Config.Speed * .7 and PICTURE or SLOW)
        end
    end
end)
