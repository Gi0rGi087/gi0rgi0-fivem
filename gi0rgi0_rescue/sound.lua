-- Our own sounds. The page of this script plays them and not the game: the game has room for a few sound files only, for all scripts of a server together, and
-- whichever comes too late is silent. Here is worked out how loud a sound is and from which side it comes, html/sound.js does the rest.

Sound = { loud = 1.0 }

local NEAR = 1.5                                       -- metres: up to here it has its full loudness, if the script does not say otherwise
local AGAIN = 100                                      -- milliseconds: so often a sound that is playing is told where it is now
local LONGEST = 30000                                  -- milliseconds: if the page never says that it is over

local playing, last, awake = {}, 0, false              -- playing[number] = { at = place or entity, range, more, ends }

local function place(at)
    if type(at) ~= 'number' then return at end
    return DoesEntityExist(at) and GetEntityCoords(at) or nil
end

-- What the player has chosen for effects in the settings of the game, 0 to 1
local function chosen()
    local level = GetProfileSetting(300)
    return type(level) == 'number' and level >= 0 and level <= 10 and level / 10 or 1.0
end

-- Whether a wall is in between. The two questions to the game err in different ways: the first counts the pavement as part of the shop behind it, the second knows
-- a room only near the player. A wall that is not there is worse than a missing one, so both have to say it.
local function apart(ped, at)
    local mine = GetInteriorFromEntity(ped)
    return mine ~= GetInteriorAtCoords(at.x, at.y, at.z) and mine ~= GetInteriorFromCollision(at.x, at.y, at.z)
end

-- How loud (0 to 1), from which side (-1 left to 1 right), and whether a wall is in between. Nothing if it is too far away.
local function heard(at, range, more)
    local near = more.near or NEAR
    local ped, eye, turn = PlayerPedId(), GetFinalRenderedCamCoord(), math.rad(GetFinalRenderedCamRot(2).z)
    local way = at - eye
    local metres = math.min(#way, #(at - GetEntityCoords(ped)))
    if metres >= range then return end
    local loud = (metres <= near and 1.0 or (near / metres) ^ .8) * math.min(1.0, (range - metres) / (range * .4)) * Sound.loud * chosen()
    local side = #way > .1 and (way.x * math.cos(turn) + way.y * math.sin(turn)) / #way * math.min(1.0, metres / 3.0) or 0.0
    local room = not more.open and apart(ped, at)
    return loud * (room and .5 or 1.0), side, room
end

local function follow()
    if awake then return end
    awake = true
    CreateThread(function()
        while next(playing) do
            Wait(AGAIN)
            for number, one in pairs(playing) do
                local at = place(one.at)
                if not at or GetGameTimer() > one.ends then
                    Sound.stop(number)
                else
                    local loud, side, room = heard(at, one.range, one.more)
                    SendNUIMessage({ sound = 'move', number = number, loud = loud or 0, side = side or 0, dull = room or false })
                end
            end
        end
        awake = false
    end)
end

-- The page fetches these, so that the first one comes without a delay. Names = files in html/sounds
function Sound.prepare(...) SendNUIMessage({ sound = 'load', names = { ... } }) end

-- at = a place, or an entity that it stays with. range = metres. Returns a number for Sound.stop, or nothing if nobody can hear it here.
-- more, all of it optional: near = metres up to which it has its full loudness, for a loud thing; open = no wall is ever in between; exact = for music, always at the
-- same speed (the others differ by up to 3 %, no two strokes of a pen sound alike).
function Sound.play(name, at, range, endless, more)
    local where = place(at)
    if not where then return end
    range, more = range or 20.0, more or {}
    local loud, side, room = heard(where, range, more)
    if not loud and not endless then return end
    last = last + 1
    playing[last] = { at = at, range = range, more = more, ends = GetGameTimer() + (endless and math.huge or LONGEST) }
    SendNUIMessage({ sound = 'play', name = name, number = last, loud = loud or 0, side = side or 0, dull = room or false, endless = endless or false, exact = more.exact or false })
    follow()
    return last
end

function Sound.stop(number)
    if not number or not playing[number] then return end
    playing[number] = nil
    SendNUIMessage({ sound = 'stop', number = number })
end

-- The page says that one is over, and how it went. Our tests listen to the event.
RegisterNUICallback('sounded', function(data, answer)
    answer({})
    if type(data) ~= 'table' then return end
    playing[data.number or 0] = nil
    TriggerEvent(GetCurrentResourceName() .. ':sounded', data)
end)
