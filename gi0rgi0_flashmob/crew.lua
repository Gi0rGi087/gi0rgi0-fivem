-- The people who dance. Every game builds them itself, from the same few numbers of the server, so for every player the same people do the same step at the same
-- moment. Those who are not from this street come around the corner and walk to their place, and at the end all of them clap and go on with their day.

Crew = {}

local BLEND = 4.0                                      -- how quickly one move goes over into the next: a quarter of a second
local EARLY = 140                                      -- milliseconds: so much before the bar the next move begins, so that it is there with the first beat
local CLOSE, FAR = 25, 350                             -- milliseconds beside the beat: up to CLOSE it is all right, up to FAR his speed puts it right, beyond that he jumps
local HANGS = 180                                      -- milliseconds: when the game has stood still for so long, all of them jump to the right place at once. Nobody sees that then
local TURNS, MATES = 24, 8                             -- every dancer is looked at once in so many pictures, and every other player who dances along
local AT_ONCE = 2                                      -- so many people are made in one picture
local MOST, COUNT = 200, 250                           -- so many people there may be in his game in all, then nobody of ours comes any more: at 256 the game ends ("Peds Pool Full"). They are counted so often, in milliseconds
local WALK = { least = 24.0, most = 40.0, patience = 26000, near = 90.0 }     -- metres from where they come, milliseconds for the way, metres from which on nobody has to come
local TURN = 500                                       -- milliseconds to turn round at his place
local NEAR, STANDS = 1.6, 700                          -- metres and milliseconds: whoever stands still so near to his place does not get any nearer, somebody dances where he wants to go through
local HOME = { least = 4000, most = 45000 }            -- milliseconds: so long at least and at most somebody of ours walks around at the end
local HIDDEN, FADE = 3, 400                            -- pictures that a new body is not seen, because in the first one it does not move yet; milliseconds in which somebody appears who cannot come from anywhere
local BLOCK = 25.0                                     -- metres around him in which cars stop when they dance on a road
local FRESH = 2500                                     -- milliseconds: so long the one of the street is still there whose place somebody takes. Later his number on the network belongs to somebody else
local SHOT = 60.0                                      -- metres: whoever is so near looks out for shots
local CLAPS = { [true] = { 'amb@world_human_cheering@female_a', 'base' }, [false] = { 'amb@world_human_cheering@male_a', 'base' } }         -- [woman]
local FACES = { 'mood_dancing_high_1', 'mood_happy_1', 'mood_dancing_medium_1' }

-- Who may come around the corner. Every flash mob takes ten of them, so the game does not have to load them all.
local WOMEN = { 'a_f_y_hipster_02', 'a_f_y_vinewood_04', 'a_f_m_downtown_01', 'a_f_y_fitness_02', 'a_f_y_soucent_01', 'a_f_m_ktown_02', 'a_f_y_eastsa_03', 'a_f_m_tourist_01', 'a_f_y_hipster_04', 'a_f_y_bevhills_01' }
local MEN = { 'a_m_y_hipster_02', 'a_m_m_business_01', 'a_m_y_breakdance_01', 'a_m_y_vinewood_03', 'a_m_y_skater_01', 'a_m_m_tourist_01', 'a_m_y_stlat_01', 'a_m_y_downtown_01', 'a_m_y_beachvesp_01', 'a_m_y_genstreet_01' }
local KINDS = 5                                        -- of each
local THINGS = { 0, 1, 2, 6, 7 }                       -- what somebody can carry on him: hat, glasses, ears, watch, bracelet

local leaving = {}                                     -- people of ours who go home: { ped =, model =, start = }
local held = {}                                        -- [file] = how many need it: models as numbers, movements as texts

-- Files --------------------------------------------------------------------------------------------------------------------------

local function hold(file) held[file] = (held[file] or 0) + 1 end
local function release(file)
    if not held[file] then return end
    held[file] = held[file] - 1
    if held[file] > 0 then return end
    held[file] = nil
    if type(file) == 'number' then SetModelAsNoLongerNeeded(file) else RemoveAnimDict(file) end
