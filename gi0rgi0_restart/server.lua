-- One time for everybody: when the server restarts. It comes from txAdmin, from Config.Times or from the command.
-- A newer time always wins. A time that nobody confirms any more is dropped: txAdmin says nothing when a restart is moved.

local WARNINGS = { [30] = 15, [15] = 10, [10] = 5, [5] = 4, [4] = 3, [3] = 2, [2] = 1, [1] = 0 }     -- minutes before the restart at which txAdmin speaks up = when it does so next
local SHOW = 'gi0rgi0_restart:clock'

-- The owner's settings, also when he has written them a little differently or left one out.
local function list(value) return type(value) == 'table' and value or { value } end
local CARDS, CLOCK, VOLUME, TOP = {}, (tonumber(Config.Clock) or 5) * 60, math.max(0, math.min(1, tonumber(Config.Volume) or 0.25)), tonumber(Config.Top)
for _, minutes in ipairs(list(Config.Cards == nil and { 30, 15 } or Config.Cards or {})) do CARDS[tonumber(minutes) or 0] = true end
local COMMAND = Config.Command == nil and 'restartclock' or Config.Command or ''
local HELP = COMMAND .. ' 10 = the server restarts in 10 minutes, ' .. COMMAND .. ' stop = it does not. This only shows the clock.'

local restart       -- { at = in the time of GetGameTimer, clock = the clock may show it, card = when the last card came }
local change = 0    -- number of the last change, so that an old timer knows it is no longer wanted
local quiet = 0     -- until then Config.Times says nothing: txAdmin has spoken about that time

local function secondsLeft()
    return restart and math.max(0, math.floor((restart.at - GetGameTimer()) / 1000 + 0.5))
end

local function txAdmin() return GetConvar('txAdmin-version', '') ~= '' end
local BOX = txAdmin() and GetConvar('txAdmin-hideDefaultScheduledRestartWarning', 'false') ~= 'true'      -- looked up once, as txAdmin does: a change counts from the next start

-- What to show, with everything that the page needs: a player who joins late gets the same. top: percent of the screen, below: pixels, because
-- txAdmin's box is as high on a small screen as on a large one.
local function block(texts) return type(texts) == 'table' and texts or {} end
local function message(sentence)
    local language = tostring(Config.Language or 'auto')
    if language:lower() == 'auto' then language = txAdmin() and GetConvar('txAdmin-locale', 'en') or 'en' end
    local all = type(Texts) == 'table' and Texts or {}
    local ours, texts = all[language] or all[language:lower()], {}
    for key, english in pairs(block(all.en or select(2, next(all)))) do
        if ours or not key:find('^hint') then texts[key] = english end
    end
    for key, text in pairs(block(ours)) do texts[key] = text end
    if not ours then texts.sentence = sentence end
    return {
        left = restart and math.max(0, restart.at - GetGameTimer()), from = restart and restart.clock and CLOCK * 1000 or 0,
        texts = texts, top = TOP or BOX and 11 or 1.5, below = not TOP and BOX and 130 or nil, volume = VOLUME, fade = Config.Fade ~= false,
    }
end

local function forget()
    restart = nil
    change = change + 1
end

local function cancel()
    if not restart then return false end
    forget()
    local out = message()
    out.cancelled = true
    TriggerClientEvent(SHOW, -1, out)
    return true
end

-- The server restarts in so many seconds. wait: how long this stays true if nobody says it again. final: nobody will, so the clock comes by itself.
local function set(seconds, wait, sentence, final)
    local now, old = GetGameTimer(), restart
    local soon = seconds <= CLOCK
    restart = { at = now + seconds * 1000, clock = soon or final, card = old and old.card }
    change = change + 1

    local moved = old ~= nil and math.abs(restart.at - old.at) >= 60000
    local minutes = math.ceil(seconds / 60)
    local news = not old and minutes ~= 30 and next(CARDS) ~= nil          -- planned just now: at 30 minutes txAdmin only begins with its usual warnings
    local card = not soon and (moved or news or CARDS[minutes])
    if card and not moved and restart.card and now - restart.card < 90000 then card = false end      -- they have just seen it
    if card then restart.card = now end

    local out = message(sentence)
    out.card, out.moved = card or nil, moved or nil
    TriggerClientEvent(SHOW, -1, out)

    local mine = change
    SetTimeout(math.floor(wait * 1000), function()
        if change ~= mine then return end
        forget()
        TriggerClientEvent(SHOW, -1, { gone = true })
    end)
