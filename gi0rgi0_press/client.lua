-- Shows the press conferences to this player. The server says which ones there are and who sits where; here they become objects, each one on the ground
-- under it. Objects stand only near him. While no press conference stands, nothing runs here.

-- For the other files. busy: he is just putting one up (place.lua). own: the number of his own one, staff: he may send everybody away from a lectern
Press = { stands = {}, language = 'en' }

local SEE, EDGE = 150.0, 1.15                          -- metres. What is there goes a little later than it comes, so that nothing flickers at the edge
local TOGETHER = 3000                                  -- milliseconds: so long everything waits for the last file, then it comes piece by piece
local PATIENCE, LATER = 60000, 30000                   -- after so many the console says that a file is missing; from then on we look for it only so often
local BREAK = 5000                                     -- whoever has not asked for a file for so long begins to wait anew: he was away, or has stopped before it came
local UP = 1500                                        -- so long after somebody has got up his chair is solid again
local NEAR, SOON, LATEST = 40.0, 3000, 10000           -- metres and milliseconds: whoever has been so near for so long sees it in any case (see plan)

local stands = Press.stands
local wake

-- Words --------------------------------------------------------------------------------------------------------------------------

-- If a translation has a mistake in its percent sign ("% s"), the English text takes its place. The server console names it at the start.
function Press.text(key, ...)
    local text = (Texts[Press.language] or {})[key] or Texts.en[key] or key
    if select('#', ...) == 0 then return text end
    for _, try in ipairs({ text, Texts.en[key] }) do
        local ok, done = pcall(string.format, try, ...)
        if ok then return done end
    end
    return text
end

-- A short line in the game's own style, above the map
function Press.say(key, ...)
    AddTextEntry('gi0_press_say', Press.text(key, ...))
    BeginTextCommandThefeedPost('gi0_press_say')
    EndTextCommandThefeedPostTicker(false, false)
end

function Press.id() return GetPlayerServerId(PlayerId()) end

-- Models -------------------------------------------------------------------------------------------------------------------------

local asked, missing, complained = {}, {}, {}          -- [name] = { since =, last = } of the time in which we ask for the file; since when it is given up; the console has said so
local held = {}                                        -- models that we hold until everything is built

local function give(name)
    missing[name] = GetGameTimer()
    local ours = name:find('^gi0_press_') and 'ours' or name
    if complained[ours] then return end                -- once is enough, the others of ours are missing for the same reason
    complained[ours] = true
    if ours == 'ours' then
        print(('^1The game does not get the object "%s". Is the folder "stream" of %s complete? Take the ZIP from the Releases page, not the source code.^7'):format(name, GetCurrentResourceName()))
    else
        print(('^3layout.lua: the game does not know the object "%s". It is left out.^7'):format(name))
    end
end

-- Is this model loaded? If not, the game is asked for it and we look again later. nil = it is given up for now. While a player joins, the script may run
-- before the game has heard of our objects at all.
local function loaded(name)
    local now, hash = GetGameTimer(), joaat(name)
    if missing[name] then
        if now - missing[name] < LATER then return nil end
        missing[name], asked[name] = nil, { since = now - PATIENCE + 2000, last = now }
    end
    if IsModelInCdimage(hash) then
        if HasModelLoaded(hash) then asked[name] = nil return true end
        RequestModel(hash)
        held[hash] = true
    end
    local wait = asked[name]
    if not wait or now - wait.last > BREAK then wait = { since = now } end
    asked[name], wait.last = wait, now
    if now - wait.since > PATIENCE then give(name) return nil end
    return false
end
Press.loaded = loaded

-- Everything is built: the game may forget the files that nothing standing there needs.
function Press.release()
    for hash in pairs(held) do SetModelAsNoLongerNeeded(hash) held[hash] = nil end
end

-- Does the game have this object at all? Whoever puts something up has been in the game for a while: what it does not know now it never will.
function Press.known(name)
    if IsModelInCdimage(joaat(name)) then return true end
    if not missing[name] then give(name) end
    return false
end

-- A local object: only this player's game has it. nil = no room for it right now.
function Press.make(name, spot)
    local object = CreateObjectNoOffset(joaat(name), spot.x, spot.y, spot.z, false, false, false)
    if object == 0 then return nil end
    SetEntityRotation(object, 0.0, 0.0, spot.turn, 2, true)
    FreezeEntityPosition(object, true)
    return object
