-- Placing and working. The player walks and looks, the see-through sign follows his view on the ground, and the keys stand at the bottom.

Place = {}

-- A little stricter than the server (server.lua: 12 metres, 15 degrees, 1.5 metres), so that it never says no to what looked possible here.
local FAR, STEEP, APART = 10.0, 14.5, 1.6
local ENTER, BACKSPACE, ESC, LEFT, RIGHT, UP, DOWN = 191, 194, 200, 189, 190, 15, 14                        -- UP and DOWN are the mouse wheel
-- What these keys and the mouse do otherwise: change the weapon, shoot, hit, take cover, phone, pause menu
local QUIET = { ENTER, BACKSPACE, ESC, 199, LEFT, RIGHT, UP, DOWN, 16, 17, 261, 262, 37, 24, 25, 257, 140, 141, 142, 263, 264, 44, 27 }
local HANDS = { work = { 'mini@repair', 'fixing_a_ped' }, type = { 'anim@heists@keypad@', 'idle_a' } }      -- every ped can do these two

-- Down or handcuffed: on QBCore and Qbox that is an animation, and for the game he is alive and free. They tell his game about every change, QBCore
-- since 2026 with an event of another name. ESX and ars_ambulancejob write it into his state.
local his = {}
local function hear(about) his = type(about) == 'table' and about or {} end
RegisterNetEvent('QBCore:Player:SetPlayerData', function(data) hear(type(data) == 'table' and data.metadata) end)
RegisterNetEvent('QBCore:Client:OnPlayerUpdated', function(what, value)
    if what == 'metadata' then hear(value) elseif what == 'all' then hear(type(value) == 'table' and value.metadata) end
end)

-- Why he can do nothing with a sign right now, or nothing.
function Place.unable(ped)
    if IsPedInAnyVehicle(ped, false) then return 'in_vehicle' end
    if IsPedDeadOrDying(ped, true) or IsPedCuffed(ped) or his.isdead or his.inlaststand or his.ishandcuffed then return 'not_now' end
    local state = LocalPlayer.state
    if state.isDead or state.dead then return 'not_now' end
end

local function quiet()
    for _, control in ipairs(QUIET) do DisableControlAction(0, control, true) end
end

-- Esc has closed something of ours: it must not open the pause menu as well. That one opens when the key is let go, however long that takes.
function Place.calm()
    CreateThread(function()
        local ends = GetGameTimer() + 500
        while GetGameTimer() < ends do
            DisableControlAction(0, ESC, true)
            DisableControlAction(0, 199, true)
            if IsDisabledControlPressed(0, ESC) then ends = math.max(ends, GetGameTimer() + 250) end
            Wait(0)
        end
    end)
end

-- The ground -----------------------------------------------------------------------------------------------------------------------

local function ground(x, y, z)
    for _, above in ipairs({ 1.5, 4.0 }) do
        local found, height = GetGroundZFor_3dCoord(x, y, z + above, false)
        if found then return height end
    end
end

-- Four metres ahead of the player, where he looks, with the front towards him: where the see-through sign stands while he writes.
function Place.ahead()
    local me, turn = GetEntityCoords(PlayerPedId()), GetGameplayCamRot(2).z
    local x, y = me.x - math.sin(math.rad(turn)) * 4.0, me.y + math.cos(math.rad(turn)) * 4.0
    return { x = x, y = y, z = ground(x, y, me.z) or me.z - 1.0, rx = 0.0, ry = 0.0, rz = turn }
end

local ray, seen                                        -- the question to the game, and its last answer

-- The point on the ground that he looks at, up to ten metres away. The game answers a frame later, so this is always the last answer.
local function aim(ped, least)
    if ray then
        local state, hit, at = GetShapeTestResult(ray)
        if state ~= 1 then
            ray = nil
            seen = state == 2 and (hit == 1 or hit == true) and at or nil
        end
    end
    local me, eye, turn = GetEntityCoords(ped), GetGameplayCamCoord(), GetGameplayCamRot(2)
    local up, round = math.rad(turn.x), math.rad(turn.z)
    local dx, dy, dz = -math.sin(round) * math.cos(up), math.cos(round) * math.cos(up), math.sin(up)
    if not ray then ray = StartShapeTestLosProbe(eye.x, eye.y, eye.z, eye.x + dx * 40, eye.y + dy * 40, eye.z + dz * 40, 1, ped, 4) end

    local x, y, z = me.x - math.sin(round) * FAR, me.y + math.cos(round) * FAR, me.z                         -- he looks at the horizon
    if seen and seen.z < me.z + 2.5 then x, y, z = seen.x, seen.y, seen.z end                                 -- but not at the ceiling
    local ahead = -math.sin(round) * (x - me.x) + math.cos(round) * (y - me.y)
    local away = math.sqrt((x - me.x) ^ 2 + (y - me.y) ^ 2)
    if away > FAR then
        x, y, z = me.x + (x - me.x) * FAR / away, me.y + (y - me.y) * FAR / away, me.z + (z - me.z) * FAR / away
    elseif ahead < least then                          -- never on his own feet
        x, y, z = me.x - math.sin(round) * least, me.y + math.cos(round) * least, me.z
    end
    return x, y, ground(x, y, z)
