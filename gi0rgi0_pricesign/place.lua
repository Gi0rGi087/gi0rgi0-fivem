-- Staff put up a sign: they walk and look, the see-through sign follows their view on the ground, and the keys stand at the bottom.

Place = {}

-- A little stricter than the server (server.lua: 16 metres, 3 metres apart), so that it never says no to what looked possible here.
local FAR, APART = 14.0, 3.2
local SINK = { tall = .50, small = .27 }               -- so deep the foot may stand out of the ground at its lowest corner: it goes a little deeper than this
local ENTER, BACKSPACE, ESC, LEFT, RIGHT, UP, DOWN, G = 191, 194, 200, 189, 190, 15, 14, 47                 -- UP and DOWN are the mouse wheel
-- What these keys and the mouse do otherwise: change the weapon, shoot, hit, take cover, phone, pause menu
local QUIET = { ENTER, BACKSPACE, ESC, 199, LEFT, RIGHT, UP, DOWN, G, 16, 17, 261, 262, 37, 24, 25, 257, 140, 141, 142, 263, 264, 44, 27, 188, 187, 172, 173, 174, 175 }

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

function Place.quiet()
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

-- The keys at the bottom, in the game's own style, from right to left: { { text, control, ... }, ... }. nil = the game does not get them, then it goes without.
function Place.bar(list)
    local bar, ends = RequestScaleformMovie('instructional_buttons'), GetGameTimer() + 2000
    while not HasScaleformMovieLoaded(bar) do
        if GetGameTimer() > ends then return nil end
        Place.quiet()
        Wait(0)
    end
    BeginScaleformMovieMethod(bar, 'CLEAR_ALL')
    EndScaleformMovieMethod()
    for slot, hint in ipairs(list) do
        BeginScaleformMovieMethod(bar, 'SET_DATA_SLOT')
        ScaleformMovieMethodAddParamInt(slot - 1)
        for n = 2, #hint do ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(2, hint[n], true)) end
        BeginTextCommandScaleformString('gi0_price_' .. hint[1])
        EndTextCommandScaleformString()
        EndScaleformMovieMethod()
    end
    BeginScaleformMovieMethod(bar, 'DRAW_INSTRUCTIONAL_BUTTONS')
    EndScaleformMovieMethod()
    return bar
end

-- The ground -----------------------------------------------------------------------------------------------------------------------

local function ground(x, y, z)
    for _, above in ipairs({ 1.5, 4.0 }) do
        local found, height = GetGroundZFor_3dCoord(x, y, z + above, false)
        if found then return height end
    end
end

local ray, seen                                        -- the question to the game, and its last answer

-- The point on the ground that he looks at, up to fourteen metres away. The game answers a frame later, so this is always the last answer.
local function aim(ped)
    if ray then
        local state, hit, at = GetShapeTestResult(ray)
        if state ~= 1 then
            ray = nil
            seen = state == 2 and (hit == 1 or hit == true) and at or nil
        end
    end
    local me, eye, turn, least = GetEntityCoords(ped), GetGameplayCamCoord(), GetGameplayCamRot(2), 2.2
    local up, round = math.rad(turn.x), math.rad(turn.z)
    local dx, dy, dz = -math.sin(round) * math.cos(up), math.cos(round) * math.cos(up), math.sin(up)
    if not ray then ray = StartShapeTestLosProbe(eye.x, eye.y, eye.z, eye.x + dx * 60, eye.y + dy * 60, eye.z + dz * 60, 1, ped, 4) end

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

-- How far the ground is below the middle of the foot, at its lowest corner.
local function slope(ghost)
    local foot, turn, low = Objects.SIZES[ghost.size].foot, math.rad(ghost.h), 0.0
    for _, corner in ipairs({ { -.5, -.5 }, { .5, -.5 }, { .5, .5 }, { -.5, .5 } }) do
        local a, b = corner[1] * foot[1], corner[2] * foot[2]
        local height = ground(ghost.x + a * math.cos(turn) - b * math.sin(turn), ghost.y + a * math.sin(turn) + b * math.cos(turn), ghost.z)
        if height then low = math.max(low, ghost.z - height) end
    end
    return low
end

-- Is a car or a person where the sign would stand? He himself does not count. Here too the answer comes a frame later.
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
        local foot = Objects.SIZES[ghost.size].foot
        box = StartShapeTestBox(ghost.x, ghost.y, ghost.z + 1.1, foot[1], foot[2], 1.6, 0.0, 0.0, ghost.h, 2, 2 + 4 + 8, ped, 4)      -- cars, people, people who lie there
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
    if slope(ghost) > SINK[ghost.size] then return 'too_steep' end
    for _, other in pairs(Board.signs) do
        if other ~= ghost and (other.x - ghost.x) ^ 2 + (other.y - ghost.y) ^ 2 + (other.z - ghost.z) ^ 2 < APART ^ 2 then return 'taken' end
    end
    if occupied(ped, ghost) then return 'blocked' end
end

