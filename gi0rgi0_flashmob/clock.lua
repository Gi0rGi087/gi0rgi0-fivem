-- What time is it on the server right now? Every beat is counted on that clock. FiveM keeps a clock that all games share (the network clock), and it goes as evenly
-- as that of the server. How far the two are apart we ask once: eight questions, the quickest answer counts.

Clock = {}

local TIMES, PAUSE = 8, 130                            -- questions, and milliseconds between two
local ROUND = 0x100000000                              -- the network clock is a number of 32 bits: after 25 days it jumps from the highest to the lowest

local last, total                                      -- what the network clock has said last, and the same without the jumps
local apart, trip                                      -- the clock of the server minus the network clock, and how long that answer took
local sent, asking = {}, false

-- The network clock, without its jumps. It also goes on within one picture, and when the game stands still for a moment.
local function net()
    local now = GetNetworkTimeAccurate()
    if not last then last, total = now, now end
    total = total + (now - last + ROUND // 2) % ROUND - ROUND // 2
    last = now
    return total
end

-- Milliseconds, or nothing as long as the server has not answered.
function Clock.now() return apart and net() + apart or nil end

RegisterNetEvent('gi0rgi0_flashmob:clock', function(n, server)
    local from = sent[n]
    if not from then return end
    sent[n] = nil
    local now = net()
    local long, found = now - from, server - (from + now) / 2
    if not trip or long < trip or math.abs(found - apart) > long then apart, trip = found, long end
end)

-- Asks again. fresh: what it knows does not count any more, for example because the game had not yet got the network clock when it asked.
function Clock.ask(fresh)
    if asking then return end
    asking = true
    if fresh then trip = nil end
    CreateThread(function()
        for n = 1, TIMES do
            sent[n] = net()
            TriggerServerEvent('gi0rgi0_flashmob:clock', n)
            Wait(PAUSE)
        end
        Wait(2000)                                     -- the server does not answer the same question twice within two seconds
        asking = false
    end)
end

RegisterNUICallback('clock', function(_, done) done({ time = Clock.now() }) end)
