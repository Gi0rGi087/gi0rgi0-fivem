-- layout.lua with the chairs and all turns worked out. The server and every game do this for themselves from the same files, so one number is enough
-- to say which chair is meant.

Plan = { STAGE = .24 }                                 -- metres: so high is the stage

-- What a player can do at an object.
local KINDS = { gi0_press_lectern = 'lectern', gi0_press_chair = 'chair', gi0_press_camera = 'camera' }
local STAGE = 'gi0_press_stage'

-- The turn with which the front of an object looks at 0, 0.
local function towards(right, ahead)
    if right == 0 and ahead == 0 then return 0.0 end
    return math.deg(math.atan(-right, ahead))
end

local function lines(size)
    local rows, chairs = size == 'large' and Config.Rows or 0, Config.Chairs
    local last = Rows.first - Rows.row * math.max(0, rows - 1)
    local list = {}
    for _, line in ipairs(Layout[size]) do
        local right, ahead = line[2] + 0.0, (line[3] == 'back' and last - Rows.back or line[3]) + 0.0
        local turn = line[4] == 'lectern' and towards(right, ahead) or (line[4] or 0) + 0.0
        list[#list + 1] = { name = line[1], right = right, ahead = ahead, turn = turn, up = line.up, must = line.must, kind = KINDS[line[1]], stage = line[1] == STAGE or nil }
    end
    local left = chairs // 2                           -- an odd number: one more on the right
    for row = 0, rows - 1 do
        for n = 1, chairs do
            local side = n <= left and -(left - n) - .5 or n - left - .5
            local right = side * Rows.chair + (side < 0 and -1 or 1) * Rows.aisle / 2
            list[#list + 1] = { name = 'gi0_press_chair', right = right, ahead = Rows.first - row * Rows.row, turn = 180.0, kind = 'chair' }
        end
    end
    return list
end

Plan.lines = { small = Layout.small and lines('small'), large = Layout.large and lines('large') }          -- one that is not in layout.lua cannot be put up

-- Where in the world is a point of a press conference? at = where its lectern stands, heading = where the audience looks.
function Plan.spot(at, right, ahead)
    local s, c = math.sin(math.rad(at.heading)), math.cos(math.rad(at.heading))
    return at.x + right * c - ahead * s, at.y + right * s + ahead * c
end

-- From where to where does it reach, seen from the audience: metres to the left, to the right, towards the chairs, towards the wall?
function Plan.reach(size)
    local left, right, near, far = 0.0, 0.0, 0.0, 0.0
    for _, line in ipairs(Plan.lines[size]) do
        left, right = math.min(left, line.right), math.max(right, line.right)
        near, far = math.min(near, line.ahead), math.max(far, line.ahead)
    end
    return left, right, near, far
end
