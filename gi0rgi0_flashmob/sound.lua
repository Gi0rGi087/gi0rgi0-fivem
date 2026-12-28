-- How loud is the music where this player stands? It gets quieter with the distance and duller in a car or in a house, and it comes from the side where the
-- loudspeaker stands. The page plays it (html/music.js). Every player has his own volume, and it stays, also after a restart of the game.

Sound = { volume = 1.0 }                               -- 0 to 1: his own

local LOUD, SHUT, AWAY = 6.0, .5, 1.25                 -- metres up to which it is as loud as it can be; what is left of it in a car or a house; so much farther than it is heard it is loaded
local SIDE = .75                                       -- how much of it comes from one side at most
local STEP = 100                                       -- milliseconds between two looks
local KEY = 'volume'

local on                                               -- the flash mob whose music plays: its number
local told = {}
local broken = {}                                      -- [number of a song] = the game cannot play it

do
    local saved = tonumber(GetResourceKvpString(KEY))
    if saved then Sound.volume = math.max(0.0, math.min(1.0, saved)) end
end
function Sound.set(volume)
    Sound.volume = math.max(0.0, math.min(1.0, volume))
    SetResourceKvp(KEY, ('%.2f'):format(Sound.volume))
end

-- How loud he has the sounds of his game (settings, audio). While he looks at the map the game gets quiet, and so do we.
function Sound.game()
    local level = GetProfileSetting(300)
    return (level >= 0 and level <= 10 and level / 10 or 1.0) * (IsPauseMenuActive() and .25 or 1.0)
end

-- 1 beside the loudspeaker, 0 where it ends
function Sound.fades(metres)
    if metres <= LOUD then return 1.0 end
    return math.max(0.0, (Config.Reach - metres) / (Config.Reach - LOUD)) ^ 1.7
end

-- Is there a wall or a window in between? In a car with a roof and on the other side of the walls of a house.
local function shut(ped, mob)
    local car = GetVehiclePedIsIn(ped, false)
    if car ~= 0 then
        local kind, roof = GetVehicleClass(car), GetConvertibleRoofState(car)
        return not (kind == 8 or kind == 13 or kind == 14 or roof == 2 and IsVehicleAConvertible(car, false))      -- motorbikes, bicycles, boats, and with the roof down
    end
    local mine = GetInteriorFromEntity(ped)
    if mine == 0 then return false end
    return mine ~= GetInteriorAtCoords(mob.x, mob.y, mob.z)
end

-- One look: what should the page play, and how loud?
function Sound.look(mob, now)
    local ped, eye = PlayerPedId(), GetGameplayCamCoord()
    local me = GetEntityCoords(ped)
    local dx, dy = mob.x - me.x, mob.y - me.y
    local metres = math.sqrt(dx * dx + dy * dy + (mob.z + 1.0 - me.z) ^ 2)
    if metres > Config.Reach * AWAY or broken[mob.track.n] then
        if on == mob.id then Sound.stop() end
        return
    end
    local behind = shut(ped, mob)
    local loud = Sound.fades(metres) * Config.Volume / 100 * Sound.volume * Sound.game() * (behind and SHUT or 1.0)
    local turn = math.rad(GetGameplayCamRot(2).z)
    local ex, ey = mob.x - eye.x, mob.y - eye.y
    local away = math.max(.1, math.sqrt(ex * ex + ey * ey))
    local side = (ex * math.cos(turn) + ey * math.sin(turn)) / away * SIDE * math.min(1.0, metres / 10.0)
    if on ~= mob.id then
        if Sound.volume <= 0 or mob.over and now > Plan.at(mob, mob.last) then return end
        on, told = mob.id, { loud = loud, side = side, dull = behind }
        local track = mob.track
        SendNUIMessage({ action = 'play', id = mob.id, track = { n = track.n, file = track.file, first = track.first, bar = Plan.bar(track), bars = track.bars, long = track.steps and track.steps[#track.steps], cut = track.cut }, zero = mob.zero, loud = loud, side = side, dull = behind })
        if mob.stops then Sound.ends(mob) end
    elseif math.abs(loud - told.loud) > .01 or math.abs(side - told.side) > .04 or behind ~= told.dull or loud == 0 and told.loud > 0 then
        told = { loud = loud, side = side, dull = behind }
        SendNUIMessage({ action = 'hear', id = mob.id, loud = loud, side = side, dull = behind })
    end
end

-- With this bar it is over: the record is stopped, and they clap.
function Sound.ends(mob)
    mob.stops = true
    if on == mob.id then SendNUIMessage({ action = 'end', id = mob.id, at = Plan.at(mob, mob.last), claps = mob.over ~= 'shot' and mob.last > 0 and 'applause.ogg' or nil }) end
end

function Sound.stop()
    if not on then return end
    SendNUIMessage({ action = 'stop', id = on })
    on = nil
end

-- Which one is heard? The nearest. Runs as long as one is near.
local running = false
function Sound.run()
    if running then return end
    running = true
    CreateThread(function()
        while true do
            local now, best, found = Clock.now(), math.huge, nil
            for _, mob in pairs(Flash.mobs) do if mob.away and mob.away < best then best, found = mob.away, mob end end
            if not found or best > Config.Reach * AWAY + 30.0 then break end
            if on and on ~= found.id then Sound.stop() end
            if now then Sound.look(found, now) end
            Wait(STEP)
        end
        Sound.stop()
        running = false
    end)
end

-- The page could not play a song. The server hears of it, because the owner looks into its console and not into this one.
function Sound.fails(n, problem)
    if broken[n] then return end
    broken[n] = true
    print(('^1music/%s: %s^7'):format(Tracks[n].file, tostring(problem)))
    TriggerServerEvent('gi0rgi0_flashmob:silent', n, problem == 'there is no such file')
end
RegisterNUICallback('music', function(data, done)
    done({})
    if type(data) ~= 'table' or not data.problem or not Tracks[data.n] then return end
    if on == data.id then on = nil end
    Sound.fails(data.n, data.problem)
end)
