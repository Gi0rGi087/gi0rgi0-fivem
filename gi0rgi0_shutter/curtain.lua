-- The curtain: how it comes down and goes up, what one hears of it, and what stops people and cars.
-- Steel and paint are two objects with the same bones, one for every slat. A movement of our own lets the slats vanish in the box one after the other,
-- and the script says in every frame how far it is. moves.lua counts that, with the same numbers for everybody.

Curtain = {}

local DICT, CLIP, LONG = 'gi0_shutter_move', 'drop', 5.0                     -- after t seconds of it the lower edge hangs t metres below the box
local OPEN = .10                                       -- metres: also of an open one the lower rail looks out of the box
local FLAT = .01                                       -- a new curtain is pressed flat until it knows its movement: so it is hidden in the edge of the box
local EVEN = 200                                       -- milliseconds: the server was a moment ahead of this game or behind it, and that is evened out

local all = Roll.all

-- What it looks like ----------------------------------------------------------------------------------------------------------------

local function start(layer)
    PlayEntityAnim(layer.object, CLIP, DICT, 1000.0, false, true, false, 0.0, 0)
    layer.still, layer.ready, layer.asked = false, false, GetGameTimer()
end

local function hang(sh, layer)
    Roll.hang(layer.object, sh, layer.part[2], layer.part[3], layer.part[4], layer.ready and 1.0 or FLAT)
end

local function set(layer, drop) SetEntityAnimCurrentTime(layer.object, DICT, CLIP, math.min(.999, math.max(OPEN, drop) / LONG)) end

-- Where the lower edge hangs right now, and whether it has arrived.
local function now(sh)
    if sh.preview then return sh.high, true end        -- while staff choose a picture they see all of it (panel.lua)
    if sh.path then
        local ms = GetGameTimer() - sh.since
        local drop, there = Moves.at(sh.path, ms)
        if ms < EVEN then drop = math.max(0.0, math.min(sh.high, drop + sh.jump * (1 - math.max(0, ms) / EVEN))) end
        return drop, there
    end
    return sh.half or sh.shut and sh.high or 0.0, true
end

-- A new curtain plays its movement only after a moment. Then it is stopped at the right place, and with the frame after that it hangs down.
local function wake(sh, layer, drop)
    if not layer.still then
        if IsEntityPlayingAnim(layer.object, DICT, CLIP, 3) then
            SetEntityAnimSpeed(layer.object, DICT, CLIP, 0.0)
            set(layer, drop)
            layer.still = true
        elseif GetGameTimer() - layer.asked > 1000 then
            start(layer)
        end
    else
        set(layer, drop)
        layer.ready = true
        hang(sh, layer)
    end
end

local function show(sh, drop)
    sh.drop = drop
    for _, layer in pairs(sh.layers) do
        if layer.ready then set(layer, drop) end
    end
end

-- What stops people and cars ----------------------------------------------------------------------------------------------------------

local WIDE, HIGH = { 1.2, 2.2, 4.1 }, { 1.8, 3.0 }     -- metres: the invisible walls that there are (assets/shutter/build.py). Two beside and two above each other fit every opening
local CLOSED, FREE = 1.3, 1.95                         -- metres between ground and rail: below the first nobody fits through any more, above the second everybody does

-- The one that fits this opening
function Curtain.wall(sh)
    local n, k = 1, 1
    while WIDE[n] * 2 < sh.wide do n = n + 1 end
    while HIGH[k] * 2 < sh.high do k = k + 1 end
    return ('gi0_shutter_wall_%d_%d'):format(n, k), n, k
end

