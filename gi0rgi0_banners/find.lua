-- Finds the street in which an admin stands, and its lamp posts. The list of loaded objects knows posts up to 80 metres only, but the game also answers about
-- those farther away when it is asked about a place. So it is asked all along the road, and the server stores what comes out. Where he has only just arrived the
-- game does not know all of them yet (once it was 14 of 16), so while he chooses the script asks again and again (Find.more).

Find = {}

-- The posts of the game, measured in the game. In this order: how high the middle of a banner hangs over the foot, how high it may go, and how thick the post
-- is there (from its middle to the surface). arm: the side of the model on which its lamp hangs over the road, in degrees. both: a lamp on that side and one
-- on the other. y: the post is not in the middle of the model. second: counts only in a street without real street lamps.
local POSTS = {
    prop_streetlight_01 = { 4.0, 6.0, .135, arm = 270, y = .07 }, prop_streetlight_01b = { 4.0, 6.0, .113, arm = 270 },
    prop_streetlight_02 = { 4.0, 6.0, .148, arm = 0, both = true },
    prop_streetlight_03 = { 4.0, 6.0, .112, arm = 270 }, prop_streetlight_03b = { 4.0, 6.0, .112, arm = 270 }, prop_streetlight_03c = { 4.0, 6.0, .112, arm = 270 },
    prop_streetlight_03d = { 4.0, 6.0, .112, arm = 90, both = true }, prop_streetlight_03e = { 4.0, 6.0, .112, arm = 270 },
    prop_streetlight_04 = { 4.0, 6.0, .105, arm = 90, both = true },
    prop_streetlight_05 = { 4.0, 6.0, .14, arm = 270 }, prop_streetlight_05_b = { 4.0, 6.0, .11, arm = 0, both = true },
    prop_streetlight_06 = { 3.3, 3.3, .114 }, prop_streetlight_08 = { 2.65, 2.65, .053 }, prop_streetlight_09 = { 3.2, 3.2, .079 },
    prop_streetlight_11b = { 4.0, 4.4, .061, arm = 180, both = true }, prop_streetlight_11c = { 4.0, 4.4, .061, arm = 180, both = true },
    prop_streetlight_14a = { 4.0, 6.0, .117, arm = 90, both = true }, prop_streetlight_16a = { 3.1, 3.1, .05, arm = 0, both = true },
    prop_snow_streetlight01 = { 4.0, 6.0, .135, arm = 270, y = .07 }, prop_snow_streetlight_09 = { 3.2, 3.2, .085 },
    prop_ind_light_02a = { 4.0, 6.0, .12 }, prop_ind_light_03a = { 4.0, 6.0, .095 },
    prop_oldlight_01a = { 2.8, 2.8, .077, second = true },
    prop_telegraph_01a = { 4.0, 6.0, .164, second = true }, prop_telegraph_01b = { 4.0, 6.0, .164, second = true }, prop_telegraph_01c = { 4.0, 6.0, .164, second = true },
    prop_telegraph_01d = { 4.0, 6.0, .164, second = true }, prop_telegraph_01e = { 4.0, 6.0, .115, second = true }, prop_telegraph_01f = { 4.0, 6.0, .164, second = true },
    prop_telegraph_01g = { 4.0, 6.0, .164, second = true }, prop_telegraph_02a = { 4.0, 6.0, .164, second = true }, prop_telegraph_02b = { 4.0, 6.0, .164, second = true },
    prop_telegraph_03 = { 4.0, 6.0, .164, second = true }, prop_telegraph_05a = { 4.0, 6.0, .127, y = .13, second = true }, prop_telegraph_05b = { 4.0, 6.0, .127, y = .13, second = true },
    prop_telegraph_05c = { 4.0, 6.0, .147, y = .13, second = true }, prop_telegraph_06a = { 4.0, 4.2, .083, y = .13, second = true },
    prop_telegraph_06b = { 4.0, 4.2, .083, y = .13, second = true }, prop_telegraph_06c = { 4.0, 4.2, .083, y = .13, second = true },
}

