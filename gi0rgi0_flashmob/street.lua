-- The street: is there room for a crowd, and who is there who could join? The game of whoever starts a flash mob looks for room behind him and asks the people who
-- walk, stand or sit around. They stop, look at him, come and dance. As soon as somebody stands at his place, every game shows him by itself (crew.lua), and the
-- one of the street goes: it could not be kept in step for everybody.

Street = {}

local FAR, HIGH = 45.0, 7.0                            -- metres: so far away, and so much higher or lower, somebody may be who is asked
local STEEP = .12                                      -- so much higher or lower the ground may be for every metre away from him, and .3 metres more
local BODY, KNEE, HEAD = .36, .75, 1.6                 -- metres: how wide somebody is, and from where to where nothing may be in his way
local THINGS = 1 + 2 + 16 + 256                        -- what can be in the way: map, cars, objects, plants
local BATCH, ENDS = 4, 32                              -- places in one go: the game answers only about ten such questions at a time (measured); after so many places without room it is no use to go on
local ENOUGH, LEAST = .7, 3                            -- with this part of the places his own direction is good enough; with fewer places than this there is no room
local PATIENCE, LOOKS = 22000, 1100                    -- milliseconds that somebody has for the way, and that he looks up before
local STEP, TAKES = 120, 3000                          -- milliseconds between two looks at them; and that another game has to hand somebody over
local CLOSE, STANDS = 1.6, 700                         -- metres and milliseconds: whoever stands still so near to his place does not get any nearer, a dancer is in his way
local ANSWER, FREES = 5000, 10000                      -- milliseconds that the server has for its answer when somebody stands at his place; and that a game has to let somebody go
local OFFICIAL = { [6] = true, [27] = true, [29] = true }              -- police, SWAT, army: they do not dance

-- Whom this game has asked stands in the flash mob itself, because it can hear of several: mob.coming = { [place] = { ped =, net =, state = , ... } }
local calm = {}                                        -- those of the street who must not be seen any more: { ped =, ends = }
local loose = {}                                       -- those who have to be let go as soon as this game moves them: { net =, ours =, ends = }

-- Room ----------------------------------------------------------------------------------------------------------------------------

-- What does the game say about this question? true = something is there, false = nothing, nil = no answer (yet). The second value: it will never answer.
local function answer(test)
    local state, hit = GetShapeTestResult(test)
    if state == 2 then return hit == 1 or hit == true end
    return nil, state == 0
end

