-- Shows the stickers to this player. The server says which cars have some. Here they are put on the metal of the cars that are near, and put on again whenever the
-- game has lost them: after a repair, with a new bonnet, when a car comes back. While no car has a sticker, nothing runs here.

Stickers = { cars = {}, pictures = {}, list = {}, language = 'en' }          -- for place.lua. cars = [network number] = car, pictures = [name] = { wide, high }, list = all of them in order
-- car = { net, body, all = what the server says, list = those of them that lie on it, sheets, on = what the game shows, waits, shut, due }

-- The game has numbers for pictures of our own: 32 that were made for emblems on cars, and 17 for marks on the ground. Each number shows one picture at a time, on as
-- many stickers as you like.
local NUMBERS = {}
for n = 10000, 10031 do NUMBERS[#NUMBERS + 1] = n end
for _, n in ipairs({ 9100, 9101, 9102, 9103, 9104, 9106, 9107, 9108, 9110, 9111, 9112, 9115, 9116, 9117, 9118, 9119, 9123 }) do NUMBERS[#NUMBERS + 1] = n end

local LOOK, IDLE = 250, 1000                           -- milliseconds between two looks at the cars, and when none is near. So long at most a car is bare after a repair
local FEW = 10                                         -- so many new stickers in a frame. The game takes 16 and refuses the rest, and the holes of bullets count, too
local SWAP = 3                                         -- frames: the age at which the game hears that a sticker has to go, and says truly whether it holds. So long the old one stays beside a new one
local PATIENCE = 1000                                  -- milliseconds: so long a car waits for a slow picture, so that all its stickers come at once
local LONGEST = 5000                                   -- milliseconds: where a sticker does not hold, we try again less and less often, but at least so often
local EDGE, AHEAD = 1.05, 10.0                         -- what is shown stays a little longer than it comes, so that nothing flickers at the edge: 5 of 100, and metres
local POINTS = 1024 * 512                              -- a picture with more is made smaller. So it takes 2 MB on the graphics card and not up to 64, and that until the player leaves
local AROUND = .5                                      -- metres: so far outside of the car a place may be. The body of some cars is a little larger than the game says
local SIGHT = Settings.distance
-- The folder of our pictures. A new name for every start: FiveM keeps the old one until the player leaves, and lets nobody put anything into it again.
local FOLDER = 'gi0_stickers_' .. GetGameTimer()

local cars = Stickers.cars
local wake

-- Words --------------------------------------------------------------------------------------------------------------------------

function Stickers.text(key, ...)
    local text = (Texts[Stickers.language] or {})[key] or Texts.en[key] or key
    if select('#', ...) == 0 then return text end
    for _, try in ipairs({ text, Texts.en[key] or key }) do
        local ok, done = pcall(string.format, try, ...)
        if ok then return done end
    end
    return text
end

-- A short line in the game's own style, above the map. Its letters lack a few of the Turkish ones.
local PLAIN = { ['ğ'] = 'g', ['Ğ'] = 'G', ['ş'] = 's', ['Ş'] = 'S', ['ı'] = 'i', ['İ'] = 'I' }
function Stickers.say(key, ...)
    AddTextEntry('gi0_stickers_say', (Stickers.text(key, ...):gsub('[\194-\244][\128-\191]*', PLAIN)))
    BeginTextCommandThefeedPost('gi0_stickers_say')
    EndTextCommandThefeedPostTicker(false, false)
end

-- Pictures -----------------------------------------------------------------------------------------------------------------------

local folder, textures, made, fresh, complained = nil, {}, 0, false, false            -- fresh: has this frame loaded a picture? One is enough, it takes a few milliseconds
local page, mirrored = false, {}                       -- does our page run? Pictures that it has turned round: [name] = text

local function complain(name)
    if complained then return end
    complained = true
    print(('^1The picture "%s" does not load. If it is new: refresh, then ensure %s.^7'):format(name, GetCurrentResourceName()))
end

local function file(name) return 'pictures/' .. name .. '.png' end
local function keyOf(name, flip) return flip and name .. '|' or name end

-- With so many points a picture goes to the graphics card.
local function fit(picture)
    local less = math.sqrt(math.max(1, picture.wide * picture.high / POINTS))
    return math.max(1, math.floor(picture.wide / less)), math.max(1, math.floor(picture.high / less))
end

-- An empty one that is filled later. If its rows are shorter than those of the graphics card, FiveM throws the picture away and tells nobody. On most cards a row is a
-- multiple of 64 points, the others say how long they want it.
local function empty(wide, high)
    folder = folder or CreateRuntimeTxd(FOLDER)
    wide = math.ceil(wide / 64) * 64
    for _ = 1, 2 do
        made = made + 1
        local called = 'p' .. made
        local texture = CreateRuntimeTexture(folder, called, wide, high)
        if not texture or texture == 0 then return end
        local row = GetRuntimeTexturePitch(texture) // 4
        if row <= wide then return called, texture, wide end
        wide = row
    end
end

local function make(name, flip)
    local picture = Stickers.pictures[name]
    if not flip and picture.wide * picture.high > POINTS then
        local called, texture = empty(fit(picture))
        return called and SetRuntimeTextureImage(texture, file(name)) and called or nil
    end
    folder = folder or CreateRuntimeTxd(FOLDER)
    made = made + 1
    local called = 'p' .. made
    local texture = CreateRuntimeTextureFromImage(folder, called, flip and mirrored[name] or file(name))
    if flip then mirrored[name] = nil end              -- it is on the graphics card now
    return texture and texture ~= 0 and called or nil
end

-- The picture as the game wants it: folder and name. Nothing while it is on its way: ask again in the next frame. false = it does not load.
function Stickers.texture(name, flip)
    local picture, key = Stickers.pictures[name], keyOf(name, flip)
    if not picture then return end
    local its = textures[key]
    if not its then
        its = { asked = 0, times = 0, without = 0 }
        textures[key] = its
    end
    if its.called then return FOLDER, its.called end
    if its.broken then return false end
    if fresh then return end
    if flip and not mirrored[name] then                -- our page turns it round
        local now = GetGameTimer()
        if now - its.asked > 3000 then                 -- it gets three tries, and ten more in which it may still be starting
            its.asked = now
            if page then its.times = its.times + 1 else its.without = its.without + 1 end
            if its.times > 3 or its.without > 10 then
                its.broken = true
                complain(name)
                return false
            end
            if page then
                local wide, high = fit(picture)
                SendNUIMessage({ action = 'mirror', name = name, file = file(name), wide = wide, high = high })
            end
        end
        return
    end
    fresh = true
    its.called = make(name, flip)
    if not its.called then
        its.broken = true
        complain(name)
        return false
    end
    return FOLDER, its.called
end

local function broken(key) return textures[key] and textures[key].broken end

-- The see-through one while he chooses. FiveM gives no picture back before the player leaves, and a hundred that he only turns over would fill his graphics card. So all of
-- them share one place, and only what is on a car has one of its own.
local glance = {}
function Stickers.glance(name)
    if textures[name] then return Stickers.texture(name) end
    if not glance.called then
        local called, texture, wide = empty(1024, 512)
        if not called then return Stickers.texture(name) end
        glance.called, glance.texture, glance.nothing = called, texture, ('\0'):rep(wide * 512 * 4)
    end
    if glance.name ~= name then
        if fresh then return end
        fresh, glance.name = true, name
        SetRuntimeTextureArgbData(glance.texture, glance.nothing, #glance.nothing)              -- the new one comes a few frames later. Until then there is nothing, and not the one before
        if not SetRuntimeTextureImage(glance.texture, file(name)) then
            textures[name] = { broken = true }
            complain(name)
            return false
        end
    end
    return FOLDER, glance.called
end

-- One frame may load one picture. Whoever draws in every frame says when a new one begins.
function Stickers.frame() fresh = false end

RegisterNUICallback('ready', function(_, answer)
    page = true
    for _, its in pairs(textures) do its.asked = 0 end
    answer({})
end)
RegisterNUICallback('mirrored', function(data, answer)
    if type(data) == 'table' and Stickers.pictures[data.name] and type(data.picture) == 'string' and data.picture:find('^data:image/png;base64,') then mirrored[data.name] = data.picture end
    answer({})
end)

-- Numbers ------------------------------------------------------------------------------------------------------------------------

local kinds, holds = {}, {}                            -- kinds = { { number, key = what it shows, from = when it may be used } }, holds[key] = kind
for _, n in ipairs(NUMBERS) do if not Settings.leaveFree[n] then kinds[#kinds + 1] = { number = n, from = 0 } end end

local bin = {}                                         -- stickers that have to go: { decal, from, till = frames }

local function alive(decal)
    local yes = IsDecalAlive(decal)
    return yes == true or yes == 1
end

-- Takes a sticker off, now or in so many frames. We say it again until it is gone, because the game does not hear us while it is very young.
local function drop(on, later)
    if not alive(on.decal) then return end
    if not later then RemoveDecal(on.decal) end
    local from = GetFrameCount() + (later or 0)
    bin[#bin + 1] = { decal = on.decal, from = from, till = from + 200 }
end

local function strip(car)
    for _, on in pairs(car.on) do drop(on) end
    car.on = {}
end

-- This picture gets a number: a free one, or one whose picture nobody near needs any more. seen = pictures that are on a car near by, wanted = those that get a number.
local function take(key, wanted, seen)
    local best
    for _, kind in ipairs(kinds) do
        if not kind.key then best = kind break end
        if not wanted[kind.key] and (not best or seen[best.key] and not seen[kind.key]) then best = kind end
    end
    if not best then return end
    local used = false
    if best.key then
        holds[best.key] = nil
        for _, car in pairs(cars) do
            for id, on in pairs(car.on) do
                if on.kind == best then
                    drop(on)
                    car.on[id], used = nil, true
                end
            end
        end
    end
    best.key, best.shows, best.from = key, nil, used and GetFrameCount() + SWAP + 2 or 0         -- first the old stickers are gone, then the number gets its new picture
    holds[key] = best
end

-- Cars ---------------------------------------------------------------------------------------------------------------------------

local function bodyOf(net)
    if not NetworkDoesEntityExistWithNetworkId(net) then return end
    local body = NetworkGetEntityFromNetworkId(net)
    return body ~= 0 and DoesEntityExist(body) and body or nil
end
Stickers.bodyOf = bodyOf

-- Are its doors, bonnet and boot shut, or torn off? While one is open, a sticker would land on what is behind it, so we ask whether its metal is there (Metal.there).
function Stickers.shut(body)
    for door = 0, 5 do
        if GetVehicleDoorAngleRatio(body, door) > .02 and not IsVehicleDoorDamaged(body, door) then return false end
    end
    return true
end

-- Only what lies on this car. Whoever has changed his game can name a place on a wall or on the car beside it. The server does not know how large a car is, so every
-- player's game looks itself, and nobody ever sees such a one.
local function trim(car)
    car.list = {}
    if not car.body then return end
    local low, high = GetModelDimensions(GetEntityModel(car.body))
    local function inside(v, axis) return v > low[axis] - AROUND and v < high[axis] + AROUND end
    for _, sticker in ipairs(car.all) do
        local at = car.sheets[sticker.id].at
        if inside(at.x, 'x') and inside(at.y, 'y') and inside(at.z, 'z') then car.list[#car.list + 1] = sticker end
    end
end

-- One look around: which cars are near, which pictures get a number, and what the game has lost. A car that needs something is "due". Returns whether there is one.
local row = {}                                         -- the cars that are near, the nearest first
local function look()
    local eye, now, near = GetFinalRenderedCamCoord(), GetGameTimer(), {}
    for net, car in pairs(cars) do
        local body = bodyOf(net)
        if body ~= car.body then                       -- the game has taken its stickers along
            strip(car)
            car.body, car.waits = body, {}
            trim(car)
        end
        local away = body and #(eye - GetEntityCoords(body)) or math.huge
        local shows = away < (car.near and SIGHT * EDGE or SIGHT)
        if shows then
            car.rank = away - (next(car.on) and AHEAD or 0.0)                -- whoever shows something keeps it, unless another car is clearly nearer
            near[#near + 1] = car
        elseif car.near then
            strip(car)
        end
        car.near = shows
    end
    table.sort(near, function(a, b) return a.rank < b.rank end)

    local wanted, seen, count = {}, {}, 0
    for _, car in ipairs(near) do
        for _, sticker in ipairs(car.list) do
            local key = keyOf(sticker.picture, sticker.flip)
            seen[key] = true
            if not wanted[key] and not broken(key) and count < #kinds then wanted[key], count = true, count + 1 end
        end
    end

    local work = false
    for _, car in ipairs(near) do
        local missing, ajar = false, false             -- ajar: this one was put on while a door was open. When all are shut it comes once more, because a piece of it may be missing
        for _, sticker in ipairs(car.list) do
            local key, on, waits = keyOf(sticker.picture, sticker.flip), car.on[sticker.id], car.waits[sticker.id]
            if wanted[key] and not holds[key] then take(key, wanted, seen) end
            if on and on.held and not alive(on.decal) then                    -- a repair, or a new part
                car.on[sticker.id], on = nil, nil
            end
            ajar = ajar or on and on.ajar
            missing = missing or not on and holds[key] and not broken(key) and not (waits and now < waits.till)
        end
        if missing or ajar then                        -- we ask for its doors only when it matters
            car.shut = Stickers.shut(car.body)
            car.due = not IsEntityDead(car.body) and (missing or car.shut)
        end
        work = work or car.due
    end
    row = near
    return work
end

-- The game draws the older of two stickers over the younger one. In one frame it is the other way round, there the later call lies on top.
local function above(a, b) return a.frame < b.frame or a.frame == b.frame and a.call > b.call end

-- Do two stickers of a car lie on each other, perhaps?
local function touch(a, b) return Metal.dot(a.n, b.n) > -.3 and #(a.at - b.at) < a.reach + b.reach end

-- Is the picture of this number there? Nothing: it is on its way.
local function shows(kind, sticker)
    if GetFrameCount() < kind.from then return end
    if not kind.shows then
        local where, called = Stickers.texture(sticker.picture, sticker.flip)
        if not where then return where end
        kind.shows = called
    end
    return true
end

-- What this car needs now, from the lowest sticker to the highest: those that are missing, and those that would lie over a new one although they belong under it. Second:
-- is a picture still on its way?
local function plan(car)
    local out, new, pending, now = {}, {}, false, GetGameTimer()
    car.shut = Stickers.shut(car.body)                 -- once more: somebody may have opened a door since our last look
    local stand = not car.shut and Metal.stand(car.body)                     -- then only those come whose metal is there
    for n = #car.list, 1, -1 do
        local sticker = car.list[n]
        local key, on, waits = keyOf(sticker.picture, sticker.flip), car.on[sticker.id], car.waits[sticker.id]
        local put = false
        if on then
            put = on.ajar and car.shut
            for m = n + 1, #car.list do
                local upper = car.list[m].id
                local its = car.on[upper]
                if (new[upper] or its and not above(its, on)) and touch(car.sheets[sticker.id], car.sheets[upper]) then put = true break end
            end
            put = put and (not stand or Metal.there(stand, car.sheets[sticker.id]))
        elseif holds[key] and not (waits and now < waits.till) and (not stand or Metal.there(stand, car.sheets[sticker.id])) then
            local there = shows(holds[key], sticker)
            put, pending = there == true, pending or there == nil
        end
        if put then
            new[sticker.id] = true
            table.insert(out, 1, sticker)
        end
    end
    return out, pending
end

local fresh, calls = {}, 0                             -- stickers of the last frames of which we do not know yet whether they hold: { car, id, on }

-- Puts one sticker on. false = the game takes no more in this frame.
local function stick(car, sticker)
    local kind = holds[keyOf(sticker.picture, sticker.flip)]
    kind.ours = true
    PatchDecalDiffuseMap(kind.number, FOLDER, kind.shows)                    -- each time: another script may have used this number while no car with it was near
    local stand, sheet = Metal.stand(car.body), car.sheets[sticker.id]
    local at, looks, right = Metal.point(stand, sheet.at), Metal.out(stand, -sheet.n), Metal.out(stand, sheet.right)
    local decal = AddDecal(kind.number, at.x, at.y, at.z, looks.x, looks.y, looks.z, right.x, right.y, right.z, sheet.wide, sheet.high, 1.0, 1.0, 1.0, 1.0, -1.0, true, false, true)
    if not decal or decal == 0 then return false end
    local before = car.on[sticker.id]
    if before then drop(before, SWAP) end              -- the new one is there first
    calls = calls + 1
    local on = { decal = decal, kind = kind, frame = GetFrameCount(), call = calls, ajar = not car.shut }
    car.on[sticker.id], fresh[#fresh + 1] = on, { car = car, id = sticker.id, on = on }
    return true
end

-- Gives a car what it needs, all in one frame if that is possible. left = so many of `most` the game still takes in this frame. Returns how many are left then.
local room, tight = FEW, 0                             -- while somebody shoots, the game takes fewer. So many it took last time, and until when we go by that
local function serve(car, left, most)
    if not car.near or not car.body or not DoesEntityExist(car.body) or cars[car.net] ~= car then
        car.due = false
        return left
    end
    local list, pending = plan(car)
    if pending then
        car.since = car.since or GetGameTimer()
        if GetGameTimer() - car.since < PATIENCE then return left end
    else
        car.since = nil
        if #list == 0 then car.due = false end
    end
    if #list > left and left < most then return 0 end   -- it gets the next frame for itself
    for n = math.max(1, #list - left + 1), #list do     -- too many for a frame: the highest ones first, because the older ones lie on top
        if not stick(car, list[n]) then
            room, tight = math.max(1, most - left), GetGameTimer() + 1000
            return 0
        end
        left = left - 1
    end
    return left
end

-- What has to be done frame by frame. Only while there is something to do.
local working = false
local function work()
    if working then return end
    working = true
    CreateThread(function()
        local busy
        repeat
            Stickers.frame()
            busy = false
            local frame, now = GetFrameCount(), GetGameTimer()
            local most = now < tight and room or FEW
            local left = most
            for _, car in ipairs(row) do
                if car.due and left > 0 then left = serve(car, left, most) end
                busy = busy or car.due
            end
            for i = #fresh, 1, -1 do
                local car, id, on = fresh[i].car, fresh[i].id, fresh[i].on
                if frame - on.frame >= SWAP then
                    table.remove(fresh, i)
                    if car.on[id] == on then
                        if alive(on.decal) then
                            on.held, car.waits[id] = true, nil
                        else                           -- there is glass, or no metal any more. Or it was repaired in this very moment, so the first time we try again at once
                            local times = car.waits[id] and car.waits[id].times + 1 or 0
                            car.on[id], car.waits[id] = nil, { times = times, till = now + math.min(LONGEST, 1000 * times) }
                        end
                    end
                end
            end
            for i = #bin, 1, -1 do
                local old = bin[i]
                if frame > old.till or not alive(old.decal) then table.remove(bin, i)
                elseif frame >= old.from then RemoveDecal(old.decal) end
            end
            Wait(0)
        until not busy and #fresh == 0 and #bin == 0
        working = false
    end)
end

-- Starts the looks, or lets the next one come at once. They end by themselves when the last car with stickers has gone.
local shift = 0
function wake()
    shift = shift + 1
    local mine = shift
    CreateThread(function()
        while shift == mine and next(cars) do
            if look() then work() end
            Wait(#row > 0 and LOOK or IDLE)
        end
    end)
    if #bin > 0 then work() end
end

-- What the server says -------------------------------------------------------------------------------------------------------------

local function dress(net, list)
    local car = cars[net] or { net = net, on = {}, waits = {} }
    car.all, car.sheets = {}, {}
    for _, sticker in ipairs(list) do
        local picture = Stickers.pictures[sticker.picture]
        if picture then
            local sheet = Metal.sheet(sticker, picture)
            sheet.reach = math.sqrt(sheet.wide ^ 2 + sheet.high ^ 2) / 2
            car.all[#car.all + 1], car.sheets[sticker.id] = sticker, sheet
        end
    end
    trim(car)
    for id, on in pairs(car.on) do
        if not car.sheets[id] then
            drop(on)
            car.on[id] = nil
        end
    end
    cars[net] = car
end

RegisterNetEvent('gi0rgi0_stickers:car', function(net, list, what, player)
    if list then
        dress(net, list)
    elseif cars[net] then
        strip(cars[net])
        cars[net] = nil
    end
    wake()
    if player ~= 0 and player == GetPlayerServerId(PlayerId()) then Place.done(what) end
end)

local heard = false                                    -- has the server answered?
RegisterNetEvent('gi0rgi0_stickers:list', function(language, pictures, list)
    heard = true
    Stickers.language, Stickers.list, Stickers.pictures = language, pictures, {}
    for _, picture in ipairs(pictures) do Stickers.pictures[picture[1]] = { wide = picture[2], high = picture[3] } end
    for _, entry in ipairs(list) do dress(entry.net, entry.list) end
    wake()
    Place.words()
end)

RegisterNetEvent('gi0rgi0_stickers:line', function(why, count) Place.line(why, count) end)

-- FiveM throws events away when very many come at once, and then nobody would answer: without the list he sees no sticker and has none to choose from.
CreateThread(function()
    repeat
        TriggerServerEvent('gi0rgi0_stickers:hello')
        Wait(10000)
    until heard
end)

-- The script goes: every sticker goes, then the numbers get back what the game had for them.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    shift, row = shift + 1, {}
    for _, car in pairs(cars) do for _, on in pairs(car.on) do if alive(on.decal) then RemoveDecal(on.decal) end end end
    for _, old in ipairs(bin) do if alive(old.decal) then RemoveDecal(old.decal) end end
    for _, kind in ipairs(kinds) do if kind.ours then UnpatchDecalDiffuseMap(kind.number) end end
end)