local MOST, NEAR = 300, 40.0                           -- road points that are asked for at once; metres to a road, or he does not stand in a street
local CELL, REACH = 8.0, 9.0                           -- metres between two questions, and how far around it the game looks
-- How much is asked in one frame, counted in questions about a lamp at a place (about .08 milliseconds). The first look has to be quick, he waits for it. Those
-- that come while he chooses must not be felt. A question about the whole street costs more, and so does one about a road point.
local QUICK, CALM = 150, 12
local WHOLE, POINT = 20, 7.5
local WIDE, DEEP, HIGH = .8, .3, 2.1                   -- metres: the room that a banner needs
local LIES = .07                                       -- a post that leans more than 15 degrees has been knocked over, and gets no banner
local WORLD = 1 + 16 + 256                             -- what can be in the way: walls and houses, objects, plants

local function yes(value) return value == 1 or value == true end

-- Says how much has been asked, and waits for the next frame when this one has had its part.
local function share(most)
    local asked = 0
    return function(cost)
        asked = asked + cost
        if asked >= most then
            asked = 0
            Wait(0)
        end
    end
end

-- Those of the owner (Config.Posts): the name alone, or with the three numbers from above
local extra
local function known()
    if extra then return POSTS end
    extra = {}
    local setting = Config.Posts
    for key, value in pairs(type(setting) == 'table' and setting or { setting }) do
        local name = type(key) == 'string' and key or value
        if type(name) ~= 'string' or not IsModelInCdimage(joaat(name)) then
            print(('^3Config.Posts: the game does not know an object "%s".^7'):format(tostring(name)))
        elseif not POSTS[name:lower()] then
            local low, high = GetModelDimensions(joaat(name))
            local middle = math.max(1.6, math.min(4.0, high.z - 1.5))
            local his = type(value) == 'table' and value or {}
            POSTS[name:lower()] = { tonumber(his[1]) or middle, tonumber(his[2]) or tonumber(his[1]) or middle, tonumber(his[3]) or .1 }
        end
    end
    return POSTS
end

-- The road -------------------------------------------------------------------------------------------------------------------------