end

-- Is this movement or this model loaded? If not, the game is asked for it.
local function loaded(dict)
    if HasAnimDictLoaded(dict) then return true end
    RequestAnimDict(dict)
    return false
end
function Crew.model(mob, hash)
    if not mob.wants[hash] then                        -- it stays until this flash mob goes, also if that happens before the file is there
        mob.wants[hash] = true
        hold(hash)
    end
    if HasModelLoaded(hash) then return true end
    RequestModel(hash)
    return false
end

-- All movements that this song can bring, from the first moment on: at the change there is no time left.
local function dances(style)
    local out = { [CLAPS[true][1]] = true, [CLAPS[false][1]] = true }
    for _, move in ipairs(Styles[style].moves) do
        for _, name in ipairs(type(move) == 'table' and move or { move }) do out[Dances[name].dict] = true end
    end
    return out
end

-- In step ------------------------------------------------------------------------------------------------------------------------

-- How a man or a woman dances this move.
function Crew.dance(style, move, woman)
    local name = Styles[style].moves[move]
    if type(name) == 'table' then name = woman and name[2] or name[1] end
    return Dances[name]
end

-- Everything that somebody has to do to be in step: the right move, at the right place in it, at the right speed. body = { ped =, woman = }: the same for the people
-- of the street and for a player. look = he is looked at now, jump = without going softly over. Returns whether he has begun something new.
function Crew.step(mob, body, now, look, jump)
    local track, ped = mob.track, body.ped
    local beats, soon = Plan.beats(mob, now), Plan.beats(mob, now + EARLY)
    local dance = Crew.dance(track.style, Plan.move(mob, math.max(0, math.floor(soon / track.beats))), body.woman)
    local round, still = Plan.round(dance, soon), Plan.still(track, beats, soon)
    if body.dance ~= dance or body.round ~= round or body.still and not still then
        if not loaded(dance.dict) then return false end
        body.dance, body.round, body.speed, body.right, body.fresh, body.still = dance, round, Plan.speed(dance, track, soon), nil, 2, nil
        beats = still or beats                         -- whoever comes now takes the pose in which the others stand
        TaskPlayAnim(ped, dance.dict, dance.clip, BLEND, -BLEND, -1, 1, Plan.phase(dance, beats + GetFrameTime() * 500 / Plan.beat(track), round), false, false, false)
        return true
    end
    if still then                                      -- before a drop: nobody moves
        body.still, body.right, body.fresh = true, nil, nil
        SetEntityAnimSpeed(ped, dance.dict, dance.clip, 0.0)
        return false
    end
    if body.fresh then                                 -- the game takes the speed only when the move has really begun, that is one picture later (measured)
        body.fresh = body.fresh > 1 and body.fresh - 1 or nil
        SetEntityAnimSpeed(ped, dance.dict, dance.clip, body.speed)
    elseif look or jump then
        local is, should = GetEntityAnimCurrentTime(ped, dance.dict, dance.clip), Plan.phase(dance, beats, round)
        if is < 0 or not IsEntityPlayingAnim(ped, dance.dict, dance.clip, 3) then body.dance = nil return false end       -- something has ended it: with the next picture anew
        local ms = ((is - should + .5) % 1.0 - .5) * dance.long / body.speed * 1000                                    -- a plus: he is too early
        body.off = ms
        if math.abs(ms) > (jump and CLOSE or FAR) then
            SetEntityAnimCurrentTime(ped, dance.dict, dance.clip, should)
            if body.right then SetEntityAnimSpeed(ped, dance.dict, dance.clip, body.speed) body.right = nil end
        elseif math.abs(ms) > CLOSE or body.right then
            body.right = math.abs(ms) > CLOSE / 3 or nil
            SetEntityAnimSpeed(ped, dance.dict, dance.clip, body.speed * (body.right and 1.0 - math.max(-.12, math.min(.12, ms / 500)) or 1.0))
        end
    end
    return false
