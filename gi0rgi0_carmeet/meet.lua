-- Shows the meet to this player: makes the objects of layout.lua when he comes near, deletes them when he leaves.
-- While no meet stands, nothing runs here.

local KEY = 'gi0_carmeet'
local THINGS = 1 + 2 + 16 + 256           -- what can be in the way: map, vehicles, objects, plants
local DISTANCE = tonumber(Config.Distance) or 0
if DISTANCE <= 0 then DISTANCE = 150 end  -- the server has named the mistake
local FLAT = 0.3                          -- what is lower than this lies on the ground and leans with it
local meet, objects, warned = nil, {}, {}
local quiet                               -- the place at which the game may not park its own cars

-- Where in the world is a point that lies so many metres to the right and ahead?
local function spot(at, right, ahead)
    local s, c = math.sin(math.rad(at.heading)), math.cos(math.rad(at.heading))
    return at.x + right * c - ahead * s, at.y + right * s + ahead * c
end

-- Ground far below means that the roof or the pier on which the meet stands is not loaded yet.
local function ground(x, y, z)
    local found, height = GetGroundZFor_3dCoord(x, y, z + 1.5, false)
    return found and height > z - 4.0 and height or nil
end

-- How a flat thing must lean to lie on a slope: forwards and sideways, in degrees.
local function lean(model, x, y, z, turn)
    local low, high = GetModelDimensions(model)
    if high.z > FLAT then return 0.0, 0.0 end
    local here = { x = x, y = y, heading = turn }
    local function height(right, ahead)
        local px, py = spot(here, right, ahead)
        return ground(px, py, z) or z
    end
    local function degrees(rise, length)
        local angle = math.deg(math.atan(rise, length))
        return math.abs(angle) <= 6.0 and angle or 0.0      -- steeper is no slope: a kerb or a box is under one end
    end
    return degrees(height(0.0, high.y) - height(0.0, low.y), high.y - low.y), degrees(height(low.x, 0.0) - height(high.x, 0.0), high.x - low.x)
end

local function clear()
    for _, one in ipairs(objects) do
        if DoesEntityExist(one.object) then DeleteEntity(one.object) end
    end
    objects = {}
end

