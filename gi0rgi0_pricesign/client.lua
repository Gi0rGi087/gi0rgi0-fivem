-- Shows the signs to this player. The server says which ones there are and what everything costs; here they become objects, and the prices pictures.
-- Objects stand only near him. The four nearest stations shine, further ones would stay dark. While none is near, he looks around once a second.

Board = { signs = {}, stations = {}, language = 'en', busy = false }         -- for place.lua, change.lua and near.lua. signs.ghost is the see-through sign of place.lua

local EDGE, AHEAD = 1.05, 20.0                         -- what is there goes a little later than it comes; another station must be so much nearer to take over a picture
local HIDE = 4.0                                       -- metres around a sign of ours, see hide()
local RUN, STEP, BLINK = 1500, 80, 350                 -- milliseconds: how long the digits run to a new price, one step of that, a line that somebody changes goes on and off
local NIGHT = Config.Night
local NAMES_AT_NIGHT = .75                             -- the names are lit from behind and stay a little brighter than the digits
-- The folder of our pictures. A new name for every start: FiveM keeps the old folder until the player leaves, and lets nobody put anything into it again.
local FOLDER = 'gi0_pricesign_' .. GetGameTimer()

local signs, stations = Board.signs, Board.stations
local slots = {}                                       -- one for each copy of the lit faces: its pictures, and the station that has it right now
local wake

-- Words --------------------------------------------------------------------------------------------------------------------------

-- If a translation has a mistake in its percent sign ("% s"), the English text takes its place. The server console names it at the start.
function Board.text(key, ...)
    local text = (Texts[Board.language] or {})[key] or Texts.en[key] or key
    if select('#', ...) == 0 then return text end
    for _, try in ipairs({ text, Texts.en[key] }) do
        local ok, done = pcall(string.format, try, ...)
        if ok then return done end
    end
    return text
end

-- A short line in the game's own style, above the map. What stands between < and >, or two ~, the game takes for a command.
function Board.tell(text)
    AddTextEntry('gi0_price_say', (text:gsub('[~<>]', '')))
    BeginTextCommandThefeedPost('gi0_price_say')
    EndTextCommandThefeedPostTicker(false, false)
end
function Board.say(key, ...) Board.tell(Board.text(key, ...)) end

-- Files --------------------------------------------------------------------------------------------------------------------------

local UNKNOWN = 'The game does not know the object'
local PATIENCE, LATER = 60000, 30000                   -- after so many milliseconds the console says that a file is missing; from then on we look for it only so often
local missing, complained = {}, false                  -- files that have not come, and when we last looked for them
local asked, held, since = {}, {}, nil                 -- when we asked for a file; models that we hold until all signs are built; since when something is due

local function lacks(name) return missing[name] ~= nil and GetGameTimer() - missing[name] < LATER end

-- Have we waited long enough for it? On the first visit to a large server thousands of files can be in front of ours.
local function late(name)
    asked[name] = asked[name] or GetGameTimer()
    return missing[name] ~= nil or GetGameTimer() - asked[name] > PATIENCE
end

local function give(name, why)
    missing[name] = GetGameTimer()
    if complained then return end                      -- once is enough, the others are missing for the same reason
    complained = true
    print(('^1%s "%s". Is the folder "stream" of %s complete? Take the ZIP from the Releases page, not the source code.^7'):format(why, name, GetCurrentResourceName()))
end

-- Is this model loaded? If not, the game is asked for it, and we look again later. While a player joins, the script may run before the game has
-- heard of our objects at all.
local function loaded(name)
    if lacks(name) then return false end
    local hash = joaat(name)
    if not IsModelInCdimage(hash) then
        if late(name) then give(name, UNKNOWN) end
    elseif HasModelLoaded(hash) then
        missing[name] = nil
        return true
    else
        RequestModel(hash)
        held[hash] = true
    end
    return false
end