end

-- What stands --------------------------------------------------------------------------------------------------------------------

-- A chair on which somebody sits is not solid: it exists only on this PC, and the game would push him off.
local function solid(stand, n)
    local object = stand.objects and stand.objects[n]
    if object and Plan.lines[stand.size][n].kind == 'chair' and DoesEntityExist(object) then
        local free = not stand.used[n]
        SetEntityCollision(object, free, free)
    end
end

local function clear(stand)
    for n, object in pairs(stand.objects or {}) do
        Press.withdraw(stand, n)
        if DoesEntityExist(object) then DeleteEntity(object) end
    end
    stand.spots, stand.objects, stand.todo, stand.done = nil, nil, nil, nil
end

-- Is the ground at the lectern as high as it was when it was put up? If not, the game does not know the floor yet: from far away it knows only what lies
-- under a building. Scripts often give the height of a player who stands there, and that is one metre more.
local function known(stand)
    local ground = Room.ground(stand.x, stand.y, stand.z)
    local over = ground and stand.z - ground
    return over and (math.abs(over) < .06 or math.abs(over - 1.0) < .1)
end

-- Where everything stands. While the ground is not there yet, the next look will see. It has to be right at once: later the game takes our own objects for the
-- ground, too. If the floor has not come when he has been near for ten seconds, everything stands as high as the lectern did when it was put up. The height
-- that a script gives may only be a guess: there the ground counts as it is, after three seconds.
local function plan(stand)
    stand.near = stand.away < NEAR and (stand.near or GetGameTimer()) or nil
    local beside, right = stand.near and GetGameTimer() - stand.near or 0, known(stand)
    if not right and beside < (stand.guess and SOON or LATEST) then return end
    local spots = Room.spots(stand, beside >= LATEST, not right and not stand.guess)
    if not spots then return end
    stand.spots, stand.objects, stand.todo, stand.since = spots, {}, {}, GetGameTimer()
    for n in ipairs(spots) do stand.todo[n] = true end
    for _, n in ipairs(stand.without) do stand.todo[n] = nil end
end

