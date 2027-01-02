-- He comes out of the car, bit by bit, as long as somebody pulls (Pierre, 29 December 2026: before that he sat there for two seconds and then climbed out by himself). Two ways:
-- 'drag': backwards in the arms of the one who pulls, out through the open door, the window or the windscreen. Until 30 December a door on the left had the game's own movement for two: in the game
-- the driver fell out on his head there, at vans and low cars right through the helper.
-- 'leave': nobody can get at him, so he climbs out as the game lets people climb out. Lets the other one go of the key, he stops where he is. Unconscious, he can be dragged on afterwards.
-- Only one game moves him: his own. A person of the game is moved by the game of the one who pulls.

Out = {}

local WAIT = 6500                                      -- milliseconds: climbing out of a car on its roof or side takes up to five seconds
local TAKES, LATE = .3, .1                             -- seconds: then he leaves his seat, before that the hands are on their way to him; so much later the game of another player hears that somebody pulls
local PACE, LEAST = 1.6, 600                           -- metres a second; milliseconds: so he is drawn out of his seat into the arms
local GLIDE = 800                                      -- milliseconds: so long he slides the rest of the way when he lies half in the car
local SITS_UP = { 'get_up@directional@movement@from_seated@standard', 'get_up_l_0' }                       -- awake: how he gets up out of the arms
local DRAG = 'combat@drag_ped@'
local LYING, LIES = 'dead', 'dead_a'
local DRAWN, REACH = 500, 6.0                          -- milliseconds: so long he is drawn from where he lies into the arms of the one who drags him; metres: from farther away he is not

local function yes(value) return value == true or value == 1 end

local busy, carried = {}, nil                          -- [number of a scene] = he is on his way out; carried = { scene, ped } that hangs on somebody

-- The movements of the ambulance scripts -----------------------------------------------------------------------------------------------

-- Qbox and QBCore keep with the character whether he is in last stand or dead, and tell his game about every change.
local his = {}
local function hear(about) his = type(about) == 'table' and about or {} end
RegisterNetEvent('QBCore:Player:SetPlayerData', function(data) hear(type(data) == 'table' and data.metadata) end)
RegisterNetEvent('QBCore:Client:OnPlayerUpdated', function(what, value)
    if what == 'metadata' then hear(value) elseif what == 'all' then hear(type(value) == 'table' and value.metadata) end
end)
-- Is he unconscious or in handcuffs, as far as his game knows? down = only the first of the two: whoever sits trapped in handcuffs can still call and free himself.
function Out.helpless(ped, down)
    local state = LocalPlayer.state
    if not down and (yes(IsPedCuffed(ped)) or his.ishandcuffed) then return true end
    return yes(IsPedDeadOrDying(ped, true)) or his.isdead or his.inlaststand or state.isDead or state.dead or false
end

-- An ambulance script starts its own pose again and again, so ours would never be seen. In last stand those of Qbox and QBCore let go while he is escorted, and that is what
-- we tell them. In all other cases he lies in the pose of his script, and we only move him.
local told = false
local function quiet(on)
    if on and not (his.inlaststand and not his.isdead) or not on and not told then return false end
    told = on
    TriggerEvent('hospital:client:isEscorted', on)
    return true
end

-- Ways out --------------------------------------------------------------------------------------------------------------------------------

local function inside(ped, car) return GetVehiclePedIsIn(ped, false) == car end
local function wait(ms, done)
    local ends = GetGameTimer() + ms
    while GetGameTimer() < ends do
        if done() then return true end
        Wait(0)
    end
    return done()
end

-- Beside the car, on his feet or as he lies. The last way, and it always works.
local function put(ped, car, place)
    local spot = DoesEntityExist(car) and Where.beside(car, place)
    if not spot then return end
    SetEntityCoordsNoOffset(ped, spot.x, spot.y, spot.z + 1.0, false, false, false)
    SetEntityHeading(ped, spot.heading)
end

local function gone(ped, car) return not DoesEntityExist(ped) or not DoesEntityExist(car) or not inside(ped, car) end
local function leave(ped, car, place)
    TaskLeaveVehicle(ped, car, 256)                    -- 256 = the door stays open
    wait(WAIT, function() return gone(ped, car) or ped == PlayerPedId() and Out.helpless(ped, true) end)
    if not gone(ped, car) then put(ped, car, place) end
end

-- Out of a car on its side he climbs onto its top and stands there. A player walks down. A person of the game would stay there for ever, so he is sent down, over the roof.
local function down(ped, car)
    if not DoesEntityExist(ped) or not DoesEntityExist(car) then return end
    local at, spot = GetEntityCoords(ped), GetOffsetFromEntityInWorldCoords(car, 0.0, -1.2, 2.6)
    local floor = Where.ground(at.x, at.y, at.z)
    if floor and at.z - floor > 1.7 then TaskGoStraightToCoord(ped, spot.x, spot.y, floor, 1.0, 6000, GetEntityHeading(ped), .3) end