-- What stands where. All of it is found before anything is made: later a tent would be in the way of the table under it.
-- Nothing if the ground is not there yet, unless there is no more hope for it.
local function plan(mine, anyway)
    local list, out = {}, {}
    for _, i in ipairs(mine.without or {}) do out[i] = true end     -- what has no room at this place
    for i, line in ipairs(Layout) do
        local model = joaat(line[1])
        if not IsModelInCdimage(model) then
            if not warned[line[1]] then
                warned[line[1]] = true
                print(('layout.lua: the game does not know "%s"'):format(line[1]))
            end
        elseif not out[i] then
            local x, y = spot(mine, line[2], line[3])
            local z = ground(x, y, mine.z)
            if not z and not anyway then return end
            local thing = { model = model, x = x, y = y, z = z or mine.z, turn = (mine.heading + (line[4] or 0)) % 360.0 }
            thing.pitch, thing.roll = lean(model, x, y, thing.z, thing.turn)
            list[#list + 1] = thing
        end
    end
    return list
end

-- Is he in the middle of it? Nobody asks the other players before a meet comes up, and nobody gets out of a solid desk.
-- What lies on the ground holds nobody, and on top of a thing he is not in it.
local ON_FOOT, IN_CAR = 0.5, 2.5          -- metres that he needs around him
local function inside(thing)
    local low, high = GetModelDimensions(thing.model)
    if high.z <= FLAT then return false end
    local ped = PlayerPedId()
    local at, room = GetEntityCoords(ped), IsPedInAnyVehicle(ped, false) and IN_CAR or ON_FOOT
    local s, c = math.sin(math.rad(thing.turn)), math.cos(math.rad(thing.turn))
    local dx, dy = at.x - thing.x, at.y - thing.y
    local right, ahead = dx * c + dy * s, dy * c - dx * s
    return right > low.x - room and right < high.x + room and ahead > low.y - room and ahead < high.y + room
        and at.z - 1.0 < thing.z + high.z - 0.1 and at.z + 1.0 > thing.z + low.z        -- his middle is a metre above his feet
end

-- He has left it: now it is as solid for him as for everybody else. Returns whether he is still in one.
local function settle()
    local still = false
    for _, one in ipairs(objects) do
        if one.loose and DoesEntityExist(one.object) then
            one.loose = inside(one.thing)
            if not one.loose then SetEntityCollision(one.object, true, true) end
            still = still or one.loose
        end
    end
    return still
end

-- Makes everything whose file is there and returns the rest. If all files come within three seconds, all of it appears at once.
-- Otherwise piece by piece: at the first visit the game still has to download them.
local function put(list, since)
    local ready, rest = {}, {}
    for _, thing in ipairs(list) do
        local there = HasModelLoaded(thing.model)
        if not there then RequestModel(thing.model) end
        local which = there and ready or rest
        which[#which + 1] = thing
    end
    if #rest > 0 and GetGameTimer() < since + 3000 then return list end

    for _, thing in ipairs(ready) do
        local object = CreateObjectNoOffset(thing.model, thing.x, thing.y, thing.z, false, false, false)
        SetEntityRotation(object, thing.pitch, thing.roll, thing.turn, 2, true)
        FreezeEntityPosition(object, true)
        local loose = object ~= 0 and inside(thing)
        if loose then SetEntityCollision(object, false, false) end       -- only in his own game: every game has objects of its own
        objects[#objects + 1] = { object = object, thing = thing, loose = loose }
    end
    for _, thing in ipairs(ready) do SetModelAsNoLongerNeeded(thing.model) end
    return rest
end

-- What another script has deleted, or the game had no room for: once more.
local function lost()
    local list = {}
    for i = #objects, 1, -1 do
        if not DoesEntityExist(objects[i].object) then list[#list + 1] = table.remove(objects, i).thing end
    end
    return list
end

-- The game parks cars of its own on many car parks. Where a meet stands they go, and no new ones come.
local function around(place)
    local x, y = spot(place, 0.0, 18.0)
    return x - 25.0, y - 25.0, place.z - 5.0, x + 25.0, y + 25.0, place.z + 10.0
end

-- Kind 2 = parked by the game. As soon as a player has sat in such a car it is another kind, so nobody loses his.
local function tow(place)
    local x1, y1, z1, x2, y2, z2 = around(place)
    for _, car in ipairs(GetGamePool('CVehicle')) do
        local at = GetEntityCoords(car)
        if GetEntityPopulationType(car) == 2 and at.x > x1 and at.x < x2 and at.y > y1 and at.y < y2 and at.z > z1 and at.z < z2 then
            if NetworkHasControlOfEntity(car) then
                SetEntityAsMissionEntity(car, true, true)
                DeleteEntity(car)
            else
                NetworkRequestControlOfEntity(car)      -- another player's game looks after it, perhaps it works the next time
            end
        end
    end
end

-- Without a place: everything is as before.
local function noParking(place)
    if quiet then
        local x1, y1, z1, x2, y2, z2 = around(quiet)
        SetAllVehicleGeneratorsActiveInArea(x1, y1, z1, x2, y2, z2, true, false)
    end
    quiet = place
    if place then
        local x1, y1, z1, x2, y2, z2 = around(place)
        SetAllVehicleGeneratorsActiveInArea(x1, y1, z1, x2, y2, z2, false, false)
        tow(place)
    end
end

local function follow(mine)
    local middleX, middleY = spot(mine, 0.0, 20.0)
    local todo, since                     -- what is still to be made. Nothing: the player is far away
    local tries = 0                       -- seconds beside the place without any ground
    Wait(0)                               -- what stood here before must be gone
    while meet == mine do
        local at = GetEntityCoords(PlayerPedId())
        local away = math.sqrt((at.x - middleX) ^ 2 + (at.y - middleY) ^ 2)
        if not todo and away < DISTANCE then
            tries = away < 60.0 and tries + 1 or 0
            todo, since = plan(mine, tries > 10), GetGameTimer()
            if todo then noParking(mine) end
        elseif todo and away > DISTANCE + 50.0 then
            clear()
            noParking(nil)
            todo, tries = nil, 0
        end
        if todo and #todo == 0 then todo = lost() end
        if todo and #todo > 0 then todo = put(todo, since) end
        local still = settle()
        Wait((still or todo and #todo > 0) and 100 or 1000)
    end
end

local function show(value)
    clear()
    noParking(nil)
    meet = value or nil
    if meet then
        local mine = meet
        CreateThread(function() follow(mine) end)
    end
end

AddStateBagChangeHandler(KEY, 'global', function(_, _, value) show(value) end)
show(GlobalState[KEY])

-- The game crashes when the pack goes while one of its objects still stands near the player.
-- So all of them go first, also those that other scripts have placed. Objects on a map cannot be taken away here.
AddEventHandler('onResourceStop', function(stopped)
    if stopped ~= GetCurrentResourceName() then return end
    noParking(nil)
    clear()
    local ours = {}
    for _, name in ipairs(Objects) do ours[joaat(name)] = true end
    for _, object in ipairs(GetGamePool('CObject')) do
        if ours[GetEntityModel(object)] then
            SetEntityAsMissionEntity(object, true, true)
            DeleteEntity(object)
        end
    end
end)

-- Is there room? ------------------------------------------------------------------------------------------

local LANE = { half = 3.0, from = -2.0, to = 25.0, step = 4.5 }   -- the way of the cars to the stage

local function where(right, ahead)
    local text = ('%d m ahead'):format(math.floor(ahead + 0.5))
    if math.abs(right) < 1.5 then return text end
    return ('%s and %d m to the %s'):format(text, math.floor(math.abs(right) + 0.5), right > 0 and 'right' or 'left')
end

-- Where a car stands, seen from the admin.
local function whereIs(entity, here)
    local at = GetEntityCoords(entity)
    local dx, dy = at.x - here.x, at.y - here.y
    local s, c = math.sin(math.rad(here.heading)), math.cos(math.rad(here.heading))
    return where(dx * c + dy * s, dy * c - dx * s)
end

-- What must be free: a box for every object, in the order of the layout, and then the way in between.
local function boxes(here)
    local list = {}
    local function add(name, right, ahead, turn, width, depth, height)
        local x, y = spot(here, right, ahead)
        list[#list + 1] = { name = name, where = where(right, ahead), x = x, y = y, z = ground(x, y, here.z), turn = here.heading + turn, width = width, depth = depth, height = height }
    end
    for _, line in ipairs(Layout) do
        local low, high = GetModelDimensions(joaat(line[1]))
        local turn = line[4] or 0
        local s, c = math.sin(math.rad(turn)), math.cos(math.rad(turn))
        local x, y = (low.x + high.x) / 2, (low.y + high.y) / 2           -- the middle of an object is not always its point zero
        add(line[1], line[2] + x * c - y * s, line[3] + x * s + y * c, turn, high.x - low.x, high.y - low.y, high.z)
    end
    for ahead = LANE.from + LANE.step / 2, LANE.to, LANE.step do
        add('the cars that come in', 0.0, ahead, 0, LANE.half * 2, LANE.step, 0.0)
    end
    return list
end

-- Asks the game whether something reaches into the box: from knee height, for kerbs and slopes,
-- up to its top, or 2 metres for the car or the player that stands on it.
local function ask(box)
    local top = math.max(box.height, 2.0)
    return StartShapeTestBox(box.x, box.y, box.z + 0.25 + top / 2, box.width, box.depth, top - 0.5, 0.0, 0.0, box.turn, 2, THINGS, PlayerPedId(), 7)
end

-- 'free', 'thing', or 'car' and the car. Nothing if the game never answers. It refuses while too many scripts ask at once, so ask again.
local function answer(box, test)
    for _ = 1, 100 do
        local state, hit, _, _, entity = GetShapeTestResult(test)
        while state == 1 do Wait(0) state, hit, _, _, entity = GetShapeTestResult(test) end
        if state == 2 then
            if hit ~= 1 and hit ~= true then return 'free' end
            if entity ~= 0 and GetEntityType(entity) == 2 then return 'car', entity end
            return 'thing'
        end
        Wait(0)
        test = ask(box)
    end
end

-- Returns what makes the place impossible, and whether another place or force is the way out. If nothing does: nil, nil and
-- the lines of the layout that have no room, because a lamp post or a tree stands there. Every car park has some.
local function check(here)
    local list, low, high, without = boxes(here), here.z, here.z, {}
    for _, box in ipairs(list) do
        if not box.z then return ('The ground is not flat, look %s.'):format(box.where), true end
        low, high = math.min(low, box.z), math.max(high, box.z)
    end
    if high - low > 0.8 then return ('The ground is not flat, %.1f m difference.'):format(high - low), true end

    local cars, seen = {}, {}
    for first = 1, #list, 15 do
        local last, tests = math.min(first + 14, #list), {}
        for i = first, last do tests[i] = ask(list[i]) end
        for i = first, last do
            local box = list[i]
            local found, car = answer(box, tests[i])
            if not found then return 'The game could not check the place, too much is going on. Try again.' end
            if found == 'car' and not seen[car] then
                seen[car] = true
                cars[#cars + 1] = whereIs(car, here)
            elseif found == 'thing' then
                -- no meet without the way in, the arch and the stage
                if i > #Layout or box.name == 'gi0_entrance_arch' or box.name:find('^gi0_podium') then
                    return ('Something stands in the way of %s, %s.'):format(box.name, box.where), true
                end
                without[#without + 1] = i
            end
        end
    end
    if #cars == 1 then                    -- nothing is left out because of a car, it can drive away
        return ('A car stands in the way, %s. Drive it away first.'):format(cars[1])
    elseif #cars > 1 then
        return ('Cars stand in the way: %s%s. Drive them away first.'):format(table.concat(cars, '; ', 1, math.min(3, #cars)), #cars > 3 and ' and more' or '')
    end
    if #without > #Layout / 4 then return ('There is no room for %d of the %d objects.'):format(#without, #Layout), true end
    return nil, nil, without
end

local looking                             -- since when, so that a second /carmeet does not start another look into the middle of the first one
RegisterNetEvent('gi0rgi0_carmeet:look', function(force, command)
    if looking and GetGameTimer() - looking < 10000 then return end
    looking = GetGameTimer()
    local ped = PlayerPedId()
    local at = GetEntityCoords(ped)
    local here = { x = at.x, y = at.y, z = ground(at.x, at.y, at.z) or at.z - 1.0, heading = GetEntityHeading(ped) }
    local problem, elsewhere, without
    if not force then
        if IsPedInAnyVehicle(ped, false) then
            problem = 'Get out of your car first and leave it outside.'
        else
            noParking(here)
            Wait(500)
            tow(here)                     -- what another player's game had to hand over first
            Wait(100)
            problem, elsewhere, without = check(here)
            if problem then noParking(nil) end
        end
    end
    if elsewhere then problem = ('%s Find another place, or use /%s force.'):format(problem, command) end
    looking = nil
    TriggerServerEvent('gi0rgi0_carmeet:place', here, problem, without)
end)
