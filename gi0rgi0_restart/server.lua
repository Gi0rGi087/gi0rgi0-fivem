-- One time for everybody: when the server restarts. It comes from txAdmin, from Config.Times or from the command.
-- A newer time always wins. A time that nobody confirms any more is dropped: txAdmin says nothing when a restart is moved.

local WARNINGS = { [30] = 15, [15] = 10, [10] = 5, [5] = 4, [4] = 3, [3] = 2, [2] = 1, [1] = 0 }     -- minutes before the restart at which txAdmin speaks up = when it does so next
local SHOW = 'gi0rgi0_restart:clock'

-- The owner's settings, also when he has written them a little differently or left one out. What nobody can use gets a value that works, and the server
-- console says so, one line for each.
local function list(value) return type(value) == 'table' and value or { value } end
local function shown(value) return type(value) == 'table' and 'a list' or type(value) == 'boolean' and tostring(value) or ('"%s"'):format(tostring(value)) end
local function wrong(name, what, now)
    print(('^3config.lua: Config.%s cannot be %s, it has to be %s. Until then it is %s.^7'):format(name, shown(Config[name]), what, now))
end
local function number(name, usual, what, most)         -- from 0 on, false = 0
    if Config[name] == nil then return usual end
    local value = Config[name] == false and 0 or tonumber(Config[name])
    local now = value and math.max(0, math.min(most, value)) or usual
    if now ~= value then wrong(name, what, now) end
    return now
end
local function word()                                  -- the command: one word, '' = none
    local value, own = Config.Command, { restart = true, start = true, stop = true, ensure = true, refresh = true, quit = true }
    if value == nil or value == true then return 'restartclock' end
    local text = type(value) == 'string' and value:gsub('^%s*/?', ''):gsub('%s+$', '') or not value and ''
    if text and own[text:lower()] then
        wrong('Command', 'another word, because FiveM has a command of this name itself', 'restartclock')
    elseif text and not text:find('%s') then
        return text
    else
        wrong('Command', 'one word', 'restartclock')
    end
    return 'restartclock'
end

-- Lua reads "0,5" as two values and keeps the 0, without a word. Only the text of the file shows what was meant.
for name, value in ('\n' .. (LoadResourceFile(GetCurrentResourceName(), 'config.lua') or '')):gmatch('\n%s*Config%.(%w+)%s*=%s*(%-?%d+,%d+)') do
    print(('^3config.lua: Config.%s cannot be "%s", it has to be written with a point: %s.^7'):format(name, value, (value:gsub(',', '.'))))
end

local CARDS, CLOCK, VOLUME = {}, number('Clock', 5, 'a number of minutes', 1440) * 60, number('Volume', 0.25, 'a number from 0 to 1', 1)
for _, minutes in ipairs(list(Config.Cards == nil and { 30, 15 } or Config.Cards or {})) do
    if WARNINGS[tonumber(minutes) or 0] then
        CARDS[tonumber(minutes)] = true
    else
        print(('^3config.lua: Config.Cards: no card comes at %s minutes. txAdmin and Config.Times speak up 30, 15, 10, 5, 4, 3, 2 and 1 minutes before.^7'):format(shown(minutes)))
    end
end
local TOP = tonumber(Config.Top) or tonumber((tostring(Config.Top):match('^%s*([%d.]+)%s*%%%s*$')))         -- '10%' is 10
if not TOP and Config.Top and tostring(Config.Top):lower() ~= 'auto' then wrong('Top', "'auto' or a number, percent of the screen's height", "'auto'") end
local FADE = tostring(Config.Fade):lower() ~= 'false'
if FADE and Config.Fade ~= nil and tostring(Config.Fade):lower() ~= 'true' then wrong('Fade', 'true or false', 'true') end
local COMMAND = word()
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
-- The language of the texts, or nothing if there are none for it. "pt-BR" is "pt".
local function language()
    local wanted = tostring(Config.Language or 'auto')
    if wanted:lower() == 'auto' then wanted = txAdmin() and GetConvar('txAdmin-locale', 'en') or 'en' end
    for _, code in ipairs({ wanted, wanted:lower(), wanted:lower():match('^(%a%a)[-_]') }) do
        if block(Texts)[code] then return code end
    end
end
if Config.Language and tostring(Config.Language):lower() ~= 'auto' and not language() then
    local codes = {}
    for code in pairs(block(Texts)) do codes[#codes + 1] = ("'%s'"):format(code) end
    table.sort(codes)
    print(('^3config.lua: Config.Language: there are no texts for %s. Write one of these: %s. Until then they are English.^7'):format(shown(Config.Language), table.concat(codes, ', ')))
end

local function message(sentence)
    local all = block(Texts)
    local ours, texts = all[language() or ''], {}
    for key, english in pairs(block(all.en or select(2, next(all)))) do
        if ours or not key:find('^hint') then texts[key] = english end
    end
    for key, text in pairs(block(ours)) do texts[key] = text end
    if not ours then texts.sentence = sentence end
    return {
        left = restart and math.max(0, restart.at - GetGameTimer()), from = restart and restart.clock and CLOCK * 1000 or 0,
        texts = texts, top = TOP or BOX and 11 or 1.5, below = not TOP and BOX and 130 or nil, volume = VOLUME, fade = FADE,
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

-- A player's game is ready to show something. It hears also that there is nothing: it asks until it has an answer.
RegisterNetEvent('gi0rgi0_restart:ask', function()
    if not restart then return TriggerClientEvent(SHOW, source, { gone = true }) end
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