end

local function upright(car) return math.abs(GetEntityRoll(car)) < 35 and math.abs(GetEntityPitch(car)) < 35 end

-- How far does he lie from the middle of the car, and is that still inside?
local function within(ped, car)
    local low, high = GetModelDimensions(GetEntityModel(car))
    local at = GetEntityCoords(ped)
    local p = GetOffsetFromEntityGivenWorldCoords(car, at.x, at.y, at.z)
    return p.x > low.x and p.x < high.x and p.y > low.y and p.y < high.y and (upright(car) or p.z > low.z and p.z < high.z)
end

local function loaded(dict)
    RequestAnimDict(dict)
    if wait(1500, function() return yes(HasAnimDictLoaded(dict)) end) then return true end
    RemoveAnimDict(dict)
    return false
end

local function sitting(car)
    local bone = GetEntityBoneIndexByName(car, 'seat_dside_f')
    return bone ~= -1 and GetWorldPositionOfEntityBone(car, bone) or GetOffsetFromEntityInWorldCoords(car, -.4, 0.0, 0.0)
end

-- Goes on while somebody pulls. When he is out, or the scene is over for whatever reason, he does the rest by himself: nobody stays there half out of a car.
local function comes(scene) return scene.pull or scene.out or scene.drag or Rescue.all[scene.id] ~= scene end

-- He lies half in the car, and nothing moves him any more: he slides the rest of the way.
local function glide(ped, car, place)
    local spot = DoesEntityExist(ped) and DoesEntityExist(car) and Where.beside(car, place)
    if not spot then return end
    local from, start = GetEntityCoords(ped), GetGameTimer()
    repeat
        Wait(0)
        if not DoesEntityExist(ped) or yes(IsEntityAttached(ped)) then return end
        local part = math.min(1.0, (GetGameTimer() - start) / GLIDE)
        local soft = part * part * (3 - 2 * part)
        SetEntityCoordsNoOffset(ped, from.x + (spot.x - from.x) * soft, from.y + (spot.y - from.y) * soft, from.z + (spot.z + 1.0 - from.z) * soft, false, false, false)
    until part >= 1
end

-- Awake: he gets up from the ground. The movement of coming out ends with his body lower than somebody who stands, so he is lifted while the one movement goes over into the other.
local RISES = 250                                      -- milliseconds
local function up(ped, how)
    if not DoesEntityExist(ped) or ped == PlayerPedId() and Out.helpless(ped, true) then return end
    if loaded(how[1]) and DoesEntityExist(ped) then TaskPlayAnim(ped, how[1], how[2], 4.0, -3.0, -1, 0, 0.0, false, false, false) else ClearPedTasks(ped) end
    RemoveAnimDict(how[1])
    local at, start = GetEntityCoords(ped), GetGameTimer()
    local floor = Where.ground(at.x, at.y, at.z + .8)
    if not floor or math.abs(floor + 1.0 - at.z) < .05 or math.abs(floor + 1.0 - at.z) > 1.2 then return end
    repeat
        Wait(0)
        if not DoesEntityExist(ped) or yes(IsEntityAttached(ped)) then return end
        local part, now = math.min(1.0, (GetGameTimer() - start) / RISES), GetEntityCoords(ped)
        SetEntityCoordsNoOffset(ped, now.x, now.y, at.z + (floor + 1.0 - at.z) * part, false, false, false)
    until part >= 1
end

-- In the arms: he hangs on the one who drags him, a step before him, and moves with him in every game ----------------------------------------------

local function letDown()
    local mine = carried
    carried = nil
    if not mine then return end
    -- If he hangs on somebody else by now, a medic has taken him over with his own script: then he is his.
    local other = DoesEntityExist(mine.ped) and yes(IsEntityAttached(mine.ped)) and not (DoesEntityExist(mine.by) and yes(IsEntityAttachedToEntity(mine.ped, mine.by)))
    if DoesEntityExist(mine.ped) and not other then
        DetachEntity(mine.ped, true, false)
        SetEntityCollision(mine.ped, true, true)
        local at = GetEntityCoords(mine.ped)
        local floor = not mine.away and Where.ground(at.x, at.y, at.z + .5)
        if floor then SetEntityCoordsNoOffset(mine.ped, at.x, at.y, floor + 1.0, false, false, false) end
        if mine.ours then StopAnimTask(mine.ped, DRAG, 'injured_drag_ped', 4.0) end
        if mine.ped ~= PlayerPedId() and mine.scene.asleep and loaded(LYING) then
            TaskPlayAnim(mine.ped, LYING, LIES, 4.0, -4.0, -1, 1, 0.0, false, false, false)
            RemoveAnimDict(LYING)
        end
    end
    RemoveAnimDict(DRAG)
