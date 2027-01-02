-- The driver who is trapped. His game keeps him in his seat, in every picture anew: no lock on the door, nothing on his body that keeps him there.
-- So whatever comes in between, he is as free as before in the next picture: a police menu, a garage, a restart of this script, his death.

Trapped = {}

local E, G = 38, 47                                    -- INPUT_PICKUP, INPUT_DETONATE
-- What he cannot do: get out, drive, hoot, fly, shoot, throw. Everything else stays: camera, phone, inventory, radio, voice, chat.
local OFF = { 75, 59, 60, 61, 62, 63, 64, 71, 72, 86, 87, 88, 89, 90, 68, 69, 70, 91, 92, 99, 100, 114, 24, 25, 58, 257, 331, 345, 346, 347 }
local LOOK, ASK = 250, 10000                           -- milliseconds between two looks at the car; and between two questions to the server whether it is still true
local HOLD, AGAIN = 2000, 1500                         -- milliseconds: so long he holds the key to free himself; so long between two calls for help
local BRAKE = 76                                       -- INPUT_VEH_HANDBRAKE: the engine is off, and on a steep road the car would roll away from whoever helps
local ENGINE = 350.0                                   -- of 1,000: below that an engine smokes black and burns in the end
local WET = 1500                                       -- milliseconds under water before he gets out
local MOVED, MISSING, LONGEST = 25.0, 1500, 185000     -- metres from one look to the next: a garage or a teleport; milliseconds out of his seat; milliseconds that a scene lasts at most
local ASLEEP = Config.Unconscious * 1000 + 140000      -- the same for somebody unconscious
local RAMMED = 2.0                                     -- points that the body of the car loses when somebody rams it. A car that only stands wedged against his takes nothing

local mine                                             -- the scene, while he is trapped

local function yes(value) return value == true or value == 1 end
function Trapped.on() return mine ~= nil end

-- A hard-hit car catches fire and blows up by itself. Not while somebody sits in it and cannot get out. on = false takes everything back.
local guarded = {}                                     -- [car] = true
function Trapped.guard(car, on)
    if not on and mine and mine.car == car then return end                                                   -- the scene has begun: from now on it looks after the car
    guarded[car] = on or nil
    if not DoesEntityExist(car) then return end
    SetDisableVehicleEngineFires(car, on)
    SetDisableVehiclePetrolTankFires(car, on)
    SetDisableVehiclePetrolTankDamage(car, on)
    if on and GetVehicleEngineHealth(car) < ENGINE then SetVehicleEngineHealth(car, ENGINE) end
end

-- The scene is over: from now on the car starts by itself again when somebody gets in, as every car does, and its handbrake is off.
local function starts(car)
    if not DoesEntityExist(car) then return end
    SetVehicleEngineOn(car, false, true, false)
    SetVehicleHandbrake(car, false)
end

local function tell(event, ...) TriggerServerEvent('gi0rgi0_rescue:' .. event, ...) end

-- What the hint in the corner says. The seconds count down.
local function hint(left)
    local text = Rescue.text('trapped') .. '~n~~INPUT_PICKUP~ ' .. Rescue.text('call')
    if left <= 0 then return text .. '~n~~INPUT_DETONATE~ ' .. Rescue.text('free') end
    return text .. '~n~' .. Rescue.text('free_in', math.ceil(left / 1000))
end

-- A look at the car, four times a second. Returns why it is over, or nothing.
local function look(scene, car, ped, seen)
    local now, at = GetGameTimer(), GetEntityCoords(car)
    if #(at - seen.at) > MOVED then return 'moved' end
    seen.at = at
    if yes(GetIsVehicleEngineRunning(car)) then SetVehicleEngineOn(car, false, true, true) end               -- a key script may start it again
    if GetVehicleEngineHealth(car) < ENGINE and yes(NetworkHasControlOfEntity(car)) then SetVehicleEngineHealth(car, ENGINE) end        -- somebody may have pushed him from the wheel
    seen.wet = (GetEntitySubmergedLevel(car) > .5 or yes(IsPedSwimmingUnderWater(ped))) and (seen.wet or now) or nil
    if seen.wet and now - seen.wet >= WET then return 'water' end
    if yes(IsEntityOnFire(ped)) or yes(IsEntityOnFire(car)) then return 'fire' end                          -- IsVehicleEngineOnFire says yes after every hard crash, without a flame
    local body = GetVehicleBodyHealth(car)
    local lost = seen.body - body
    seen.body = body
    if scene.danger or now < seen.calm then return end
    if not seen.told and (yes(HasEntityBeenDamagedByAnyPed(ped)) or yes(HasEntityBeenDamagedByAnyPed(car)) or yes(HasEntityBeenDamagedByAnyVehicle(car)) and lost >= RAMMED) then
        seen.told = true
        return tell('danger')
    end
    if now >= seen.siren then
        seen.siren = now + 1000
        local siren = Crash.sirens(at, scene.helps)[1]
        if siren then tell('danger', siren) end
    end
