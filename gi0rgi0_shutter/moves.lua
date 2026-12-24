-- How a shutter moves, and where something is as seen from it. The server and every player's game count with the same lines: so all see the same.
-- drop = how many metres its lower edge hangs below the box: 0 = open, as much as the opening is high = shut.

Moves = { WIDE = { 1.2, 8.0 }, HIGH = { 1.8, 5.0 } }   -- metres: the smallest and the largest opening

-- By hand it goes as fast as the body does it. The movement of the body (stream/gi0_shutter_body.ycd) was made with the same numbers: assets/shutter/body.py
local GRIP, LET = 1.86, .45                            -- metres above the ground: here his hands take hold of it, and here he lets it fall
local REACH, PULL, BEND, PUSH = .50, .62, .62, .93     -- seconds: until his hands are up on it, how long he pulls; until they are down at it, how long he pushes
local STEP = 40                                        -- milliseconds between two entries of a way

-- One part of a way: so many metres in so many seconds, with the speed at its beginning and at its end.
local function part(metres, seconds, from, to)
    local most = 3 * metres / seconds                  -- faster than that at one end, and it would have to go back in between
    return { metres = metres, seconds = seconds, from = math.min(from, most), to = math.min(to, most) }
end
local function still(seconds) return part(0.0, seconds, 0.0, 0.0) end

-- Returns the parts, and the second at which his body begins. A tall one comes down to his hands first, and for a very tall one he waits a little.
local function closing(high)
    local grip = math.min(high, GRIP)
    local wait = math.max(0.0, (high - grip) / 3.5 - .36)
    return { still(.10), part(high - grip, wait + .36, 0.0, 0.0), still(REACH - .46), part(grip - LET, PULL, 0.0, 3.6), part(LET, .115, 3.6, 4.2) }, wait
end

local function opening(high)
    local grip = math.min(high, GRIP)
    local above = high - grip                          -- the rest it runs by itself
    return { still(BEND), part(grip, PUSH, 0.0, above > 0 and 1.8 or .4), above > 0 and part(above, math.max(.3, above / 1.6), 1.8, .4) or nil }, 0.0
end

-- The whole way from where it hangs now. by_hand = somebody pulls it down or pushes it up, and it begins at one end. Otherwise it moves by itself.
-- path.time = how many milliseconds it takes, path.body = when his body begins (nothing = it moves by itself).
function Moves.path(high, shut, from, by_hand)
    local to = shut and high or 0.0
    local metres, way, body = math.abs(to - from), nil, nil
    if by_hand and metres >= high - .01 then
        if shut then way, body = closing(high) else way, body = opening(high) end
    else
        way = { part(metres, .2 + metres / (shut and 1.4 or 1.6), 0.0, shut and 1.4 or .5) }
    end
    local path, sign, done, gone = { from }, shut and 1 or -1, 0.0, 0.0      -- seconds and metres of the parts that are over
    for _, piece in ipairs(way) do
        local ends = done + piece.seconds
        while #path * STEP / 1000 < ends do
            local t = (#path * STEP / 1000 - done) / piece.seconds
            local on = piece.metres * t * t * (3 - 2 * t) + piece.seconds * (piece.from * t * (1 - t) ^ 2 + piece.to * t * t * (t - 1))
            path[#path + 1] = from + sign * (gone + on)
        end
        done, gone = ends, gone + piece.metres
    end
    path[#path + 1], path.time, path.body = to, math.floor(done * 1000 + .5), body and math.floor(body * 1000)
    return path
end

function Moves.time(path) return path.time end

-- Where the lower edge is after so many milliseconds, and whether it has arrived.
function Moves.at(path, ms)
    if ms >= path.time then return path[#path], true end
    if ms <= 0 then return path[1], false end
    local n = ms // STEP + 1
    local from, long = path[n], n + 1 < #path and STEP or path.time - (n - 1) * STEP       -- the last step is a shorter one
    return from + (path[n + 1] - from) * (ms - (n - 1) * STEP) / long, false
end

-- A place as seen from the shutter: metres to the right of the middle, metres behind it (less than 0 = before it, on the side of the picture), metres above the ground.
function Moves.seen(sh, x, y, z)
    local turn, dx, dy = math.rad(sh.turn), x - sh.x, y - sh.y
    return dx * math.cos(turn) + dy * math.sin(turn), dy * math.cos(turn) - dx * math.sin(turn), z - sh.z
end

-- And the other way round.
function Moves.place(sh, right, behind, up)
    local turn = math.rad(sh.turn)
    return sh.x + right * math.cos(turn) - behind * math.sin(turn), sh.y + right * math.sin(turn) + behind * math.cos(turn), sh.z + up
end

-- Do both hang in the same opening? The same floor, the same direction or the opposite one, one before the other, and side by side they overlap.
function Moves.overlap(one, other)
    if math.abs(one.z - other.z) > 1.8 then return false end
    local apart = math.abs((one.turn - other.turn + 90) % 180 - 90)          -- 0 = parallel
    local right, behind = Moves.seen(one, other.x, other.y, other.z)
    return apart < 25 and math.abs(behind) < .5 and math.abs(right) < (one.wide + other.wide) / 2 - .05
end
