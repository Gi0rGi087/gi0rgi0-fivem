-- Whoever helps. He steps up to the window, hits it three times with the emergency hammer, each time when the ring closes, and pulls the driver out. If the window has broken in the
-- crash, he bends the door open instead. The server says whether he may, and it counts the hits.

Helper = {}

local E = 38                                           -- INPUT_PICKUP
local NEAR, AT, SEEN = 7.0, 1.25, 12.0                 -- metres: here his game asks and loads what it needs; so near he has to stand; so near the car is looked at
-- While he does it: walking, running, jumping, weapons, cars, cover
local QUIET = { 30, 31, 32, 33, 34, 35, 21, 22, 23, 24, 25, 37, 44, 45, 140, 141, 142, 257, 263, 264 }
local WALK = { 32, 33, 34, 35 }                        -- whoever wants to walk stops working
local HAMMER, HAND = 'gi0_rescue_hammer', 57005        -- the bone of the right hand
local HELD = { .11, .015, -.01, -90.0, 0.0, 0.0 }      -- how it lies in the hand
-- A round: the ring closes, and at the same moment his hand is there. He may press so many milliseconds too early or too late.
local ROUND, EARLY, LATE, PAUSE = 1000, 190, 150, 260
-- Seconds: he has bent down and has got hold of him; so long he pulls at least, for each way out (out.lua), and at the very most; so long he keeps somebody who is half out without the key
local GRAB, PULLS, MOST, KEEPS = .6, { drag = 1.9, leave = 2.0 }, 3.0, 2.5
local BACK = 1.5                                       -- metres that he goes backwards with him in his arms: then the feet of the driver are out, too
local GREEN, WHITE, RED = { 120, 230, 120 }, { 255, 255, 255 }, { 235, 80, 70 }
-- The movements, all of the game: dictionary, name, after how many milliseconds the hand is there
local HIGH = { 'melee@small_wpn@streamed_core', 'car_down_attack', 650 }                                    -- a window at the height of his belt
-- A car on its roof: window and door are at his feet. He kneels before it, and only his upper body hits (48). The game's blow at something on the ground bends him so far forward that his head was in the car.
local LOW = { 'melee@small_wpn@streamed_core', 'car_down_attack', 650, flag = 48, knees = { 'amb@medic@standing@kneel@base', 'base' } }
local BEND = { 'veh@std@ds@enter_exit', 'd_locked', 500 }                                                   -- he tears at the door
local BOW = { 'mini@repair', 'fixing_a_ped' }                                                               -- nobody can get at the driver: he bows, both hands inside
local DRAG = { 'combat@drag_ped@', 'injured_drag_plyr' }                                                    -- everywhere else: backwards, the driver in his arms
local TURN = 70.0                                      -- degrees a second while he drags

local may, asked = nil, -10000                         -- may he help? Only asked where not everybody may, and again as long as he is near: his job can change
local ASK = 5000                                       -- milliseconds between two of these questions
local standing, busy                                   -- the hint on the screen: { scene, spot }; what he does right now
local fresh                                            -- the scene whose car he has just opened
local waiting                                          -- the answer of the server that he waits for

local function yes(value) return value == true or value == 1 end
local function tell(event, ...) TriggerServerEvent('gi0rgi0_rescue:' .. event, ...) end

local function unable(ped) return IsPedInAnyVehicle(ped, false) or IsPedRagdoll(ped) or Out.helpless(ped) or Trapped.on() or not Crash.human(ped) end

local function quiet() for _, control in ipairs(QUIET) do DisableControlAction(0, control, true) end end
local function walks() for _, control in ipairs(WALK) do if yes(IsDisabledControlPressed(0, control)) then return true end end return false end

local dicts = {}
local function loaded(dict, ms, each)
    local ends = GetGameTimer() + (ms or 0)
    dicts[dict] = true
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) and GetGameTimer() < ends do
        Wait(0)
        if each then each() end
    end
    return yes(HasAnimDictLoaded(dict))
end

