-- Shows the flash mobs to this player. The server says which ones there are, who dances and with which bar the move changes. Here the people appear (crew.lua), he
-- himself dances along (dance.lua), and the music plays (sound.lua). While none is near nothing runs here.

-- For the other files. mobs: [number] = flash mob, as the server sends it, with away = metres from here. world: in which one he is (routing bucket)
Flash = { mobs = {}, language = 'en', world = 0 }

local SEE, EDGE = 140.0, 1.15                          -- metres. What is there goes a little later than it comes, so that nothing flickers at the edge

local mobs = Flash.mobs
local wake

-- Words --------------------------------------------------------------------------------------------------------------------------

-- If a translation has a mistake in its percent sign ("% s"), the English text takes its place. The server console names it at the start.
function Flash.text(key, ...)
    local text = (Texts[Flash.language] or {})[key] or Texts.en[key] or key
    if select('#', ...) == 0 then return text end
    for _, try in ipairs({ text, Texts.en[key] }) do
        local ok, done = pcall(string.format, try, ...)
        if ok then return done end
    end
    return text
end

-- A short line in the game's own style, above the map
function Flash.say(key, ...)
    AddTextEntry('gi0_flashmob_say', Flash.text(key, ...))
    BeginTextCommandThefeedPost('gi0_flashmob_say')
    EndTextCommandThefeedPostTicker(false, false)
end

function Flash.id() return GetPlayerServerId(PlayerId()) end

-- Down or handcuffed: on QBCore and Qbox that is an animation, and for the game he is alive and free. They tell his game about every change, QBCore
-- since 2026 with an event of another name. ESX and ars_ambulancejob write it into his state.
local his = {}
local function hear(about) his = type(about) == 'table' and about or {} end
RegisterNetEvent('QBCore:Player:SetPlayerData', function(data) hear(type(data) == 'table' and data.metadata) end)
RegisterNetEvent('QBCore:Client:OnPlayerUpdated', function(what, value)
    if what == 'metadata' then hear(value) elseif what == 'all' then hear(type(value) == 'table' and value.metadata) end
end)

-- Why he cannot dance right now, or nothing.
function Flash.unable(ped)
    if IsPedInAnyVehicle(ped, false) then return 'in_vehicle' end
    if IsPedDeadOrDying(ped, true) or IsPedCuffed(ped) or his.isdead or his.inlaststand or his.ishandcuffed then return 'not_now' end
    local state = LocalPlayer.state
    if state.isDead or state.dead then return 'not_now' end
    if IsPedSwimming(ped) then return 'in_water' end
    if IsPedFalling(ped) or IsPedRagdoll(ped) or IsPedClimbing(ped) or IsPedInCombat(ped, 0) then return 'not_now' end
end

-- What goes on around him --------------------------------------------------------------------------------------------------------

-- One look around: what comes near, and what goes. Returns after how many milliseconds the next look is due.
local function look()
    local me, closest = GetEntityCoords(PlayerPedId()), math.huge
    for _, mob in pairs(mobs) do
        mob.away = mob.world == Flash.world and math.sqrt((me.x - mob.x) ^ 2 + (me.y - mob.y) ^ 2 + (me.z - mob.z) ^ 2) or math.huge
        closest = math.min(closest, mob.away)
        if mob.shown and mob.away > SEE * EDGE then Crew.hide(mob) elseif not mob.shown and mob.away < SEE then Crew.show(mob) end
    end
    if closest < Config.Reach * 1.5 + 30.0 then Sound.run() end
    if closest < 40.0 then Dance.near(me) end
    return closest < 60.0 and 250 or closest < 300.0 and 500 or 1500
end

-- Starts the looks, or lets the next one come at once. They end by themselves when the last flash mob has gone.
local shift = 0
function wake()
    shift = shift + 1
    local mine = shift
    CreateThread(function() while shift == mine and next(mobs) do Wait(look()) end end)
end

-- What the server says ----------------------------------------------------------------------------------------------------------

