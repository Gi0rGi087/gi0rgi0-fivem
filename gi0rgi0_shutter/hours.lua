-- Opening hours: a shutter goes up when the shop opens and comes down when it closes. In between everybody may do what he may. Only while a shutter has
-- hours does something run here. The server does not know the hour of the game, every player's game has its own. So it asks a few of them, and the one in
-- the middle counts: from three players on, a single changed game cannot close the shops.

local LOOK, ASKED = 10000, 5                           -- milliseconds between two looks at the clock; at most so many players are asked
local ROOM = 3.0                                       -- metres before and behind a shutter in which no car may stand when it comes down by itself

local AHEAD = tonumber(Config.ClockHours)
if not AHEAD or AHEAD ~= AHEAD or math.abs(AHEAD) > 24 then
    if Config.ClockHours ~= nil then print('Config.ClockHours has a value that means nothing here. It counts as 0.') end
    AHEAD = 0
end

local running, question = false, nil                   -- question: who was asked for the hour of the game, and what they have said
local ingame                                           -- minutes since midnight in the game, or nothing: nobody has said it yet

local function real()
    local now = os.date('*t', os.time() + math.floor(AHEAD * 3600))
    return now.hour * 60 + now.min
end

-- Ask: the answers come back until the next look at the clock.
local function ask()
    local players, asked = GetPlayers(), {}
    question = { asked = asked, said = {} }
    for _ = 1, math.min(ASKED, #players) do
        local player = tonumber(table.remove(players, math.random(#players)))
        asked[player] = true
        TriggerClientEvent('gi0rgi0_shutter:hour', player)
    end
end

RegisterNetEvent('gi0rgi0_shutter:hour', function(minute)
    local player = tonumber(source)
    if not question or not player or not question.asked[player] then return end
    question.asked[player] = nil                       -- everybody has one answer
    if math.type(minute) and minute >= 0 and minute < 1440 then table.insert(question.said, math.floor(minute)) end
end)

local function hear()
    local said = question and question.said or {}
    if #said == 0 then return end
    table.sort(said)
    ingame = said[(#said + 1) // 2]
end

local function open(hours, now)
    if hours.open < hours.close then return now >= hours.open and now < hours.close end
    return now >= hours.open or now < hours.close      -- a bar, over midnight
end

-- Nobody has to be near when the shutter comes down, so no game tells us what stands there. The server knows the places of the cars, but not their size.
local function carInTheWay(sh)
    for _, car in ipairs(GetAllVehicles()) do
        local ok, at = pcall(GetEntityCoords, car)     -- it may be gone since a moment
        if ok then
            local right, behind, up = Moves.seen(sh, at.x, at.y, at.z)
            if math.abs(behind) < ROOM and math.abs(right) < sh.wide / 2 + 1.0 and math.abs(up) < ROOM then return true end
        end
    end
    return false
end

-- One look at the clock. Returns whether there is a shutter with hours at all.
local function look()
    local any, inGame = false, false
    hear()
    for _, sh in ipairs(Shutters.all()) do
        if sh.hours then
            any, inGame = true, inGame or sh.hours.clock == 'game'
            local now = sh.hours.clock == 'real' and real() or sh.hours.clock == 'game' and ingame
            if now then
                local inside = open(sh.hours, now)
                if inside ~= sh.inside then sh.inside, sh.pending = inside, true end
                if sh.pending and not sh.move then     -- something stood in the way? Then once more with the next look
                    if sh.shut == not inside then sh.pending = nil elseif inside or not carInTheWay(sh) then Shutters.move(sh, not inside, 0, true) end
                end
            end
        end
    end
    question = nil
    if inGame then ask() end
    return any
end

local function run()
    if running then return end
    running = true
    CreateThread(function()
        while look() do Wait(LOOK) end
        running, ingame = false, nil
    end)
end

-- server.lua: a shutter was put up or changed.
AddEventHandler('gi0rgi0_shutter:hours', run)
run()