RegisterNetEvent('gi0rgi0_rescue:may', function(answer) may = answer end)
RegisterNetEvent('gi0rgi0_rescue:answer', function(id, ok, why, what)
    if waiting and waiting.id == id then waiting.ok, waiting.why, waiting.what, waiting.come = ok, why, what, true end
end)
-- He has let too many rings pass, and the server has given his place away. Without this he would go on, and no hit would count.
RegisterNetEvent('gi0rgi0_rescue:lost', function(id)
    if not busy or busy.scene.id ~= id then return end
    busy = nil
    Rescue.say('lost')
end)
-- Asks the server. The answer comes into what is returned.
local function asks(event, scene, ...)
    waiting = { id = scene.id, ends = GetGameTimer() + 1500 }
    tell(event, scene.id, ...)
    return waiting
end
-- true = he may, false = he may not (the reason has been told), nothing = no answer yet
local function answered(mine)
    if not mine.come and GetGameTimer() < mine.ends then return nil end
    if waiting == mine then waiting = nil end
    if mine.come and not mine.ok and not mine.told and mine.why ~= 'gone' then Rescue.say(mine.why, mine.what) end
    mine.told = true
    return mine.ok == true
end
-- The same, and he waits for it.
local function ask(...)
    local mine = asks(...)
    while answered(mine) == nil do
        Wait(0)
        quiet()
    end
    return mine.ok == true
end

-- The hammer ------------------------------------------------------------------------------------------------------------------------------

-- Every game puts it by itself into the hand of the one who uses it, as an object of its own: so none can be left behind.
local hammers = {}                                     -- [number of a player] = { object, ends }
local complained = false

local function drop(player)
    local his = hammers[player]
    hammers[player] = nil
    if his and his.object and DoesEntityExist(his.object) then
        DetachEntity(his.object, true, true)           -- a thing that is deleted while it hangs on somebody can end the game
        DeleteEntity(his.object)
    end
end
local function take(player)
    local index, hash = GetPlayerFromServerId(player), joaat(HAMMER)
    local ped = index ~= -1 and GetPlayerPed(index) or 0
    if ped == 0 or #(GetEntityCoords(ped) - GetEntityCoords(PlayerPedId())) > 80 then return end
    if not yes(IsModelInCdimage(hash)) then
        if player == Rescue.me() and not complained then
            complained = true
            Rescue.say('broken')                       -- he hits with his fist
        end
        return
    end
    local mine = hammers[player] or {}
    hammers[player], mine.ends = mine, GetGameTimer() + 60000            -- longer than all rings that he may miss
    if mine.object then return end
    CreateThread(function()
        RequestModel(hash)
        while hammers[player] == mine and not HasModelLoaded(hash) and GetGameTimer() < mine.ends do Wait(0) end
        if hammers[player] ~= mine or not HasModelLoaded(hash) or not DoesEntityExist(ped) then return end
        local at = GetEntityCoords(ped)
        mine.object = CreateObjectNoOffset(hash, at.x, at.y, at.z - 3.0, false, false, false)
        SetModelAsNoLongerNeeded(hash)
        SetEntityCollision(mine.object, false, false)
        AttachEntityToEntity(mine.object, ped, GetPedBoneIndex(ped, HAND), HELD[1], HELD[2], HELD[3], HELD[4], HELD[5], HELD[6], true, true, false, true, 1, true)
        while hammers[player] == mine and GetGameTimer() < mine.ends and DoesEntityExist(ped) do Wait(250) end
        if hammers[player] == mine then drop(player) end
    end)
end
RegisterNetEvent('gi0rgi0_rescue:hammer', function(player, on) if on then take(player) else drop(player) end end)

-- Where he stands ----------------------------------------------------------------------------------------------------------------------------

local function off(ped, heading) return (heading - GetEntityHeading(ped) + 180) % 360 - 180 end

local function upright(car) return math.abs(GetEntityRoll(car)) < 35 and math.abs(GetEntityPitch(car)) < 35 end
-- On its roof: its doors still open. (Its angles say nothing: the game calls the same car rolled by 175 degrees or pitched by 171.)
local function over(car) return GetOffsetFromEntityInWorldCoords(car, 0.0, 0.0, 1.0).z - GetEntityCoords(car).z < -.8 end
-- Beside the door, where the game lets people get in: from here a door opens past him, and he can bend into the car. At a car on its roof the game knows no such place: a step behind the window.
local BEHIND = .60                                     -- metres
local function at_door(car, spot)
    if not spot.door or not upright(car) and not over(car) then return spot end
    local p = GetEntryPositionOfDoor(car, spot.door)
    if over(car) then
        local way = GetEntityForwardVector(car)
        p = vector3(spot.x - way.x * BEHIND, spot.y - way.y * BEHIND, spot.z)
    end
    return { number = spot.number, kind = spot.kind, window = spot.window, door = spot.door, pane = spot.pane, x = p.x, y = p.y, z = spot.z, heading = spot.heading }
