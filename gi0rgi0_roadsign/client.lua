-- Shows the signs to this player. The server says which ones there are; here they become objects, and their text a picture on the panel.
-- Objects stand only near him. The nearest eight signs within 150 metres shine, the others stay dark. While no sign stands, nothing runs here.

Board = { signs = {}, language = 'en', busy = false }  -- for near.lua, place.lua and panel.lua. signs.ghost is the see-through sign of panel.lua
Board.kinds = {
    trailer = { body = 'gi0_sign_trailer', led = 'gi0_sign_led_big_' },
    tripod = { body = 'gi0_sign_tripod', led = 'gi0_sign_led_small_' },
}

local BODY, LIGHT, EDGE = 250.0, 150.0, 1.04           -- metres. What is there goes a little later than it comes, so that nothing flickers at the edge
local NEAR, MARGIN = 25.0, 1.5                         -- up to here every LED is a round point, from here on a full square: easier to read from afar
local SLOTS, AHEAD = 8, 10.0                           -- so many signs shine. Another one must be so much nearer to take the place of one that does
local PAGE = math.floor(Config.PageTime * 1000)        -- milliseconds, as all of these:
local FLASH, LIT, RUN, START = 1000, 650, 350, 400     -- one flash, how long it is on, one step of a running arrow, all LEDs on after the start
local NIGHT = Config.Night
local WIDE, HIGH = Picture.WIDE * Picture.POINT, Picture.HIGH * Picture.POINT                               -- pixels of a picture
-- The folder of our pictures. A new name for every start: FiveM keeps the old folder until the player leaves, and lets nobody put anything into it again.
local FOLDER = 'gi0_roadsign_' .. GetGameTimer()
local MOST = 32                                        -- pictures that are kept because they come again, 663 KB each: a running arrow has four, on eight signs

local slow = Config.SlowTraffic or { radius = 0 }
local SLOW = { radius = (tonumber(slow.radius) or 45) + 0.0, speed = math.max(1, tonumber(slow.speed) or 30) / 3.6 }        -- metres, metres per second
Board.slows = SLOW.radius > 0

local signs, slots = Board.signs, {}                   -- slots[1 to 8]: a panel of our own, with the sign that has it right now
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

-- A short line in the game's own style, above the map
function Board.say(key, ...)
    AddTextEntry('gi0_sign_say', Board.text(key, ...))
    BeginTextCommandThefeedPost('gi0_sign_say')
    EndTextCommandThefeedPostTicker(false, false)
end

-- Models -------------------------------------------------------------------------------------------------------------------------

local UNKNOWN = 'The game does not know the object'
local PATIENCE, LATER = 60000, 30000                   -- after so many milliseconds the console says that a file is missing; from then on we look for it only so often
local missing, complained = {}, false                  -- files that have not come, and when we last looked for them
local asked, held, since = {}, {}, nil                 -- when we asked for a file; models that we hold until all signs are built; since when something is due

local function gone(name) return missing[name] ~= nil and GetGameTimer() - missing[name] < LATER end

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
    if gone(name) then return false end
    local hash = joaat(name)
    if not IsModelInCdimage(hash) then
        if late(name) then give(name, UNKNOWN) end
    elseif HasModelLoaded(hash) then
        return true
    else
        RequestModel(hash)
        held[hash] = true
    end
    return false
end

-- FiveM exchanges a picture only while the original is in memory, and the exchange is lost when that one leaves. So the original is loaded first,
-- and it stays until the script stops. The game is asked for it even if it is there already: then it came with an object, and it would go with it.
local function exchanged(slot, name)
    if slot.pictures[name] then return true end
    RequestStreamedTextureDict(name, false)
    if HasStreamedTextureDictLoaded(name) then
        AddReplaceTexture(name, 'gi0_led', FOLDER, slot.name)
        slot.pictures[name] = true
        return true
    end
    if late(name) then give(name, 'The game does not get the picture of the object') end
    return false
end

-- A local object: only this player's game has it. nil = no room for it right now.
local function make(name, sign)
    local object = CreateObjectNoOffset(joaat(name), sign.x, sign.y, sign.z, false, false, false)
    if object == 0 then return nil end
    SetEntityRotation(object, sign.rx, sign.ry, sign.rz, 2, true)
    FreezeEntityPosition(object, true)
    return object
