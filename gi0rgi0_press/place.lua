-- Putting one up: a see-through press conference stands where he looks and follows his view. Green lines on the ground: there is room. Red ones: something
-- is in the way. What is red and not wall, lectern or stage is left out.

Place = {}

local FREE, RANGE, FAR = .9, 7.0, 17.0                 -- metres between him and the nearest thing, how much farther he can look, at most to the lectern
local RISE, WIDE = .25, 1.0                            -- metres that the ground may differ: under wall, lectern and stage, and under everything
local APART = 5.2                                      -- metres to the next press conference, a little more than the server wants
local THROUGH, SOFT = 165, 14.0                        -- how see-through (255 = not at all), how quickly it follows
local GREEN, RED = { 70, 215, 120 }, { 235, 65, 55 }
local WAIT, PAUSE = 5000, 1100                         -- milliseconds for the answer of the server, and after a "no": it wants to be asked only once a second

local ghost                                            -- what he carries around right now
local ray, seen                                        -- the question to the game where he looks, and its last answer

-- The other size, if there is one in layout.lua
local function other(size)
    size = size == 'small' and 'large' or 'small'
    return Plan.lines[size] and size
end

local function bare(g)
    for _, object in pairs(g.objects) do if DoesEntityExist(object) then DeleteEntity(object) end end
    g.objects, g.hidden, g.about = {}, {}, {}
end

function Place.stop()
    local g = ghost
    if not g then return end
    ghost, Press.busy = nil, false
    bare(g)
    Press.hide(nil)                                    -- if his old one is still there, he sees it again
    Press.release()
    Keys.drop(g.bar)
    ClearPrints()
end

-- The server has said yes (the press conference that stands now) or no.
function Place.answered(stand)
    if ghost and ghost.sent then
        ghost.sent = stand and ghost.sent or nil
        ghost.stand, ghost.after = stand, GetGameTimer() + PAUSE
    end
end

-- The point on the ground that he looks at, not nearer than least and not farther than most. The game answers a frame later, so this is always the last answer.
local function aim(ped, least, most)
    if ray then
        local state, hit, at, out = GetShapeTestResult(ray)
        if state ~= 1 then
            ray = nil
            seen = state == 2 and (hit == 1 or hit == true) and out.z > -.3 and at or nil      -- not at the ceiling
        end
    end
    local me, eye, turn = GetEntityCoords(ped), GetGameplayCamCoord(), GetGameplayCamRot(2)
    local up, round = math.rad(turn.x), math.rad(turn.z)
    local dx, dy, dz = -math.sin(round) * math.cos(up), math.cos(round) * math.cos(up), math.sin(up)
    if not ray then ray = StartShapeTestLosProbe(eye.x, eye.y, eye.z, eye.x + dx * 40, eye.y + dy * 40, eye.z + dz * 40, 1, ped, 4) end
    local away = most
    if seen then away = -math.sin(round) * (seen.x - me.x) + math.cos(round) * (seen.y - me.y) end
    away = math.max(least, math.min(most, away))
    local x, y, feet = me.x - math.sin(round) * away, me.y + math.cos(round) * away, me.z - 1.0
    return x, y, Room.ground(x, y, feet) or Room.ground(x, y, feet + 2.0), turn.z
end

-- To where he looks, softly, so that it does not jump with every little thing on the ground.
local function follow(g, ped)
    local _, _, near = Plan.reach(g.size)
    local least = FREE - near
    local x, y, z, turn = aim(ped, least, math.min(FAR, least + RANGE))
    g.ground = z ~= nil
    z = z or g.z or GetEntityCoords(ped).z - 1.0
    local soft = g.x and math.min(1.0, GetFrameTime() * SOFT) or 1.0
    g.x, g.y, g.z = (g.x or x) + (x - (g.x or x)) * soft, (g.y or y) + (y - (g.y or y)) * soft, z
    g.heading = (turn + g.turn) % 360
    local last = g.last
    if not last or (last.x - g.x) ^ 2 + (last.y - g.y) ^ 2 > .0009 or math.abs((last.heading - g.heading + 180) % 360 - 180) > .4 or math.abs(last.z - g.z) > .03 then
        g.last, g.moved = { x = g.x, y = g.y, z = g.z, heading = g.heading }, GetGameTimer()
    end
    g.spots, g.rise, g.wide = Room.spots(g, true)
end

-- The see-through objects. What has no room is not there, only its red lines.
local function show(g)
    for n, line in ipairs(Plan.lines[g.size]) do
        local object, spot = g.objects[n], g.spots[n]
        if not object and Press.known(line.name) and Press.loaded(line.name) then
            object = Press.make(line.name, spot)
            if object then
                SetEntityCollision(object, false, false)
                SetEntityAlpha(object, THROUGH, false)
                g.objects[n] = object
            end
        elseif object then
            SetEntityCoordsNoOffset(object, spot.x, spot.y, spot.z, false, false, false)
            SetEntityRotation(object, 0.0, 0.0, spot.turn, 2, true)
            local hide = g.about.blocked and g.about.blocked[n] and not line.must or false
            if hide ~= (g.hidden[n] or false) then
                g.hidden[n] = hide
                SetEntityVisible(object, not hide, false)
            end
        end
    end
end

