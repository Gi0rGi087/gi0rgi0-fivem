-- Shows the signs to this player. The server says which cars have one; here two objects of our own hang on each of these cars that is near: the body, and
-- the plastic, whose picture this script paints (paint.lua). While there is no sign, nothing runs here.

-- for panel.lua. all = [network number of the car] = sign. all.draft is the one that he is writing, hidden the car on which he writes: what is really there
-- comes back when he has finished
Show = { all = {}, language = 'en', hidden = nil }

local SIGHT, EDGE = 220.0, 1.04                        -- metres: so far away they are drawn. What is there goes a little later than it comes
local LOOK, SOON, PATIENCE = 1000, 100, 60000          -- milliseconds between two looks at the cars, and while something is on its way; after so long the console says that a file is missing
local SLOTS, AHEAD = 8, 10.0                           -- so many different signs of one shape can be seen near him. Another one must be so many metres nearer to take the place of one that is there
local PATIENT = 10                                     -- looks at a car on which no place is found. After that only every tenth one counts
local FALL, FROM = 240, .30                            -- a new sign falls onto the roof: milliseconds, metres
local NIGHT, OFF = Config.Night, .62                   -- how bright a picture is at night, and that of a sign without light
local FACES = { 'gi0_face', 'gi0_face_2', 'gi0_face_3', 'gi0_face_4' }                                      -- the four pictures of the plastic
-- The folder of our pictures. A new name for every start: FiveM keeps the old folder until the player leaves, and lets nobody put anything into it again.
local FOLDER = 'gi0_roofsign_' .. GetGameTimer()

local all, wake = Show.all, nil

-- Words --------------------------------------------------------------------------------------------------------------------------

function Show.text(key, ...)
    local text = (Texts[Show.language] or {})[key] or Texts.en[key] or key
    if select('#', ...) == 0 then return text end
    local ok, done = pcall(string.format, text, ...)
    return ok and done or Texts.en[key]:format(...)
end

-- A short line in the game's own style, above the map
function Show.say(key, ...)
    AddTextEntry('gi0_roofsign_say', Show.text(key, ...))
    BeginTextCommandThefeedPost('gi0_roofsign_say')
    EndTextCommandThefeedPostTicker(false, false)
end

-- Files ---------------------------------------------------------------------------------------------------------------------------

local asked, complained = {}, false

-- Have we waited too long for this file? Then the console says so, once: the others are missing for the same reason.
local function late(name)
    asked[name] = asked[name] or GetGameTimer()
    if GetGameTimer() - asked[name] <= PATIENCE or complained then return end
    complained = true
    Show.say('broken')
    print(('^1The game does not know the object "%s". Is the folder "stream" of %s complete? Take the ZIP from the Releases page, not the source code.^7'):format(name, GetCurrentResourceName()))
end

-- Is this model here? If not, the game is asked for it, and we look again later.
local function loaded(name)
    local hash = joaat(name)
    if IsModelInCdimage(hash) then
        if HasModelLoaded(hash) then
            asked[name] = nil
            return hash
        end
        RequestModel(hash)
    end
    late(name)
end

function Show.installed() return IsModelInCdimage(joaat('gi0_roofsign_classic')) end

-- Pictures ------------------------------------------------------------------------------------------------------------------------
-- Every shape has eight pieces of plastic with pictures of their own. Two cars with the same sign share one of them, so twenty taxis need only one.

local slots, folder = {}, nil                          -- [shape][1 to 8] = { name, textures, id = what it shows, want = what it shall show, done = what it does show }
local painting = false

local function brightness(light)
    if not light then return OFF end
    local hour = GetClockHours() + GetClockMinutes() / 60
    if hour >= 7 and hour < 20 then return 1.0 end
    if hour < 6 or hour >= 21 then return NIGHT end
    return (1 + NIGHT) / 2
end

-- The picture of this size of a slot, made when it is needed for the first time. Some graphics cards want longer rows than ours: gap = zeros for their ends.
local function textureOf(slot, level)
    local known = slot.textures[level]
    if known then return known end
    folder = folder or CreateRuntimeTxd(FOLDER)
    local wide, high = Paint.size(slot.shape, level)
    known = { name = ('%s_%d'):format(slot.name, level) }
    known.handle = CreateRuntimeTexture(folder, known.name, wide, high)
    known.gap = ('\0'):rep(GetRuntimeTexturePitch(known.handle) - wide * 4)
    slot.textures[level] = known
    return known