end

local function delete(object)
    if object and DoesEntityExist(object) then DeleteEntity(object) end
end

-- Is this kind of sign installed? If not, the console says so. The player has been in the game for a while when somebody asks this.
function Board.installed(kind)
    local name = Board.kinds[kind].body
    if IsModelInCdimage(joaat(name)) then return true end
    give(name, UNKNOWN)
    return false
end

-- What a sign shows --------------------------------------------------------------------------------------------------------------

-- Every page gets a name. Two signs with the same text, one for each direction, share their pictures.
local function dress(sign)
    sign.names, sign.changes = {}, sign.flash or #sign.pages > 1
    for n, page in ipairs(sign.pages) do
        page.colour = sign.colour
        sign.names[n] = table.concat({ sign.colour, page.arrow or '', table.unpack(page.lines) }, '\n')
        sign.changes = sign.changes or Picture.steps(page) > 1
    end
end
Board.dress = dress

-- What stands on a sign at this moment: the name of the picture, the page and the step to draw it from, and for how many milliseconds it stays.
-- All players see the same, because the network clock is the same for all of them.
local function moment(sign)
    if sign.refused then return 'full red', 'red', nil, 1000 end             -- it cannot stand there (place.lua)
    local start = sign.start and sign.start + START - GetGameTimer() or 0
    if start > 0 then return 'full ' .. sign.colour, sign.colour, nil, start end

    local time, n, rest = GetNetworkTime(), 1, 1000
    if #sign.pages > 1 then n, rest = time // PAGE % #sign.pages + 1, PAGE - time % PAGE end
    if sign.flash then
        local at = time % FLASH
        if at >= LIT then return 'dark', {}, 0, math.min(rest, FLASH - at) end
        rest = math.min(rest, LIT - at)
    end
    local page, step = sign.pages[n], 0
    local steps = Picture.steps(page)
    if steps > 1 then step, rest = time // RUN % steps, math.min(rest, RUN - time % RUN) end
    return sign.names[n] .. '\n' .. step, page, step, rest
end

local kept, drawn = {}, false                          -- [name] = { bytes, when it was used }; has this frame drawn a picture?
local fill = ''                                        -- zeros for the end of each row: some graphics cards want longer rows than ours

local function draw(field, near, bright)
    local bytes = Picture.bytes(field, near, bright)
    if fill == '' then return bytes end
    local rows, long = {}, WIDE * 4
    for y = 1, HIGH do rows[y] = bytes:sub((y - 1) * long + 1, y * long) end
    return table.concat(rows, fill) .. fill
end

local function keep(name, bytes)
    local count, oldest = 0, nil
    for other, picture in pairs(kept) do
        count = count + 1
        if not oldest or picture.used < kept[oldest].used then oldest = other end
    end
    if count >= MOST then kept[oldest] = nil end
    kept[name] = { bytes = bytes, used = GetGameTimer() }
end

-- Pictures that nobody has needed for a while: their signs are far away or show something else.
local function tidy()
    local now = GetGameTimer()
    for name, picture in pairs(kept) do
        if now - picture.used > 3 * PAGE + 5000 then kept[name] = nil end
    end
end

-- By day as bright as possible, by night about half, in between something in between.
local function brightness()
    local hour = GetClockHours() + GetClockMinutes() / 60
    if hour >= 7 and hour < 20 then return 1.0 end
    if hour < 6 or hour >= 21 then return NIGHT end
    return (1 + NIGHT) / 2
end

