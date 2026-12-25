-- Shows the shutters to this player. The server says which ones there are and when one moves; here they become objects.
-- They hang only near him, and only while one moves something runs in every frame (curtain.lua). While there is no shutter, nothing runs here.

Roll = { all = {}, language = 'en', busy = false }     -- for the other files. all.ghost is the see-through shutter of place.lua

local SEEN, EDGE = 120.0, 1.04                         -- metres. What hangs there goes a little later than it comes, so that nothing flickers at the edge
local WIDTHS, HEIGHTS = { 1.5, 2.5, 4.5, 8.0 }, { 2.4, 4.0 }                 -- metres: the openings that the objects are made for (assets/shutter/build.py)
local MOVE = 'gi0_shutter_move'                        -- the movement of the curtain

local all = Roll.all
local wake

-- Words --------------------------------------------------------------------------------------------------------------------------

-- If a translation has a mistake in its percent sign ("%. 2f"), the English text takes its place. The server console names it at the start.
function Roll.text(key, ...)
    local text = (Texts[Roll.language] or {})[key] or Texts.en[key] or key
    if select('#', ...) == 0 then return text end
    for _, try in ipairs({ text, Texts.en[key] }) do
        local ok, done = pcall(string.format, try, ...)
        if ok then return done end
    end
    return text
end

-- A short line in the game's own style, above the map
function Roll.say(key, ...)
    AddTextEntry('gi0_shutter_say', Roll.text(key, ...))
    BeginTextCommandThefeedPost('gi0_shutter_say')
    EndTextCommandThefeedPostTicker(false, false)
end

-- Files of the game --------------------------------------------------------------------------------------------------------------

local UNKNOWN = 'The game does not know the object'
local PATIENCE, LATER = 60000, 30000                   -- after so many milliseconds the console says that a file is missing; from then on we look for it only so often
local missing, complained = {}, false                  -- files that have not come, and when we last looked for them
local asked, since = {}, nil                           -- when we asked for a file; since when something is due
local held, kept, holds = {}, {}, {}                   -- models that we hold until all is built, and until the script stops; movements and pictures that we hold

function Roll.gone(name) return missing[name] ~= nil and GetGameTimer() - missing[name] < LATER end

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

-- A file that is in memory already may belong to somebody else, or be left over from before this script was restarted. It leaves with him, and with a picture
-- everything goes that was exchanged for it. So the script asks for every file itself, also when it is there, and holds it.
local function hold(name, ask, there, why)
    if not holds[name] then
        holds[name] = true
        ask(name)
    end
    if there(name) then
        missing[name] = nil
        return true
    end
    if not Roll.gone(name) then
        ask(name)
        if late(name) then give(name, why) end
    end
    return false
end

-- Is this model loaded? If not, the game is asked for it, and we look again later. While a player joins, the script may run before the game has
-- heard of our objects at all. keep = the script holds it until it stops. Otherwise until all is built: from then on the objects hold it.
function Roll.loaded(name, keep)
    if Roll.gone(name) then return false end
    local hash = joaat(name)
    if not IsModelInCdimage(hash) then
        if late(name) then give(name, UNKNOWN) end
        return false
    end
    if keep and not kept[hash] then
        kept[hash] = true
        RequestModel(hash)
    end
    if HasModelLoaded(hash) then
        missing[name] = nil
        return true
    end
    RequestModel(hash)
    if not keep then held[hash] = true end
    return false
end

-- A movement, of the curtain or of a person
function Roll.moves(dict) return hold(dict, RequestAnimDict, HasAnimDictLoaded, 'The game does not get the movement') end

-- The empty picture of a coat. Only while it is in memory it can be exchanged for ours.
function Roll.original(name)
    return hold(name, function() RequestStreamedTextureDict(name, false) end, HasStreamedTextureDictLoaded, 'The game does not get the picture of the object')
end

-- Are the shutters installed? If not, the console says so. The player has been in the game for a while when somebody asks this.
function Roll.installed()
    if IsModelInCdimage(joaat('gi0_shutter_steel_1')) then return true end
    give('gi0_shutter_steel_1', UNKNOWN)
    return false
end

-- Objects -----------------------------------------------------------------------------------------------------------------------

-- The one of these sizes that has to be stretched least, and how much.
local function fitting(sizes, metres, more)
    local best, least
    for n, size in ipairs(sizes) do
        local by = (metres + more) / (size + more)
        local much = math.max(by, 1 / by)
        if not least or much < least then best, least = n, much end
    end
    return best, (metres + more) / (sizes[best] + more)
end

-- A local object: only this player's game has it. nil = no room for it right now.
function Roll.make(name, sh)
    local object = CreateObjectNoOffset(joaat(name), sh.x, sh.y, sh.z, false, false, false)
    if object == 0 then return nil end
    SetEntityRotation(object, 0.0, 0.0, sh.turn, 2, true)
    FreezeEntityPosition(object, true)
    SetEntityCollision(object, false, false)
    if sh.ghost then SetEntityAlpha(object, sh.alpha or 170, false) end
    return object