end

-- Is the window at his feet?
local function low(spot) return not spot.anywhere and spot.pane.z - spot.z < .75 end

-- He steps up to the window and looks at it. Never longer than a second: if something is in his way, he does it from where he stands. each = what is drawn in the meantime
local function step(ped, spot, each)
    if spot.anywhere then return TaskTurnPedToFaceCoord(ped, spot.pane.x, spot.pane.y, spot.pane.z, 600) end
    local ends = GetGameTimer() + 1000
    local function far() local me = GetEntityCoords(ped) return math.sqrt((me.x - spot.x) ^ 2 + (me.y - spot.y) ^ 2) end
    if far() > .15 or math.abs(off(ped, spot.heading)) > 20 then
        TaskGoStraightToCoord(ped, spot.x, spot.y, spot.z, 1.0, 3500, spot.heading, .05)
        while GetGameTimer() < ends and far() > .2 and not unable(ped) do
            Wait(0)
            quiet()
            if each then each() end
        end
        ClearPedTasks(ped)
    end
    local start, from, by = GetGameTimer(), GetEntityHeading(ped), off(ped, spot.heading)
    local ms = 120 + math.abs(by) * 2
    repeat
        Wait(0)
        quiet()
        if each then each() end
        SetEntityHeading(ped, (from + by * math.min(1.0, (GetGameTimer() - start) / ms)) % 360)
    until GetGameTimer() - start >= ms
end

-- How far is he from the car itself, whatever its length? 0 = he touches it.
local function beside(car, me)
    local low, high = GetModelDimensions(GetEntityModel(car))
    local p = GetOffsetFromEntityGivenWorldCoords(car, me.x, me.y, me.z)
    local function over(at, from, to) return math.max(from - at, at - to, 0.0) end
    return math.sqrt(over(p.x, low.x, high.x) ^ 2 + over(p.y, low.y, high.y) ^ 2 + over(p.z, low.z, high.z) ^ 2)
end

-- Can this scene and this place still be worked at?
local function still(job)
    local ped = PlayerPedId()
    if busy ~= job or Rescue.all[job.scene.id] ~= job.scene or unable(ped) or not DoesEntityExist(job.car) or #(GetEntityCoords(job.car) - job.at) > .6 then return false end      -- 0.6: somebody pulls the car away
    if job.spot.anywhere then return beside(job.car, GetEntityCoords(ped)) < 2.8 end
    return #(GetEntityCoords(ped) - job.spot.pane) < 2.8
end

-- Begins something that takes a while, and cleans up behind it, whatever has happened.
local function work(scene, car, spot, fn)
    if busy then return end
    local job = { scene = scene, car = car, spot = spot, at = GetEntityCoords(car) }
    busy, standing = job, nil
    CreateThread(function()
        local ped = PlayerPedId()
        if GetResourceState('ox_inventory') == 'started' then TriggerEvent('ox_inventory:disarm', true) end          -- or it puts the weapon back into his hand five times a second
        SetCurrentPedWeapon(ped, joaat('WEAPON_UNARMED'), true)
        fn(job, ped)
        if busy == job then busy = nil end
        Helper.visit(GetEntityCoords(ped))             -- what comes next, without a pause
    end)
end

-- Opening the car -----------------------------------------------------------------------------------------------------------------------------