end

-- Another player who dances along. His own game makes him dance, and here he is seen as the network shows him: a little late, and as fast as the dance was once
-- recorded. So this game puts him right as well.
function Crew.mate(mob, ped, now)
    local track = mob.track
    local beats = Plan.beats(mob, now)
    local dance = Crew.dance(track.style, Plan.move(mob, math.max(0, math.floor(beats / track.beats))), not IsPedMale(ped))
    if not IsEntityPlayingAnim(ped, dance.dict, dance.clip, 3) then return end                                      -- it has not arrived here yet
    if Plan.still(track, beats, beats) then return SetEntityAnimSpeed(ped, dance.dict, dance.clip, 0.0) end
    local is, should, speed = GetEntityAnimCurrentTime(ped, dance.dict, dance.clip), Plan.phase(dance, beats), Plan.speed(dance, track, beats)
    local ms = ((is - should + .5) % 1.0 - .5) * dance.long / speed * 1000
    if math.abs(ms) > HANGS then
        SetEntityAnimCurrentTime(ped, dance.dict, dance.clip, should)
        ms = 0
    end
    SetEntityAnimSpeed(ped, dance.dict, dance.clip, speed * (1.0 - math.max(-.12, math.min(.12, ms / 500))))
end

-- People -------------------------------------------------------------------------------------------------------------------------

-- A number that looks like chance and is the same in every game.
local function chance(mob, n, what, most)
    local h = (mob.seed * 7919 + n * 104729 + what * 1299709) % 2147483647
    return h * 48271 % 2147483647 // 7 % most
end

