-- What his body does at his place: behind the lectern, on a chair, behind the camera. Leaving gives everything back, however it comes about: he presses E, he
-- dies or is handcuffed, somebody moves him away, the press conference is taken away, or the script stops.

People = {}

local LOOK, HINT = 250, 7000                           -- milliseconds between two looks, and of the hint
local STRAY, FAR = 1.5, 8.0                            -- metres: so far he may be from his place, and on the way to it. Beyond that somebody has moved him
local QUICK, SLOW = 2500, 4500                         -- milliseconds for the way to a chair, and to the lectern or a camera
local NEAR, OVER = .5, 1.3                             -- metres: from so near he glides to his place; and from so far onto a chair, over its back
local CHEST = 1.1                                      -- metres over the ground, above the back of every chair
local MAP, ALL = 1, 1 + 2 + 16                         -- what a ray stops at: the map; the map, cars and objects
local ROUND = 900                                      -- milliseconds that he has at the end of the way to turn round by himself
local PATIENCE = 1000                                  -- and so long he waits for his movement, which the game has to load the first time
local GLIDE = 450                                      -- milliseconds from standing before it to his place, and back

-- Where he stands or sits: metres to the right of the object and behind it, his middle over the ground, degrees beside "straight". All of it measured in the
-- game. Then the movement.
local MOVES = {
    lectern = { { .01, .58, 1.0, 2, 'anim@amb@casino@valet_scenario@pose_a@', 'base_a_m_y_vinewood_01' } },
    camera = { { 0.0, .62, 1.0, 0, 'missheist_agency3a_camera_men', 'mcs2_crew_idle_m_camera' } },
    chair = {
        men = {
            { .002, .136, .441, 0, 'amb@prop_human_seat_chair@male@generic@base', 'base' },
            { .002, .062, .523, 0, 'anim@amb@facility@briefing_room@seating@male@var_c@', 'base' },
            { -.003, .024, .508, 0, 'anim@amb@facility@briefing_room@seating@male@var_d@', 'base' },
            { -.041, .062, .539, 9, 'anim@amb@facility@briefing_room@seating@male@var_b@', 'base' },
        },
        women = {
            { .022, .110, .453, 0, 'amb@prop_human_seat_chair@female@proper@base', 'base' },
            { -.025, .091, .526, 0, 'anim@amb@facility@briefing_room@seating@female@var_c@', 'base' },
            { -.004, .129, .498, 0, 'amb@prop_human_seat_chair@female@legs_crossed@base', 'base' },
            { -.006, .061, .552, 0, 'anim@amb@facility@briefing_room@seating@female@var_e@', 'base' },
        },
    },
}
-- What his hands do now and then while he talks
local HANDS = 'gestures@m@standing@casual'
local GESTURES = { 'gesture_hand_right', 'gesture_easy_now', 'gesture_hand_left', 'gesture_you_soft', 'gesture_what_soft', 'gesture_i_will' }

local mine                                             -- his place: { stand =, n =, kind =, spot = the object, x, y, z, heading = where he is there, on = he has got there }
local rising                                           -- he is just getting up from a chair: his body

function People.kind() return mine and mine.kind end

-- A point near an object, seen from its front: to the right of it, and behind it.
local function point(spot, right, behind)
    local s, c = math.sin(math.rad(spot.turn)), math.cos(math.rad(spot.turn))
    return spot.x + right * c - behind * s, spot.y + right * s + behind * c
end
People.point = point

-- And the other way round: where is somebody, seen from the object?
local function seen(spot, x, y)
    local s, c = math.sin(math.rad(spot.turn)), math.cos(math.rad(spot.turn))
    local dx, dy = x - spot.x, y - spot.y
    return dx * c + dy * s, dy * c - dx * s
end