end

-- One of the eight warnings. The next one has to come, or something has changed.
local function warned(minutes, sentence)
    local next = WARNINGS[minutes] or 0
    set(minutes * 60, (minutes - next) * 60 + (next > 0 and 15 or 20), sentence)
end

local function spoken(data)
    local seconds = type(data) == 'table' and tonumber(data.secondsRemaining) or 0
    quiet = GetGameTimer() + (math.max(0, seconds) + 120) * 1000
    return seconds
end

AddEventHandler('txAdmin:events:scheduledRestart', function(data)
    local seconds = spoken(data)
    if seconds > 0 then warned(math.ceil(seconds / 60), data.translatedMessage) end
end)

local function cancelled(data)
    spoken(data)
    cancel()
end
AddEventHandler('txAdmin:events:scheduledRestartSkipped', cancelled)
AddEventHandler('txAdmin:events:skippedNextScheduledRestart', cancelled)      -- the old name, still sent right after the new one

-- A player's game is ready to show something.
RegisterNetEvent('gi0rgi0_restart:ask', function()
    if not restart then return end
    local out = message()
    out.late = true
    TriggerClientEvent(SHOW, source, out)
end)

exports('SecondsLeft', secondsLeft)
exports('IsSoon', function(minutes)
    local left = secondsLeft()
    return left ~= nil and left <= (tonumber(minutes) or 30) * 60
end)

-- Own times, for a server that something else restarts --------------------------------------------------------------

local times = {}
for _, text in ipairs(list(Config.Times)) do
    local hour, minute = tostring(text):match('^%s*(%d%d?):(%d%d)%s*$')
    if hour and tonumber(hour) < 24 and tonumber(minute) < 60 then
        times[#times + 1] = hour * 3600 + minute * 60
        print(('Config.Times: the clock comes before %02d:%02d. On this server it is %s now.'):format(hour, minute, os.date('%H:%M')))
    else
        print(('Config.Times: "%s" is not a time. Write it like this: \'06:00\''):format(tostring(text)))
    end
end

if #times > 0 then
    CreateThread(function()
        while true do
            local t, wait = os.date('*t'), nil
            for _, at in ipairs(times) do
                local seconds = (at - t.hour * 3600 - t.min * 60 - t.sec) % 86400
                wait = math.min(wait or seconds, seconds)
            end
            local minutes = math.ceil(wait / 60)
            if minutes * 60 - wait <= 3 and WARNINGS[minutes] and GetGameTimer() >= quiet then warned(minutes) end
            Wait((wait - (minutes - 1) * 60) * 1000)
        end
    end)
end

-- By hand -------------------------------------------------------------------------------------------------------

if COMMAND ~= '' then
    RegisterCommand(COMMAND, function(player, args)
        local minutes, answer = tonumber(args[1]), nil
        if args[1] == 'stop' then
            answer = cancel() and 'The restart is taken back. Players see it for a few seconds.' or 'There is nothing to take back: no restart is known.'
        elseif minutes and minutes > 0 and minutes <= 1440 then
            set(math.floor(minutes * 60), minutes * 60 + 20, nil, true)
            answer = ('Players see a restart in %s minutes. Nothing restarts.'):format(args[1])
        elseif player ~= 0 then
            TriggerClientEvent('chat:addMessage', player, { args = { 'Restart Clock', '/' .. HELP } })
        end
        if player == 0 then print(answer or HELP) end
    end, true)
end

if BOX then
    print('txAdmin still shows its own box at every warning. To see only the clock: txAdmin, Settings, Game, Notifications, "Hide Scheduled Restart Warnings", then restart the server.')
end