end

-- Our pictures take the places of those in the file. FiveM forgets that as soon as the file leaves the memory, and then the sign would be empty.
local function exchange(slot)
    slot.first = slot.want.fine and 0 or 1             -- the one who writes looks at his sign from very near: the first picture is larger then
    for level, face in ipairs(FACES) do AddReplaceTexture(slot.name, face, FOLDER, textureOf(slot, level == 1 and slot.first or level).name) end
end

-- So the script asks for the file, also when it is there already, and holds it until it stops: another one that has asked for it may give it back at any moment.
local function exchanged(slot)
    if not slot.held then
        RequestStreamedTextureDict(slot.name, false)
        slot.held = true
    end
    if not slot.here then
        if not HasStreamedTextureDictLoaded(slot.name) then
            late(slot.name .. '.ytd')
            return false
        end
        slot.here, asked[slot.name .. '.ytd'] = true, nil
    end
    if slot.first ~= (slot.want.fine and 0 or 1) then exchange(slot) end
    return true
end

-- One picture in a frame, the nearest sign first: a large one takes about two milliseconds.
local function paint()
    if painting then return end
    painting = true
    CreateThread(function()
        while true do
            local slot
            for _, list in pairs(slots) do
                for _, one in pairs(list) do
                    if one.want and one.done ~= one.want and (not slot or one.away < slot.away) then slot = one end
                end
            end
            if not slot then break end
            local job = slot.want
            for n = 1, 4 do
                local texture = textureOf(slot, n == 1 and job.fine and 0 or n)
                local bytes = Paint.bytes(job.sign, n == 1 and job.fine and 0 or n, job.bright, texture.gap, function() Wait(0) end)
                SetRuntimeTextureArgbData(texture.handle, bytes, #bytes)
                if n == (job.fine and 1 or 4) then         -- the one who writes stands right before it: he need not wait for the pictures for the distance
                    slot.done = job
                    wake()
                end
                Wait(0)
                if slot.want ~= job then break end         -- he has typed the next letter
            end
        end
        painting = false
    end)
end

-- What this slot shall show. It is painted only if that is something new.
local function show(slot, sign, away)
    slot.away = away
    local bright, stamp = brightness(sign.light), sign.stamp or 0
    local want = slot.want
    if want and want.bright == bright and want.stamp == stamp and want.fine == sign.draft and slot.id == sign.id then return end
    slot.id = sign.id
    slot.want = { bright = bright, stamp = stamp, fine = sign.draft, sign = { shape = sign.shape, lines = sign.lines, colour = sign.colour, letters = sign.letters } }
    paint()
end

-- Two signs with the same name can share a slot.
local function idOf(sign) return sign.draft and 'draft' or table.concat({ sign.colour, sign.letters, sign.light and 'on' or 'off', table.unpack(sign.lines) }, '\n') end

-- Objects ------------------------------------------------------------------------------------------------------------------------

local function delete(object)
    if object and DoesEntityExist(object) then DeleteEntity(object) end
end

local function takeDown(sign)
    delete(sign.body)
    delete(sign.plastic)
    delete(sign.dark)
    sign.body, sign.plastic, sign.dark, sign.wears, sign.stands, sign.car = nil, nil, nil, nil, nil, nil
end

-- A part of a sign, near its car. Or nothing while its file is not here.
local function make(name, car)
    local hash = loaded(name)
    if not hash then return end
    local at = GetOffsetFromEntityInWorldCoords(car, 0.0, 0.0, 0.0)
    local object = CreateObjectNoOffset(hash, at.x, at.y, at.z, false, false, false)
    SetModelAsNoLongerNeeded(hash)
    if object == 0 then return end
    SetEntityCollision(object, false, false)
    return object
end

local function hang(object, sign, up)
    local place = sign.place
    AttachEntityToEntity(object, sign.car, 0, place.x, place.y, place.z + (up or 0.0), place.pitch, place.roll, 0.0, false, false, false, false, 2, true)
end

-- The lamp in the sign throws its colour onto the roof. A black sign has light only behind its letters.
local function colour(sign)
    local name = sign.colour == 'black' and sign.letters or sign.colour
    if not sign.light or sign.tone == name then return end
    local tone = Colours[name].face
    SetObjectLightColor(sign.plastic, true, tone[1], tone[2], tone[3])
    sign.tone = name
end

-- A piece of plastic that is needed in a moment: the game is asked for it already now. Returns nothing if there is no such file.
local function soon(name)
    local hash = joaat(name)
    if not IsModelInCdimage(hash) then return end
    RequestModel(hash)
    return hash
end

-- The light comes on as in an old tube. For that a piece of plastic without light, with the same picture, takes turns with the lit one.
local function flicker(sign, plastic, name)
    local hash, till = soon(name .. '_off'), GetGameTimer() + 600
    while hash and not HasModelLoaded(hash) and sign.plastic == plastic and GetGameTimer() < till do Wait(0) end
    if not hash or not HasModelLoaded(hash) or sign.plastic ~= plastic or not DoesEntityExist(sign.car) then
        if hash then SetModelAsNoLongerNeeded(hash) end                      -- too late: then it simply burns
        return
    end
    local dark = make(name .. '_off', sign.car)
    if not dark then return end
    sign.dark = dark
    hang(dark, sign)
    for n, ms in ipairs({ 140, 50, 110, 40, 60 }) do
        local lit = n % 2 == 0
        if sign.plastic ~= plastic or sign.dark ~= dark or not DoesEntityExist(plastic) or not DoesEntityExist(dark) then break end
        SetEntityVisible(plastic, lit, false)
        SetEntityVisible(dark, not lit, false)
        Wait(ms)
    end
    if DoesEntityExist(plastic) then SetEntityVisible(plastic, true, false) end
    if sign.dark == dark then
        delete(dark)
        sign.dark = nil
    end
end

-- A new sign falls onto the roof, and its magnets click.
local function fall(sign, body, name)
    local start = GetGameTimer()
    while sign.body == body and DoesEntityExist(body) and DoesEntityExist(sign.plastic) and DoesEntityExist(sign.car) do      -- the car can go at any moment
        local t = (GetGameTimer() - start) / FALL
        local up = t < 1 and FROM * (1 - t * t) or 0.0
        hang(body, sign, up)
        hang(sign.plastic, sign, up)
        if t >= 1 then
            PlaySoundFromEntity(-1, 'Place_Prop_Success', sign.car, 'DLC_Dmod_Prop_Editor_Sounds', false, 0)
            if sign.light then flicker(sign, sign.plastic, name) end
            return
        end
        Wait(0)
    end
end

-- Body and plastic onto this car, or another piece of plastic in the place of the one that is there. slot = the picture is ready; nothing: the plain one.
-- Returns true when all is as it should be.
local function build(sign, car, slot)
    local name = slot and slot.name or ('gi0_roofsign_%s_0'):format(sign.shape)
    local model = name .. (sign.light and '' or '_off')
    if sign.car == car and sign.stands == sign.shape and sign.wears == model then
        colour(sign)                                                         -- the same piece may have got a picture in another colour
        return true
    end
    if sign.car ~= car or sign.stands ~= sign.shape then
        -- where it stands on this roof. A car that has just come near may still be loading: then a ray goes right through it, and we ask again
        local id = car .. sign.shape
        if sign.placed ~= id then
            if sign.asks ~= id then sign.asks, sign.asked = id, 0 end
            sign.asked = sign.asked + 1
            if sign.asked > PATIENT and sign.asked % PATIENT ~= 0 then return true end               -- it has no roof: that is not worth many rays a second
            sign.place = Roof.place(car, Shapes[sign.shape])
            sign.placed = sign.place and id or nil
        end
        if not sign.place then                                               -- no roof, or not yet: at the next look
            if sign.body then takeDown(sign) end                             -- it had another shape until now, and that one had a place
            return true
        end
        if not loaded('gi0_roofsign_' .. sign.shape) then return complained end
    end
    if not loaded(model) then return complained end

    local before = sign.car == car and sign.stands == sign.shape and sign.plastic
    if not before then
        takeDown(sign)
        sign.car = car
        sign.body = make('gi0_roofsign_' .. sign.shape, car)
        if sign.body then hang(sign.body, sign) end
    end
    local plastic = make(model, car)
    if not plastic or not sign.body then                                     -- the game has no room for more objects right now
        delete(plastic)
        return true
    end
    hang(plastic, sign)
    if slot then exchange(slot) end                                          -- with every new piece once more: he may have been far away
    delete(before or nil)
    delete(sign.dark)
    sign.dark, sign.plastic, sign.wears, sign.stands, sign.tone = nil, plastic, model, sign.shape, nil
    colour(sign)

    local fresh, lit = sign.fresh and GetGameTimer() - sign.fresh < 4000, sign.flick
    sign.fresh, sign.flick = nil, nil
    if sign.light and (lit or fresh and not before) then soon(name .. '_off') end
    if fresh and not before then
        hang(sign.body, sign, FROM)
        hang(plastic, sign, FROM)
        local body = sign.body
        CreateThread(function() fall(sign, body, name) end)
    elseif lit and sign.light then
        CreateThread(function() flicker(sign, plastic, name) end)
    end
    return true
end

-- Every sign where it belongs -----------------------------------------------------------------------------------------------------

-- The car of this sign, if it is in this game right now and can carry one: not blown up, and its roof is closed (0, or 5 = stuck, but closed).
local function carOf(net, sign)
    if sign.draft then return DoesEntityExist(sign.on) and sign.on or nil end
    if net == Show.hidden or not NetworkDoesEntityExistWithNetworkId(net) then return end
    local car = NetworkGetEntityFromNetworkId(net)
    if car == 0 or GetEntityModel(car) ~= sign.model or IsEntityDead(car) then return end
    local top = GetConvertibleRoofState(car)
    return (top == 0 or top == 5) and car or nil
end

-- The eight slots of a shape go to the nearest signs. The others show plain plastic, lit or dark.
local function share(shape, wanted)
    local list, his = {}, slots[shape] or {}
    slots[shape] = his
    for _, slot in pairs(his) do
        slot.worn = false
        for _, sign in pairs(all) do if sign.wears == slot.name or sign.wears == slot.name .. '_off' then slot.worn = true end end
    end
    for id, it in pairs(wanted) do
        it.id = id
        for _, slot in pairs(his) do if slot.id == id then it.slot = slot end end
        it.rank = it.sign.draft and -1 or it.away - (it.slot and AHEAD or 0)
        list[#list + 1] = it
    end
    table.sort(list, function(a, b) return a.rank < b.rank end)
    for n, it in ipairs(list) do if n > SLOTS then it.slot = nil end end
    local taken = {}
    for _, it in ipairs(list) do if it.slot then taken[it.slot] = true end end
    for n = 1, math.min(#list, SLOTS) do
        local it, free = list[n], nil
        for number = 1, it.slot and 0 or SLOTS do      -- one that nobody wears any more, if there is one: a sign that is about to change still shows its old picture
            local slot = his[number]
            if not slot then
                slot = { shape = shape, name = ('gi0_roofsign_%s_%d'):format(shape, number), textures = {} }
                his[number] = slot
            end
            if not taken[slot] and (not free or free.worn and not slot.worn) then free = slot end
        end
        if free then it.slot, taken[free], free.id, free.want, free.done = free, true, nil, nil, nil end
        show(it.slot, it.sign, it.away)
    end
    for _, slot in pairs(his) do if not taken[slot] then slot.id, slot.want, slot.done = nil, nil, nil end end
end

-- One look around. It never waits: what is not ready yet comes with one of the next looks. Returns after how many milliseconds the next one is due.
local function look()
    local eye, near, due = GetFinalRenderedCamCoord(), {}, false
    for net, sign in pairs(all) do
        local car = carOf(net, sign)
        local at = car and GetEntityCoords(car)
        sign.away = at and math.sqrt((eye.x - at.x) ^ 2 + (eye.y - at.y) ^ 2 + (eye.z - at.z) ^ 2) or math.huge
        if sign.body and not (DoesEntityExist(sign.body) and DoesEntityExist(sign.plastic) and IsEntityAttachedToEntity(sign.body, car or 0)) then takeDown(sign) end
        if sign.away < (sign.body and SIGHT * EDGE or SIGHT) then
            sign.id, sign.near = idOf(sign), car
            near[sign.shape] = near[sign.shape] or {}
            local it = near[sign.shape][sign.id]
            if not it or sign.away < it.away then near[sign.shape][sign.id] = { sign = sign, away = sign.away } end
        else
            sign.near = nil
            if sign.body then takeDown(sign) end
        end
    end
    for _, shape in ipairs(Signs.SHAPES) do share(shape, near[shape] or {}) end
    for net, sign in pairs(all) do
        if sign.near then
            local slot = near[sign.shape][sign.id].slot
            if slot and not (exchanged(slot) and slot.done) then             -- its picture is still being painted: what hangs there stays until then
                due = due or not complained
            else
                due = not build(sign, sign.near, slot) or due
            end
        end
    end
    -- He has finished writing: his draft goes when the real sign is there.
    local draft = all.draft
    if draft and draft.closing and (not all[draft.closing] or all[draft.closing].plastic or GetGameTimer() > draft.till) then
        takeDown(draft)
        all.draft = nil
    end
    return (due or draft and draft.closing) and SOON or LOOK
end

-- Starts the looks, or lets the next one come at once. They end by themselves when the last sign has gone.
local shift = 0
function wake()
    shift = shift + 1
    local mine = shift
    CreateThread(function()
        while shift == mine and next(all) do Wait(look()) end
    end)
end
Show.wake = wake

function Show.remove(net)
    if all[net] then takeDown(all[net]) end
    all[net] = nil
    wake()
end

-- What the server says -------------------------------------------------------------------------------------------------------------

local function take(net, data)
    local sign = all[net] or {}
    for _, key in ipairs({ 'model', 'shape', 'lines', 'colour', 'letters', 'light' }) do sign[key] = data[key] end
    all[net] = sign
    return sign
end

local told = false
RegisterNetEvent('gi0rgi0_roofsign:sign', function(net, data, what, player)
    if not data then return Show.remove(net) end
    local sign = take(net, data)
    if what == 'put' or what == 'back' then sign.fresh = GetGameTimer() end
    if what == 'on' then sign.flick = true end
    wake()
    if player ~= GetPlayerServerId(PlayerId()) or what ~= 'put' and what ~= 'write' then return end
    -- The server cannot see roofs: a ready sign may have a shape that has no place on this one.
    if NetworkDoesEntityExistWithNetworkId(net) and not Roof.place(NetworkGetEntityFromNetworkId(net), Shapes[sign.shape]) then return Show.say('no_roof') end
    if not told and Show.command ~= '' then
        told = true                                    -- once is enough
        Show.say('tip', Show.command)
        Show.say('tip_off', Show.command)
    end
end)

local heard = false                                    -- has the server answered?
RegisterNetEvent('gi0rgi0_roofsign:list', function(language, list, staff)
    Show.language, heard = language, true
    for _, entry in ipairs(list) do if not all[entry.net] then take(entry.net, entry) end end
    wake()
    Show.words(staff)
end)

-- Questions to the server, one of each kind at a time. Returns nothing when all is well, or why not, and something that belongs to it.
local open = {}
function Show.ask(what, ...)
    local mine
    for _ = 1, 3 do
        mine = {}
        open[what] = mine
        local ends = GetGameTimer() + 5000
        TriggerServerEvent('gi0rgi0_roofsign:' .. what, ...)
        while not mine.told and GetGameTimer() < ends do Wait(0) end
        open[what] = nil
        if mine.why ~= 'quick' then break end
        Wait(400)                                      -- the server takes only so many a second: he need not know
    end
    if not mine.told then return 'failed' end
    return mine.why or nil, mine.more
end

RegisterNetEvent('gi0rgi0_roofsign:answer', function(what, why, more)
    if open[what] then
        open[what].told, open[what].why, open[what].more = true, why, more
    elseif why and why ~= 'quick' then
        Show.say(why, more)
    elseif what == 'put' and more == 'off' then        -- he has typed what was there already, perhaps because it had just come back out of the garage
        Show.say('twice')
    end
end)

-- FiveM throws events away when very many come at once, and then nobody would answer: without the list he sees no sign and has no command.
CreateThread(function()
    repeat
        TriggerServerEvent('gi0rgi0_roofsign:hello')
        Wait(10000)
    until heard
end)

-- The game crashes when a script goes while one of its objects still stands near the player. So all of them go first.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    shift = shift + 1
    for _, sign in pairs(all) do takeDown(sign) end
    for _, list in pairs(slots) do
        for _, slot in pairs(list) do
            if slot.here then for _, face in ipairs(FACES) do RemoveReplaceTexture(slot.name, face) end end
            if slot.held then SetStreamedTextureDictAsNoLongerNeeded(slot.name) end
        end
    end
end)
