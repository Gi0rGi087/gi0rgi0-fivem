-- The body of a car: rays that find it, and directions on it. Everything is counted from the car, in metres: x to its right, y ahead, z up.

Metal = {}

-- What the game calls the five kinds of car glass. No sticker holds there.
local GLASS = { [0x4A57FFCA] = true, [0x23EF48BC] = true, [0x3FD6150A] = true, [0x995DA5E6] = true, [0x1E94B2B7] = true }

function Metal.dot(a, b) return a.x * b.x + a.y * b.y + a.z * b.z end
function Metal.cross(a, b) return vector3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x) end
function Metal.unit(a)
    local long = #a
    return long > .00001 and a / long or vector3(0.0, 0.0, 1.0)
end
local dot, cross, unit = Metal.dot, Metal.cross, Metal.unit

-- How the car stands in the world at this moment
function Metal.stand(car)
    local ahead, right, up, middle = GetEntityMatrix(car)
    return { car = car, at = middle, right = right, ahead = ahead, up = up }
end

-- A direction on the car as one in the world, a point on the car as one in the world, and a direction in the world as one on the car
function Metal.out(stand, v) return stand.right * v.x + stand.ahead * v.y + stand.up * v.z end
function Metal.point(stand, v) return stand.at + Metal.out(stand, v) end
function Metal.into(stand, v) return vector3(dot(v, stand.right), dot(v, stand.ahead), dot(v, stand.up)) end

-- The first car between two points of the world: the car, where the ray meets it, where the surface looks, and what it is made of. Or nothing.
local function ray(from, to)
    local probe = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 2, 0, 4)              -- 2 = only cars
    local _, hit, stop, normal, material, car = GetShapeTestResultIncludingMaterial(probe)
    if hit == 1 or hit == true then return car, stop, normal, material end
end
function Metal.first(from, to) return (ray(from, to)) end

-- What a ray meets on this car: the place and where the surface looks, both counted from the car, and whether it is glass. Nothing: it passes, or another car is in the way.
function Metal.touch(stand, from, to)
    local car, stop, normal, material = ray(from, to)
    if car ~= stand.car then return end
    return Metal.into(stand, stop - stand.at), unit(Metal.into(stand, normal)), GLASS[material & 0xFFFFFFFF] == true
end

-- Is the metal there on which this sticker lies? Not while its door, the bonnet or the boot is open: then the ray meets nothing, or the seat behind it.
function Metal.there(stand, sheet)
    local on, n = Metal.touch(stand, Metal.point(stand, sheet.at + sheet.n * .15), Metal.point(stand, sheet.at - sheet.n * .1))
    return on ~= nil and #(on - sheet.at) < .04 and dot(n, sheet.n) > .5
end

-- A sticker with numbers that have a point: its middle, where it looks, where its right-hand side and its upper edge point to, width and height
function Metal.sheet(sticker, picture)
    local n = unit(vector3(sticker.nx / 1000, sticker.ny / 1000, sticker.nz / 1000))
    local right = vector3(sticker.rx / 1000, sticker.ry / 1000, sticker.rz / 1000)
    right = unit(right - n * dot(n, right))
    local wide = sticker.wide / 1000
    return { at = vector3(sticker.x / 1000, sticker.y / 1000, sticker.z / 1000), n = n, right = right, up = cross(n, right), wide = wide, high = wide * picture.high / picture.wide }
end