-- Makes what can be made. If all files are there within three seconds, all of it appears at once. Otherwise piece by piece: at the first visit the game
-- still has to download them. Returns whether something is still on its way.
local function build(stand)
    local lines, ready, rest = Plan.lines[stand.size], {}, false
    for n in pairs(stand.todo) do
        local there = loaded(lines[n].name)
        if there then ready[#ready + 1] = n elseif there == false then rest = true end
    end
    if rest and GetGameTimer() - stand.since < TOGETHER then return true end
    for _, n in ipairs(ready) do
        stand.objects[n] = Press.make(lines[n].name, stand.spots[n])
        if stand.objects[n] then
            stand.todo[n] = nil
            solid(stand, n)
            if lines[n].kind then Press.offer(stand, n) end
        else
            rest = true
        end
    end
    return rest
end

-- One look around: what comes near, what goes, whose look the pictures show, who can be heard, and what he can do where he stands. It never waits.
-- Returns after how many milliseconds the next look is due.
local function look()
    local me, rest = GetEntityCoords(PlayerPedId()), 1000
    local closest, nearest, due = math.huge, nil, false
    for _, stand in pairs(stands) do
        stand.away = math.sqrt((me.x - stand.x) ^ 2 + (me.y - stand.y) ^ 2 + (me.z - stand.z) ^ 2)
        if stand.away >= (stand.spots and SEE * EDGE or SEE) or stand.id == Press.hidden then
            if stand.spots then clear(stand) end
        else
            if not stand.spots then plan(stand) end
            if stand.todo and next(stand.todo) then
                if build(stand) then
                    due = true
                elseif not stand.done then             -- all that this game has. What it does not know stays in the list
                    stand.done = true
                    Pictures.again()
                end
            end
            if stand.away < closest then closest, nearest = stand.away, stand end
        end
    end
    if nearest and nearest.spots and not Press.busy then Pictures.wear(nearest.look) end
    if not (due or Press.busy) then Press.release() end
    if Voice.hear() then rest = 250 end
    if closest < 20.0 then Press.visit(me) end
    return math.min(rest, due and 100 or 1000, closest < 20.0 and 200 or closest < 60.0 and 500 or 1000)
end

-- Starts the looks, or lets the next one come at once. They end by themselves when the last press conference has gone.
local shift = 0
function wake()
    shift = shift + 1
    local mine = shift
    CreateThread(function()
        while shift == mine and next(stands) do Wait(look()) end
        if shift ~= mine then return end
        Voice.hear()                                   -- nobody speaks any more: his voice is as before
        if not Press.busy then Press.release() end
    end)
end

-- He is looking for a new place: his old one is not there for him until he has found one or gives up. For the others it goes when the new one stands.
function Press.hide(id)
    Press.hidden = id
    if stands[id or 0] then
        clear(stands[id])
        wake()
    elseif next(stands) then
        wake()
    end
end

-- What the server says ----------------------------------------------------------------------------------------------------------

local function take(data)
    local stand = { used = {}, without = data.without or {} }
    for _, key in ipairs({ 'id', 'size', 'x', 'y', 'z', 'heading', 'look', 'guess' }) do stand[key] = data[key] end
    for _, entry in ipairs(data.used or {}) do
        stand.used[entry.line] = entry.player
        if entry.person or Plan.lines[stand.size][entry.line].kind == 'lectern' then stand.person, stand.speaker = entry.person, entry.player end
    end
    stands[stand.id] = stand
end

local function drop(stand)
    stands[stand.id] = nil
    People.gone(stand)
    clear(stand)
end

local heard = false
RegisterNetEvent('gi0rgi0_press:list', function(language, list, own, staff)
    heard, Press.language, Press.own, Press.staff = true, language, own, staff
    local before = {}
    for _, stand in pairs(stands) do before[#before + 1] = stand end
    for _, stand in ipairs(before) do drop(stand) end
    for _, data in ipairs(list) do take(data) end
    Press.words()
    wake()
end)

RegisterNetEvent('gi0rgi0_press:stand', function(id, data, what, player)
    if stands[id] then drop(stands[id]) end
    if data then
        take(data)
        if player == Press.id() then Place.answered(stands[id]) end
    end
    TriggerEvent('gi0rgi0_press:here', id, what, player)       -- for other scripts of the owner
    wake()
end)

RegisterNetEvent('gi0rgi0_press:mine', function(id) Press.own = id end)
RegisterNetEvent('gi0rgi0_press:staff', function(staff) Press.staff = staff end)

-- Somebody has taken a place (player = his number) or left it (false).
RegisterNetEvent('gi0rgi0_press:used', function(id, n, player, person)
    local stand = stands[id]
    if not stand then return end
    local before = stand.used[n]
    stand.used[n] = player or nil
    if Plan.lines[stand.size][n].kind == 'lectern' then stand.speaker, stand.person = player or nil, player and person or nil end
    if player then
        solid(stand, n)
        if player == Press.id() then People.take(stand, n) end
    else
        if before == Press.id() then People.gone(stand, n) end
        SetTimeout(UP, function() if stands[id] == stand and not stand.used[n] then solid(stand, n) end end)
    end
    wake()
end)

RegisterNetEvent('gi0rgi0_press:no', function(key, ...)
    Place.answered(nil)
    Press.say(key, ...)
end)

-- The server does not answer the same player twice within three seconds.
CreateThread(function()
    repeat
        TriggerServerEvent('gi0rgi0_press:hello')
        Wait(8000)
    until heard
end)

-- For other scripts in the player's game: does he stand at a lectern right now?
exports('AtLectern', function() return People.kind() == 'lectern' end)

-- The game crashes when a script goes while one of its objects still stands near the player. So all of them go first.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    shift = shift + 1
    Place.stop()
    People.stop(true)
    for _, stand in pairs(stands) do clear(stand) stand.speaker = nil end
    Voice.hear()
    Pictures.stop()
    local ours = {}
    for _, lines in pairs(Plan.lines) do
        for _, line in ipairs(lines) do if line.name:find('^gi0_press_') then ours[joaat(line.name)] = true end end
    end
    for _, object in ipairs(GetGamePool('CObject')) do
        if ours[GetEntityModel(object)] then
            SetEntityAsMissionEntity(object, true, true)
            DeleteEntity(object)
        end
    end
end)