-- Adds the road points around a place to the list: { x, y, z, turn, street, off }. seen: those that are in it already.
local function points(list, seen, x, y, z, reach, pause)
    for n = 1, MOST do
        local found, at, turn = GetNthClosestVehicleNodeWithHeading(x, y, z, n, 1, 3.0, 0.0)
        if not yes(found) or (at.x - x) ^ 2 + (at.y - y) ^ 2 > reach ^ 2 then break end
        local key = ('%.1f %.1f %.1f'):format(at.x, at.y, at.z)
        if not seen[key] then
            seen[key] = true
            local street = GetStreetNameAtCoord(at.x, at.y, at.z)
            local _, _, flags = GetVehicleNodeProperties(at.x, at.y, at.z)
            list[#list + 1] = { x = at.x, y = at.y, z = at.z, turn = turn, street = street, off = (flags or 0) & 8 ~= 0 }
        end
        pause(POINT)
    end
end

-- In which street does he stand? The name of the nearest road point. Parking lots and back lanes only if there is nothing else.
local function here(list, at)
    local name, near
    for _, p in ipairs(list) do
        local metres = math.sqrt((p.x - at.x) ^ 2 + (p.y - at.y) ^ 2 + 9 * (p.z - at.z) ^ 2)
        if metres < NEAR then
            metres = metres + (p.off and 30 or 0)
            if not near or metres < near then name, near = p.street, metres end
        end
    end
    return name
end

-- The posts ------------------------------------------------------------------------------------------------------------------------

-- Where to ask: a net of points over the lanes and what is beside them
local function net(line, own, half)
    local out, seen = {}, {}
    for _, p in ipairs(own) do
        local s = Road.at(line, p.x, p.y)
        if math.abs(s) <= half + 10 then
            local ax, ay = -math.sin(math.rad(p.turn)), math.cos(math.rad(p.turn))                          -- along the lane
            for along = -16, 16, 8 do
                for across = -24, 24, 8 do
                    local x, y = p.x + ax * along + ay * across, p.y + ay * along - ax * across
                    local key = ('%d %d %d'):format(x // CELL, y // CELL, p.z // 6)
                    if not seen[key] then
                        seen[key] = true
                        out[#out + 1] = { x = x, y = y, z = p.z }
                    end
                end
            end
        end
    end
    return out
end

-- What we want to know about a post: where its foot is, how it leans, and to which side its lamp hangs
local function measure(object, name, post)
    local y = post.y or 0.0
    local foot, top = GetOffsetFromEntityInWorldCoords(object, 0.0, y, 0.0), GetOffsetFromEntityInWorldCoords(object, 0.0, y, 10.0)
    local long = math.sqrt((top.x - foot.x) ^ 2 + (top.y - foot.y) ^ 2 + (top.z - foot.z) ^ 2)
    local out = { x = foot.x, y = foot.y, z = foot.z, lx = (top.x - foot.x) / long, ly = (top.y - foot.y) / long, object = object, model = joaat(name), kind = post, both = post.both, second = post.second }
    if post.arm then
        local hand = GetOffsetFromEntityInWorldCoords(object, math.cos(math.rad(post.arm)) * 10.0, y + math.sin(math.rad(post.arm)) * 10.0, 0.0)
        out.arm = math.deg(math.atan(hand.y - foot.y, hand.x - foot.x))
    end
    return out
end

-- Now and then the game does not know a lamp that stands there (15 of 16, once 13 of 16, and a moment later all of them). So it is asked about every kind that is
-- here, twice if there is no other look after this one, and the loaded objects around him are looked through as well.
local function posts(spots, at, reach, pause, twice)
    local out, seen, kinds, some = {}, {}, {}, {}
    local function add(object, name, post)
        local place = GetEntityCoords(object, false)
        local key = ('%.1f %.1f'):format(place.x, place.y)
        if seen[key] then return end
        seen[key] = true
        local one = measure(object, name, post)
        if one.lx ^ 2 + one.ly ^ 2 < LIES then out[#out + 1] = one end
    end
    local function ask(name, post, hash)
        local found = false
        for _, spot in ipairs(spots) do
            local object = GetClosestObjectOfType(spot.x, spot.y, spot.z, REACH, hash, false, false, false)
            if object ~= 0 then
                found = true
                add(object, name, post)
            end
            pause(1)
        end
        return found
    end
    for name, post in pairs(known()) do
        local hash = joaat(name)
        kinds[hash] = { name, post }
        local here = GetClosestObjectOfType(at.x, at.y, at.z, reach, hash, false, false, false) ~= 0       -- is there one at all?
        pause(WHOLE)
        if here and ask(name, post, hash) then some[#some + 1] = hash end
    end
    if twice then for _, hash in ipairs(some) do ask(kinds[hash][1], kinds[hash][2], hash) end end
    for _, object in ipairs(GetGamePool('CObject')) do
        local kind = DoesEntityExist(object) and kinds[GetEntityModel(object)]
        if kind then add(object, kind[1], kind[2]) end
        pause(1)
    end
    return out
end

-- Things in the way ----------------------------------------------------------------------------------------------------------------

-- Looks at both sides of every post. The game answers some frames later, and only once: so every question is looked at in every frame.
local function look(lamps, objects)
    local open, ends = {}, GetGameTimer() + 3000
    for n = 1, #lamps * 2 do
        local lamp, way = lamps[(n + 1) // 2], (n - 1) % 2
        local angle, far = math.rad(lamp[4] + way * 180), lamp[7] + .1 + WIDE / 2
        local x, y = lamp[1] + math.cos(angle) * far, lamp[2] + math.sin(angle) * far
        local object = objects[(n + 1) // 2]
        local ask = StartShapeTestBox(x, y, lamp[3], WIDE, DEEP, HIGH, 0.0, 0.0, lamp[4] + 0.0, 2, WORLD, DoesEntityExist(object) and object or 0, 4)
        open[ask] = { lamp = lamp, bit = way + 1 }
        while next(open) and (n % 8 == 0 or n == #lamps * 2) and GetGameTimer() < ends do
            Wait(0)
            for number, what in pairs(open) do
                local state, hit = GetShapeTestResult(number)
                if state ~= 1 then
                    open[number] = nil
                    if state == 2 and yes(hit) then what.lamp[11] = what.lamp[11] | what.bit end
                end
            end
        end
    end
end

-- The road on which he stands, or on which he stood at that place, so many metres to each side of him: its name, its line, the points of its own lanes, and all
-- points around. Or nothing.
function Find.road(half, at, pause)
    local list, seen = {}, {}
    at, pause = at or GetEntityCoords(PlayerPedId()), pause or share(QUICK)
    points(list, seen, at.x, at.y, at.z, half + 60, pause)
    local name = here(list, at)
    if not name then return nil end
    local line, own
    for _ = 1, 4 do                                    -- a long street, or many lanes: more points around its ends, until it does not get longer
        line, own = Road.follow(list, at.x, at.y, at.z, name, half)
        local count = #list
        for _, stop in ipairs({ line[1], line[#line] }) do
            if math.abs(stop.s) < half and math.abs(stop.s) > 60 then points(list, seen, stop.x, stop.y, stop.z, 100.0, pause) end
        end
        if #list == count then break end
    end
    return name, line, own, list
end

-- All posts that the game knows along a road, and one of them as it goes to the server (Street.LAMP)
local function along(where, half, pause, twice)
    where.spots = where.spots or net(where.line, where.own, half)
    return posts(where.spots, where.at, half + 60, pause, twice)
end
local function lampOf(one)
    local post = one.post
    local high, most, thick = table.unpack(post.kind)
    local up = math.sqrt(1 - post.lx ^ 2 - post.ly ^ 2)
    return { post.x + post.lx * high, post.y + post.ly * high, post.z + up * high, one.turn, post.lx, post.ly, thick, high, most, post.model, 0, one.side }
end

-- The street around him: { name, lamps = as in street.lua }, or nothing and why. metres: how long it may be, half of it to each side of him. The third value is
-- where it was looked for, so that Find.more can go on. It takes about half a second, a little of it in every frame.
function Find.street(metres)
    local at, half, pause = GetEntityCoords(PlayerPedId()), metres / 2, share(QUICK)
    local name, line, own, list = Find.road(half, at, pause)
    if not name then return nil, 'no_street' end
    local where = { at = { x = at.x, y = at.y, z = at.z }, name = name, line = line, own = own, list = list }
    local lamps, objects = {}, {}
    for n, one in ipairs(Road.posts(line, own, list, name, along(where, half, pause, true), half)) do lamps[n], objects[n] = lampOf(one), one.post.object end
    if #lamps == 0 then return nil, 'no_lamps' end
    look(lamps, objects)
    return { name = GetStreetNameFromHashKey(name), lamps = lamps }, nil, where
end

-- Is this post one of these lamps? They are stored with the place where the banner hangs, so many metres up a post that may lean.
local function among(lamps, post)
    for _, lamp in ipairs(lamps) do
        if (lamp[1] - lamp[5] * lamp[8] - post.x) ^ 2 + (lamp[2] - lamp[6] * lamp[8] - post.y) ^ 2 < 1 then return true end
    end
    return false
end

-- One more look from the same place, spread so thinly over the frames that he does not feel it. lamps: those that there are, none of them goes. where: as above,
-- or only { at = the place } when this street has not been looked for yet. free(lamp): may this one have banners? Returns the longer list, in the order of the
-- street, or nothing if no lamp has come.
function Find.more(lamps, where, metres, free)
    local half, pause, all = metres / 2, share(CALM), nil
    if where.line then
        all = along(where, half, pause)
    else
        local road = { at = where.at }
        road.name, road.line, road.own, road.list = Find.road(half, where.at, pause)
        if not road.name then return nil end
        all = along(road, half, pause)
        local ours = 0
        for _, post in ipairs(all) do if among(lamps, post) then ours = ours + 1 end end
        if ours < #lamps / 2 then return nil end       -- not our street: he has another map now, or is too far away for the game to know it
        for key, value in pairs(road) do where[key] = value end
    end
    local out, new, objects = {}, {}, {}
    for n, lamp in ipairs(lamps) do
        local s, _, left = Road.at(where.line, lamp[1], lamp[2])
        out[n] = { lamp = lamp, s = s, side = left > 0 and 1 or 2 }
    end
    for _, one in ipairs(Road.posts(where.line, where.own, where.list, where.name, all, half)) do
        local close = among(lamps, one.post)
        for n = 1, #lamps do close = close or out[n].side == one.side and math.abs(out[n].s - one.s) < Road.APART end
        local lamp = not close and lampOf(one)
        if lamp and free(lamp) then
            new[#new + 1], objects[#objects + 1] = lamp, one.post.object
            out[#out + 1] = { lamp = lamp, s = one.s, side = one.side }
        end
    end
    if #new == 0 then return nil end
    look(new, objects)
    table.sort(out, function(a, b) return a.s < b.s or a.s == b.s and a.lamp[1] < b.lamp[1] end)
    for n, one in ipairs(out) do
        out[n] = { table.unpack(one.lamp) }
        out[n][12] = one.side
    end
    return out
end
