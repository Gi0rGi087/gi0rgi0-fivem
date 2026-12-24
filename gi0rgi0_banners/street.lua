-- From the lamp posts of a street, and what the admin has chosen, to the places of its banners. The server counts them with this, and every game hangs
-- them with it, so all see the same. No natives here.

Street = {}

-- What a lamp post is, in this order. The admin's game measures it once (find.lua), the server stores it:
--   x, y, z      the middle of the post, where the middle of a banner usually hangs
--   turn         the direction in which the road is, in degrees, 0 = +x
--   lx, ly       how far the post leans over: metres to +x and +y for each metre of the post
--   thick        from the middle of the post to its surface
--   high, most   how high that place is over the foot of the post, and how high a banner may go
--   model        the lamp
--   blocked      something is in the way: 1 = towards the road, 2 = away from it, 3 = on both sides
--   side         of the street: 1 or 2
Street.LAMP = { 'x', 'y', 'z', 'turn', 'lx', 'ly', 'thick', 'high', 'most', 'model', 'blocked', 'side' }

local LOW = 3.0                                        -- metres over the foot: lower no middle of a banner goes, unless the post is short
Street.TWIST = 0.0                                     -- degrees: so far the objects are turned in their files

-- The place and the turns of an object that reaches away from a post in this direction. up: metres higher or lower than usual, as far as the post allows
-- it. The post may lean, and the object leans with it.
function Street.place(lamp, up, turn)
    local x, y, z, _, ux, uy, thick, high, most = table.unpack(lamp)
    up = math.max(math.min(high, LOW), math.min(most, high + up)) - high
    local uz = math.sqrt(1 - ux * ux - uy * uy)        -- u = along the post
    local dx, dy = math.cos(math.rad(turn)), math.sin(math.rad(turn))                                       -- d = away from it, at right angles
    local lean = dx * ux + dy * uy
    local dz = -uz * lean
    dx, dy = dx - ux * lean, dy - uy * lean
    local long = math.sqrt(dx * dx + dy * dy + dz * dz)
    dx, dy, dz = dx / long, dy / long, dz / long
    local ex, ey, ez = uy * dz - uz * dy, uz * dx - ux * dz, ux * dy - uy * dx                                -- e = at right angles to both
    local s, c = math.sin(math.rad(Street.TWIST)), math.cos(math.rad(Street.TWIST))
    local ax, bx, by, bz = dz * c + ez * s, ex * c - dx * s, ey * c - dy * s, ez * c - dz * s                -- the object's own axes, as far as needed
    return {
        x = x + ux * up + dx * thick, y = y + uy * up + dy * thick, z = z + uz * up + dz * thick,
        rx = math.deg(math.asin(bz)), ry = math.deg(math.atan(-ax, uz)), rz = math.deg(math.atan(-bx, by)) % 360,
    }
end

-- Every banner of a street: { x, y, z, rx, ry, rz, lamp = number of the post, way = 1 towards the road, 2 away from it, n = a running number for its
-- picture }. The second value is the number of posts. Neighbours never show the same picture, as long as there are two.
function Street.banners(street)
    local out, posts, seen = {}, 0, { 0, 0 }
    for number, lamp in ipairs(street.lamps) do
        local turn, blocked, side = lamp[4], lamp[11], lamp[12]
        local ways = {}
        if street.sides ~= 'walk' and blocked & 1 == 0 then ways[1] = 1 end
        if street.sides ~= 'road' and blocked & 2 == 0 then ways[#ways + 1] = 2 end
        if #ways > 0 then
            seen[side] = seen[side] + 1                -- every second one is meant for each side of the street, or one side would stay empty
            if (seen[side] - 1) % street.every == 0 then
                posts = posts + 1
                for n, way in ipairs(ways) do
                    local banner = Street.place(lamp, street.up, turn + (way - 1) * 180)
                    banner.lamp, banner.way, banner.n = number, way, posts + n - 1
                    out[#out + 1] = banner
                end
            end
        end
    end
    return out, posts
end