local function take(data)
    local before = mobs[data.id]
    local mob = before or {}
    for key, value in pairs(data) do if key ~= 'crew' and key ~= 'people' and key ~= 'track' then mob[key] = value end end
    mob.track, mob.crew, mob.people = Tracks[data.track], {}, {}
    for _, entry in ipairs(data.crew or {}) do mob.crew[entry[1]] = entry[2] end
    for _, player in ipairs(data.people or {}) do mob.people[player] = true end
    mobs[data.id] = mob
    if before and mob.shown then Crew.again(mob) end
    return mob
end

local function drop(mob)
    mobs[mob.id] = nil
    Dance.gone(mob)
    Street.gone(mob)
    Crew.leave(mob)                                    -- its people go on with their day
end

-- The songs come in pieces, and then everything else. If a piece is missing he asks once more.
RegisterNetEvent('gi0rgi0_flashmob:songs', function(from, songs) for n, song in ipairs(songs) do Tracks[from + n - 1] = song end end)

local heard = false
RegisterNetEvent('gi0rgi0_flashmob:list', function(language, count, list, world)
    if #Tracks < count then return end
    heard, Flash.language, Flash.world = true, language, world
    local before = {}
    for _, mob in pairs(mobs) do before[#before + 1] = mob end
    for _, mob in ipairs(before) do drop(mob) end
    for _, data in ipairs(list) do take(data) end
    Dance.words()
    Clock.ask(true)                                    -- now, so that the time is known when the first one begins
    wake()
end)

RegisterNetEvent('gi0rgi0_flashmob:world', function(world)
    Flash.world = world
    wake()
end)

RegisterNetEvent('gi0rgi0_flashmob:mob', function(id, data)
    if not data then
        if mobs[id] then drop(mobs[id]) end
    else
        local new = not mobs[id]
        local mob = take(data)
        if new then
            Clock.ask()
            if mob.player == Flash.id() then
                if Menu.answered(mob) == 'never' then return TriggerServerEvent('gi0rgi0_flashmob:stop', id) end        -- he has closed the menu in the meantime. It ends before the first beat
                Dance.begin(mob)
            end
        end
        Street.began(mob)
        TriggerEvent('gi0rgi0_flashmob:here', id, mob.player or 0)             -- for other scripts of the owner
    end
    wake()
end)

RegisterNetEvent('gi0rgi0_flashmob:dances', function(id, player, on)
    local mob = mobs[id]
    if not mob then return end
    mob.people[player] = on and true or nil
    if player == Flash.id() then if on then Dance.begin(mob) else Dance.gone(mob) end end
end)

RegisterNetEvent('gi0rgi0_flashmob:moves', function(id, moves) if mobs[id] then mobs[id].moves = moves end end)

RegisterNetEvent('gi0rgi0_flashmob:crew', function(id, n, one)
    local mob = mobs[id]
    if not mob then return end
    mob.crew[n] = one
    if mob.shown then Crew.comes(mob, n) end
end)

RegisterNetEvent('gi0rgi0_flashmob:last', function(id, bar, how)
    local mob = mobs[id]
    if not mob then return end
    mob.last, mob.over = bar, how
    Sound.ends(mob)
end)

RegisterNetEvent('gi0rgi0_flashmob:no', function(key, ...)
    if not Menu.answered(nil, Flash.text(key, ...)) then Flash.say(key, ...) end
end)

RegisterNetEvent('gi0rgi0_flashmob:volume', function(value)
    if value then Sound.set(value / 100) end
    Flash.say('volume_is', math.floor(Sound.volume * 100 + .5))
end)

-- The server does not answer the same player twice within three seconds.
CreateThread(function()
    repeat
        TriggerServerEvent('gi0rgi0_flashmob:hello')
        Wait(8000)
    until heard
end)

-- For other scripts in the player's game: the number of the flash mob in which he dances right now, or false.
exports('Dancing', function() return Dance.where() or false end)

-- Is this person one of the dancers? For scripts that take whoever is nearest on the street.
exports('IsDancer', function(ped)
    for _, mob in pairs(mobs) do for _, body in pairs(mob.bodies or {}) do if body.ped == ped then return true end end end
    return false
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    shift = shift + 1
    Menu.stop()
    Dance.stop()
    Street.stop()
    for _, mob in pairs(mobs) do Crew.hide(mob) end
    Crew.stop()
    Sound.stop()
end)