-- The moment in which he hits: the movement of the game comes down lower than most windows are, so his hand is led there, and the head of the hammer meets the glass.
local SHOULDER = 40269                                 -- of the arm with the hammer
local BEFORE, AFTER, HEAD = 130, 130, .15              -- milliseconds; metres from his wrist to the head of the hammer
local function strikes(ped, spot, ms)                  -- ms = after the hit, less than 0 = before it
    if spot.kind ~= 'window' or ms < -BEFORE or ms > AFTER then return end
    local from = GetPedBoneCoords(ped, SHOULDER, 0.0, 0.0, 0.0)
    local way = spot.pane - from
    local far = math.max(.01, #way)
    local to = from + way * (math.min(.56, math.max(.15, far - HEAD)) / far)
    SetIkTarget(ped, 4, 0, 0, to.x, to.y, to.z, 0, 90, 160)
end

-- One round. The ring closes and his arm comes down at the same time. Returns 'hit', 'miss', or nothing when he stops.
local function round(job, ped, how)
    local start, swung, hit, early = GetGameTimer(), false, false, false
    while true do
        Wait(0)
        quiet()
        local t = GetGameTimer() - start
        if not still(job) or t > 200 and walks() then return nil end
        if not swung and t >= ROUND - how[3] then
            swung = true
            if yes(HasAnimDictLoaded(how[1])) then TaskPlayAnim(ped, how[1], how[2], 6.0, -6.0, -1, how.flag or 0, 0.0, false, false, false) end
        end
        Rescue.hint('~INPUT_PICKUP~ ' .. Rescue.text('hit'))
        Rescue.draw('spot', job.spot.pane, .05, hit and GREEN or WHITE, 150)
        Rescue.draw('ring', job.spot.pane, .05 + .16 * math.max(0.0, 1 - t / ROUND), hit and GREEN or early and RED or WHITE, 235)
        if not hit and not early and yes(IsControlJustPressed(0, E)) then
            if t >= ROUND - EARLY then hit = true else early = true end
        end
        if hit then strikes(ped, job.spot, t - ROUND) end
        if hit and t >= ROUND then return 'hit' end
        if early and t >= ROUND - how[3] or t >= ROUND + LATE then return 'miss' end
    end
end

local function open_it(job, ped)
    local scene, spot = job.scene, job.spot
    local kind = spot.kind
    if kind == 'door' then
        spot = at_door(job.car, spot)
        job.spot = spot
    end
    step(ped, spot)
    if not still(job) or not ask('start', scene, spot.number, kind) then return end
    local how = low(spot) and LOW or kind == 'door' and BEND or HIGH
    loaded(how[1], 1500)
    if how.knees and loaded(how.knees[1], 1500) and still(job) then
        job.knees = how.knees
        TaskPlayAnim(ped, how.knees[1], how.knees[2], 4.0, -4.0, -1, 1, 0.0, false, false, false)
        local ends = GetGameTimer() + 550              -- until he is down
        while GetGameTimer() < ends do
            Wait(0)
            quiet()
        end
    end
    local hits = 0
    while hits < 3 and still(job) and not scene.open do
        local result = round(job, ped, how)
        if not result then
            StopAnimTask(ped, how[1], how[2], 4.0)
            tell('stop')
            return
        end
        if result == 'hit' then
            hits = hits + 1
            tell('hit', scene.id)
            if hits < 3 then Rescue.sound((kind == 'window' and 'tap' or 'bend') .. hits, spot.pane) end
        else
            StopAnimTask(ped, how[1], how[2], 4.0)
            tell('miss', scene.id)                     -- he is still at it: the server keeps his place
        end
        local now = GetGameTimer()
        local ends = now + (result == 'hit' and PAUSE + 140 or PAUSE)
        while GetGameTimer() < ends do
            Wait(0)
            quiet()
            if result == 'hit' then strikes(ped, spot, GetGameTimer() - now) end
        end
    end
    -- The last hit is on its way: the server says when the car is open. If it has not counted one, he goes on.
    local ends = GetGameTimer() + 900
    while not scene.open and GetGameTimer() < ends and still(job) do Wait(0) end
    fresh = scene.open and scene or nil
end
local function open(job, ped)
    open_it(job, ped)
    if job.knees and not (fresh == job.scene and yes(IsControlPressed(0, E))) then StopAnimTask(ped, job.knees[1], job.knees[2], 3.0) end        -- whoever pulls at once stays down
end

-- Pulling him out ------------------------------------------------------------------------------------------------------------------------------

-- He gets up from pulling, whichever movement it was. Most of them go on until somebody stops them.
local function rise(ped)
    for _, how in ipairs({ BOW, DRAG, LOW.knees }) do if how[1] then StopAnimTask(ped, how[1], how[2], 3.0) end end
end

-- Where his hands go: outside onto the shoulders of the driver, one onto each. Until 29 December they were led to the bones inside, often both to the same one: the arms went through the driver.
local ARMS, SHOULDERS, CHEST = { { 4, 40269 }, { 3, 45509 } }, { 40269, 45509 }, 24818                      -- his arms; bones of the upper arms and of the chest
local LONG, PALM, ASIDE, SKIN, THICK = .54, .09, .10, .16, .17                                              -- metres: from shoulder to wrist; from wrist to palm; from the joint out to the sleeve; so far from the joint his wrist stays at least; the chest
local function bone(ped, which) return GetPedBoneCoords(ped, which, 0.0, 0.0, 0.0) end
local function toward(way, metres) return way * (metres / math.max(.01, #way)) end
local function dot(a, b) return a.x * b.x + a.y * b.y + a.z * b.z end
-- How near does a straight arm from a to b come to this place?
local function passes(a, b, place)
    local way = b - a
    local part = math.max(0.0, math.min(1.0, dot(place - a, way) / math.max(.0001, dot(way, way))))
    return #(a + way * part - place)
end
-- { { arm, from, to, far = metres from his shoulder to that of the driver }, ... }
local function grips(ped, him)
    local chest, mine, his = bone(him, CHEST), {}, {}
    for n = 1, 2 do mine[n], his[n] = bone(ped, ARMS[n][2]), bone(him, SHOULDERS[n]) end
    -- They stand face to face, or one behind the other: each arm takes the shoulder with which the two do not cross.
    if #(mine[1] - his[2]) + #(mine[2] - his[1]) < #(mine[1] - his[1]) + #(mine[2] - his[2]) then his[1], his[2] = his[2], his[1] end
    local out = {}
    for n = 1, 2 do
        local from, joint = mine[n], his[n]
        local out_of_him = toward(joint - chest, ASIDE) + toward(from - joint, PALM)
        out[n] = { arm = ARMS[n][1], from = from, to = joint + toward(out_of_him, math.max(SKIN, #out_of_him)), far = #(joint - from), other = his[3 - n] }
    end
    return out, chest
end
local function hold(ped, him)
    if not him or not DoesEntityExist(him) then return end
    local both, chest = grips(ped, him)
    for _, one in ipairs(both) do
        local way = one.to - one.from
        local to = one.from + toward(way, math.min(LONG, #way))
        -- The shoulder behind the chest or behind the other shoulder cannot be reached from here: this hand does what the movement of the game does with it.
        if one.far < 1.6 and passes(one.from, to, chest) >= THICK and passes(one.from, to, one.other) >= THICK then SetIkTarget(ped, one.arm, 0, 0, to.x, to.y, to.z, 0, 150, 200) end
    end
end

-- Cars are not equally wide: if his arms are too short from where he stands, he goes on a little, until his hands are at the driver. most = metres. The car does not stop him in the meantime.
local STEP = .8                                        -- metres a second
local function closer(job, ped, him, most)
    if not him or not DoesEntityExist(him) or yes(IsEntityAttachedToEntity(him, ped)) then return end
    SetEntityNoCollisionEntity(ped, job.car, true)
    local both = grips(ped, him)
    local least = math.min(#(both[1].to - both[1].from), #(both[2].to - both[2].from))
    job.near = job.near or 0.0
    if least <= LONG or least > 1.6 or job.near >= most then return end
    local go = math.min(STEP * GetFrameTime(), most - job.near)
    local me, to = GetEntityCoords(ped), bone(him, SHOULDERS[1])
    local x, y = to.x - me.x, to.y - me.y
    local far = math.max(.01, math.sqrt(x * x + y * y))
    SetEntityCoordsNoOffset(ped, me.x + x / far * go, me.y + y / far * go, me.z, true, true, false)
    job.near = job.near + go
end

-- He opened the door from behind it. While he pulls he steps before the opening, or the driver would come through the pillar and the door behind it (seen in the game on 30 December 2026).
local OPENS, BACKWARDS = .35, 1.15                     -- seconds: then the door is out of his way; metres a second: a body that is moved does not walk by itself, so for this moment he is moved backwards, too
local function aside(job, ped, goes)
    if job.stands or not DoesEntityExist(job.car) then return end
    local seat = Rescue.seat(job.car)
    local way, me = GetEntityForwardVector(job.car), GetEntityCoords(ped)
    local to = GetOffsetFromEntityInWorldCoords(job.car, seat.x, seat.y, seat.z)
    local flat = math.max(.01, math.sqrt(way.x * way.x + way.y * way.y))
    local x, y = way.x / flat, way.y / flat
    local far = (to.x - me.x) * x + (to.y - me.y) * y
    if math.abs(far) < .03 then
        job.stands = true
        return
    end
    local go = (far < 0 and -1 or 1) * math.min(STEP * GetFrameTime(), math.abs(far))
    local ahead, back = GetEntityForwardVector(ped), goes and BACKWARDS * GetFrameTime() or 0.0
    SetEntityCoordsNoOffset(ped, me.x + x * go - ahead.x * back, me.y + y * go - ahead.y * back, me.z, true, true, false)
end

-- In which second of the movement is he? For the driver, if this game moves him as well (out.lua): so both of them are always at the same one.
function Helper.second(scene) return busy and busy.scene == scene and busy.second or nil end

-- He bends down to the driver from the first picture on, whatever the server is still thinking, and as soon as his hands are there the driver comes. The key is held: both go on. It is let go: both
-- stop where they are, and go on from there with the next press.
local function pull(job, ped)
    local scene, car, spot = job.scene, job.car, job.spot
    local way = spot.anywhere and 'leave' or 'drag'
    spot = at_door(car, spot)                          -- he comes out through the door, and that opens past him
    job.spot = spot
    local function ring(part)
        Rescue.hint('~INPUT_PICKUP~ ' .. Rescue.text('pull'))
        Rescue.draw('spot', spot.pane, .05, WHITE, 120)
        Rescue.draw('ring', spot.pane, .05 + .09 * math.max(0.0, 1 - part), WHITE, 235)
    end
    step(ped, spot, function() ring(0.0) end)          -- he sees from the first moment that he has to hold the key
    if not still(job) then return end
    local how = way == 'drag' and DRAG or BOW
    local door = spot.door and (upright(car) or over(car))
    if door then
        SetVehicleDoorOpen(car, spot.door, false, false)
        SetEntityNoCollisionEntity(ped, car, true)
    end
    loaded(how[1], 1500, function() ring(0.0) end)
    local plays, him = false, Rescue.driverOf(scene, car)
    local function begins()                            -- on a slow PC the movement comes later than he does
        if plays or not yes(HasAnimDictLoaded(how[1])) then return end
        plays = true
        TaskPlayAnim(ped, how[1], how[2], 4.0, -4.0, -1, 1, 0.0, false, false, false)
    end
    begins()
    local t, before, on, since, begun = 0.0, GetGameTimer(), true, 0, GetGameTimer()                        -- t = seconds that he has pulled; since = when he has let go of the key
    local at = GetEntityCoords(ped)
    local answer = asks('pull', scene, way)
    local function stops(away)
        rise(ped)
        tell('stop', away)
    end
    while true do
        Wait(0)
        quiet()
        local now = GetGameTimer()
        if on then t = t + (now - before) / 1000 end
        before = now
        job.second = t
        begins()
        if plays then SetEntityAnimSpeed(ped, how[1], how[2], on and (way ~= 'drag' or t >= GRAB) and 1.0 or 0.0) end
        if t > .15 and (way ~= 'drag' or t < GRAB + .2) then
            if way ~= 'drag' then closer(job, ped, him, .25) end
            hold(ped, him)
        end
        if on and door and way == 'drag' and t >= OPENS then aside(job, ped, t >= GRAB) end
        ring(t / PULLS[way])
        local loose = way ~= 'leave' and him and DoesEntityExist(him) and GetVehiclePedIsIn(him, false) ~= car          -- the driver is half out
        if not still(job) then return stops(true) end
        if answered(answer) == false then return rise(ped) end
        if yes(IsControlPressed(0, E)) or yes(IsDisabledControlPressed(0, E)) then
            if not on and now - begun > 350 then       -- the server does not listen to the same question twice in 0.3 seconds
                on, begun, answer = true, now, asks('pull', scene, way)
            end
        elseif not on then
            if walks() or now - since > KEEPS * 1000 then return stops(true) end
        elseif now - begun > 150 then
            if not loose then return stops() end
            on, since = false, now
            tell('stop')
        end
        if on and t >= PULLS[way] and (way ~= 'drag' or t >= MOST or #(GetEntityCoords(ped) - at) >= BACK) then break end
    end
    -- He is out. In the pose in which he holds him he waits for the word of the server. If that has got lost, he says it again.
    local ends, again = GetGameTimer() + 2000, 0
    while GetGameTimer() < ends and still(job) and not scene.out and not scene.drag do
        if GetGameTimer() >= again then
            again = GetGameTimer() + 500
            tell('pulled', scene.id)
        end
        if plays and way == 'drag' then SetEntityAnimSpeed(ped, how[1], how[2], 0.0) end
        Wait(0)
        quiet()
    end
    if not scene.drag then rise(ped) end
end

-- Dragging -----------------------------------------------------------------------------------------------------------------------------------------

-- He walks backwards and drags him along: forwards and backwards on the keys are the same, left and right turn him. E lets go.
local function drag(scene)
    local ped, start = PlayerPedId(), GetGameTimer()
    -- He has to lie on the ground first. If he is a player, his own game puts him there, and here one sees when he hangs on us. Until then nobody walks away with him.
    while not scene.out_done and GetGameTimer() - start < 4200 and Rescue.all[scene.id] == scene do
        local car = Rescue.carOf(scene)
        local him = Rescue.driverOf(scene, car)
        if him and DoesEntityExist(him) and yes(IsEntityAttachedToEntity(him, ped)) then break end
        Wait(0)
        quiet()
    end
    if Rescue.all[scene.id] ~= scene or unable(ped) or not loaded(DRAG[1], 1500, quiet) then
        rise(PlayerPedId())
        return tell('stop')
    end
    if not yes(IsEntityPlayingAnim(ped, DRAG[1], DRAG[2], 3)) then TaskPlayAnim(ped, DRAG[1], DRAG[2], 4.0, -4.0, -1, 1, 0.0, false, false, false) end
    local before = GetGameTimer()
    while Rescue.all[scene.id] == scene and not unable(ped) do
        Wait(0)
        quiet()
        local now = GetGameTimer()
        local by = TURN * (now - before) / 1000
        before = now
        local goes = yes(IsDisabledControlPressed(0, 32)) or yes(IsDisabledControlPressed(0, 33))
        SetEntityAnimSpeed(ped, DRAG[1], DRAG[2], goes and 1.0 or 0.0)
        if yes(IsDisabledControlPressed(0, 34)) then SetEntityHeading(ped, (GetEntityHeading(ped) + by) % 360) end
        if yes(IsDisabledControlPressed(0, 35)) then SetEntityHeading(ped, (GetEntityHeading(ped) - by) % 360) end
        Rescue.hint('~INPUT_PICKUP~ ' .. Rescue.text('let_go'))
        if yes(IsControlJustPressed(0, E)) then break end
    end
    if Rescue.all[scene.id] == scene then tell('stop') end
    StopAnimTask(PlayerPedId(), DRAG[1], DRAG[2], 3.0)
end

local drags                                            -- the scene in which he drags somebody
function Helper.go(scene)
    if scene.drag ~= Rescue.me() or drags == scene then return end
    drags = scene
    CreateThread(function()
        drag(scene)
        if drags == scene then drags = nil end
    end)
end

-- With the key ----------------------------------------------------------------------------------------------------------------------------------------

-- What he can do at this place right now: its hint, and what happens then
local function offer(scene, car, spot)
    if scene.open then return 'pull', pull end
    spot.kind = spot.window and yes(IsVehicleWindowIntact(car, spot.window)) and 'window' or 'door'
    if spot.number == 3 then return spot.kind == 'window' and 'windscreen' or 'frame', open end
    return spot.kind, open
end

-- The place that he stands at: { spot, metres }
local function place(car, me)
    local best, least
    for _, spot in ipairs(Where.places(car)) do
        local metres = spot.anywhere and beside(car, me) or math.sqrt((me.x - spot.x) ^ 2 + (me.y - spot.y) ^ 2) + math.max(0.0, math.abs(me.z - 1.0 - spot.z) - .8)
        if metres <= AT and (not least or metres < least) then best, least = spot, metres end
    end
    return best, least
end

-- The game wants the hint in every frame, so this runs in every frame, but only while he stands there.
local function stand(scene, car, spot)
    local mine = { scene = scene, spot = spot }
    standing = mine
    CreateThread(function()
        local ped, look, text, act = PlayerPedId(), 0, nil, nil
        while standing == mine and not busy and Rescue.all[scene.id] == scene and not scene.out and DoesEntityExist(car) do
            local now = GetGameTimer()
            if now >= look then
                look = now + 200
                spot = place(car, GetEntityCoords(ped))
                if not spot or unable(ped) or Rescue.asks and not may then break end
                text, act = offer(scene, car, spot)
            end
            Rescue.hint('~INPUT_PICKUP~ ' .. Rescue.text(text))
            -- Whoever has just opened the car and holds the key already goes on at once.
            if yes(IsControlJustPressed(0, E)) or act == pull and fresh == scene and yes(IsControlPressed(0, E)) then
                fresh = nil
                work(scene, car, spot, act)
                break
            end
            Wait(0)
        end
        if standing == mine then standing = nil end
    end)
end

-- Somebody who is trapped and at whom he aims can get out at once: only his own game knows whom he aims at.
local warned, AGAIN = {}, 2000                         -- [number of a scene] = when he has told it last; milliseconds. The first time his weapon may not have reached the server yet
local function aims()
    if not yes(IsPlayerFreeAiming(PlayerId())) then return end
    local on, entity = GetEntityPlayerIsFreeAimingAt(PlayerId())
    if not yes(on) then return end
    for id, scene in pairs(Rescue.all) do
        local car = GetGameTimer() - (warned[id] or -AGAIN) >= AGAIN and scene.player ~= Rescue.me() and Rescue.carOf(scene)
        if car and (entity == car or entity == Rescue.driverOf(scene, car)) then
            warned[id] = GetGameTimer()
            tell('aims', id)
        end
    end
end

-- In the game F at the door of a car pulls its driver out: two seconds, and nobody would need a hammer. So the key does nothing beside his seat, and whoever is on his way to this seat
-- from farther off stops. Every other seat and every other car is as always.
local ENTER, WHEEL, CLOSE = 23, -1, 2.6                -- INPUT_ENTER; his seat; metres from it
local doors = false
local function shut()
    if doors then return end
    doors = true
    CreateThread(function()
        local look, cars = 0, {}
        repeat
            local ped, now = PlayerPedId(), GetGameTimer()
            if now >= look then
                look, cars = now + 100, {}
                local me = GetEntityCoords(ped)
                for _, scene in pairs(Rescue.all) do
                    local car = not scene.out and Rescue.carOf(scene)
                    if car and #(GetEntityCoords(car) - me) < SEEN and not IsPedInAnyVehicle(ped, false) then
                        local seat = Rescue.seat(car)
                        cars[car] = #(GetOffsetFromEntityInWorldCoords(car, seat.x, seat.y, seat.z) - me)
                    end
                end
            end
            local to = next(cars) and GetVehiclePedIsTryingToEnter(ped) or 0
            if cars[to] and GetSeatPedIsTryingToEnter(ped) == WHEEL then ClearPedTasks(ped) end
            for _, metres in pairs(cars) do if metres < CLOSE then DisableControlAction(0, ENTER, true) end end
            Wait(0)
        until not next(cars)
        doors = false
    end)
end

-- Part of every look around in client.lua: is there a car near, and does he stand at a place where he can do something?
function Helper.visit(me)
    aims()
    if busy or drags then return end
    local ped, near = PlayerPedId(), false
    for _, scene in pairs(Rescue.all) do
        local car = not scene.out and scene.player ~= Rescue.me() and Rescue.carOf(scene)
        if car and #(GetEntityCoords(car) - me) < SEEN then
            near = scene
            shut()
            if Rescue.asks and GetGameTimer() - asked > (may == nil and 2000 or ASK) then
                asked = GetGameTimer()
                tell('may')
            end
            if not standing and (may or not Rescue.asks) and not unable(ped) then
                local spot = place(car, me)
                if spot then
                    stand(scene, car, spot)
                    break
                end
            end
        end
    end
    if near then
        for _, how in ipairs({ HIGH, LOW.knees, BEND, BOW, DRAG }) do loaded(how[1]) end                                    -- so that his body knows them when he presses E
    else
        may = nil                                      -- his job may have changed when he comes back
        if next(dicts) then
            for dict in pairs(dicts) do RemoveAnimDict(dict) end
            dicts = {}
        end
    end
end

function Helper.over(scene)
    warned[scene.id] = nil
    if standing and standing.scene == scene then standing = nil end
end

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    local ped = PlayerPedId()
    for player in pairs(hammers) do drop(player) end
    if busy or drags then ClearPedTasks(ped) end
    busy, drags, standing = nil, nil, nil
end)