end

-- Where he begins. In the movement in which he hangs in the arms he sits on a floor that is a metre below his place, and in the car he sat round it: while the one pose goes over into the other (BLEND)
-- he is lifted by LAP, so that his body stays where it is. On its wheels that is his seat. In a car on its roof or side it is the ground inside it: led from the seat itself, he came up through the
-- bottom of the car (seen in the game on 30 December 2026).
local LAP, BLEND = .85, 250                            -- metres; milliseconds
local EDGE = .30                                       -- metres: the lower edge of a windscreen that stands upright beside a car on its side. He is lifted over it
local function sits(car)
    local seat = sitting(car)
    local low = (Where.ground(seat.x, seat.y, seat.z + 1.0) or seat.z - .5) + 1.0 - LAP
    return vector3(seat.x, seat.y, upright(car) and math.max(low, seat.z) or low)
end

-- Out of his seat (car), or from the ground. Returns whether somebody else has him now.
local function carry(scene, ped, car)
    local own = ped == PlayerPedId()
    local index = GetPlayerFromServerId(scene.drag or scene.out or scene.pull or 0)
    local by = index ~= -1 and GetPlayerPed(index) or 0
    if by == 0 or not loaded(DRAG) or Rescue.all[scene.id] ~= scene then return end
    local seated = car and inside(ped, car)
    if not seated and (yes(IsEntityAttached(ped)) or #(GetEntityCoords(ped) - GetEntityCoords(by)) > REACH) then return true end          -- somebody else has him already
    if own and scene.asleep then quiet(true) end
    local ours = not own or told or not scene.asleep
    local mine = { scene = scene, ped = ped, ours = ours, by = by }
    carried = mine
    local at, heading, lift = GetEntityCoords(ped), GetEntityHeading(ped), 0.0
    if seated then
        at, heading, lift = sits(car), GetEntityHeading(car), LAP
        SetEntityNoCollisionEntity(ped, car, false)
        SetEntityCoordsNoOffset(ped, at.x, at.y, at.z, false, false, false)
    end
    if ours then TaskPlayAnim(ped, DRAG, 'injured_drag_ped', 4.0, -4.0, -1, 1, 0.0, false, false, false) end
    -- In our movement he sits before the other one's knees. In the pose of an ambulance script he lies on his back with his arms over his head, so he hangs a little farther away.
    local edge = seated and scene.open == 3 and EDGE or 0.0
    local ahead, before, start = ours and .5 or 1.15, GetGameTimer(), GetGameTimer()
    local function off() return GetOffsetFromEntityGivenWorldCoords(by, at.x, at.y, at.z) end
    local from, turn = off(), (heading - GetEntityHeading(by) + 180) % 360 - 180
    local ms = seated and math.max(LEAST, #(from - vector3(0.0, ahead, 0.0)) / PACE * 1000) or DRAWN
    local left, t, down, last, loose = 1.0, 0, Out.helpless(ped, true), at, 0
    while true do
        if comes(scene) then t = t + GetGameTimer() - before end                                             -- nobody pulls: he stays where he is
        before = GetGameTimer()
        if left > 0 or loose > 0 then                  -- loose: the game has lost him for a picture
            if seated then from = off() end            -- his way begins at his seat, wherever the other one steps in the meantime
            local part = math.min(1.0, t / ms)
            left = seated and 1 - part * part * (3 - 2 * part) or (1 - part) ^ 2
            AttachEntityToEntity(ped, by, 11816, from.x * left, ahead + (from.y - ahead) * left, (from.z + lift * math.min(1.0, (before - start) / BLEND)) * left + edge * 4 * left * (1 - left), 0.0, 0.0, turn * left, false, false, false, false, 2, false)
        end
        scene.out_done = scene.drag ~= nil             -- the one who drags bends down now
        Wait(0)
        if carried ~= mine or not DoesEntityExist(ped) then return end
        -- Another script has him now, or his own one is about to put him somewhere else: he wakes up, or his screen goes dark before a hospital. Then he is let go at once and not
        -- when the server says so: whoever hangs on somebody cannot be put into a bed.
        local now, there = GetEntityCoords(ped), DoesEntityExist(by)
        mine.away = #(now - (there and GetEntityCoords(by) or last)) > REACH
        last = now
        local on = there and yes(IsEntityAttachedToEntity(ped, by))
        loose = on and 0 or loose + 1
        if mine.away or not there or loose >= 3 or not on and yes(IsEntityAttached(ped)) or own and (down and not Out.helpless(ped, true) or yes(IsScreenFadingOut()) or yes(IsScreenFadedOut())) then
            letDown()
            return there or mine.away                  -- if not: the one who had him in his arms has left the server: he does the rest by himself
        end
    end
end

-- What the server says -----------------------------------------------------------------------------------------------------------------------

local half = {}                                        -- [number of a scene] = our movement has taken him out of his seat
function Out.half(scene) return half[scene.id] or false end

-- Everything from his seat to the ground. Returns whether another script has him now.
local function out(scene, own, ped, car)
    -- The car may belong to the game of somebody else, and with it whoever sits in it.
    if not own and inside(ped, car) then
        wait(1500, function()
            if not DoesEntityExist(ped) or not DoesEntityExist(car) or yes(NetworkHasControlOfEntity(ped)) and yes(NetworkHasControlOfEntity(car)) then return true end
            NetworkRequestControlOfEntity(ped)
            NetworkRequestControlOfEntity(car)
        end)
    end
    -- First the hands have to be there. Lets he go of the key before that, nothing has happened.
    local way, start, at = scene.way, GetGameTimer(), 0.0
    repeat
        if Rescue.all[scene.id] ~= scene or not scene.pull and not scene.out then return end
        at = Helper.second(scene) or LATE + (GetGameTimer() - start) / 1000
        if scene.out or way == 'drag' and at >= TAKES then break end
        Wait(0)
    until false
    if not inside(ped, car) then return end            -- another script was faster: we do not move him
    if way ~= 'drag' then
        leave(ped, car, scene.open)
        if scene.player == 0 then down(ped, car) end
        return
    end
    half[scene.id] = true
    local other = carry(scene, ped, car)
    if other or not DoesEntityExist(ped) then return other end
    if DoesEntityExist(car) and not yes(IsEntityAttached(ped)) then
        if inside(ped, car) then
            put(ped, car, scene.open)                  -- his movements could not be loaded
        elseif within(ped, car) then
            glide(ped, car, scene.open)
        end
    end
    if not scene.asleep then up(ped, SITS_UP) end
end

-- He is pulled out, or dragged from now on. In one game he moves, in another somebody pulls.
function Out.go(scene)
    local me = Rescue.me()
    local own = scene.player == me
    if (own or scene.player == 0 and (scene.drag or scene.out or scene.pull) == me) and not busy[scene.id] then
        busy[scene.id] = true
        CreateThread(function()
            local car = Rescue.carOf(scene)
            local ped = own and PlayerPedId() or Rescue.driverOf(scene, car)
            local other
            if car and ped then
                other = out(scene, own, ped, car)
                -- He lies on the ground now, and the server lets him be dragged.
                if not other and scene.out and wait(2500, function() return scene.drag or Rescue.all[scene.id] ~= scene end) and scene.drag and Rescue.all[scene.id] == scene then other = carry(scene, ped) end
                if other and Rescue.all[scene.id] == scene then
                    if own then TriggerServerEvent('gi0rgi0_rescue:free', 'moved') else TriggerServerEvent('gi0rgi0_rescue:stop', true) end
                end
            end
            half[scene.id] = nil
            if Rescue.all[scene.id] ~= scene then quiet(false) end
            if scene.out then scene.out_done = true else busy[scene.id] = nil end                            -- he still sits there: next time from the beginning
        end)
    end
    if scene.out == me or scene.drag == me then Helper.go(scene) end
end

-- Whatever has ended it: nobody hangs on anybody any more. Whoever has freed himself, or sits in water or fire, gets out.
local GETS_OUT = { self = true, water = true, fire = true }
function Out.over(scene, how)
    busy[scene.id] = nil
    if carried and carried.scene == scene then letDown() end
    if scene.player ~= Rescue.me() then return end
    quiet(false)
    if not GETS_OUT[how] or scene.asleep then return end
    CreateThread(function()
        local ped, car = PlayerPedId(), Rescue.carOf(scene)
        if car and inside(ped, car) and not Out.helpless(ped, true) then leave(ped, car) end
    end)
end

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    if carried and DoesEntityExist(carried.ped) and (yes(IsEntityAttachedToEntity(carried.ped, carried.by)) or not yes(IsEntityAttached(carried.ped))) then
        DetachEntity(carried.ped, true, false)
        SetEntityCollision(carried.ped, true, true)
        if carried.ours then ClearPedTasks(carried.ped) end
    end
    for id in pairs(half) do
        local scene = Rescue.all[id]
        local car = scene and Rescue.carOf(scene)
        local ped = car and Rescue.driverOf(scene, car)
        if ped and not inside(ped, car) and within(ped, car) then
            ClearPedTasks(ped)
            put(ped, car, scene.open)                  -- nobody is left who could move him bit by bit
        end
    end
    if told then TriggerEvent('hospital:client:isEscorted', false) end
end)
