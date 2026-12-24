-- Where the light sits: over the one who puts it there, a little towards his window, on the roof as it really is. A ray from above finds it, on every car.
-- Every game asks for itself and gets the same answer, because the shape of the car is the same.

Roof = {}

local SEATS = { left = 'seat_dside_f', right = 'seat_pside_f' }           -- left = over the driver, right = over the one beside him
local LOWEST, HIGHEST, STEEPEST = 0.6, 2.6, 20.0        -- metres above the seat: lower than that is a door or a bonnet, higher is a stage or a crane, not a roof; degrees
-- Towards the window and forwards, counted from the seat, the best place first. The others are for racks, hatches and boxes behind the cab.
local PLACES = { { .05, -.10 }, { 0.0, -.25 }, { -.10, -.10 }, { 0.0, .10 }, { .05, -.45 }, { -.15, -.40 }, { 0.0, -.70 } }

-- What a ray from above meets on this car: height, and how the surface leans, both as seen from the car. Or nothing.
local function above(car, x, y, top)
    local from, to = GetOffsetFromEntityInWorldCoords(car, x, y, top + 1.0), GetOffsetFromEntityInWorldCoords(car, x, y, -1.0)
    local ray = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 2, 0, 4)                   -- 2 = only cars
    local _, hit, stop, normal, entity = GetShapeTestResult(ray)
    if hit ~= 1 and hit ~= true or entity ~= car then return end
    local on = GetOffsetFromEntityGivenWorldCoords(car, stop.x, stop.y, stop.z)
    local up = GetOffsetFromEntityGivenWorldCoords(car, stop.x + normal.x, stop.y + normal.y, stop.z + normal.z)
    return on.z, up.x - on.x, up.y - on.y, up.z - on.z
end

-- Where this seat is, as seen from the car, and on which side its window is. In a car with the wheel on the right the driver sits on the right.
function Roof.seat(car, side)
    local bone = GetEntityBoneIndexByName(car, SEATS[side])
    if bone == -1 then return end
    local seat = GetWorldPositionOfEntityBone(car, bone)
    seat = GetOffsetFromEntityGivenWorldCoords(car, seat.x, seat.y, seat.z)
    return seat, seat.x > 0.0 and 'right' or 'left'
end

-- { x, y, z, pitch, roll } as AttachEntityToEntity wants it, and up = how far above the seat. Or nothing: no roof, or no car.
function Roof.place(car, side)
    local model = GetEntityModel(car)
    local seat, window = Roof.seat(car, side)
    if not IsThisModelACar(model) or not seat then return end
    local _, high = GetModelDimensions(model)
    for _, place in ipairs(PLACES) do
        local x, y = seat.x + (window == 'left' and -place[1] or place[1]), seat.y + place[2]
        local z, nx, ny, nz = above(car, x, y, high.z)
        if z and z - seat.z >= LOWEST and z - seat.z <= HIGHEST and nz >= math.cos(math.rad(STEEPEST)) then
            return { x = x, y = y, z = z, up = z - seat.z, pitch = math.deg(math.atan(-ny, nz)), roll = math.deg(math.asin(math.max(-1.0, math.min(1.0, nx)))) }
        end
    end
end