-- The see-through sign shows the prices of the station that it would belong to.
local function dress(ghost)
    local best, metres = nil, Prices.HERE
    for id, station in pairs(Board.stations) do
        local away = math.sqrt((ghost.x - station.x) ^ 2 + (ghost.y - station.y) ^ 2 + (ghost.z - station.z) ^ 2)
        if id ~= 'ghost' and away < metres then best, metres = station, away end
    end
    local mine = Board.stations.ghost
    if best then
        mine.prices, mine.lines = best.prices, best.lines
    elseif mine.source ~= 'config' then
        mine.prices = {}
        for _, line in ipairs(Prices.lines) do mine.prices[line.fuel] = line.price end
        mine.lines = Prices.shown(mine.prices)
        if #mine.lines == 0 then mine.lines[1] = { line = Prices.lines[1] } end
    end
    mine.source = best and best.id or 'config'
end

-- He carries the sign around until he puts it up. Returns whether he did.
local function choose(ghost)
    local ped = PlayerPedId()
    local start, told, turn, look = GetGameTimer(), 0, GetGameplayCamRot(2).z, 0
    local bar = Place.bar({ { 'put', ENTER }, { 'turn', 242, 241 }, { 'size', G }, { 'stop', BACKSPACE } })
    ray, seen, box, blocked = nil, nil, nil, nil
    local done, other
    while done == nil do
        Wait(0)
        Place.quiet()
        local function hit(control) return IsDisabledControlJustPressed(0, control) end
        local function down(control) return IsDisabledControlPressed(0, control) end
        if hit(UP) then turn = turn + 6.0 elseif hit(DOWN) then turn = turn - 6.0 end
        if down(RIGHT) then turn = turn + 75.0 * GetFrameTime() elseif down(LEFT) then turn = turn - 75.0 * GetFrameTime() end
        if hit(G) then other = ghost.size == 'tall' and 'small' or 'tall' end
        if other and Board.there(ghost, other) then
            Board.clear(ghost)
            ghost.size, other = other, nil
            Board.wake()
        end

        local x, y, z = aim(ped)
        ghost.x, ghost.y, ghost.z, ghost.h = x, y, z or GetEntityCoords(ped).z - 1.0, turn % 360
        Board.move(ghost)
        local why, now = problem(ped, ghost, z), GetGameTimer()
        if now >= look then
            look = now + 500
            dress(ghost)
        end
        if why and now - told > 250 then
            told = now
            BeginTextCommandPrint('gi0_price_' .. why)
            EndTextCommandPrint(500, true)
        elseif not why and told > 0 then
            told = 0
            ClearPrints()
        end
        local red, green, blue = 90, 200, 120
        if why then red, green, blue = 230, 60, 50 end
        local wide = ghost.size == 'tall' and 3.6 or 2.0
        DrawMarker(25, ghost.x, ghost.y, ghost.z + .05, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, wide, wide, 1.0, red, green, blue, 170, false, false, 2, false, nil, nil, false)
        if bar then DrawScaleformMovieFullscreen(bar, 255, 255, 255, 255, 0) end

        if hit(ESC) or hit(BACKSPACE) or Place.unable(ped) == 'not_now' then
            done = false
        elseif hit(ENTER) and not why and ghost.parts and now - start > 700 then
            done = true                                -- not in the first moment: the Enter that sent the command may still be held, and Windows repeats it
        end
    end
    if bar then SetScaleformMovieAsNoLongerNeeded(bar) end
    if told > 0 then ClearPrints() end
    Place.calm()
    return done
end

-- The see-through sign stays until the real one shines in its place. Otherwise nothing would stand there for a moment.
local function until_it_shines(ghost)
    local till = GetGameTimer() + 1000
    while GetGameTimer() < till do
        for _, sign in pairs(Board.signs) do
            if sign ~= ghost and sign.face and (sign.x - ghost.x) ^ 2 + (sign.y - ghost.y) ^ 2 < .01 then return end
        end
        Wait(0)
    end
end

local function finish()
    local ghost = Board.signs.ghost
    if ghost then Board.clear(ghost) end
    Board.signs.ghost, Board.stations.ghost = nil, nil
    Board.wake()
end

RegisterNetEvent('gi0rgi0_pricesign:place', function(size)
    Board.during(function()
        local ped = PlayerPedId()
        local why = Place.unable(ped) or not Board.installed() and 'broken'
        if why then return Board.say(why) end
        local me = GetEntityCoords(ped)
        local ghost = { id = 'ghost', ghost = true, size = Objects.SIZES[size] and size or 'tall', station = 'ghost', x = me.x, y = me.y, z = me.z - 1.0, h = 0.0 }
        Board.stations.ghost = { id = 'ghost', x = 0.0, y = 0.0, z = -1000.0, prices = {} }
        dress(ghost)
        Board.signs.ghost = ghost
        Board.wake()
        local reason
        local ok, put = pcall(choose, ghost)
        if ok and put then
            reason = Board.ask('put', { size = ghost.size, x = ghost.x, y = ghost.y, z = ghost.z, h = ghost.h })
            if not reason then until_it_shines(ghost) end
        end
        finish()
        if not ok then error(put, 0) end
        if reason then Board.say(reason) end
    end)
end)