-- Puts the right picture on the panel of a sign. Returns after how many milliseconds the next one is due, or 0 if another frame has to draw it:
-- a picture takes 2 ms, so there is only one in a frame.
local function show(sign, bright)
    local slot = sign.slot
    slot.near = sign.away < NEAR + (slot.near and MARGIN or -MARGIN)
    local name, page, step, rest = moment(sign)
    name = ('%s\n%s%.2f'):format(name, slot.near and 'near' or 'far', bright)
    if slot.shown == name then return rest end

    local picture = kept[name]
    local bytes = picture and picture.bytes
    if picture then
        picture.used = GetGameTimer()
    else
        if drawn then return 0 end
        drawn = true
        bytes = draw(step and Picture.field(page, step) or Picture.full(page), slot.near, bright)
        if sign.changes then keep(name, bytes) end
    end
    SetRuntimeTextureArgbData(slot.texture, bytes, #bytes)
    slot.shown = name
    return rest
end

-- Objects -----------------------------------------------------------------------------------------------------------------------

-- The panel goes, the sign itself stays. Its housing is dark.
local function darken(sign)
    local slot = sign.slot
    if not slot then return end
    delete(slot.object)
    slot.object, slot.sign, slot.shown, sign.slot = nil, nil, nil, nil
end

-- The game's own cars slow down as long as the sign stands near this player.
local function traffic(sign)
    local on = Board.slows and sign.slow and sign.body and not sign.ghost
    if on and not sign.zone then
        sign.zone = AddRoadNodeSpeedZone(sign.x, sign.y, sign.z, SLOW.radius, SLOW.speed, false)
    elseif not on and sign.zone then
        RemoveRoadNodeSpeedZone(sign.zone)
        sign.zone = nil
    end
end

local function build(sign)
    local name = Board.kinds[sign.kind].body
    sign.body = loaded(name) and make(name, sign) or nil
    if not sign.body then return end
    missing[name] = nil
    if sign.ghost then
        SetEntityCollision(sign.body, false, false)
        SetEntityAlpha(sign.body, 153, false)
    else
        Board.offer(sign)
        traffic(sign)
    end
end

local function clear(sign)
    darken(sign)
    if sign.body and not sign.ghost then Board.withdraw(sign) end
    delete(sign.body)
    sign.body = nil
    traffic(sign)
end
Board.clear = clear

-- To where the numbers of the sign say. Only the see-through one ever moves.
function Board.move(sign)
    for _, object in pairs({ sign.body, sign.slot and sign.slot.object }) do
        SetEntityCoordsNoOffset(object, sign.x, sign.y, sign.z, false, false, false)
        SetEntityRotation(object, sign.rx, sign.ry, sign.rz, 2, true)
    end
end

-- One of the eight panels. It gets a picture of its own when it is needed for the first time.
local function panelFor(sign)
    for n = 1, SLOTS do
        local slot = slots[n]
        if not slot then
            slots.folder = slots.folder or CreateRuntimeTxd(FOLDER)
            slot = { number = n, name = 'panel' .. n, pictures = {} }
            slot.texture = CreateRuntimeTexture(slots.folder, slot.name, WIDE, HIGH)
            fill = ('\0'):rep(GetRuntimeTexturePitch(slot.texture) - WIDE * 4)
            slots[n] = slot
        end
        if not slot.sign then
            slot.sign, sign.slot, slot.near = sign, slot, nil
            return
        end
    end
end

-- First the picture, then the object: a panel never shows what it has shown somewhere else before. Returns when the next picture is due, or nothing if
-- a file is still missing.
local function shine(sign, bright)
    local slot = sign.slot
    if slot.object and not DoesEntityExist(slot.object) then slot.object = nil end
    if slot.object then return show(sign, bright) end

    local name = Board.kinds[sign.kind].led .. slot.number
    if gone(name) then return 1000 end
    local there = loaded(name)
    if not exchanged(slot, name) or not there then return gone(name) and 1000 or nil end
    missing[name] = nil
    if sign.fresh then
        if GetGameTimer() - sign.fresh < 5000 then sign.start = GetGameTimer() end      -- it has just been put up: all LEDs light up once
        sign.fresh = nil
    end
    local rest = show(sign, bright)
    if rest == 0 then return 0 end                     -- another frame has to draw it
    slot.object = make(name, sign)
    return slot.object and rest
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
        SetModelAsNoLongerNeeded(hash)
        held[hash] = nil
    end
    return 1000
end

-- One look around: what comes near, what goes, who shines, which page is on. It never waits. What is not ready yet comes with one of the next looks.
-- Returns after how many milliseconds the next look is due.
local function look()
    local eye, bright = GetFinalRenderedCamCoord(), brightness()
    local rest, closest, near, due = 1000, math.huge, {}, false
    drawn = false
    for _, sign in pairs(signs) do
        sign.away = sign.ghost and 0.0 or math.sqrt((eye.x - sign.x) ^ 2 + (eye.y - sign.y) ^ 2 + (eye.z - sign.z) ^ 2)
        closest = math.min(closest, sign.away)
        if sign.body and not DoesEntityExist(sign.body) then clear(sign) end                -- another script has deleted it
        if sign.away >= (sign.body and BODY * EDGE or BODY) then
            if sign.body then clear(sign) end
        else
            local name = Board.kinds[sign.kind].body
            if not sign.body and not gone(name) then
                build(sign)
                due = due or not sign.body and not gone(name)
            end
            if sign.body and sign.away < (sign.slot and LIGHT * EDGE or LIGHT) then
                sign.rank = sign.away - (sign.slot and AHEAD or 0)
                near[#near + 1] = sign
            else
                darken(sign)
            end
        end
    end

    table.sort(near, function(a, b) return a.rank < b.rank end)
    for n = #near, SLOTS + 1, -1 do
        darken(near[n])
        near[n] = nil
    end
    for _, sign in ipairs(near) do
        if not sign.slot then panelFor(sign) end
        local wait = shine(sign, bright)
        rest = math.min(rest, wait or 1000)
        due = due or not wait or wait == 0
    end
    tidy()
    if closest < 40 then Board.visit() end
    return math.min(rest, patience(due), closest < 60 and 250 or closest < LIGHT and 500 or 1000)
end

-- Starts the looks, or lets the next one come at once. They end by themselves when the last sign has gone.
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

-- What the server says is kept as it came: whoever tries out a new text and gives up gets the old one back (Board.restore).
function Board.restore(sign)
    for key, value in pairs(sign.told) do sign[key] = value end
    dress(sign)
    traffic(sign)
end

local function take(data, fresh)
    local sign = signs[data.id] or {}
    signs[data.id], sign.told, sign.fresh = sign, data, fresh and GetGameTimer() or nil
    Board.restore(sign)
end
local heard = false                                    -- has the server answered?
RegisterNetEvent('gi0rgi0_roadsign:list', function(language, list)
    Board.language, heard = language, true
    for id, sign in pairs(signs) do
        if not sign.ghost then
            clear(sign)
            signs[id] = nil
        end
    end
    for _, data in ipairs(list) do take(data) end
    wake()
    Board.words()
end)

RegisterNetEvent('gi0rgi0_roadsign:sign', function(id, data, what)
    if data then
        take(data, what == 'put')
    elseif signs[id] then
        clear(signs[id])
        signs[id] = nil
    end
    wake()
end)

-- Questions to the server, one of each kind at a time. Returns nothing when all is well, or why not (and a number that belongs to it).
local open = {}
function Board.ask(what, ...)
    local mine
    for _ = 1, 3 do
        mine = {}
        open[what] = mine
        local ends = GetGameTimer() + 5000
        TriggerServerEvent('gi0rgi0_roadsign:' .. what, ...)
        while not mine.told and GetGameTimer() < ends do Wait(0) end
        open[what] = nil
        if mine.why ~= 'quick' then break end
        Wait(1000)                                     -- the server takes one action a second: he need not know
    end
    if not mine.told then return 'failed' end
    return mine.why, mine.count
end

RegisterNetEvent('gi0rgi0_roadsign:answer', function(what, why, count)
    if open[what] then
        open[what].told, open[what].why, open[what].count = true, why, count
    elseif why then
        Board.say(why, count)                          -- nobody waits for it: the command, or the key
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

-- FiveM throws events away when very many come at once, and then nobody would answer: without the list he sees no sign and has no key.
CreateThread(function()
    repeat
        TriggerServerEvent('gi0rgi0_roadsign:hello')
        Wait(10000)
    until heard
end)

-- The game crashes when a script goes while one of its objects still stands near the player. So all of them go first.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    shift = shift + 1
    for _, sign in pairs(signs) do clear(sign) end
    local ours = {}
    for _, kind in pairs(Board.kinds) do
        ours[joaat(kind.body)] = true
        for n = 1, SLOTS do ours[joaat(kind.led .. n)] = true end
    end
    for _, object in ipairs(GetGamePool('CObject')) do
        if ours[GetEntityModel(object)] then
            SetEntityAsMissionEntity(object, true, true)
            DeleteEntity(object)
        end
    end
    for n = 1, SLOTS do
        for picture in pairs(slots[n] and slots[n].pictures or {}) do
            RemoveReplaceTexture(picture, 'gi0_led')
            SetStreamedTextureDictAsNoLongerNeeded(picture)
        end
    end
end)