local function lines(g, why)
    for n, line in ipairs(Plan.lines[g.size]) do
        local blocked = g.about.blocked and g.about.blocked[n]
        if blocked or not line.up and Press.known(line.name) then
            local colour, points, z = (blocked or why and why ~= 'blocked') and RED or GREEN, Room.corners(line, g.spots[n]), g.spots[n].z + .04
            for i = 1, 4 do
                local a, b = points[i], points[i % 4 + 1]
                DrawLine(a.x, a.y, z, b.x, b.y, z, colour[1], colour[2], colour[3], 220)
            end
        end
    end
end

-- Why it cannot stand there, or nothing, and what is left out.
local function problem(g, ped)
    if IsPedInAnyVehicle(ped, false) then return 'in_vehicle' end
    if not g.ground then return 'no_ground' end
    local wet, height = GetWaterHeightNoWaves(g.x, g.y, g.z + 1.0)
    if wet and height > g.z + .1 or IsPedSwimming(ped) then return 'in_water' end
    if g.rise > RISE or g.wide > WIDE then return 'too_steep' end
    for _, stand in pairs(Press.stands) do             -- his own one goes when this one stands
        if stand.id ~= Press.own and (stand.x - g.x) ^ 2 + (stand.y - g.y) ^ 2 < APART ^ 2 and math.abs(stand.z - g.z) < APART then return 'too_close' end
    end
    return Room.problem(g, g.about)
end

local function tell(g, why)
    local now = GetGameTimer()
    if why and now - g.told > 250 then
        g.told = now
        BeginTextCommandPrint('gi0_press_' .. why)
        EndTextCommandPrint(500, true)
    elseif not why and g.told > 0 then
        g.told = 0
        ClearPrints()
    end
end

-- Sent to the server: the see-through one waits until the real one stands in its place, or goes on if the server has said no. Returns whether it is over.
local function waits(g)
    if g.stand then
        local stand = Press.stands[g.stand.id]
        return not stand or stand.done or GetGameTimer() - g.sent > WAIT
    end
    if GetGameTimer() - g.sent > WAIT then
        g.sent = nil
        Press.say('failed')
    end
end

local function carry(size, look)
    local ped, start = PlayerPedId(), GetGameTimer()
    local g = { size = size, turn = 0.0, objects = {}, hidden = {}, about = {}, told = 0, moved = 0 }
    ghost, Press.busy, ray, seen = g, true, nil, nil
    Press.hide(Press.own)                              -- his old one is out of the way meanwhile, only for him
    Pictures.wear(look)                                -- so he sees at once whose wall it will be
    CreateThread(function()
        local hints = { { 'gi0_press_put', Keys.ENTER }, { 'gi0_press_turn', table.unpack(Keys.WHEEL) }, { 'gi0_press_size', Keys.G }, { 'gi0_press_stop', Keys.BACKSPACE } }
        if not other(size) then table.remove(hints, 3) end
        local bar = Keys.bar(hints)
        if ghost == g then g.bar = bar else Keys.drop(bar) end
    end)
    while ghost == g do
        Keys.quiet(false)
        DisableControlAction(0, Keys.ENTER, true)
        DisableControlAction(0, Keys.BACKSPACE, true)
        DisableControlAction(0, Keys.ESC, true)
        if g.sent then
            if waits(g) then return Place.stop() end
        elseif Press.unable(ped) == 'not_now' or PlayerPedId() ~= ped or Keys.hit(Keys.BACKSPACE) then
            return Place.stop()
        elseif Keys.hit(Keys.ESC) then
            Keys.calm()
            return Place.stop()
        else
            if Keys.hit(Keys.WHEEL_UP) then g.turn = g.turn + 5.0 elseif Keys.hit(Keys.WHEEL_DOWN) then g.turn = g.turn - 5.0 end
            if Keys.hit(Keys.G) and other(g.size) then
                bare(g)
                g.size, g.x, g.y, g.last = other(g.size), nil, nil, nil
            end
            follow(g, ped)
            show(g)
            Room.watch(g, g.spots, g.about, ped)
            local why, without = problem(g, ped)
            tell(g, why)
            lines(g, why)
            Keys.draw(g.bar)
            -- Not in the first moment: the Enter that has sent the command may still be held, and Windows repeats it.
            if Keys.hit(Keys.ENTER) and GetGameTimer() - start > 500 then g.wants = GetGameTimer() end
            if g.wants and (why or GetGameTimer() - g.wants > 1500) then g.wants = nil end
            if g.wants and GetGameTimer() >= (g.after or 0) and Room.seen(g, g.about, g.moved) then        -- every place has been looked at since it moved last
                g.wants, g.sent, g.stand = nil, GetGameTimer(), nil
                ClearPrints()
                TriggerServerEvent('gi0rgi0_press:put', { size = g.size, x = g.x, y = g.y, z = g.z, heading = g.heading, without = without })
            end
        end
        Wait(0)
    end
end

-- The command: the server has looked whether he may.
RegisterNetEvent('gi0rgi0_press:look', function(size, look)
    if ghost then
        if ghost.size == size or ghost.sent then return Place.stop() end      -- once more: he has changed his mind
        bare(ghost)
        ghost.size, ghost.x, ghost.y, ghost.last = size, nil, nil, nil
        return
    end
    if not (Plan.lines[size] and Press.known('gi0_press_lectern')) then return Press.say('broken') end
    local why = Press.unable(PlayerPedId())
    if why then return Press.say(why) end
    People.stop()
    carry(size, look)
end)