-- FiveM exchanges a picture only while the original is in memory, and the exchange is lost when that one leaves. So the original is loaded first, and it
-- stays until the script stops. We ask for it also if it is there already: an object may have brought it, and then it would go with that object.
local originals = {}                                   -- [file] = is it there?
local function original(name)
    if originals[name] then return true end
    RequestStreamedTextureDict(name, false)
    originals[name] = HasStreamedTextureDictLoaded(name) and true or false
    if originals[name] then
        missing[name] = nil
    elseif late(name) then
        give(name, 'The game does not get the picture file')
    end
    return originals[name]
end

-- A local object: only this player's game has it. nil = no room for it right now.
local function make(name, x, y, z, h)
    local object = CreateObjectNoOffset(joaat(name), x, y, z, false, false, false)
    if object == 0 then return nil end
    SetEntityRotation(object, 0.0, 0.0, h, 2, true)
    FreezeEntityPosition(object, true)
    return object
end
local function delete(object) if object and DoesEntityExist(object) then DeleteEntity(object) end end
-- What it is. The game also lists things that are just going, and asking one of them for its model is an error that would end everything after it.
local function modelOf(entity)
    local ok, model = pcall(GetEntityModel, entity)
    return ok and model or nil
end

-- Is this sign installed? If not, the console says so. The player has been in the game for a while when somebody asks this.
function Board.installed()
    if IsModelInCdimage(joaat('gi0_price_tall')) then return true end
    give('gi0_price_tall', UNKNOWN)
    return false
end

-- Pictures ------------------------------------------------------------------------------------------------------------------------

local folder
local pictures = {}                                    -- [name] = { texture, zeros for the end of each row }: some graphics cards want longer rows than ours

local function picture(name, wide, high)
    folder = folder or CreateRuntimeTxd(FOLDER)
    local texture = CreateRuntimeTexture(folder, name, wide, high)
    pictures[name] = { texture = texture, fill = ('\0'):rep(GetRuntimeTexturePitch(texture) - wide * 4) }
end

