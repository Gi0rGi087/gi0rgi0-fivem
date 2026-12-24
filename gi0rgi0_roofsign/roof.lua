-- Where the sign stands: in the middle of the roof, on its four magnets, as upright as the roof allows. Rays from above find the roof as it really is, on every car.
-- Every game asks for itself and gets the same answer, because the shape of the car is the same.

Roof = {}

local LOWEST, HIGHEST, STEEPEST = 0.6, 2.6, 20.0        -- metres above the seat: lower than that is a door or a bonnet, higher is a stage or a crane, not a roof; degrees
-- How far behind the driver's seat, the best place first. Farther in front there may be a Roof Siren of ours (seat -0.10), and still farther the windscreen begins.
local USUAL = { -.40, -.45, -.35, -.50, -.55, -.60 }
local OTHER = { -.25, -.70, -.10, -.80, 0.0, -.90, .10, -1.05, -1.20 }                                       -- for racks, hatches and cars that have a sign of their own
local GOOD, STEP = .22, .008                           -- a usual place that costs less is good enough; so much more costs every place than the one before it in the list
local LIFT = .02                                       -- metres: the sign may stand so much higher than its magnets would. Nobody sees that gap under the black bottom

-- How a sign would stand at one place, and what that costs: 0 = perfect. ask(x, y) = height of the roof, or nothing. No natives in here.
function Roof.try(ask, shape, y, seat)
    local fx, fy = shape.feet[1], shape.feet[2]
    local a, b, c, d = ask(-fx, y - fy), ask(fx, y - fy), ask(fx, y + fy), ask(-fx, y + fy)
    if not (a and b and c and d) then return end
    local middle, uphill, aside = (a + b + c + d) / 4, (c + d - a - b) / (4 * fy), (b + c - a - d) / (4 * fx)
    if middle - seat < LOWEST or middle - seat > HIGHEST then return end
    local pitch, roll = math.deg(math.atan(uphill)), -math.deg(math.atan(aside))
    if math.abs(pitch) > STEEPEST or math.abs(roll) > STEEPEST then return end
    -- The roof between the magnets and round them: does it reach into the bottom of the sign?
    local rise = 0.0
    for _, at in ipairs(shape.bottom) do
        local z = ask(at[1], y + at[2])
        if z then rise = math.max(rise, z - (middle + uphill * at[2] + aside * at[1]) - at[3]) end
    end
    local twist, lean = math.abs(a + c - b - d) / 4, math.abs(pitch) + math.abs(roll)                        -- twist: so far are the four magnets from one common plane
    local cost = rise * 4 + math.max(0.0, rise - LIFT) * 12 + twist * 12 + lean / 120 + math.max(0.0, lean - 6) / 30
    return { x = 0.0, y = y, z = middle + math.min(rise, LIFT), pitch = pitch, roll = roll }, cost
end

-- The best place on this roof, or nothing. y, z = where the driver sits.
function Roof.choose(ask, shape, y, z)
    local best, least
    for number, list in ipairs({ USUAL, OTHER }) do
        for n, back in ipairs(list) do
            local place, cost = Roof.try(ask, shape, y + back, z)
            if place then
                cost = cost + STEP * (n - 1) + (number - 1) * .1
                if not best or cost < least then best, least = place, cost end
            end
        end
        if best and least < GOOD then return best end
    end
    return best
end

-- How high the roof is at this place, as seen from the car. Or nothing.
local function above(car, x, y, top)
    local from, to = GetOffsetFromEntityInWorldCoords(car, x, y, top + 1.0), GetOffsetFromEntityInWorldCoords(car, x, y, -1.0)
    local ray = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 2, 0, 4)                   -- 2 = only cars
    local _, hit, stop, _, entity = GetShapeTestResult(ray)
    if hit ~= 1 and hit ~= true or entity ~= car then return end
    return GetOffsetFromEntityGivenWorldCoords(car, stop.x, stop.y, stop.z).z
end

function Roof.seat(car)
    local bone = GetEntityBoneIndexByName(car, 'seat_dside_f')
    if bone == -1 then return end
    local seat = GetWorldPositionOfEntityBone(car, bone)
    return GetOffsetFromEntityGivenWorldCoords(car, seat.x, seat.y, seat.z)
end

-- { x, y, z, pitch, roll } as AttachEntityToEntity wants it. Or nothing: no roof, or no car.
function Roof.place(car, shape)
    local model, seat = GetEntityModel(car), Roof.seat(car)
    if not IsThisModelACar(model) or not seat then return end
    local _, high = GetModelDimensions(model)
    return Roof.choose(function(x, y) return above(car, x, y, high.z) end, shape, seat.y, seat.z)
end