end

function Roll.delete(object)
    if object and DoesEntityExist(object) then DeleteEntity(object) end
end

-- Hangs an object where it belongs and stretches it: so many times as wide and as high. That changes only how it looks, not where one bumps into it.
function Roll.hang(object, sh, right, up, wide, high)
    local x, y, z = Moves.place(sh, right, 0.0, up)
    local c, s = math.cos(math.rad(sh.turn)), math.sin(math.rad(sh.turn))
    SetEntityMatrix(object, -s, c, 0.0, c * wide, s * wide, 0.0, 0.0, 0.0, high, x, y, z)
end

-- What this shutter is made of: name of the object, where it hangs, how much it is stretched.
local function plan(sh)
    local box, wide = fitting(WIDTHS, sh.wide, .22)
    local steel, across = fitting(WIDTHS, sh.wide, .06)
    local rail, high = fitting(HEIGHTS, sh.high, 0)
    return {
        box = { 'gi0_shutter_box_' .. box, 0.0, sh.high, wide, 1.0 },
        left = { 'gi0_shutter_left_' .. rail, -sh.wide / 2, 0.0, 1.0, high },
        right = { 'gi0_shutter_right_' .. rail, sh.wide / 2, 0.0, 1.0, high },
        steel = { 'gi0_shutter_steel_' .. steel, 0.0, sh.high, across, 1.0 },
    }
end

-- All four parts or none, and only when the wall that belongs to it is loaded too: that one has to be there in the moment when it is shut.
-- Returns whether it hangs now.
local function build(sh)
    local wants, ready = plan(sh), Roll.moves(MOVE)
    ready = Roll.loaded(Curtain.wall(sh), true) and ready
    for _, part in pairs(wants) do ready = Roll.loaded(part[1]) and ready end
    if not ready then return false end
    local parts = {}
    for name, part in pairs(wants) do
        parts[name] = Roll.make(part[1], sh)
        if not parts[name] then
            for _, object in pairs(parts) do Roll.delete(object) end
            return false
        end
        if name ~= 'steel' then Roll.hang(parts[name], sh, table.unpack(part, 2)) end
    end
    sh.parts, sh.names = parts, wants
    Curtain.add(sh, 'steel', parts.steel, wants.steel)
    Curtain.look(sh)                                   -- a closed one has its wall at once
    if not sh.ghost then Near.offer(sh) end
    return true
end

local function clear(sh)
    if sh.parts and not sh.ghost then Near.withdraw(sh) end
    Paint.off(sh)
    Curtain.clear(sh)
    for _, object in pairs(sh.parts or {}) do Roll.delete(object) end
    sh.parts = nil
end
Roll.clear = clear

-- The numbers of the see-through shutter have changed: its parts go there. If another size of object fits better now, it is built again.
function Roll.move(sh)
    if not sh.parts then return end
    local wants = plan(sh)
    for name, part in pairs(wants) do
        if part[1] ~= sh.names[name][1] then
            clear(sh)
            return wake()
        end
    end
    sh.names = wants
    for name, part in pairs(wants) do
        if name ~= 'steel' then Roll.hang(sh.parts[name], sh, table.unpack(part, 2)) end
    end
    Curtain.move(sh, wants.steel)
end

local function whole(sh)
    for _, object in pairs(sh.parts) do
        if not DoesEntityExist(object) then return false end
    end
    return true
end

-- Files are still on their way: look again soon, or after a while less often, because the first download can take its time.
-- Is all there, the game may forget the models that nothing is made of any more.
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

-- One look around: what comes near, what goes, which pictures show. It never waits. What is not ready yet comes with one of the next looks.
-- Returns after how many milliseconds the next look is due.
local function look()
    local eye, closest, due = GetFinalRenderedCamCoord(), math.huge, false
    for _, sh in pairs(all) do
        -- to the nearest place of the opening, not to its middle: some are eight metres wide
        local right, behind, up = Moves.seen(sh, eye.x, eye.y, eye.z)
        right, up = math.max(0, math.abs(right) - sh.wide / 2), math.max(0, math.abs(up - sh.high / 2) - sh.high / 2)
        sh.away = math.sqrt(right * right + behind * behind + up * up)
        closest = math.min(closest, sh.away)
        if sh.parts and not whole(sh) then clear(sh) end                      -- another script has deleted something of it
        if sh.away >= (sh.parts and SEEN * EDGE or SEEN) or sh.hidden then
            if sh.parts then clear(sh) end
        elseif not sh.parts then
            due = not build(sh) or due
        else
            Curtain.look(sh)
        end
    end
    due = Paint.look() or due
    if closest < 40 then Near.visit() end
    Curtain.hear(closest)
    return math.min(patience(due), closest < 60 and 250 or 1000)
end