end

-- Puts the sign down there. It lies as the ground does, that is what the game's own function is for.
local function follow(ghost, x, y, z, turn)
    ghost.x, ghost.y, ghost.z, ghost.rx, ghost.ry, ghost.rz = x, y, z, 0.0, 0.0, turn
    if not ghost.body or not DoesEntityExist(ghost.body) then return end
    SetEntityCoordsNoOffset(ghost.body, x, y, z, false, false, false)
    SetEntityRotation(ghost.body, 0.0, 0.0, turn, 2, true)
    PlaceObjectOnGroundProperly(ghost.body)
    local at, lies = GetEntityCoords(ghost.body), GetEntityRotation(ghost.body, 2)
    if math.abs(at.z - z) < 1.5 then ghost.z, ghost.rx, ghost.ry = at.z, lies.x, lies.y end                   -- on top of something else? Then flat on the ground
    Board.move(ghost)
end

-- Is a car or a person where the sign would stand? He himself does not count. Here too the answer comes a frame later. The boards hang higher than this.
local ROOM = { trailer = { 2.0, 1.6, 1.5 }, tripod = { 1.2, 1.0, 1.4 } }                                     -- metres wide, long, high
local box, blocked
local function occupied(ped, ghost)
    if box then
        local state, hit = GetShapeTestResult(box)
        if state ~= 1 then
            box = nil
            blocked = state == 2 and (hit == 1 or hit == true)
        end
    end
    if not box then
        local wide, long, high = table.unpack(ROOM[ghost.kind])
        box = StartShapeTestBox(ghost.x, ghost.y, ghost.z + .3 + high / 2, wide, long, high, ghost.rx, ghost.ry, ghost.rz, 2, 2 + 4 + 8, ped, 4)      -- cars, people, people who lie there
    end
    return blocked
end

-- Why it cannot stand there, or nothing.
local function problem(ped, ghost, z)
    if IsPedInAnyVehicle(ped, false) then return 'in_vehicle' end
    if not z then return 'no_ground' end
    local me = GetEntityCoords(ped)
    if (me.x - ghost.x) ^ 2 + (me.y - ghost.y) ^ 2 + (me.z - 1.0 - ghost.z) ^ 2 > (FAR + .5) ^ 2 then return 'too_far' end
    local wet, height = GetWaterHeightNoWaves(ghost.x, ghost.y, ghost.z + 1.0)
    if wet and height > ghost.z + .15 or IsPedSwimming(ped) then return 'in_water' end
    if math.deg(math.acos(math.cos(math.rad(ghost.rx)) * math.cos(math.rad(ghost.ry)))) > STEEP then return 'too_steep' end
    for _, other in pairs(Board.signs) do
        if other ~= ghost and (other.x - ghost.x) ^ 2 + (other.y - ghost.y) ^ 2 + (other.z - ghost.z) ^ 2 < APART ^ 2 then return 'taken' end
    end
    if occupied(ped, ghost) then return 'blocked' end
end

-- The keys at the bottom, in the game's own style. From right to left. nil = the game does not get them, then it goes without.
local function hints()
    local bar, ends = RequestScaleformMovie('instructional_buttons'), GetGameTimer() + 2000
    while not HasScaleformMovieLoaded(bar) do
        if GetGameTimer() > ends then return nil end
        quiet()
        Wait(0)
    end
    BeginScaleformMovieMethod(bar, 'CLEAR_ALL')
    EndScaleformMovieMethod()
    for slot, hint in ipairs({ { 'gi0_sign_put', ENTER }, { 'gi0_sign_turn', 242, 241 }, { 'gi0_sign_back', BACKSPACE } }) do
        BeginScaleformMovieMethod(bar, 'SET_DATA_SLOT')
        ScaleformMovieMethodAddParamInt(slot - 1)
        for n = 2, #hint do ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(2, hint[n], true)) end
        BeginTextCommandScaleformString(hint[1])
        EndTextCommandScaleformString()
        EndScaleformMovieMethod()
    end
    BeginScaleformMovieMethod(bar, 'DRAW_INSTRUCTIONAL_BUTTONS')
    EndScaleformMovieMethod()
    return bar
end

