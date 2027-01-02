-- Where one can get at the driver: his own window, the one on the other side, the windscreen, and if all of that lies on the ground or stands at a wall, anywhere at the car.
-- All of it is measured at the car as it lies there right now.

Where = {}

local STEEP = .70                                      -- a side that looks so far up or down cannot be reached: the car lies on it
local ROOM, STAND = .85, .74                           -- metres of free air that he needs beside the window; so far from it he stands
local LOWEST, HIGHEST = -.35, 2.7                      -- metres above the ground: only there a window can be reached

local function add(a, b, by) return vector3(a.x + b.x * by, a.y + b.y * by, a.z + b.z * by) end
local function axis(car, x, y, z)
    local a, b = GetEntityCoords(car), GetOffsetFromEntityInWorldCoords(car, x, y, z)
    return vector3(b.x - a.x, b.y - a.y, b.z - a.z)
end

-- Is there free air from here to there? The car itself does not count, and neither do people.
local function free(from, to, car)
    local ray = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 1 + 2 + 16, car, 7)
    local _, hit = GetShapeTestResult(ray)
    return hit ~= 1 and hit ~= true
end
Where.free = free

local function ground(x, y, z)
    local found, floor = GetGroundZFor_3dCoord(x, y, z, false)
    return (found == true or found == 1) and floor or nil
end
Where.ground = ground

-- A place on the ground before a window: { pane = the window, x, y, z = where his feet are, heading = he looks at it }, or nothing.
local function before(car, pane, out, far)
    if math.abs(out.z) > STEEP then return nil end
    local flat = math.sqrt(out.x ^ 2 + out.y ^ 2)
    out = vector3(out.x / flat, out.y / flat, 0.0)
    local spot = add(pane, out, far)
    local floor = ground(spot.x, spot.y, pane.z + .6)
    if not floor or pane.z - floor < LOWEST or pane.z - floor > HIGHEST or not free(add(pane, out, .15), add(pane, out, ROOM), car) then return nil end
    return { pane = pane, x = spot.x, y = spot.y, z = floor, heading = GetHeadingFromVector_2d(-out.x, -out.y) }
end

-- The parts of a place that do not depend on how the car lies: its window, its door, and where it is.
function Where.place(car, place)
    local seat = Rescue.seat(car)
    local left = seat.x < 0
    if place == 2 then left = not left end
    if place <= 2 then
        local bone, door = GetEntityBoneIndexByName(car, left and 'window_lf' or 'window_rf'), place - 1
        -- The window hangs on the door: when that stands open or is gone, the window is where nobody sits. Then we count from the seat.
        if bone ~= -1 and (GetVehicleDoorAngleRatio(car, door) > .02 or IsVehicleDoorDamaged(car, door)) then bone = -1 end
        local pane = bone ~= -1 and GetWorldPositionOfEntityBone(car, bone) or GetOffsetFromEntityInWorldCoords(car, (left and -1 or 1) * (math.abs(seat.x) + .30), seat.y + .20, seat.z + .55)
        return { pane = pane, window = left and 0 or 1, door = place - 1, sign = left and -1.0 or 1.0 }      -- door 0 is that of the driver, 1 the one beside him
    end
    local bone = place == 3 and GetEntityBoneIndexByName(car, 'windscreen') or -1
    return { pane = bone ~= -1 and GetWorldPositionOfEntityBone(car, bone) or GetEntityCoords(car), window = place == 3 and 6 or nil }
end

-- All places that can be reached right now, the best one first. Each: number, pane, window, door, x, y, z, heading
function Where.places(car)
    local out = {}
    for n = 1, 2 do
        local about = Where.place(car, n)
        local spot = before(car, about.pane, axis(car, about.sign, 0.0, 0.0), STAND)
        if spot then
            spot.number, spot.window, spot.door = n, about.window, about.door
            out[#out + 1] = spot
        end
    end
    if #out > 0 then return out end
    -- On its side: the windscreen stands upright beside him who stands before the roof or the bonnet. Upright between two walls: from ahead.
    local about = Where.place(car, 3)
    local up = axis(car, 0.0, 0.0, 1.0)
    local low, high = GetModelDimensions(GetEntityModel(car))
    local spot = before(car, about.pane, up, STAND) or before(car, about.pane, axis(car, 0.0, 1.0, 0.0), math.max(STAND, high.y - GetOffsetFromEntityGivenWorldCoords(car, about.pane.x, about.pane.y, about.pane.z).y + .5))
    if spot then
        spot.number, spot.window = 3, 6
        return { spot }
    end
    return { { number = 4, pane = GetEntityCoords(car), anywhere = true } }
end

-- Free ground beside the car for somebody who is put there: first where this place is, then round the car.
function Where.beside(car, place)
    for _, spot in ipairs(Where.places(car)) do if spot.x and (not place or spot.number == place) then return spot end end
    local low, high = GetModelDimensions(GetEntityModel(car))
    local at, reach = GetEntityCoords(car), math.max(high.x, high.z) + .9
    local along = high.y + .9
    for n = 0, 11 do
        local a = math.rad(GetEntityHeading(car) + 90 + n * 30)
        local far = math.abs(math.sin(math.rad(90 + n * 30))) > .8 and reach or along
        local x, y = at.x - math.sin(a) * far, at.y + math.cos(a) * far
        local floor = ground(x, y, at.z + 1.5)
        if floor and math.abs(floor - at.z) < 2.5 and free(vector3(at.x, at.y, at.z + .4), vector3(x, y, floor + .8), car) then return { x = x, y = y, z = floor, heading = GetEntityHeading(car) } end
    end
end
