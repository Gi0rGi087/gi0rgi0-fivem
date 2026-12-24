-- Where does everything stand, and is there room for it? Every chair stands on the ground under it, what belongs onto the stage stands on the stage.

Room = {}

local LIFT = .25                                       -- metres: what is lower than this on the ground is not in the way: a kerb, a small slope
local HEAD = 2.0                                       -- metres of free height over a chair, the lectern and a camera: somebody stands there
local THINGS, PEOPLE = 1 + 2 + 16 + 256, 4 + 8         -- what can be in the way: map, cars, objects, plants; and people, for what must have room
local SAMPLES = { { -2.9, -1.4 }, { 2.9, -1.4 }, { -2.9, 1.4 }, { 2.9, 1.4 }, { 0.0, -1.4 }, { 0.0, 1.4 } }      -- points under the stage
local WALL = 1.4                                       -- metres from the middle of the wall to its feet

-- The ground near this height. Far below means that the roof or the floor on which it stands has not been loaded yet.
function Room.ground(x, y, z)
    local found, height = GetGroundZFor_3dCoord(x, y, z + 1.5, false)
    return found and height > z - 4.0 and height or nil
end

-- For every line of Plan.lines: { x, y, z, turn } in the world. Then the metres between the highest and the lowest ground, first only under wall, lectern
-- and stage, then under everything. Nothing if there is no ground yet, or with anyway: then what has none stands as high as the lectern. With flat all of it
-- does, whatever the ground is.
function Room.spots(stand, anyway, flat)
    local out, lines, stage = {}, Plan.lines[stand.size], nil
    local low, high, lowest, highest = math.huge, -math.huge, math.huge, -math.huge
    for n, line in ipairs(lines) do
        local x, y = Plan.spot(stand, line.right, line.ahead)
        local z = flat and stand.z or Room.ground(x, y, stand.z)
        if not z and not anyway then return end
        local top = z or stand.z
        if line.must then
            low, high = math.min(low, top), math.max(high, top)
            for _, point in ipairs(line.stage and SAMPLES or line.name == 'gi0_press_wall' and { { -WALL, 0.0 }, { WALL, 0.0 } } or {}) do
                local px, py = Plan.spot(stand, line.right + point[1], line.ahead + point[2])
                local pz = not flat and Room.ground(px, py, stand.z)
                if pz then
                    low, high = math.min(low, pz), math.max(high, pz)
                    if line.stage then top = math.max(top, pz) end              -- the highest corner counts, or the ground would come through
                end
            end
        end
        lowest, highest = math.min(lowest, top), math.max(highest, top)
        if line.stage then stage = top end
        out[n] = { x = x, y = y, z = top, turn = (stand.heading + line.turn) % 360 }
    end
    for n, line in ipairs(lines) do
        if line.up and stage then out[n].z = stage + Plan.STAGE end
    end
    return out, math.max(0.0, high - low), highest - lowest
end

-- How large an object is: its middle from its point zero, how wide, long and high.
local sizes = {}
local function sizeOf(name)
    local size = sizes[name]
    if not size then
        local low, high = GetModelDimensions(joaat(name))
        size = { x = (low.x + high.x) / 2, y = (low.y + high.y) / 2, wide = high.x - low.x, long = high.y - low.y, high = high.z }
        sizes[name] = size
    end
    return size
end

-- The four corners of the ground that it covers: x1, y1 to x4, y4
function Room.corners(line, spot)
    local size, out = sizeOf(line.name), {}
    local s, c = math.sin(math.rad(spot.turn)), math.cos(math.rad(spot.turn))
    for n, way in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
        local x, y = size.x + way[1] * size.wide / 2, size.y + way[2] * size.long / 2
        out[n] = { x = spot.x + x * c - y * s, y = spot.y + x * s + y * c }
    end
    return out
end

-- The box that must be free for this object: middle, size, turn. It begins a little over the ground.
local function box(line, spot)
    local size = sizeOf(line.name)
    local s, c = math.sin(math.rad(spot.turn)), math.cos(math.rad(spot.turn))
    local top = math.max(size.high, (line.kind or line.stage) and HEAD or 0.0, LIFT + .1)
    return spot.x + size.x * c - size.y * s, spot.y + size.x * s + size.y * c, spot.z + LIFT + (top - LIFT) / 2, size.wide, size.long, top - LIFT
end

-- Asks the game whether something is in the box. The answer comes with one of the next frames.
local function ask(line, spot, ped)
    local x, y, z, wide, long, high = box(line, spot)
    return StartShapeTestBox(x, y, z, wide + 0.0, long + 0.0, high + 0.0, 0.0, 0.0, spot.turn, 2, line.must and THINGS + PEOPLE or THINGS, ped, 7)
end

-- One look around for a press conference that is carried about: asks for some lines in every frame and never waits. about = a table that stays the same
-- from frame to frame, about.blocked = [line] = true where something is in the way, about.all = every line has been asked since `since`.
function Room.watch(stand, spots, about, ped)
    local lines, each = Plan.lines[stand.size], 8
    about.blocked, about.open, about.next, about.asked = about.blocked or {}, about.open or {}, about.next or 1, about.asked or {}
    for n, test in pairs(about.open) do
        local state, hit = GetShapeTestResult(test.id)
        if state ~= 1 then
            about.open[n] = nil
            if state == 2 then about.blocked[n], about.asked[n] = (hit == 1 or hit == true) or nil, test.at end
        end
    end
    for _ = 1, math.min(each, #lines) do
        local n = about.next
        about.next = n % #lines + 1
        if not Press.known(lines[n].name) then
            about.asked[n] = GetGameTimer()            -- layout.lua names an object that this game does not have: it needs no room
        elseif not about.open[n] then
            about.open[n] = { id = ask(lines[n], spots[n], ped), at = GetGameTimer() }
        end
    end
end

-- Has every line been asked since this moment?
function Room.seen(stand, about, since)
    for n in ipairs(Plan.lines[stand.size]) do
        local last = about.asked and about.asked[n]
        if not last or last < since then return false end
    end
    return true
end

-- What is in the way: nil and the list of what has to be left out, or why it cannot stand here.
function Room.problem(stand, about)
    local lines, without = Plan.lines[stand.size], {}
    for n, line in ipairs(lines) do
        if about.blocked[n] then
            if line.must then return 'blocked' end
            without[#without + 1] = n
        end
    end
    if #without > #lines / 3 then return 'no_room' end
    return nil, without
end