-- rows: a list of rows of pixels, from the top
local function draw(name, rows)
    local it = pictures[name]
    local bytes = table.concat(rows, it.fill) .. it.fill
    SetRuntimeTextureArgbData(it.texture, bytes, #bytes)
end

-- By day as bright as possible, by night less, in between something in between.
local function brightness()
    local hour = GetClockHours() + GetClockMinutes() / 60
    if hour >= 7 and hour < 20 then return 1.0 end
    if hour < 6 or hour >= 21 then return NIGHT end
    return (1 + NIGHT) / 2
end

-- The names of all lines, each drawn once, near by and far away. It takes some milliseconds, so one frame draws the name of one line, or the pictures of one
-- station: when four stations come at once, after a jump over the map, they come one after the other.
local labels, drawn = {}, false
-- The owner's name for this line, that of the language or the English one: the first that the sign has letters for.
local function nameOf(line)
    if line.name == '' then return '' end
    for _, name in ipairs({ line.name or '', Board.text(line.fuel), Texts.en[line.fuel] or '' }) do if Print.clean(name) ~= '' then return name end end
    return line.fuel
end
local function label(line)
    if labels[line] then return labels[line] end
    if drawn then return nil end
    drawn = true
    labels[line] = Print.label(nameOf(line), line.unit, Prices.PANEL[line.colour])
    return labels[line]
end

-- The head: the owner's name or his picture takes the place of ours on all signs. Drawn once; put there again with every sign that comes, to be safe.
local head                                             -- nothing = not done yet, false = he has none
local function headFor()
    if head then for _, it in ipairs({ 'gi0_head', 'gi0_head_far' }) do AddReplaceTexture(Objects.HEAD, it, FOLDER, it) end end
    if head ~= nil then return true end
    local name, file = Print.clean(Config.Name), 'pictures/gi0_head.png'
    local own = LoadResourceFile(GetCurrentResourceName(), file) ~= nil
    if name == '' and not own then
        head = false
        return true
    end
    if drawn or not original(Objects.HEAD) then return false end
    head, drawn = true, true
    if own then                                        -- the small one for far away is a file as well, or the same picture again
        folder = folder or CreateRuntimeTxd(FOLDER)
        local far = 'pictures/gi0_head_far.png'
        CreateRuntimeTextureFromImage(folder, 'gi0_head', file)
        CreateRuntimeTextureFromImage(folder, 'gi0_head_far', LoadResourceFile(GetCurrentResourceName(), far) and far or file)
    else
        local canvas = Print.head(name, Config.NameColour)
        picture('gi0_head', canvas.wide, canvas.high)
        picture('gi0_head_far', canvas.wide // Print.SMALL, canvas.high // Print.SMALL)
        draw('gi0_head', Print.rows(canvas, 1))
        draw('gi0_head_far', Print.rows(canvas, Print.SMALL))
    end
    return headFor()
end

-- What stands on a sign ------------------------------------------------------------------------------------------------------------

-- The lines of a station, from the top to the bottom. A station without any price shows one line with dashes: nothing is for sale here.
local function linesOf(station)
    local shown = Prices.shown(station.prices)
    if #shown == 0 then shown[1] = { line = Prices.lines[1] } end
    return shown
end

-- The price of a line at this moment, while the digits run from the old one to the new one.
local function running(station, fuel, price)
    local old = station.old and station.old[fuel]
    local share = station.since and (GetGameTimer() - station.since) / RUN or 1
    if not price or not old or share >= 1 then return price end
    share = 1 - (1 - share) ^ 3                        -- fast at first, then slower and slower
    local step = Prices.step(price)
    return math.floor((old + (price - old) * share) / step + .5) * step
end

-- What the digits say at this moment, and after how many milliseconds they say something else.
local function moment(station)
    local try, now, out, rest = station.try, GetGameTimer(), {}, 1000
    if station.since and now - station.since >= RUN then station.since, station.old = nil, nil end
    if station.since then rest = STEP end
    for n, it in ipairs(station.lines) do
        local fuel, price = it.line.fuel, running(station, it.line.fuel, it.price)
        if try then
            price = try.prices[fuel] or price
            if try.fuel == fuel then rest = BLINK - (now - try.since) % BLINK end
        end
        local dark = try and try.fuel == fuel and (now - try.since) // BLINK % 3 == 2
        out[n] = dark and '' or price and Prices.text(price) or '----'
    end
    return out, rest
end

-- The colour of the digits says it, in words for Digits.row
local function show(station, bright)
    local slot = station.slot
    local texts, rest = moment(station)
    local name = table.concat(texts, '\n') .. ('\n%.2f'):format(bright)
    if slot.shown ~= name then
        local rows = {}
        for n, text in ipairs(texts) do rows[n] = Digits.row(text, station.lines[n].line.colour) end
        for look, it in ipairs(Objects.LED) do draw(it[1] .. slot.number, Digits.picture(rows, look, bright)) end
        slot.shown = name
    end
    return rest
end

-- The names beside the digits. false = another frame has to draw one of them.
local function name(station, bright)
    local slot, now = station.slot, {}
    for n, it in ipairs(station.lines) do now[n] = it.line.fuel end
    local light = bright >= 1 and 1 or NAMES_AT_NIGHT
    local key = table.concat(now, ' ') .. light
    if slot.named == key then return true end
    if drawn then return false end
    local near, far, dark = {}, {}, nil
    for n = 1, Objects.ROWS do
        local it = station.lines[n]
        local canvas = it and label(it.line)
        if it and not canvas then return false end
        if not canvas then
            dark = dark or Print.canvas(Print.WIDE, Print.HIGH, '000000', '000000')
            canvas = dark
        end
        for _, row in ipairs(Print.rows(canvas, 1, light)) do near[#near + 1] = row end
        for _, row in ipairs(Print.rows(canvas, Print.SMALL, light)) do far[#far + 1] = row end
    end
    draw(Objects.NAMES[1][1] .. slot.number, near)
    draw(Objects.NAMES[2][1] .. slot.number, far)
    slot.named, drawn = key, true
    return true
end

-- Objects -----------------------------------------------------------------------------------------------------------------------

-- The lit face goes, the sign itself stays. Its housing is dark.
local function darken(sign)
    delete(sign.face)
    sign.face = nil
end

local function clear(sign)
    if sign.parts and not sign.ghost then Board.withdraw(sign) end
    darken(sign)
    for _, object in pairs(sign.parts or {}) do delete(object) end
    sign.parts, sign.count = nil, nil
end
Board.clear = clear

-- Are posts, head and all rows there? Another script may have deleted some of them, or the game had no room.
local function whole(sign)
    for n = 1, sign.count + 1 do
        if not sign.parts[n] or not DoesEntityExist(sign.parts[n]) then return false end
    end
    return true
end

-- Posts and head, and a row for every line. nil = something is still missing.
local function build(sign, count)
    local size, frame = Objects.SIZES[sign.size], 'gi0_price_' .. sign.size
    local there = loaded(frame)
    if not loaded(frame .. '_row') or not there or not headFor() then return nil end
    local parts = { make(frame, sign.x, sign.y, sign.z, sign.h) }
    for n = 1, count do parts[n + 1] = make(frame .. '_row', sign.x, sign.y, sign.z + (Objects.TOP - (n - 1) * Objects.STEP) * size.share, sign.h) end
    sign.parts, sign.count = parts, count
    if sign.ghost then
        for _, object in pairs(parts) do
            SetEntityCollision(object, false, false)
            SetEntityAlpha(object, 180, false)
        end
    else
        Board.offer(sign)
    end
end

-- Are the files for this sign in another size there? The game gets them now, if they are not.
function Board.there(sign, size)
    local frame, slot = 'gi0_price_' .. size, stations[sign.station].slot
    local one, two = loaded(frame), loaded(frame .. '_row')                       -- all of them at the same time
    local three = not slot or loaded(('%s_face_%d_%d'):format(frame, sign.count or 1, slot.number))
    return one and two and three
end

-- To where the numbers of the sign say. Only the see-through one ever moves.
function Board.move(sign)
    local share = Objects.SIZES[sign.size].share
    local function to(object, up)
        if not object or not DoesEntityExist(object) then return end        -- another script has deleted it, and the next look around makes a new one
        SetEntityCoordsNoOffset(object, sign.x, sign.y, sign.z + up, false, false, false)
        SetEntityRotation(object, 0.0, 0.0, sign.h, 2, true)
    end
    for n, object in pairs(sign.parts or {}) do to(object, n == 1 and 0.0 or (Objects.TOP - (n - 2) * Objects.STEP) * share) end
    to(sign.face, 0.0)
end

-- One of the four copies.
local function slotFor(station)
    for n = 1, Objects.COPIES do
        slots[n] = slots[n] or { number = n }
        if not slots[n].station then
            slots[n].station, station.slot = station, slots[n]
            return
        end
    end
end
local function free(station)
    if not station.slot then return end
    station.slot.station, station.slot.fresh, station.slot = nil, nil, nil              -- whoever has it next puts the pictures there again, to be safe
end

-- First the pictures, then the objects: a sign never shows what another one has shown before. Returns when the next picture is due, or nothing if a file is
-- still missing.
local function shine(station, bright)
    local slot, dict = station.slot, Objects.FACE .. station.slot.number
    if not original(dict) then return nil end
    if not slot.fresh then
        if drawn then return 0 end                     -- another station's turn
        if not slot.exchanged then for _, list in ipairs({ Objects.LED, Objects.NAMES }) do for _, it in ipairs(list) do picture(it[1] .. slot.number, it[2], it[3]) end end end
        slot.fresh, slot.exchanged = true, true
        for _, list in ipairs({ Objects.LED, Objects.NAMES }) do for _, it in ipairs(list) do AddReplaceTexture(dict, it[1], FOLDER, it[1] .. slot.number) end end
    end
    if not name(station, bright) then return 0 end
    local rest, waits = show(station, bright), false
    for _, sign in ipairs(station.near) do
        if sign.face and not DoesEntityExist(sign.face) then sign.face = nil end
        if not sign.face then
            local face = ('gi0_price_%s_face_%d_%d'):format(sign.size, sign.count, slot.number)
            if loaded(face) then sign.face = make(face, sign.x, sign.y, sign.z, sign.h) else waits = true end
        end
    end
    return not waits and rest or nil
end

-- Files are still on their way: look again soon, or after a while less often, because the first download can take its time.
-- Is all there, the game may forget the models that no sign shows any more.
local function patience(due)
    if due then
        since = since or GetGameTimer()
        return GetGameTimer() - since < 5000 and 50 or 500
    end
    since = nil
    if next(missing) then return 1000 end              -- something may still be on its way: what we have asked for stays asked for
    for hash in pairs(held) do
        if HasModelLoaded(hash) then                   -- one that is still on its way is wanted for the other size, see Board.there
            SetModelAsNoLongerNeeded(hash)
            held[hash] = nil
        end
    end
    return 1000
end

-- One look around: what comes near, what goes, which stations shine, what they show. It never waits. What is not ready yet comes with one of the next looks.
-- Returns after how many milliseconds the next look is due.
local function look()
    local eye, bright = GetFinalRenderedCamCoord(), brightness()
    local rest, closest, near, due = 1000, math.huge, {}, false
    drawn = false
    for _, station in pairs(stations) do station.near, station.away = nil, math.huge end
    for _, sign in pairs(signs) do
        local station, reach = stations[sign.station], Objects.SIZES[sign.size].reach + 10
        local away = sign.ghost and 0.0 or math.sqrt((eye.x - sign.x) ^ 2 + (eye.y - sign.y) ^ 2 + (eye.z - sign.z) ^ 2)
        closest = math.min(closest, away)
        if sign.parts and not whole(sign) then clear(sign) end
        if not station or away >= (sign.parts and reach * EDGE or reach) then
            if sign.parts then clear(sign) end
        else
            if sign.parts and sign.count ~= #station.lines then clear(sign) end
            if not sign.parts then build(sign, #station.lines) end
            if sign.parts then
                if not station.near then station.near, near[#near + 1] = {}, station end
                station.near[#station.near + 1], station.away = sign, math.min(station.away, away)
            else
                due = due or not lacks('gi0_price_' .. sign.size)
            end
        end
    end

    for _, slot in pairs(slots) do                     -- also what a station had that is gone by now, as the one of the see-through sign
        local his = slot.station
        if his and (not his.near or stations[his.id] ~= his) then free(his) end
    end
    table.sort(near, function(a, b) return a.away - (a.slot and AHEAD or 0) < b.away - (b.slot and AHEAD or 0) end)
    for n = #near, Objects.COPIES + 1, -1 do
        for _, sign in ipairs(near[n].near) do darken(sign) end
        free(near[n])
        near[n] = nil
    end
    for _, station in ipairs(near) do
        if not station.slot then slotFor(station) end
        local wait = shine(station, bright)
        rest = math.min(rest, wait or 1000)
        due = due or not wait or wait == 0
    end
    if closest < 40 then Board.visit() end
    return math.max(0, math.min(rest, patience(due), closest < 60 and 250 or closest < 400 and 500 or 1000))
end

-- Starts the looks, or lets the next one come at once. They end by themselves when there is no sign any more.
local shift = 0
function wake()
    shift = shift + 1
    local mine = shift
    CreateThread(function()
        while shift == mine and next(signs) do Wait(look()) end
    end)
end
Board.wake = wake

-- What the server says ----------------------------------------------------------------------------------------------------------

local function takeStation(data)
    local station = stations[data.id] or {}
    stations[data.id] = station
    station.id, station.x, station.y, station.z, station.prices = data.id, data.x, data.y, data.z, data.prices
    station.lines = linesOf(station)
end

-- A sign of the map with painted prices that stood here before (stations.lua, "hides"). It goes while ours is there. Signs of scripts stay.
local function hide(sign, on)
    if not sign.hides then return end
    if on then CreateModelHideExcludingScriptObjects(sign.x, sign.y, sign.z, HIDE, joaat(sign.hides), true)
    else RemoveModelHide(sign.x, sign.y, sign.z, HIDE, joaat(sign.hides), false) end
end

local function takeSign(data)
    if signs[data.id] then clear(signs[data.id]) else hide(data, true) end
    signs[data.id] = data
end
local function forget(id)
    clear(signs[id])
    hide(signs[id], false)
    signs[id] = nil
end

local heard                                            -- the server has told him all signs
RegisterNetEvent('gi0rgi0_pricesign:list', function(language, list, places)
    heard, Board.language, labels = true, language, {}
    for id, sign in pairs(signs) do if not sign.ghost then forget(id) end end
    for _, slot in pairs(slots) do slot.named = nil end
    for id, station in pairs(stations) do
        free(station)
        stations[id] = nil
    end
    for _, station in ipairs(places) do takeStation(station) end
    for _, sign in ipairs(list) do takeSign(sign) end
    wake()
    Board.words()
end)

-- station: the one that it belongs to. If a sign goes, only the id of its station, and only if that one goes with it.
RegisterNetEvent('gi0rgi0_pricesign:sign', function(id, sign, station)
    if sign then
        takeStation(station)
        takeSign(sign)
    else
        if signs[id] then forget(id) end
        if stations[station] then
            free(stations[station])
            stations[station] = nil
        end
    end
    wake()
end)

-- New prices: the digits run to them, at the same time for everybody.
RegisterNetEvent('gi0rgi0_pricesign:prices', function(news)
    for id, prices in pairs(news) do
        local station = stations[id]
        if station then
            local from = {}                            -- from where they are: they may still run to the price before
            for fuel, price in pairs(station.prices) do from[fuel] = running(station, fuel, price) end
            station.old, station.since, station.prices = from, GetGameTimer(), prices
            station.lines = linesOf(station)
        end
    end
    wake()
end)

RegisterNetEvent('gi0rgi0_pricesign:text', function(text) Board.tell(text) end)

-- Questions to the server, one of each kind at a time. Returns nothing when all is well, or why not (and something that belongs to it).
local open = {}
function Board.ask(what, ...)
    local mine
    for _ = 1, 3 do
        mine = {}
        open[what] = mine
        local ends = GetGameTimer() + 5000
        TriggerServerEvent('gi0rgi0_pricesign:' .. what, ...)
        while not mine.told and GetGameTimer() < ends do Wait(0) end
        open[what] = nil
        if mine.why ~= 'quick' then break end
        Wait(700)                                      -- the server takes one action at a time: he need not know
    end
    if not mine.told then return 'failed' end
    return mine.why, mine.more
end

RegisterNetEvent('gi0rgi0_pricesign:answer', function(what, why, more)
    if open[what] then
        open[what].told, open[what].why, open[what].more = true, why, more
    elseif why then
        Board.say(why, more)                           -- nobody waits for it: the command
    end
end)

-- One thing at a time. Whatever goes wrong on the way, afterwards the player is free again.
function Board.during(what, ...)
    if Board.busy then return end
    Board.busy = true
    local ok, problem = pcall(what, ...)
    Board.busy = false
    if not ok then print('^1' .. tostring(problem) .. '^7') end
end

-- FiveM's server throws events away when very many come at once, and then nobody would answer: without the list he sees no sign.
CreateThread(function()
    repeat
        TriggerServerEvent('gi0rgi0_pricesign:hello')
        Wait(10000)
    until heard
end)

-- What a vehicle takes, and what it costs here. For petrol scripts that ask the sign (pump.lua) ---------------------------------------

local ELECTRIC = {}                                    -- for games before build 3258, which do not know it themselves
for _, name in ipairs({ 'airtug', 'buffalo5', 'caddy', 'caddy2', 'caddy3', 'coureur', 'cyclone', 'cyclone2', 'dilettante', 'dilettante2', 'envisage', 'imorgon', 'inductor', 'inductor2',
    'iwagen', 'khamelion', 'neon', 'omnisegt', 'pipistrello', 'powersurge', 'raiden', 'rcbandito', 'surge', 'tezeract', 'virtue', 'vivanite', 'voltic', 'voltic2' }) do ELECTRIC[joaat(name)] = true end

local function takes(vehicle)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return nil end
    local model = modelOf(vehicle)
    local ok, own = pcall(function() return model and GetIsVehicleElectric(model) end)
    if ELECTRIC[model or 0] or ok and (own == 1 or own == true) then return 'electric' end
    return Prices.takes[GetVehicleClass(vehicle)] or 'regular'
end

-- Some petrol scripts work out the money on the server, so it has to know this too. We say it until the server has heard it, or he would pay for another kind.
local told, saying                                     -- what the server has understood, and what we have said last
RegisterNetEvent('gi0rgi0_pricesign:takes', function(fuel) told = fuel end)
local function tell(fuel)
    saying = fuel
    CreateThread(function()
        repeat
            TriggerServerEvent('gi0rgi0_pricesign:takes', fuel)
            Wait(1000)
        until told == fuel or saying ~= fuel
    end)
end

-- The price at the station where he is, for this vehicle or the last one he has driven. kind: the price of this kind of petrol, or of anything but electricity (false).
-- What comes back is false where there is no station, or if it does not have this kind. The server looks for the station in the same way (pumps in server.lua).
exports('Price', function(vehicle, kind)
    local ped = PlayerPedId()
    local me, best, metres = GetEntityCoords(ped), nil, Prices.HERE
    local function near(it, station)
        local away = math.sqrt((me.x - it.x) ^ 2 + (me.y - it.y) ^ 2 + (me.z - it.z) ^ 2)
        if away < metres then best, metres = station, away end
    end
    for _, station in pairs(stations) do near(station, station) end
    for _, sign in pairs(signs) do if not sign.ghost then near(sign, stations[sign.station]) end end
    if not best then return false end
    if kind then return best.prices[Prices.fuel(kind) or ''] or false end
    local fuel = takes(vehicle or GetVehiclePedIsIn(ped, true))
    if kind == false then return fuel ~= 'electric' and best.prices[fuel or ''] or best.prices.regular or false end
    if fuel ~= saying then tell(fuel) end
    return best.prices[fuel or ''] or best.prices.regular or best.lines[1].price or false
end)

-- The end ------------------------------------------------------------------------------------------------------------------------

-- The game crashes when a script goes while one of its objects still stands near the player. So all of them go first.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    shift = shift + 1
    for _, sign in pairs(signs) do
        clear(sign)
        hide(sign, false)
    end
    local ours = {}
    for size in pairs(Objects.SIZES) do
        for _, part in ipairs({ '', '_row' }) do ours[joaat('gi0_price_' .. size .. part)] = true end
        for rows = 1, Objects.ROWS do for copy = 1, Objects.COPIES do ours[joaat(('gi0_price_%s_face_%d_%d'):format(size, rows, copy))] = true end end
    end
    for _, object in ipairs(GetGamePool('CObject')) do
        if ours[modelOf(object) or 0] then
            SetEntityAsMissionEntity(object, true, true)
            DeleteEntity(object)
        end
    end
    for _, slot in pairs(slots) do
        if slot.exchanged then
            for _, list in ipairs({ Objects.LED, Objects.NAMES }) do for _, it in ipairs(list) do RemoveReplaceTexture(Objects.FACE .. slot.number, it[1]) end end
        end
    end
    if head then for _, it in ipairs({ 'gi0_head', 'gi0_head_far' }) do RemoveReplaceTexture(Objects.HEAD, it) end end
    for dict in pairs(originals) do SetStreamedTextureDictAsNoLongerNeeded(dict) end
end)