-- He carries the sign around until he puts it up ('put'), goes back to the text ('back') or stops ('stop').
function Place.choose(ghost)
    local ped, turn, bar = PlayerPedId(), ghost.rz, hints()
    local start, told, how = GetGameTimer(), 0, nil
    ray, seen, box, blocked = nil, nil, nil, nil
    while not how do
        Wait(0)
        quiet()
        local function hit(control) return IsDisabledControlJustPressed(0, control) end
        local function down(control) return IsDisabledControlPressed(0, control) end
        if hit(UP) then turn = turn + 6.0 elseif hit(DOWN) then turn = turn - 6.0 end
        if down(RIGHT) then turn = turn + 75.0 * GetFrameTime() elseif down(LEFT) then turn = turn - 75.0 * GetFrameTime() end

        local x, y, z = aim(ped, ghost.kind == 'trailer' and 2.6 or 1.6)
        follow(ghost, x, y, z or GetEntityCoords(ped).z - 1.0, turn % 360)
        local why, now = problem(ped, ghost, z), GetGameTimer()
        if (why ~= nil) ~= (ghost.refused == true) then
            ghost.refused = why ~= nil
            Board.wake()                               -- the panel turns red, or shows the text again
        end
        if why and now - told > 250 then
            told = now
            BeginTextCommandPrint('gi0_sign_' .. why)
            EndTextCommandPrint(500, true)
        elseif not why and told > 0 then
            told = 0
            ClearPrints()
        end
        -- From behind he does not see the panel: a ring on the ground says the same.
        local red, green, blue = 255, 170, 40
        if why then red, green, blue = 230, 60, 50 end
        local wide = ghost.kind == 'trailer' and 3.4 or 1.8
        DrawMarker(25, ghost.x, ghost.y, ghost.z + .05, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, wide, wide, 1.0, red, green, blue, 170, false, false, 2, false, nil, nil, false)
        if bar then DrawScaleformMovieFullscreen(bar, 255, 255, 255, 255, 0) end

        if hit(ESC) or Place.unable(ped) == 'not_now' then
            how = 'stop'
        elseif hit(BACKSPACE) then
            how = 'back'
        elseif hit(ENTER) and not why and ghost.body and now - start > 700 then
            how = 'put'                                -- not in the first moment: the Enter that closed the panel may still be held, and Windows repeats it
        end
    end
    if bar then SetScaleformMovieAsNoLongerNeeded(bar) end
    if told > 0 then ClearPrints() end
    ghost.refused = false
    Board.wake()
    return how
end

local hand                                             -- what his hands do: folder, name, and on = it runs. It goes round and round until we stop it
function Place.rest()
    if not hand then return end
    if hand.on then StopAnimTask(PlayerPedId(), hand[1], hand[2], 4.0) end
    RemoveAnimDict(hand[1])
    hand = nil
end
AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then Place.rest() end
end)

-- Does he look at the sign? His body turns slower than his view.
local function faces(ped, sign)
    local me = GetEntityCoords(ped)
    local off = math.deg(math.atan(me.x - sign.x, sign.y - me.y)) - GetEntityHeading(ped)
    return math.abs((off + 180) % 360 - 180) < 15
end

-- First he turns to the sign, then his hands begin: 'work' or 'type'. What comes back is for every frame, and says whether he has begun.
-- Whoever cannot turn begins after a second and a half all the same.
function Place.hands(what, sign)
    Place.rest()
    local ped, start, turned = PlayerPedId(), GetGameTimer(), false
    local mine = { table.unpack(HANDS[what]) }
    hand = mine
    TaskTurnPedToFaceCoord(ped, sign.x, sign.y, sign.z, 1500)
    RequestAnimDict(mine[1])
    return function()
        local passed = GetGameTimer() - start
        turned = turned or passed > 1500 or passed > 300 and faces(ped, sign)
        if turned and hand == mine and not mine.on and HasAnimDictLoaded(mine[1]) then
            mine.on = true
            TaskPlayAnim(ped, mine[1], mine[2], 4.0, -4.0, -1, 1, 0.0, false, false, false)
        end
        return turned
    end
end

-- He works on the sign for so many seconds. Returns whether he got to the end: whoever dies, is handcuffed or leaves has stopped.
-- long: with the seconds on the screen, and Backspace stops it.
function Place.work(seconds, sign, long)
    local ped = PlayerPedId()
    local start, begun = GetEntityCoords(ped), Place.hands('work', sign)
    local now, ends, told, done = GetGameTimer(), nil, 0, true
    while not ends or now < ends do
        Wait(0)
        now = GetGameTimer()
        quiet()
        DisableControlAction(0, 30, true)              -- walking
        DisableControlAction(0, 31, true)
        DisableControlAction(0, 22, true)              -- jumping
        if begun() and not ends then ends = now + seconds * 1000 end
        if long and now - told > 200 then
            told = now
            local left = ends and math.ceil((ends - now) / 1000) or seconds
            AddTextEntry('gi0_sign_working', ('%s   ~INPUT_FRONTEND_RRIGHT~ %s'):format(Board.text('working', left), Board.text('stop')))
            BeginTextCommandPrint('gi0_sign_working')
            EndTextCommandPrint(400, true)
        end
        local me = GetEntityCoords(ped)
        if Place.unable(ped) or (me.x - start.x) ^ 2 + (me.y - start.y) ^ 2 > 4.0 or long and IsDisabledControlJustPressed(0, BACKSPACE) then
            done = false
            break
        end
    end
    Place.rest()
    if long then ClearPrints() end
    return done
end