-- Places behind him where somebody can stand and that he could see: { { number, metres higher than he }, ... }, at most so many. In every picture it asks about BATCH
-- places and hears what the game says about the ones before. his.gone = he has changed his mind.
local function room(place, ped, most, his)
    local out, tests, n, ends = {}, {}, 0, GetGameTimer() + 8000
    while GetGameTimer() < ends and not (his and his.gone) do
        local still = {}
        for _, test in ipairs(tests) do
            local never
            if test.hit == nil then test.hit, never = answer(test.body) end
            if test.wall and test.behind == nil and not never then test.behind, never = answer(test.wall) end
            if test.hit == false and test.behind == false then
                if #out < most then out[#out + 1] = { test.n, math.floor(test.up * 100 + .5) / 100 } end
            elseif not never and (test.hit == nil or test.behind == nil) then
                still[#still + 1] = test
            end
        end
        tests = still
        if #out >= most or n >= ENDS and #out + #tests < LEAST then break end          -- enough, or this direction is no good
        while #tests < BATCH and n < Plan.MOST do
            n = n + 1
            local x, y = Plan.place(place, n)
            local found, z = GetGroundZFor_3dCoord(x, y, place.z + 2.0, false)
            if found and math.abs(z - place.z) < .3 + STEEP * Plan.away(n) then
                tests[#tests + 1] = { n = n, up = z - place.z,
                    body = StartShapeTestCapsule(x, y, z + KNEE, x, y, z + HEAD, BODY, THINGS, ped, 7),
                    wall = StartShapeTestLosProbe(place.x, place.y, place.z + 1.3, x, y, z + 1.3, 1, ped, 7) }
            end
        end
        if #tests == 0 then break end
        Wait(0)
    end
    return out
end

Street.room = room

-- Everybody who could join, the nearest first. Nobody from a script, nobody in a car, no police, nobody who fights, flees or lies on the ground. Every person of the
-- street is moved by the game of one player: those of other players are asked as well, then that game hands them over.
local function people(place)
    local out = {}
    for _, ped in ipairs(GetGamePool('CPed')) do
        local at = GetEntityCoords(ped)
        local far = math.sqrt((at.x - place.x) ^ 2 + (at.y - place.y) ^ 2)
        if far < FAR and math.abs(at.z - 1.0 - place.z) < HIGH and not IsPedAPlayer(ped) and IsPedHuman(ped) and not IsPedDeadOrDying(ped, true) and not IsPedInAnyVehicle(ped, true)
            and not IsEntityAMissionEntity(ped) and NetworkGetEntityIsNetworked(ped) and not OFFICIAL[GetPedType(ped)]
            and not IsPedFleeing(ped) and not IsPedInCombat(ped, 0) and not IsPedRagdoll(ped) and GetInteriorFromEntity(ped) == GetInteriorFromEntity(PlayerPedId()) then
            out[#out + 1] = { ped = ped, far = far, net = NetworkGetNetworkIdFromEntity(ped) }
        end
    end
    table.sort(out, function(a, b) return a.far < b.far end)
    return out
end

-- Where he stands, and which way he looks when he dances: his own direction, or a better one if there is no room behind him.
-- Returns the place, the free places, and how many people of the street could come. Or nil and why not. his = what he waits for (menu.lua).
function Street.look(ped, his)
    local at = GetEntityCoords(ped)
    local found, z = GetGroundZFor_3dCoord(at.x, at.y, at.z + .5, false)
    local place = { x = at.x, y = at.y, z = found and math.abs(at.z - 1.0 - z) < .6 and z or at.z - 1.0, heading = GetEntityHeading(ped) }
    if Config.Dancers == 0 then return place, {}, 0 end
    local own, best, spots = place.heading, place.heading, nil
    for _, turn in ipairs({ 0.0, 180.0, 90.0, 270.0 }) do
        place.heading = (own + turn) % 360
        local now = room(place, ped, Config.Dancers, his)
        if not spots or #now > #spots then spots, best = now, place.heading end
        if #spots >= Config.Dancers * ENOUGH or his and his.gone then break end
    end
    place.heading = best
    if #spots < math.min(LEAST, Config.Dancers) then return nil, 'no_room' end
    return place, spots, math.min(#people(place), #spots)
end

-- One that a script has started: this player is nearest, so his game looks for room there.
RegisterNetEvent('gi0rgi0_flashmob:host', function(id)
    local mob = Flash.mobs[id]
    if not mob then return end
    CreateThread(function()
        local spots = room(mob, PlayerPedId(), mob.wanted)
        if Flash.mobs[id] == mob then TriggerServerEvent('gi0rgi0_flashmob:spots', id, spots, math.min(#people(mob), #spots)) end
    end)
end)

-- Come and dance ------------------------------------------------------------------------------------------------------------------

-- He is free again: nobody stays behind with something that we have told him. Only the game that moves him can do that. If it is not this one at the moment, it takes
-- him back for it.
local function free(ped)
    SetEntityAsMissionEntity(ped, true, true)          -- it may have been the script in another player's game that has held him
    ClearPedTasks(ped)
    SetBlockingOfNonTemporaryEvents(ped, false)
    SetEntityAsNoLongerNeeded(ped)
end
local function letGo(net, ours)
    loose[#loose + 1] = { net = net, ours = ours, ends = GetGameTimer() + FREES }
    if #loose > 1 then return end
    CreateThread(function()
        while #loose > 0 do
            local time = GetGameTimer()
            for i = #loose, 1, -1 do
                local one = loose[i]
                local ped = NetworkDoesNetworkIdExist(one.net) and NetworkGetEntityFromNetworkId(one.net) or 0
                local there = ped ~= 0 and DoesEntityExist(ped)
                if there and NetworkHasControlOfEntity(ped) then
                    if IsEntityAMissionEntity(ped) and not IsPedAPlayer(ped) then free(ped) end
                    there = false
                elseif there and one.ours then
                    NetworkRequestControlOfEntity(ped)
                end
                if time > one.ends or one.ours and not there then table.remove(loose, i) end
            end
            Wait(STEP)
        end
    end)
end
local function goes(one, last)                         -- last = the script stops: there is no later any more
    if not one.mine or not DoesEntityExist(one.ped) then return end
    if last or NetworkHasControlOfEntity(one.ped) then free(one.ped) else letGo(one.net, true) end
end
local function lost(mob, n, one)
    mob.coming[n] = nil
    goes(one)
    if Flash.mobs[mob.id] == mob then TriggerServerEvent('gi0rgi0_flashmob:lost', mob.id, n) end
end

-- The game of the player who had asked these people has gone, and they belong to those of others now.
RegisterNetEvent('gi0rgi0_flashmob:free', function(nets) for _, net in ipairs(nets) do letGo(net) end end)

-- One step of somebody: he looks up, he comes, he is there.
local function step(mob, n, one, time)
    local ped = one.ped
    if not DoesEntityExist(ped) or IsPedDeadOrDying(ped, true) or IsPedFleeing(ped) or one.mine and not NetworkHasControlOfEntity(ped) then return lost(mob, n, one) end
    if time < one.due then return end
    if one.state == 'asked' then
        if not NetworkHasControlOfEntity(ped) then     -- he belongs to the game of another player
            if time > one.due + TAKES then return lost(mob, n, one) end
            return NetworkRequestControlOfEntity(ped)
        end
        SetEntityAsMissionEntity(ped, true, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        one.mine = true
        ClearPedTasks(ped)                             -- whoever sits or leans somewhere gets up by himself
        TaskTurnPedToFaceEntity(ped, PlayerPedId(), LOOKS)
        one.state, one.due = 'looks', time + LOOKS
    elseif one.state == 'looks' then
        local x, y, heading = Plan.place(mob, n)
        one.x, one.y, one.ends, one.state = x, y, time + PATIENCE, 'comes'
        TaskFollowNavMeshToCoord(ped, x, y, mob.z + one.up, one.far > 16.0 and 2.0 or 1.0, -1, .25, 0, heading)
    elseif one.state == 'comes' then
        local at = GetEntityCoords(ped)
        local far = math.sqrt((at.x - one.x) ^ 2 + (at.y - one.y) ^ 2)
        one.still = far < CLOSE and GetEntitySpeed(ped) < .3 and (one.still or time) or nil
        if far < .5 or one.still and time - one.still > STANDS then
            one.state, one.due = 'there', time + ANSWER
            TriggerServerEvent('gi0rgi0_flashmob:came', mob.id, n, Crew.wears(ped))
            TaskAchieveHeading(ped, select(3, Plan.place(mob, n)), 600)
        elseif time > one.ends then
            lost(mob, n, one)
        end
    elseif one.state == 'there' then                   -- the server has not answered
        lost(mob, n, one)
    end
end

local running = false
local function run()
    if running then return end
    running = true
    CreateThread(function()
        local some = true
        while some do
            some = false
            for _, mob in pairs(Flash.mobs) do
                for n, one in pairs(mob.coming or {}) do
                    some = true
                    step(mob, n, one, GetGameTimer())
                end
            end
            Wait(STEP)
        end
        running = false
    end)
end

-- It has begun. If this is his own, or if the server has chosen his game for it, the people around are asked: everybody gets the place that is nearest to him.
function Street.began(mob)
    if mob.host ~= Flash.id() or mob.asked or not mob.street or mob.street == 0 then return end
    mob.asked, mob.coming = true, {}
    local list, out, taken = people(mob), {}, {}
    for i = 1, mob.street do
        local n, up = mob.spots[i][1], mob.spots[i][2]
        local x, y = Plan.place(mob, n)
        local best, found = math.huge, nil
        for _, one in ipairs(list) do
            if not taken[one] then
                local at = GetEntityCoords(one.ped)
                local far = (at.x - x) ^ 2 + (at.y - y) ^ 2
                if far < best then best, found = far, one end
            end
        end
        if found then
            taken[found] = true
            out[#out + 1] = { found.net, n }
            mob.coming[n] = { ped = found.ped, net = found.net, far = found.far, up = up, state = 'waits', due = 0 }
        else
            TriggerServerEvent('gi0rgi0_flashmob:lost', mob.id, n)              -- he has gone since then
        end
    end
    if #out > 0 then TriggerServerEvent('gi0rgi0_flashmob:ask', mob.id, out) end
end

-- The server has looked at them. One after the other, the nearest first, from the first beat on.
RegisterNetEvent('gi0rgi0_flashmob:may', function(id, list)
    local mob, may = Flash.mobs[id], {}
    if not mob or not mob.coming then return end
    for _, entry in ipairs(list) do may[entry[2]] = entry[1] end
    local wait = math.max(0, mob.zero - (Clock.now() or mob.zero - 2500))
    for n, one in pairs(mob.coming) do
        if one.state == 'waits' then
            if may[n] == one.net then
                one.state, one.due = 'asked', GetGameTimer() + math.floor(wait + one.far * 130)
            else
                mob.coming[n] = nil
                TriggerServerEvent('gi0rgi0_flashmob:lost', id, n)
            end
        end
    end
    run()
end)

-- He stands at his place, and this game has made its own body for him, in the same clothes. From this moment on the other one is not seen here any more, and a
-- moment later the server takes him away.
function Street.exchange(mob, n, net)
    if mob.coming then mob.coming[n] = nil end
    if not NetworkDoesNetworkIdExist(net) then return end
    local other = NetworkGetEntityFromNetworkId(net)
    if other == 0 or not DoesEntityExist(other) then return end
    calm[#calm + 1] = { ped = other, ends = GetGameTimer() + 6000 }
    if #calm > 1 then return end
    CreateThread(function()
        while #calm > 0 do
            local time = GetGameTimer()
            for i = #calm, 1, -1 do
                local one = calm[i]
                if not DoesEntityExist(one.ped) or time > one.ends then
                    table.remove(calm, i)
                else
                    SetEntityLocallyInvisible(one.ped)
                    SetEntityNoCollisionEntity(one.ped, PlayerPedId(), true)
                end
            end
            Wait(0)
        end
    end)
end

-- It is over, or the script stops: whoever is still on his way goes on with his day.
function Street.gone(mob, last)
    for _, one in pairs(mob.coming or {}) do goes(one, last) end
    mob.coming = nil
end
function Street.stop()
    for _, mob in pairs(Flash.mobs) do Street.gone(mob, true) end
    for _, one in ipairs(calm) do                      -- the server has forgotten that it wanted to take them away
        if DoesEntityExist(one.ped) and NetworkHasControlOfEntity(one.ped) and IsEntityAMissionEntity(one.ped) then free(one.ped) end
    end
    calm, loose = {}, {}
end