-- All of them or none. If one is missing, because the game had no room for it or another script has deleted it, the next look around makes them again: what
-- looks shut has to be shut.
local function wall(sh, on)
    local whole = sh.walls ~= nil
    for _, object in ipairs(sh.walls or {}) do whole = whole and DoesEntityExist(object) end
    if on and whole then return end
    for _, object in ipairs(sh.walls or {}) do Roll.delete(object) end
    sh.walls = nil
    if not on or sh.ghost then return end
    local name, n, k = Curtain.wall(sh)
    if not Roll.loaded(name, true) then return end
    sh.walls = {}
    local out, up = (sh.wide - WIDE[n]) / 2, sh.high - HIGH[k]
    for _, right in ipairs(out > .01 and { -out, out } or { 0.0 }) do
        for _, above in ipairs(up > .01 and { 0.0, up } or { 0.0 }) do
            local x, y, z = Moves.place(sh, right, 0.0, above)
            local object = Roll.make(name, { x = x, y = y, z = z, turn = sh.turn })
            if not object then return wall(sh, false) end
            SetEntityVisible(object, false, false)
            SetEntityCollision(object, true, true)
            sh.walls[#sh.walls + 1] = object
        end
    end
end

-- Does he count, or this car, when it is under a shutter? Every game knows best about what it moves itself: his own body, the car that he drives, people and cars
-- around him. What another game moves is shown here a moment late, so it counts only while it stands still, and another player never: his own game speaks for him.
-- What a script has made for this game alone does not count, the server could not look whether it is there.
local function counts(entity, player)
    if not NetworkGetEntityIsNetworked(entity) then return false end
    return NetworkHasControlOfEntity(entity) or not player and GetEntitySpeed(entity) < .2
end

local HEAD, BODY = 31086, { 31086, 11816, 14201, 52301 }                      -- his head; and with it his pelvis and his feet, as the game numbers them

-- How high he reaches at the place where the curtain comes down, or nothing: he is not there. Who stands is at one place. Who lies there, dead or in last
-- stand, may be under it with his legs alone. For the game somebody in last stand is alive and stands, but his head is on the ground.
local function reach(sh, ped, at)
    local right, behind, up = Moves.seen(sh, at.x, at.y, at.z)
    if math.abs(behind) > 1.3 or math.abs(right) > sh.wide / 2 + 1.3 or math.abs(up - 1.0) > 1.5 then return nil end
    local head = GetPedBoneCoords(ped, HEAD, 0.0, 0.0, 0.0)
    if head.z - sh.z > .7 then return math.abs(behind) < .28 and math.abs(right) < sh.wide / 2 + .1 and up + .85 or nil end
    local first, last, beside, top = math.huge, -math.huge, math.huge, -math.huge
    for _, bone in ipairs(BODY) do
        local b = GetPedBoneCoords(ped, bone, 0.0, 0.0, 0.0)
        right, behind, up = Moves.seen(sh, b.x, b.y, b.z)
        first, last, beside, top = math.min(first, behind), math.max(last, behind), math.min(beside, math.abs(right)), math.max(top, up)
    end
    return first < .2 and last > -.2 and beside < sh.wide / 2 + .1 and top + .2 or nil
end

-- Is somebody under the rail when it is so low? He stands, he lies there, or it is a car. Returns him or the car, or nothing.
local function under(sh, rail, soon)
    for _, ped in ipairs(GetGamePool('CPed')) do
        local top = reach(sh, ped, GetEntityCoords(ped))
        -- lower than that already? Then he has run against it. Whoever pulls it down stands before it
        if top and soon < top and rail > top - .6 and counts(ped, IsPedAPlayer(ped)) and not IsPedInAnyVehicle(ped, false) and not Near.pulls(ped, sh) then return ped end
    end
    for _, car in ipairs(GetGamePool('CVehicle')) do
        local ahead, side, above, at = GetEntityMatrix(car)
        local right, behind, up = Moves.seen(sh, at.x, at.y, at.z)
        if math.abs(behind) < 12 and math.abs(right) < sh.wide / 2 + 8 and math.abs(up) < 6 and counts(car) then
            local low, high = GetModelDimensions(GetEntityModel(car))
            local x, y, z = (low.x + high.x) / 2, (low.y + high.y) / 2, (low.z + high.z) / 2
            right, behind, up = Moves.seen(sh, at.x + side.x * x + ahead.x * y + above.x * z, at.y + side.y * x + ahead.y * y + above.y * z, at.z + side.z * x + ahead.z * y + above.z * z)
            local c, s = math.cos(math.rad(sh.turn)), math.sin(math.rad(sh.turn))
            -- how far the car reaches from its middle: to the right, to behind and up, as seen from the shutter
            local function far(dx, dy, dz)
                return (math.abs(side.x * dx + side.y * dy + side.z * dz) * (high.x - low.x) + math.abs(ahead.x * dx + ahead.y * dy + ahead.z * dz) * (high.y - low.y)
                    + math.abs(above.x * dx + above.y * dy + above.z * dz) * (high.z - low.z)) / 2
            end
            if math.abs(behind) < far(-s, c, 0) and math.abs(right) < sh.wide / 2 + far(c, s, 0) and soon < up + far(0, 0, 1) and up - far(0, 0, 1) < sh.high then return car end
        end
    end
end

-- What one hears --------------------------------------------------------------------------------------------------------------------

-- By itself it moves with the electric motor of the game's garage doors: set and name. The first two go on until we stop them.
local MOTOR = {
    down = { 'DOOR_GARAGE', 'CLOSING' },
    up = { 'DOOR_GARAGE', 'OPENING' },
    bang = { 'DOOR_GARAGE', 'CLOSED' },
}

-- By hand there is no motor, and the game has nothing that sounds like it. So the rail plays short sounds of our own (sound.lua) while it moves: as long as it is slow, every slat
-- knocks for itself; when it is fast, nobody can tell them apart, and one piece of rattling follows the other. When the rail stops, it is quiet.
local HEARD = 40.0                                     -- metres: so far away one hears our own sounds
local HOW = { near = 5.5, open = true }                -- full loudness up to 5.5 metres; it hangs in the opening, so no wall is in between, whether he stands inside or outside
local SLAT, FAST, AGAIN = .077, 1.6, 140               -- metres from one slat to the next; metres a second; milliseconds from one piece of rattling to the next

local fetched = false                                  -- has the page been asked for our sounds?

-- Part of every look around: how many metres is it to the nearest shutter? The page fetches our sounds when he comes near one for the first time, and keeps them.
function Curtain.hear(metres)
    if fetched or metres >= 50 then return end
    fetched = true
    Sound.prepare('slat1', 'slat2', 'slat3', 'run1', 'run2', 'run3', 'bang', 'clack')
end

-- A sound of the game, or one of our own. up = metres above the ground
local function play(sh, id, set, name, up)
    local x, y, z = Moves.place(sh, 0.0, 0.0, up)
    PlaySoundFromCoord(id, name, x, y, z, set, false, 25, false)
end
local function own(sh, name, up)
    local x, y, z = Moves.place(sh, 0.0, 0.0, up)
    Sound.play(name, vector3(x, y, z), HEARD, false, HOW)
end

local function quiet(sh)
    if not sh.noise then return end
    StopSound(sh.noise)
    ReleaseSoundId(sh.noise)
    sh.noise = nil
end

-- The motor runs as long as it moves. The game has a number for every sound that somebody has to stop. If there is none left, it moves without.
local function motor(sh, name)
    quiet(sh)
    local id = GetSoundId()
    if id == -1 then return end
    sh.noise = id
    play(sh, id, MOTOR[name][1], MOTOR[name][2], sh.high)
end

-- One of the three parts with this name, and never the same twice in a row: one would hear that at once.
local played = { slat = 1, run = 1 }
local function part(name)
    played[name] = (played[name] + math.random(2) - 1) % 3 + 1
    return name .. played[name]
end

-- The rail has moved with his hands: does a slat knock?
local function knock(sh, drop, ms)
    local slat, last = drop // SLAT, sh.knocked
    if last and slat == last.slat then return end
    sh.knocked = { slat = slat, drop = drop, ms = ms, ran = last and last.ran or -AGAIN }
    if not last then return end                        -- there it hangs before it begins
    if math.abs(drop - last.drop) * 1000 / math.max(1, ms - last.ms) < FAST then
        own(sh, part('slat'), sh.high)
    elseif ms - last.ran >= AGAIN then
        sh.knocked.ran = ms
        own(sh, part('run'), sh.high)
    end
end

-- Movement --------------------------------------------------------------------------------------------------------------------------

local AHEAD, HELD = 150, 1000                          -- milliseconds: so far ahead we look for somebody under it; so long it waits for what the server says then

-- It has arrived.
local function finish(sh)
    sh.path, sh.held = nil, nil
    quiet(sh)
    if not sh.parts then return end
    show(sh, now(sh))
    wall(sh, sh.shut)
end

-- One frame of a shutter that moves
local function step(sh)
    local ms = GetGameTimer() - sh.since
    if sh.held then
        if GetGameTimer() - sh.held < HELD then return end
        sh.held = nil                                  -- the server did not think so
    end
    local drop, there = now(sh)
    local rail = sh.high - drop
    if sh.shut and not there and ms >= (sh.looked or 0) + 40 then
        sh.looked = ms
        local what = under(sh, rail, sh.high - Moves.at(sh.path, ms + AHEAD))
        if what then
            sh.held = GetGameTimer()                   -- it stops above him at once, and with the answer of the server it goes up again
            quiet(sh)
            return TriggerServerEvent('gi0rgi0_shutter:blocked', sh.id, NetworkGetNetworkIdFromEntity(what))          -- the server looks itself whether he is there
        end
    end
    if not sh.heard then
        if sh.own then knock(sh, drop, ms) end
        if sh.shut and ms >= sh.bang then
            sh.heard = true
            if sh.own then own(sh, 'bang', .1) else play(sh, -1, MOTOR.bang[1], MOTOR.bang[2], 1.2) end
        elseif not sh.shut and drop <= OPEN then       -- the rail meets the box
            sh.heard = true
            if sh.own then own(sh, 'clack', sh.high) end
        end
    end
    if there then return finish(sh) end
    show(sh, drop)
    if sh.shut and rail < CLOSED then wall(sh, true) elseif not sh.shut and rail > math.min(FREE, sh.high - .15) then wall(sh, false) end
end

-- Runs in every frame, but only while a shutter near him moves or a new one does not hang yet.
local running = false
local function run()
    if running then return end
    running = true
    CreateThread(function()
        while running do
            local busy = false
            for _, sh in pairs(all) do
                if sh.parts then
                    for _, layer in pairs(sh.layers) do
                        if not layer.ready then
                            busy = true
                            wake(sh, layer, (now(sh)))
                        end
                    end
                    if sh.path then
                        busy = true
                        step(sh)
                    end
                end
            end
            running = busy
            Wait(0)
        end
    end)
end

-- The server says that it begins to move. by = the player who pulls or pushes it, 0 = it moves by itself. ms = so long ago.
function Curtain.begin(sh, shut, from, by, ms)
    if not (sh.path and sh.parts) then sh.own = by ~= 0 end        -- if it turns round on the way, it sounds on as it did
    sh.knocked = nil
    sh.jump = sh.parts and sh.path and sh.drop and sh.drop - from or 0.0
    sh.shut, sh.since, sh.held, sh.looked, sh.heard = shut, GetGameTimer() - ms, nil, nil, ms > 300
    sh.path = Moves.path(sh.high, shut, from, by ~= 0)
    sh.bang = Moves.time(sh.path) - (sh.own and 30 or 60)                    -- one hears it a moment after the script has asked for it, and the motor's bang takes longer to swell
    if sh.parts then
        if ms < 300 and not sh.own then motor(sh, shut and 'down' or 'up') end
        run()
    end
end

-- A new layer: 'steel', and 'paint' as soon as its picture is there (paint.lua). part = what plan() in client.lua says about it.
function Curtain.add(sh, name, object, part)
    sh.layers = sh.layers or {}
    local layer = { object = object, part = part }
    sh.layers[name] = layer
    start(layer)
    hang(sh, layer)
    run()
end

function Curtain.drop(sh, name)
    if sh.layers then sh.layers[name] = nil end
end

-- The see-through shutter goes to another place or gets another size.
function Curtain.move(sh, part)
    for _, layer in pairs(sh.layers or {}) do
        layer.part = { layer.part[1], part[2], part[3], layer.object == sh.parts.steel and part[4] or Paint.stretch(sh), 1.0 }
        hang(sh, layer)
        if layer.ready then set(layer, (now(sh))) end
    end
end

-- Part of every look around: whatever it has missed, now it is as it should be.
function Curtain.look(sh)
    if sh.path then
        if Moves.time(sh.path) + HELD < GetGameTimer() - sh.since then finish(sh) end
        return
    end
    wall(sh, sh.shut and not sh.preview)
    for _, layer in pairs(sh.layers) do
        if layer.ready and not IsEntityPlayingAnim(layer.object, DICT, CLIP, 3) then
            start(layer)
            hang(sh, layer)
            run()
        end
    end
    local drop = now(sh)
    if sh.drop ~= drop then show(sh, drop) end
end

function Curtain.clear(sh)
    quiet(sh)
    wall(sh, false)
    sh.layers, sh.drop = nil, nil
end

-- The names of the walls, for the moment when the script stops
function Curtain.names()
    local out = {}
    for n = 1, #WIDE do
        for k = 1, #HIGH do out[#out + 1] = ('gi0_shutter_wall_%d_%d'):format(n, k) end
    end
    return out
end
