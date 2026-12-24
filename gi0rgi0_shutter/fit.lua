-- Finds the opening that an admin looks at and measures it: the wall before him, the hole in it, its two sides and what is above. All of that with rays of
-- the game that meet only the map, so a door, a bin or a car in the opening does not count.
-- ray(x, y, z, x, y, z) says where something is between two points, and where its surface looks to: x, y, z, nx, ny, nz. Or nothing.

Fit = { RAIL = .09, BOX = .32, BEFORE = .10, BEHIND = .12 }            -- metres: a side rail, the box above, and how far before or behind the front of the wall it hangs

local FAR, EYES = 16.0, 1.2                            -- metres: so far we look for a wall, at this height
local WIDE, HIGH = 3.0, 2.8                            -- where nothing can be measured
local MOST, TOP = Moves.WIDE[2], 6.0

-- The walls around him, each with the direction that it looks to and how far it is away. He stands at 0, 0.
local function walls(ray, me, turn)
    local out = {}
    for a = -80, 80, 5 do
        local r = math.rad(turn + a)
        local x, y, _, nx, ny, nz = ray(me.x, me.y, me.z + EYES, me.x - math.sin(r) * FAR, me.y + math.cos(r) * FAR, me.z + EYES)
        if x and math.abs(nz) < .3 then
            local long, same = math.sqrt(nx * nx + ny * ny), nil
            nx, ny, x, y = nx / long, ny / long, x - me.x, y - me.y
            for _, wall in ipairs(out) do
                if wall.nx * nx + wall.ny * ny > .99 and math.abs(wall.nx * x + wall.ny * y + wall.away) < .12 then same = wall break end
            end
            if same then same.hits = same.hits + 1 else out[#out + 1] = { nx = nx, ny = ny, away = -(nx * x + ny * y), hits = 1 } end
        end
    end
    return out
end

-- The nearest wall that looks at him. Through the opening he sees the next one behind it, but that is farther away.
local function front(ray, me, turn)
    local dx, dy, best = -math.sin(math.rad(turn)), math.cos(math.rad(turn)), nil
    for _, wall in ipairs(walls(ray, me, turn)) do
        if wall.hits >= 2 and wall.nx * dx + wall.ny * dy < -.4 and wall.away > .05 and (not best or wall.away < best.away) then best = wall end
    end
    return best, dx, dy
end

-- me: where he stands, on the ground. eye: where he looks from, turn: the direction. Returns the opening, or nothing when there is no wall at all.
function Fit.opening(ray, me, eye, turn)
    local wall, dx, dy = front(ray, me, turn)
    if not wall then return nil end
    local nx, ny = wall.nx, wall.ny
    local rx, ry = -ny, nx                             -- to the right, for somebody who looks at the wall
    -- where his view meets the wall: so many metres to the right of the place that is nearest to him
    local ex, ey = eye.x - me.x, eye.y - me.y
    local on = (-wall.away - nx * ex - ny * ey) / (nx * dx + ny * dy)
    local aim = math.max(-10.0, math.min(10.0, (ex + dx * on) * rx + (ey + dy * on) * ry))

    local function at(right, deep, up)                 -- deep: metres into the wall
        return me.x + rx * right - nx * (wall.away + deep), me.y + ry * right - ny * (wall.away + deep), me.z + up
    end
    local function meets(right, deep, up, to_right, to_deep, to_up)
        local ax, ay, az = at(right, deep, up)
        local bx, by, bz = at(to_right, to_deep, to_up)
        local x, y, z = ray(ax, ay, az, bx, by, bz)
        if x then return math.sqrt((x - ax) ^ 2 + (y - ay) ^ 2 + (z - az) ^ 2), z end
    end

    -- the nearest place beside his view where one can walk through
    local hole
    for n = 0, 8 do
        for _, right in ipairs(n == 0 and { aim } or { aim - n * .4, aim + n * .4 }) do
            if not hole and not meets(right, -.35, EYES, right, .25, EYES) then hole = right end
        end
    end

    local left, right, sides, top = aim - WIDE / 2, aim + WIDE / 2, false, nil
    if hole then
        local function edge(way)
            local nearest
            for _, deep in ipairs({ .06, .15 }) do
                for _, up in ipairs({ .5, EYES, 1.9 }) do
                    local metres = meets(hole, deep, up, hole + way * (MOST + .3), deep, up)
                    if metres and (not nearest or metres < nearest) then nearest = metres end
                end
            end
            return nearest and hole + way * nearest
        end
        local a, b = edge(-1), edge(1)
        sides = a ~= nil and b ~= nil
        if sides and b - a <= MOST then
            left, right = a, b
        elseif sides then                              -- wider than any shutter: as wide as it gets, where he looks
            local middle = math.max(a + MOST / 2, math.min(b - MOST / 2, aim))
            left, right = middle - MOST / 2, middle + MOST / 2
        elseif a or b then
            left, right = a or b - WIDE, b or a + WIDE
        end
    end
    local middle, wide = (left + right) / 2, math.max(Moves.WIDE[1], right - left)

    local low = me.z
    for n, part in ipairs({ -.42, 0, .42 }) do         -- the lowest place of the ground: so there is no gap below
        local _, z = meets(middle + part * wide, -.15, EYES, middle + part * wide, -.15, -2.0)
        if z and (n == 1 or z < low) then low = z end
    end
    if hole then
        for _, deep in ipairs({ .06, .15 }) do
            for _, part in ipairs({ -.42, -.2, 0, .2, .42 }) do
                local _, z = meets(middle + part * wide, deep, EYES, middle + part * wide, deep, TOP)
                if z and (not top or z < top) then top = z end
            end
        end
    end
    local x, y = at(middle, 0.0, 0.0)
    return { x = x, y = y, z = low, nx = nx, ny = ny, wide = wide, high = math.max(Moves.HIGH[1], math.min(Moves.HIGH[2], top and top - low or HIGH)), measured = sides and top ~= nil }
end

-- A shutter for this opening. It hangs before the wall, with rails and box around the opening, which stays free as a whole. inside = between the two sides,
-- where rails and box take a little of it. A small door has no room for that.
function Fit.mount(opening, inside)
    local wide, high = opening.wide - 2 * Fit.RAIL, opening.high - Fit.BOX
    inside = inside and wide >= Moves.WIDE[1] and high >= Moves.HIGH[1]
    local before = inside and -Fit.BEHIND or Fit.BEFORE
    return { x = opening.x + opening.nx * before, y = opening.y + opening.ny * before, z = opening.z, turn = math.deg(math.atan(opening.nx, -opening.ny)) % 360,
        wide = inside and wide or opening.wide, high = inside and high or opening.high }
end