-- Who is it? Returns his model, and whether it is a woman.
function Crew.look(mob, n)
    local woman = chance(mob, n, 1, 100) < 50
    local list = woman and WOMEN or MEN
    return joaat(list[(chance(mob, 0, 2, #list) + chance(mob, n, 3, KINDS)) % #list + 1]), woman
end

local function dress(mob, n, ped)
    SetPedDefaultComponentVariation(ped)
    for part = 0, 11 do
        local kinds = GetNumberOfPedDrawableVariations(ped, part)
        if kinds > 0 then
            local kind = chance(mob, n, 10 + part, kinds)
            local colour = chance(mob, n, 30 + part, math.max(1, GetNumberOfPedTextureVariations(ped, part, kind)))
            if IsPedComponentVariationValid(ped, part, kind, colour) then SetPedComponentVariation(ped, part, kind, colour, 0) end
        end
    end
end

-- What somebody of the street wears, as a list of small numbers, and the other way round: twelve parts, five things that he carries on him.
function Crew.wears(ped)
    local out = {}
    for part = 0, 11 do out[#out + 1], out[#out + 2] = GetPedDrawableVariation(ped, part), GetPedTextureVariation(ped, part) end
    for _, part in ipairs(THINGS) do
        local thing = GetPedPropIndex(ped, part)
        out[#out + 1], out[#out + 2] = thing, thing >= 0 and GetPedPropTextureIndex(ped, part) or 0
    end
    return out
end
local function wear(ped, list)
    for part = 0, 11 do
        local kind, colour = list[part * 2 + 1], list[part * 2 + 2]
        if IsPedComponentVariationValid(ped, part, kind, colour) then SetPedComponentVariation(ped, part, kind, colour, 0) end
    end
    ClearAllPedProps(ped)
    for i, part in ipairs(THINGS) do
        local thing, colour = list[23 + i * 2], list[24 + i * 2]
        if thing >= 0 and thing < GetNumberOfPedPropDrawableVariations(ped, part) and colour >= 0 and colour < GetNumberOfPedPropTextureVariations(ped, part, thing) then
            SetPedPropIndex(ped, part, thing, colour, true)
        end
    end
end

-- Somebody whom only this game has. Nothing frightens him, and he never falls.
local function make(hash, x, y, z, heading)
    local ped = CreatePed(4, hash, x, y, z, heading, false, false)
    if ped == 0 then return nil end
    SetEntityHeading(ped, heading)
    SetBlockingOfNonTemporaryEvents(ped, true) SetEntityInvincible(ped, true) SetPedCanRagdoll(ped, false) SetPedCanBeTargetted(ped, false)
    return ped
end

function Crew.ground(x, y, z)
    local found, height = GetGroundZFor_3dCoord(x, y, z + 1.6, false)
    return found and math.abs(height - z) < 3.0 and height or z
end

-- A place around the corner from where he comes: on a pavement, and best of all where this player does not look.
local function corner(mob, n)
    local last
    for try = 0, 7 do
        local turn, far = math.rad(chance(mob, n, 50 + try, 360) + 0.0), WALK.least + chance(mob, n, 60 + try, 100) / 100 * (WALK.most - WALK.least)
        local found, at = GetSafeCoordForPed(mob.x + math.cos(turn) * far, mob.y + math.sin(turn) * far, mob.z, true, 16)
        if found and math.abs(at.z - mob.z) < 6.0 and (at.x - mob.x) ^ 2 + (at.y - mob.y) ^ 2 > 100.0 then
            last = at
            if not IsSphereVisible(at.x, at.y, at.z + 1.0, 1.2) then return at end
        end
    end
    return last
end

-- He stands at his place and dances from now on.
local function stands(mob, body, now)
    if not body.held then
        local x, y, heading = Plan.place(mob, body.n)
        body.held = true
        SetEntityCoordsNoOffset(body.ped, x, y, body.z + 1.0, true, true, false)
        SetEntityHeading(body.ped, heading)
        FreezeEntityPosition(body.ped, true)
    end
    body.state = 'dances'
    Crew.step(mob, body, now)
end

-- A new body that is simply there. In the place of somebody from the street it takes over at once, otherwise it appears softly.
local function appears(mob, body)
    if body.hidden > 0 then
        body.hidden = body.hidden - 1
        if body.hidden > 0 then return end
        SetEntityVisible(body.ped, true, false)
        body.since = GetGameTimer()
        if body.net then Street.exchange(mob, body.n, body.net) body.hidden = nil return end
    end
    local part = (GetGameTimer() - body.since) / FADE
    if part >= 1.0 or mob.away > WALK.near then
        ResetEntityAlpha(body.ped)
        body.hidden = nil
    else
        SetEntityAlpha(body.ped, math.floor(part * 255), false)
    end
end

-- Makes the body for a place. Returns false if the game still has to load something.
local function build(mob, n, now)
    local one, x, y, heading = mob.crew[n], Plan.place(mob, n)
    local street = one.model ~= nil and not (mob.more and mob.more.crowd)          -- a crowd in costume looks like its costume
    local hash, woman = one.model, nil
    if not street then hash, woman = Crew.look(mob, n) end
    if not IsModelInCdimage(hash) then return true end
    if not Crew.model(mob, hash) then return false end
    local z = mob.z
    for _, spot in ipairs(mob.spots) do if spot[1] == n then z = z + spot[2] break end end
    local body = { n = n, z = Crew.ground(x, y, z), model = hash }
    local late = now - one.since > WALK.patience * .5 or mob.away > WALK.near
    local from = not one.model and not late and corner(mob, n)
    body.ped = from and make(hash, from.x, from.y, from.z, heading) or not from and make(hash, x, y, body.z, heading)
    if not body.ped then return false end
    hold(hash)
    if street then wear(body.ped, one.wears) body.woman = not IsPedMale(body.ped) else dress(mob, n, body.ped) body.woman = woman end
    SetFacialIdleAnimOverride(body.ped, FACES[chance(mob, n, 4, #FACES) + 1], 0)
    mob.bodies[n] = body
    if from then
        body.state, body.ends = 'walks', GetGameTimer() + WALK.patience
        TaskFollowNavMeshToCoord(body.ped, x, y, body.z, 1.5 + chance(mob, n, 5, 100) / 200, -1, .25, 0, heading)
    else
        body.hidden, body.net = HIDDEN, now - one.since < FRESH and one.net or nil
        SetEntityVisible(body.ped, false, false)
        stands(mob, body, now)
    end
    return true
end

local function away(mob, body)
    if DoesEntityExist(body.ped) then DeleteEntity(body.ped) end
    release(body.model)
end

-- Somebody new has got a place, or this player has just come near.
function Crew.comes(mob, n)
    if mob.bodies[n] then away(mob, mob.bodies[n]) mob.bodies[n] = nil end
    mob.todo[n] = true
end

local function walks(mob, body, now)
    local x, y, heading = Plan.place(mob, body.n)
    local at, time = GetEntityCoords(body.ped), GetGameTimer()
    local far = math.sqrt((at.x - x) ^ 2 + (at.y - y) ^ 2)
    body.still = far < NEAR and GetEntitySpeed(body.ped) < .3 and (body.still or time) or nil
    if body.turned then
        if time - body.turned > TURN then stands(mob, body, now) end
    elseif far < .4 or body.still and time - body.still > STANDS then
        body.turned = time
        TaskAchieveHeading(body.ped, heading, TURN)
    elseif time > body.ends and (not IsEntityOnScreen(body.ped) or time > body.ends + 15000) then        -- something is in his way: he is simply there
        stands(mob, body, now)
    end
end

-- The end ------------------------------------------------------------------------------------------------------------------------

local function claps(body)
    local clap = CLAPS[body.woman and true or false]
    if not loaded(clap[1]) then return end
    body.state = 'claps'
    TaskPlayAnim(body.ped, clap[1], clap[2], 3.0, -3.0, -1, 1, math.random(), false, false, false)
end

local function goes(body, from)
    local ped = body.ped
    ClearPedTasks(ped)
    FreezeEntityPosition(ped, false)
    ClearFacialIdleAnimOverride(ped)
    if from then TaskSmartFleeCoord(ped, from.x, from.y, from.z, 150.0, -1, false, false) else TaskWanderStandard(ped, 10.0, 10) end
    leaving[#leaving + 1] = { ped = ped, model = body.model, start = GetGameTimer() }
end

-- Whoever is on his way home is taken away as soon as this player does not see him.
local function home()
    local time = GetGameTimer()
    for i = #leaving, 1, -1 do
        local one = leaving[i]
        local long = time - one.start
        if not DoesEntityExist(one.ped) or long > HOME.most or long > HOME.least and not IsEntityOnScreen(one.ped) then
            away(nil, one)
            table.remove(leaving, i)
        end
    end
end

-- Every picture ------------------------------------------------------------------------------------------------------------------

-- Is there room for one more? Players, drivers and the people of other scripts count as well.
local counted, many = -COUNT, 0
local function room()
    if GetGameTimer() - counted >= COUNT then counted, many = GetGameTimer(), #GetGamePool('CPed') end
    return many < MOST
end

local function frame(mob, now, hangs)
    Speaker.frame(mob, now)
    if not mob.stopped and now >= Plan.at(mob, mob.last) then
        mob.stopped = GetGameTimer()
        if not mob.stops then Sound.ends(mob) end
    end
    -- Somebody fires a shot beside them: nobody dances on. Every game looks out for it, because the leader may have gone for a walk, and one of a script has none.
    if not mob.shot and not mob.over and not mob.stopped and mob.away < SHOT and IsAnyPedShootingInArea(mob.x - 25.0, mob.y - 25.0, mob.z - 5.0, mob.x + 25.0, mob.y + 25.0, mob.z + 12.0, false, true) then
        mob.shot = true
        TriggerServerEvent('gi0rgi0_flashmob:stop', mob.id, true)
    end
    local made = 0
    for n in pairs(mob.todo) do
        if made >= AT_ONCE then break end
        if mob.stopped or not mob.crew[n] then
            mob.todo[n] = nil
        elseif mob.crew[n].since <= now then
            if not room() then break end               -- he comes as soon as somebody else has gone
            if build(mob, n, now) then mob.todo[n], many = nil, many + 1 end
            made = made + 1
        end
    end
    mob.turn = (mob.turn or 0) + 1
    if not mob.stopped and mob.turn % MATES == 0 and now >= mob.zero then
        for player in pairs(mob.people) do
            local other = player ~= Flash.id() and GetPlayerFromServerId(player) or -1
            if other ~= -1 then Crew.mate(mob, GetPlayerPed(other), now) end
        end
    end
    for n, body in pairs(mob.bodies) do
        if body.hidden then appears(mob, body) end
        if body.state == 'dances' then
            if not mob.stopped then
                Crew.step(mob, body, now, (n + mob.turn) % TURNS == 0, hangs)
            elseif mob.over ~= 'shot' and mob.last > 0 and GetGameTimer() - mob.stopped > n * 37 % 700 then
                claps(body)
            end
        elseif body.state == 'walks' and (n + mob.turn) % 8 == 0 then
            if mob.stopped then                        -- he is still on his way, and there is nothing to see any more
                goes(body, mob.over == 'shot' and mob or nil)
                mob.bodies[n] = nil
            else
                walks(mob, body, now)
            end
        end
    end
end

local running = false
local function run()
    if running then return end
    running = true
    CreateThread(function()
        local before
        while true do
            local now, some = Clock.now(), #leaving > 0
            some = Speaker.fade() or some
            for _, mob in pairs(Flash.mobs) do
                if mob.shown then
                    some = true
                    if now then frame(mob, now, before and now - before > HANGS) end
                end
            end
            if not some then break end
            before = now
            home()
            Wait(0)
        end
        running = false
    end)
end

-- What client.lua asks for -------------------------------------------------------------------------------------------------------

-- Does one of them dance on a road? Then the cars of the game stop before them.
local function onRoad(mob)
    if IsPointOnRoad(mob.x, mob.y, mob.z, 0) then return true end
    for _, spot in ipairs(mob.spots or {}) do
        local x, y = Plan.place(mob, spot[1])
        if IsPointOnRoad(x, y, mob.z + spot[2], 0) then return true end
    end
    return false
end

function Crew.show(mob)
    mob.shown, mob.bodies, mob.todo, mob.wants, mob.files = true, {}, {}, {}, dances(mob.track.style)
    for dict in pairs(mob.files) do hold(dict) loaded(dict) end
    for n in pairs(mob.crew) do mob.todo[n] = true end
    if onRoad(mob) then mob.zone = AddRoadNodeSpeedZone(mob.x, mob.y, mob.z, BLOCK, 0.0, false) end
    run()
end

-- The server has said something new about the whole of it.
function Crew.again(mob) for n in pairs(mob.crew) do if not mob.bodies[n] then mob.todo[n] = true end end end

-- Everything of it goes at once: he is far away, or the script stops.
function Crew.hide(mob)
    if not mob.shown then return end
    mob.shown = false
    for _, body in pairs(mob.bodies) do away(mob, body) end
    Speaker.hide(mob)
    if mob.zone then RemoveRoadNodeSpeedZone(mob.zone) end
    for dict in pairs(mob.files) do release(dict) end
    for hash in pairs(mob.wants) do release(hash) end
    mob.bodies, mob.todo, mob.wants, mob.zone = nil, nil, nil, nil
end

-- It is over: they go on with their day. After a shot they run.
function Crew.leave(mob)
    if not mob.shown then return end
    for n, body in pairs(mob.bodies) do
        if DoesEntityExist(body.ped) then goes(body, mob.over == 'shot' and mob or nil) else release(body.model) end
        mob.bodies[n] = nil
    end
    Speaker.leave(mob)
    Crew.hide(mob)
    run()
end

function Crew.stop()
    Speaker.stop()
    for _, one in ipairs(leaving) do away(nil, one) end
    leaving = {}
end