end

-- The server knows who drives this car with its siren on: he comes to help.
RegisterNetEvent('gi0rgi0_rescue:helps', function(net)
    if not mine then return end
    mine.helps = mine.helps or {}
    mine.helps[net] = true
end)

local function run(scene)
    local car = Rescue.carOf(scene)
    if not car then
        if mine == scene then mine = nil end
        return tell('free', 'left_car')
    end
    scene.car = car
    local now = GetGameTimer()
    local seen = { at = GetEntityCoords(car), body = GetVehicleBodyHealth(car), siren = now, calm = now + 1500 }          -- calm: what the crash itself has done does not count as an attack
    local looked, asked, called, held, missing, cleared = 0, now, -AGAIN, nil, nil, false
    Trapped.guard(car, true)
    SetVehicleHandbrake(car, true)
    ShakeGameplayCam('MEDIUM_EXPLOSION_SHAKE', .22)
    while mine == scene and not scene.out and now - scene.since < (scene.asleep and ASLEEP or LONGEST) do
        Wait(0)
        now = GetGameTimer()
        local ped = PlayerPedId()
        if mine ~= scene or not DoesEntityExist(car) then break end
        if GetVehiclePedIsIn(ped, false) == car and GetPedInVehicleSeat(car, -1) == ped then missing = nil else missing = missing or now end
        if missing and now - missing > MISSING and not Out.half(scene) then
            tell('free', 'left_car')
            break
        end
        if not missing then
            for _, control in ipairs(OFF) do DisableControlAction(0, control, true) end
            DisableControlAction(27, 75, true)
            SetControlNormal(0, BRAKE, 1.0)            -- whoever sits at the wheel has the handbrake in his hand: what a script sets is gone in the next picture
        end
        if not cleared and now >= seen.calm then
            cleared = true
            ClearEntityLastDamageEntity(ped) ClearEntityLastDamageEntity(car)
        end
        if now - looked >= LOOK then
            looked = now
            local why = look(scene, car, ped, seen)
            if why then
                tell('free', why)
                break
            end
        end
        if now - asked >= ASK then
            asked = now
            Rescue.ask()
        end
        -- Unconscious: no hint and no key. E is "go to hospital" in the screens of the ambulance scripts.
        if not missing and not scene.asleep and not Out.helpless(ped, true) and not yes(IsPauseMenuActive()) then
            local rest = scene.free - now
            Rescue.hint(hint(rest))
            if yes(IsControlJustPressed(0, E)) and now - called >= AGAIN then
                called = now
                tell('call')
            end
            if rest <= 0 and (yes(IsControlPressed(0, G)) or yes(IsDisabledControlPressed(0, G))) then
                held = held or now
                Rescue.draw('spot', nil, .05, { 255, 255, 255 }, 120)
                Rescue.draw('ring', nil, .05 + .07 * math.max(0.0, 1 - (now - held) / HOLD), { 255, 255, 255 }, 230)
                if now - held >= HOLD then
                    held = now + 1500                  -- if the answer gets lost, he holds it once more
                    tell('free', 'self')
                end
            else
                held = nil
            end
        end
    end
    if mine == scene then mine = nil end
    Trapped.guard(car, false)
    if not (mine and mine.car == car) then starts(car) end
end

function Trapped.begin(scene)
    if mine == scene or scene.out or scene.drag then return end
    mine = scene
    CreateThread(function() run(scene) end)
end

function Trapped.over(scene)
    if mine == scene then mine = nil end
    if scene.kept then
        Trapped.guard(scene.kept, false)
        starts(scene.kept)
    end
end

-- The driver is a person of the game: whose game moves the car keeps it from burning, and him in his seat.
function Trapped.keep(scene, car, ped)
    if scene.player ~= 0 or scene.out or not yes(NetworkHasControlOfEntity(car)) then return end
    scene.kept = car
    Trapped.guard(car, true)
    SetVehicleHandbrake(car, true)
    if yes(GetIsVehicleEngineRunning(car)) then SetVehicleEngineOn(car, false, true, true) end
    if ped and yes(NetworkHasControlOfEntity(ped)) then SetBlockingOfNonTemporaryEvents(ped, true) end
end

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    if mine and mine.car then starts(mine.car) end
    mine = nil
    for _, scene in pairs(Rescue.all) do if scene.kept then starts(scene.kept) end end
    for car in pairs(guarded) do Trapped.guard(car, false) end
    StopGameplayCamShaking(true)
end)