-- Starts the looks, or lets the next one come at once. They end by themselves when the last shutter has gone.
local shift = 0
function wake()
    shift = shift + 1
    local mine = shift
    CreateThread(function()
        while shift == mine and next(all) do Wait(look()) end
        if shift == mine then Curtain.hear(math.huge) end
    end)
end
Roll.wake = wake

-- What the server says ----------------------------------------------------------------------------------------------------------

-- What the server says is kept as it came: whoever tries out another picture and gives up gets the old one back (Roll.restore).
function Roll.restore(sh)
    for _, name in ipairs({ 'colour', 'picture', 'text' }) do sh[name] = sh.told[name] end
    if sh.turn ~= sh.told.turn then
        sh.turn = sh.told.turn
        Roll.move(sh)
    end
end

local function take(data)
    local old = all[data.id]
    if old then clear(old) end                         -- another place or another size: it is built again
    local sh = { told = data, may = old and old.may, asked = nil }
    for key, value in pairs(data) do sh[key] = value end
    all[data.id] = sh
    if data.moving then Curtain.begin(sh, data.shut, data.moving.from, data.moving.by, data.moving.ms) end
end

local heard = false                                    -- has the server answered?
RegisterNetEvent('gi0rgi0_shutter:list', function(language, list, command)
    Roll.language, heard = language, true
    for id, sh in pairs(all) do
        if not sh.ghost then
            clear(sh)
            all[id] = nil
        end
    end
    for _, data in ipairs(list) do take(data) end
    wake()
    Near.words(command)
end)

RegisterNetEvent('gi0rgi0_shutter:shutter', function(id, data)
    if data then
        take(data)
    elseif all[id] then
        clear(all[id])
        all[id] = nil
    end
    wake()
end)

RegisterNetEvent('gi0rgi0_shutter:move', function(id, shut, from, by)
    local sh = all[id]
    if not sh then return end
    sh.told.shut, sh.told.moving = shut, nil
    Curtain.begin(sh, shut, from, by, 0)
    if by == GetPlayerServerId(PlayerId()) then Near.pull(sh) end
end)

-- Every player's game has its own hour. The server asks a few of them because of the opening hours.
RegisterNetEvent('gi0rgi0_shutter:hour', function() TriggerServerEvent('gi0rgi0_shutter:hour', GetClockHours() * 60 + GetClockMinutes()) end)

-- Questions to the server, one of each kind at a time. Returns nothing when all is well, or why not.
local open = {}
function Roll.ask(what, ...)
    local mine
    for _ = 1, 3 do
        mine = {}
        open[what] = mine
        local ends = GetGameTimer() + 5000
        TriggerServerEvent('gi0rgi0_shutter:' .. what, ...)
        while not mine.told and GetGameTimer() < ends do Wait(0) end
        open[what] = nil
        if mine.why ~= 'quick' then break end
        Wait(1000)                                     -- the server takes one action a second: he need not know
    end
    if not mine.told then return 'failed' end
    return mine.why
end

function Roll.answered(what, why)
    if not open[what] then return false end
    open[what].told, open[what].why = true, why
    return true
end

RegisterNetEvent('gi0rgi0_shutter:answer', function(what, why)
    if not Roll.answered(what, why) and why then Roll.say(why) end           -- nobody waits for it: the command
end)

-- One thing at a time. Whatever goes wrong on the way, afterwards the player is free again.
function Roll.during(what, ...)
    if Roll.busy then return end
    Roll.busy = true
    local ok, problem = pcall(what, ...)
    Roll.busy = false
    if not ok then print('^1' .. tostring(problem) .. '^7') end
end

-- FiveM throws events away when very many come at once, and then nobody would answer: without the list he sees no shutter, and walks through those that are shut.
CreateThread(function()
    repeat
        TriggerServerEvent('gi0rgi0_shutter:hello')
        Wait(10000)
    until heard
end)

-- The game crashes when a script goes while one of its objects still stands near the player. So all of them go first.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    shift = shift + 1
    for _, sh in pairs(all) do clear(sh) end
    local ours = {}
    for n = 1, #WIDTHS do ours[joaat('gi0_shutter_box_' .. n)], ours[joaat('gi0_shutter_steel_' .. n)] = true, true end
    for n = 1, #HEIGHTS do ours[joaat('gi0_shutter_left_' .. n)], ours[joaat('gi0_shutter_right_' .. n)] = true, true end
    for _, more in ipairs({ Paint.names(), Curtain.names() }) do
        for _, object in ipairs(more) do ours[joaat(object)] = true end
    end
    for _, object in ipairs(GetGamePool('CObject')) do
        if ours[GetEntityModel(object)] then
            SetEntityAsMissionEntity(object, true, true)
            DeleteEntity(object)
        end
    end
    Paint.stop()
    Curtain.hear(math.huge)
    for hash in pairs(kept) do SetModelAsNoLongerNeeded(hash) end
    RemoveAnimDict(MOVE)
end)
