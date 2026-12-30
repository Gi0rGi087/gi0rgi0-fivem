-- The menu: which song? And before it begins: is there room for a crowd behind him?

Menu = {}

local WAIT = 6000                                      -- milliseconds for the answer of the server

local open = false                                     -- the menu is on the screen
local asks                                             -- he has chosen, and waits for the server: { ends =, sent =, done = }
local never                                            -- he has closed the menu when the server had been asked already: until when its answer can come
local last                                             -- the song that he had last

local WORDS = { 'title', 'choose', 'style', 'unknown', 'volume', 'off', 'start', 'close', 'wait', 'failed' }

local function show(why)
    local songs, texts = {}, {}
    for n, track in ipairs(Tracks) do
        local best = track.drops[1] or track.breaks[1] or 0               -- a sample from there
        songs[n] = { n = n, name = track.name, style = Styles[track.style].label, file = track.file, first = track.first, bar = track.bpm and Plan.bar(track) or 2000, bars = track.bars or false,
            long = track.steps and track.steps[#track.steps], best = track.bpm and Plan.time(track, best * track.beats) or 0,
            artist = track.artist, licence = track.licence, link = track.link, changes = track.changes, colour = Styles[track.style].colour }
    end
    for _, word in ipairs(WORDS) do texts[word] = Flash.text('menu_' .. word) end
    open = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'menu', songs = songs, texts = texts, why = why, volume = Sound.volume, loud = Config.Volume / 100 * Sound.game(), language = Flash.language, last = last or 0 })
end

local function shut()
    if not open then return end
    open = false
    if asks and not asks.done then                     -- he does not want it any more
        never = asks.sent and asks.ends or nil
        asks.done, asks.gone = true, true
    end
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'shut' })
    Dance.calm()
end
function Menu.stop() shut() end

-- Whoever is hit or handcuffed while he looks for a song has other worries. before = why he could not dance when it opened: that he reads in the menu.
local function guard()
    local before = Flash.unable(PlayerPedId())
    CreateThread(function()
        while open do
            local why = Flash.unable(PlayerPedId())
            if why == 'not_now' and before ~= why then return shut() end
            before = why
            Wait(250)
        end
    end)
end

-- He wants this one. Returns nothing when it has begun, otherwise why not.
local function start(n)
    local ped = PlayerPedId()
    local why = Flash.unable(ped)
    if why then return Flash.text(why) end
    local mine = { ends = math.huge }
    asks, last = mine, n
    local place, spots, street = Street.look(ped, mine)
    if not place or mine.gone then
        asks = nil
        return not mine.gone and Flash.text(spots) or nil
    end
    mine.ends, mine.sent, never = GetGameTimer() + WAIT, true, nil
    TriggerServerEvent('gi0rgi0_flashmob:start', { track = n, x = place.x, y = place.y, z = place.z, heading = place.heading, spots = spots, street = street })
    while not mine.done and GetGameTimer() < mine.ends do Wait(0) end
    if asks == mine then asks = nil end
    return not mine.done and Flash.text('failed') or mine.why
end

-- The server has said yes (the flash mob that has begun) or no. Returns whether somebody has waited for it here, or 'never': he has closed the menu since then.
function Menu.answered(mob, why)
    if never and GetGameTimer() < never then
        never = nil
        return 'never'
    end
    if not asks or not asks.sent or asks.done then return false end
    asks.done, asks.why = true, not mob and (why or Flash.text('failed')) or nil
    if mob then shut() end
    return true
end

RegisterNetEvent('gi0rgi0_flashmob:menu', function(why, value)
    if IsPauseMenuActive() or open or asks then return end
    show(why and Flash.text(why, value) or nil)
    guard()
end)

-- /flashmob house: without the menu
RegisterNetEvent('gi0rgi0_flashmob:go', function(n)
    if asks then return end
    local why = start(n)
    if why then
        AddTextEntry('gi0_flashmob_say', why)
        BeginTextCommandThefeedPost('gi0_flashmob_say')
        EndTextCommandThefeedPostTicker(false, false)
    end
end)

RegisterNUICallback('choose', function(data, done)
    local n = type(data) == 'table' and data.n
    if not open or asks or not Tracks[n] then return done({}) end
    local why = start(n)
    done(why and { why = why } or { ok = true })
end)
RegisterNUICallback('close', function(_, done) done({}) shut() end)
RegisterNUICallback('volume', function(data, done)
    done({})
    if type(data) == 'table' and tonumber(data.value) then Sound.set(tonumber(data.value)) end
end)

-- For a file that stands behind this one: the answer comes later, so many milliseconds from now. And: has he closed the menu since he asked?
function Menu.waits(ms)
    if asks then asks.ends = GetGameTimer() + ms end
    if never then never = GetGameTimer() + ms end
end
function Menu.left() return never ~= nil and GetGameTimer() < never end
