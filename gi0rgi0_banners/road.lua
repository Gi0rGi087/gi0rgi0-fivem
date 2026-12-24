-- From the road points and the lamp posts that the game knows to a street as people see it: its line, and the posts beside it, one after the other.
-- No natives here, so the tests can follow streets that were written down in the game.

Road = {}

local GAP, STEEP = 70.0, .35                           -- metres to the next point of the street, for example across a junction; metres up for each metre ahead
local BESIDE, HIGH = 20.0, 3.5                         -- metres from the middle of a lane to a post; metres that it may stand higher or lower than the road
local ALONG = 20.0                                     -- metres: so far ahead and back a road point speaks for its lane
local TURNED, ACROSS = 35.0, 40.0                      -- degrees between the arm of a lamp and the way to the road; between a lane and the street
local APART, FEW = 5.0, 3                              -- metres between two posts of one side; with fewer street lamps than this the other posts count, too
Road.APART = APART
local TRIES = 6                                        -- so many road points around him are tried as the start: at a junction the nearest one may lead away

local function unit(x, y)
    local long = math.sqrt(x * x + y * y)
    return x / long, y / long
end

-- Degrees from one direction to another, between -180 and 180
local function between(from, to) return (to - from + 180) % 360 - 180 end

-- The line of the street: a list of { x, y, z, s = metres from the start }, from one end to the other, and the points that belong to it. half = so many
-- metres to each side. points: { x, y, z, turn (degrees, 0 = north), street, off = a parking lot or a back lane }. A lane with the name of the street
-- next to it counts only if he stands in it.
function Road.follow(points, x, y, z, name, half)
    local own, away, off = {}, {}, nil
    for _, p in ipairs(points) do
        if p.street == name then
            away[p] = math.sqrt((p.x - x) ^ 2 + (p.y - y) ^ 2 + 9 * (p.z - z) ^ 2)
            own[#own + 1] = p
        end
    end
    table.sort(own, function(a, b) return away[a] + (a.off and 30 or 0) < away[b] + (b.off and 30 or 0) end)
    if #own == 0 then return {}, {} end
    off = own[1].off
    for n = #own, 1, -1 do if own[n].off ~= off then table.remove(own, n) end end

    -- One way: from point to point, always the next one that lies ahead. Straight on is better than near.
    local function walk(from, dx, dy)
        local out, here, s = {}, from, 0
        while s < half do
            local best, cost
            for _, p in ipairs(own) do
                local px, py = p.x - here.x, p.y - here.y
                local ahead, beside = px * dx + py * dy, math.abs(px * dy - py * dx)
                if ahead > 1 and ahead < GAP and math.abs(p.z - here.z) < 2 + ahead * STEEP and beside < math.max(math.min(ahead, 12), ahead * .3) then
                    local price = ahead * (1 + 6 * (beside / ahead) ^ 2)
                    if not cost or price < cost then best, cost = p, price end
                end
            end
            if not best then break end
            local px, py = best.x - here.x, best.y - here.y
            s = s + math.sqrt(px * px + py * py)
            out[#out + 1] = { x = best.x, y = best.y, z = best.z, s = s }
            px, py = unit(px, py)
            dx, dy = unit(dx + px, dy + py)            -- half the old direction, half the new one: a change of lanes is no curve
            here = best
        end
        return out, s
    end

    local line, long = {}, 0
    for n = 1, math.min(TRIES, #own) do
        local from = own[n]
        local dx, dy = -math.sin(math.rad(from.turn)), math.cos(math.rad(from.turn))
        local back, far = walk(from, -dx, -dy)
        local ahead, near = walk(from, dx, dy)
        if n == 1 or far + near > long * 1.25 then
            line, long = {}, far + near
            for k = #back, 1, -1 do
                back[k].s = -back[k].s
                line[#line + 1] = back[k]
            end
            line[#line + 1] = { x = from.x, y = from.y, z = from.z, s = 0 }
            for _, p in ipairs(ahead) do line[#line + 1] = p end
        end
    end
    return line, own
end

-- How far a place is from the lane of a road point: at right angles to it, as long as it is beside it
local function aside(p, x, y)
    local angle = math.rad(p.turn)
    local px, py = x - p.x, y - p.y
    if math.abs(py * math.cos(angle) - px * math.sin(angle)) > ALONG then return math.huge end
    return math.abs(px * math.cos(angle) + py * math.sin(angle))
end

-- The nearest place of the line: metres from the start (beyond its ends it goes on), its height, and how far to the left of the line x, y is
function Road.at(line, x, y)
    local best, s, z, left = nil, math.huge, 0, 0
    for n = 1, #line - 1 do
        local a, b = line[n], line[n + 1]
        local vx, vy = b.x - a.x, b.y - a.y
        local long = math.sqrt(vx * vx + vy * vy)
        if long > .01 then
            local part = ((x - a.x) * vx + (y - a.y) * vy) / long ^ 2
            local on = math.max(0, math.min(1, part))
            local metres = (x - a.x - vx * on) ^ 2 + (y - a.y - vy * on) ^ 2
            if not best or metres < best then
                local beyond = (n == 1 and part < 0 or n == #line - 1 and part > 1) and (part - on) * long or 0
                best, s, z, left = metres, a.s + (b.s - a.s) * on + beyond, a.z + (b.z - a.z) * on, (vx * (y - a.y) - vy * (x - a.x)) / long
            end
        end
    end
    return s, z, left
end

-- The direction of the street at a place of the line: over some metres, so that a change of lanes does not turn a banner. Beyond its ends it goes on straight.
function Road.along(line, s)
    local a, b = line[1], line[#line]
    s = math.max(a.s, math.min(b.s, s))
    for _, p in ipairs(line) do
        if p.s <= s - 6 then a = p end
        if p.s >= s + 6 then b = p break end
    end
    return unit(b.x - a.x, b.y - a.y)
end

-- In which direction the road is, seen from a post (degrees, 0 = +x), or nothing if the post belongs to another street
local function toRoad(post, own, others, dx, dy)
    local mine, other, nearest = math.huge, math.huge, nil
    local street = math.deg(math.atan(-dx, dy))
    for _, p in ipairs(own) do
        local off = math.abs(between(street, p.turn))
        if math.min(off, 180 - off) < ACROSS and math.abs(p.z - post.z) < 2 * HIGH then                    -- lanes that turn off into another street do not count
            local metres = aside(p, post.x, post.y)
            if metres < mine then mine, nearest = metres, p end
        end
    end
    for _, p in ipairs(others) do
        if math.abs(p.z - post.z) < 2 * HIGH then other = math.min(other, aside(p, post.x, post.y)) end
    end
    if mine > BESIDE or mine > other + 1 then return nil end
    if dx * (nearest.y - post.y) - dy * (nearest.x - post.x) < 0 then dx, dy = -dx, -dy end                  -- the lane has to be on the left of that way
    local turn = math.deg(math.atan(dx, -dy)) % 360
    if not post.arm then return turn end
    local off = between(turn, post.arm)
    if post.both and math.abs(off) > 90 then off = between(turn, post.arm + 180) end
    if math.abs(off) <= TURNED then return (turn + off) % 360 end                                           -- the lamp knows better than the line where its road is
    if post.both then return turn end
end

-- The posts that stand along this street, in order: { post, s, side (1 = left of the line, 2 = right), turn = where the road is, in degrees, 0 = +x }.
-- posts: { x, y, z of the foot, arm = the direction in which the lamp hangs over the road, both = there is a second one on the other side, second = this
-- kind of post counts only in a street without real lamps }
function Road.posts(line, own, points, name, posts, half)
    local all, others, lamps, out = {}, {}, 0, {}
    if #line < 2 then return out end
    for _, p in ipairs(points) do if p.street ~= name and not p.off then others[#others + 1] = p end end
    for _, post in ipairs(posts) do
        local s, z, left = Road.at(line, post.x, post.y)
        if math.abs(s) <= half and math.abs(post.z - z) <= HIGH then
            local turn = toRoad(post, own, others, Road.along(line, s))
            if turn then
                all[#all + 1] = { post = post, s = s, side = left > 0 and 1 or 2, turn = turn }
                if not post.second then lamps = lamps + 1 end
            end
        end
    end
    table.sort(all, function(one, two) return one.s < two.s or one.s == two.s and one.post.x < two.post.x end)
    local before = {}
    for _, one in ipairs(all) do
        if (not one.post.second or lamps < FEW) and not (before[one.side] and one.s - before[one.side] < APART) then
            before[one.side] = one.s
            out[#out + 1] = one
        end
    end
    return out
end