local function choose(kind, ped, n)
    local list = MOVES[kind]
    if list.men then list = IsPedMale(ped) and list.men or list.women end
    return list[n % #list + 1]                         -- so not everybody in a row sits in the same way
end

-- So many degrees are between where he looks and where he should look.
local function beside(ped, heading) return math.abs((heading - GetEntityHeading(ped) + 180.0) % 360 - 180.0) end

-- Holds him and moves him softly to a point. goes() = nothing has come in between. Returns whether he is there: not if somebody has moved him elsewhere.
local function glide(ped, x, y, z, heading, goes)
    local from, turn, start = GetEntityCoords(ped), GetEntityHeading(ped), GetGameTimer()
    local round, last = (heading - turn + 180.0) % 360 - 180.0, from
    FreezeEntityPosition(ped, true)
    while true do
        local his, part = GetEntityCoords(ped), math.min(1.0, (GetGameTimer() - start) / GLIDE)
        if (his.x - last.x) ^ 2 + (his.y - last.y) ^ 2 + (his.z - last.z) ^ 2 > STRAY ^ 2 then return false end
        local soft = part * part * (3 - 2 * part)
        last = { x = from.x + (x - from.x) * soft, y = from.y + (y - from.y) * soft, z = from.z + (z - from.z) * soft }
        -- The first "true" keeps what he does. Without it every one of these small jumps ends his movement, and the game shows him stiff and the wrong way round.
        SetEntityCoordsNoOffset(ped, last.x, last.y, last.z, true, true, false)
        SetEntityHeading(ped, (turn + round * soft) % 360)
        if part >= 1 then return true end
        Wait(0)
        if not goes() then return false end
    end
end

-- He is free to go again.
local function free()
    if rising and DoesEntityExist(rising) then FreezeEntityPosition(rising, false) end
    rising = nil
end

-- He gives back what he had. atOnce = the script stops, there is no next moment.
local function finish(me, atOnce)
    if me.kind == 'lectern' then Voice.quiet() elseif me.kind == 'camera' then Film.finish() end
    local ped = me.ped
    if not DoesEntityExist(ped) then
        -- another character, or he has left
    elseif me.held then
        StopAnimTask(ped, me.dict, me.clip, 3.0)
        local his = GetEntityCoords(ped)
        local here = (his.x - me.x) ^ 2 + (his.y - me.y) ^ 2 < STRAY ^ 2 and math.abs(his.z - me.z) < STRAY
        rising = ped
        if me.kind == 'chair' and here and not IsPedDeadOrDying(ped, true) then                    -- up, and one step before the chair
            local x, y = point(me.spot, 0.0, -.46)
            local z = me.spot.z + 1.0
            if atOnce then
                SetEntityCoordsNoOffset(ped, x, y, z, false, false, false)
                free()
            else
                CreateThread(function()
                    glide(ped, x, y, z, me.heading, function() return rising == ped end)
                    if rising == ped then free() end
                end)
            end
        else
            free()
        end
    elseif me.way then
        ClearPedTasks(ped)
    end
    RemoveAnimDict(me.dict)
    if me.hands then RemoveAnimDict(HANDS) end
end

-- He leaves. tell = the server does not know it yet.
local function leave(tell, atOnce)
    local me = mine
    if not me then return end
    mine = nil
    if tell then TriggerServerEvent('gi0rgi0_press:leave') end
    finish(me, atOnce)
end
function People.stop(atOnce)
    leave(true, atOnce)
    if atOnce then free() end
end

-- The server says that this place is free again, or the whole press conference has gone (without n).
function People.gone(stand, n)
    if mine and mine.stand == stand and (not n or mine.n == n) then leave(false) end
end

-- Is he still where he should be, and can he still do it?
local function lost(me)
    local ped = PlayerPedId()
    if ped ~= me.ped or Press.unable(ped) then return true end
    local his = GetEntityCoords(ped)
    return (his.x - me.x) ^ 2 + (his.y - me.y) ^ 2 + (his.z - me.z) ^ 2 > (me.on and STRAY or FAR) ^ 2
end

-- He has not got there by himself: a wall, a car or somebody stands in his way. Then he is not put there, behind a wall may be a room that is locked. Only
-- between two rows of chairs he may stand behind the one that he wants: he gets onto it over its back, if nothing higher is in between.
local function barred(me, x, y)
    local his = GetEntityCoords(me.ped)
    local near = (his.x - x) ^ 2 + (his.y - y) ^ 2 <= NEAR ^ 2
    if not near and (me.kind ~= 'chair' or (his.x - me.x) ^ 2 + (his.y - me.y) ^ 2 > OVER ^ 2) then return true end
    local high = me.spot.z + CHEST
    local _, hit = GetShapeTestResult(StartExpensiveSynchronousShapeTestLosProbe(his.x, his.y, high, me.x, me.y, high, near and MAP or ALL, me.ped, 4))
    return hit == 1 or hit == true
end

-- He walks there by himself, around the lectern if he comes from the front. Returns whether he may take his place.
local function walk(me)
    local x, y = me.x, me.y
    if me.kind == 'chair' then x, y = point(me.spot, 0.0, -.42) end
    local ped, ends = me.ped, GetGameTimer() + (me.kind == 'chair' and QUICK or SLOW)
    local stops = { { x = x, y = y } }
    local his = GetEntityCoords(ped)
    local right, behind = seen(me.spot, his.x, his.y)
    if me.kind ~= 'chair' and behind < .15 then
        local px, py = point(me.spot, right < 0 and -.95 or .95, .3)
        table.insert(stops, 1, { x = px, y = py })
    end
    me.way = true
    for n, stop in ipairs(stops) do
        -- The task gets more time than he has: when its own is over the game puts him there, through whatever is in his way.
        TaskGoStraightToCoord(ped, stop.x, stop.y, me.spot.z + 1.0, 1.0, math.max(1, ends - GetGameTimer()) + 2000, me.heading, .1)
        local look, there = 0, nil
        while mine == me and GetGameTimer() < ends do
            Keys.quiet(true)
            his = GetEntityCoords(ped)
            if (his.x - stop.x) ^ 2 + (his.y - stop.y) ^ 2 < .04 then
                there = there or GetGameTimer()
                if n < #stops or beside(ped, me.heading) < 25.0 or GetGameTimer() - there > ROUND then break end      -- at the end he turns round: with his back to the chair
            end
            if GetGameTimer() >= look then
                look = GetGameTimer() + LOOK
                if lost(me) then leave(true) end
            end
            Wait(0)
        end
        if mine ~= me then return false end
    end
    ends = GetGameTimer() + PATIENCE
    while mine == me and not HasAnimDictLoaded(me.dict) and GetGameTimer() < ends do Keys.quiet(true) Wait(0) end
    if mine ~= me then return false end
    if lost(me) then leave(true) return false end
    if barred(me, x, y) then
        leave(true)
        Press.say('blocked')
        return false
    end
    return true
end

-- His movement goes round and round until he leaves. If the game does not have it, he just stands there.
local function pose(me)
    if not HasAnimDictLoaded(me.dict) or IsEntityPlayingAnim(me.ped, me.dict, me.clip, 3) then return end
    TaskPlayAnim(me.ped, me.dict, me.clip, 2.5, -2.5, -1, 1, 0.0, false, false, false)
end

local function gesture(me, now)
    if now < me.next then return end
    me.next = now + 300
    if not (NetworkIsPlayerTalking(PlayerId()) and HasAnimDictLoaded(HANDS)) then return end
    me.last = (me.last + math.random(#GESTURES - 1) - 1) % #GESTURES + 1       -- never the same twice
    TaskPlayAnim(me.ped, HANDS, GESTURES[me.last], 3.0, -3.0, -1, 48, 0.0, false, false, false)
    me.next = now + 3500 + math.random(4500)
end

local function stay(me)
    local ped = me.ped
    RequestAnimDict(me.dict)
    if me.kind == 'lectern' then RequestAnimDict(HANDS) me.hands = true end
    -- ox_inventory puts a weapon that it has given out back into his hand every 200 milliseconds, unless it hears of this.
    if GetResourceState('ox_inventory') == 'started' then TriggerEvent('ox_inventory:disarm', true) end
    SetCurrentPedWeapon(ped, joaat('WEAPON_UNARMED'), true)
    if not walk(me) then return end
    me.held = true
    ClearPedTasks(ped)                                 -- he has walked enough
    pose(me)
    if not glide(ped, me.x, me.y, me.z, me.heading, function() Keys.quiet(true) return mine == me end) then return mine == me and leave(true) end
    me.on, me.next, me.last = true, 0, 1
    if me.kind == 'lectern' then Voice.speak() elseif me.kind == 'camera' then Film.begin(me) end

    local start, look = GetGameTimer(), 0
    while mine == me do
        local now = GetGameTimer()
        Keys.quiet(true)
        if me.kind ~= 'camera' and now - start < HINT then                     -- it says that everybody hears him only if that is so
            DisplayHelpTextThisFrame(me.kind == 'chair' and 'gi0_press_rise' or Voice.carries() and 'gi0_press_quiet' or 'gi0_press_alone', false)
        end
        if now >= look then
            look = now + LOOK
            if lost(me) then return leave(true) end
            pose(me)
        end
        if me.kind == 'camera' then
            if Film.frame(now) then return leave(true) end
        elseif Keys.let(Keys.E) then
            return leave(true)
        elseif me.kind == 'lectern' then
            gesture(me, now)
        end
        Wait(0)
    end
end

-- The server has given him this place.
function People.take(stand, n)
    leave(false)
    local ped, kind, spot = PlayerPedId(), Plan.lines[stand.size][n].kind, stand.spots and stand.spots[n]
    if not spot or Press.unable(ped) then return TriggerServerEvent('gi0rgi0_press:leave') end          -- he has gone away in the meantime
    free()
    local right, behind, up, turn, dict, clip = table.unpack(choose(kind, ped, n))
    local x, y = point(spot, right, behind)
    local me = { stand = stand, n = n, kind = kind, spot = spot, ped = ped, dict = dict, clip = clip, x = x, y = y, z = spot.z + up, heading = (spot.turn + 180.0 + turn) % 360 }
    mine = me
    CreateThread(function() stay(me) end)
end
