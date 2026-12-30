-- The server keeps the list of press conferences and who is at which place, and it decides everything. A player's game only asks, and whatever it sends is
-- looked at again here. Whose a press conference is stays on the server, only he himself hears that it is his.

local REACH, STEP, STRAY = 18.0, 4.0, 6.0              -- metres: from him to the lectern when he puts it up, to a chair that he wants, from the chair he has
local NEAR, APART = 10.0, 5.0                          -- metres: so near he stands to take away that of a colleague; from one lectern to the next
local LOOK = 5000                                      -- milliseconds between two looks at those who sit, stand and film
local STAYS, OUT = 300000, 60000                       -- so long it stays when whoever put it up has left the server; so long nobody goes back to a lectern from which he was sent away
local DONE = { put = 'put up', away = 'took away', late = 'took away (Config.Hours)', left = 'took away (whoever put it up has left the server)' }

local stands, number = {}, 0                           -- [number] = press conference, and the last number
local places = {}                                      -- [player] = { stand = , line = }: where he sits, stands or films
local last = {}                                        -- for each player: when he did what

-- The language of txAdmin or of the config (settings.lua)
local function language()
    local code = Config.Language
    if code == 'auto' then code = GetConvar('txAdmin-version', '') ~= '' and GetConvar('txAdmin-locale', 'en'):lower() or 'en' end
    return Texts[code] and code or Texts[code:sub(1, 2)] and code:sub(1, 2) or 'en'
end

-- Players ------------------------------------------------------------------------------------------------------------------------

local function say(player, event, ...) TriggerClientEvent('gi0rgi0_press:' .. event, player, ...) end

-- Has he done this within so many milliseconds? If not, it counts from now on. abs: a clock that jumps back must lock nobody out.
local function again(player, what, wait)
    local his, now = last[player] or {}, GetGameTimer()
    if his[what] and math.abs(now - his[what]) < wait then return true end
    his[what], last[player] = now, his
    return false
end

local function licence(player) return GetPlayerIdentifierByType(player, 'license') or 'player:' .. player end

local GONE = {}                                        -- signs that turn a row round, so that it reads backwards, or take room and show nothing
for _, row in ipairs({ { 0xAD, 0xAD }, { 0x61C, 0x61C }, { 0x200B, 0x200B }, { 0x200E, 0x200F }, { 0x2028, 0x202E }, { 0x2060, 0x206F }, { 0xFEFF, 0xFEFF } }) do
    for code = row[1], row[2] do GONE[utf8.char(code)] = true end
end

-- Without colours, line breaks and signs of the game, and not longer than this: a name must not be able to write lines of its own anywhere.
local function clean(text, most)
    text = type(text) == 'string' and text:gsub('%^%d', ''):gsub('[%c%^~]', '') or ''
    if not utf8.len(text) then return (text:gsub('[^\32-\126]', ''):sub(1, most)) end
    text = text:gsub(utf8.charpattern, function(sign) return GONE[sign] and '' or nil end)
    local cut = utf8.offset(text, most + 1)
    return cut and text:sub(1, cut - 1) or text
end
local function nameOf(player) return clean(GetPlayerName(player) or '?', 40) end

-- What a player's game says. Events that another script on the server makes up do not count. A changed game can send things that we cannot read, a function
-- in the place of a text for example: then nothing happens, and once a minute the console says whose game it was.
local function listen(event, fn)
    RegisterNetEvent('gi0rgi0_press:' .. event, function(...)
        local player = tonumber(source)
        if not player or player <= 0 then return end
        local ok, problem = pcall(fn, player, ...)
        if not ok and not again(player, 'broken', 60000) then
            print(('Something from the game of %s (%d) could not be read: %s'):format(nameOf(player), player, problem))
        end
    end)
end

-- Is he so near to this point? Floors above and below do not count.
local function isNear(player, x, y, z, metres)
    local ped = GetPlayerPed(player)
    if not ped or ped == 0 then return false end
    local his = GetEntityCoords(ped)
    return (his.x - x) ^ 2 + (his.y - y) ^ 2 <= metres ^ 2 and math.abs(his.z - 1.0 - z) <= math.min(metres, 6.0)
end

-- 'staff', 'job' (also those of his colleagues), 'own' or nil. And his job. An admin who may use every command also has "command.pressstaff".
local function rights(player)
    local job, grade = Bridge.job(player)
    job = job and job:lower()
    if IsPlayerAceAllowed(player, 'press.staff') or IsPlayerAceAllowed(player, 'command.pressstaff') then return 'staff', job end
    if job and Config.Jobs[job] and (tonumber(grade) or 0) >= Config.Jobs[job] then return 'job', job end
    return (IsPlayerAceAllowed(player, 'press.use') or Config.Everyone) and 'own' or nil, job
end

-- Press conferences --------------------------------------------------------------------------------------------------------------

-- By number, as a list of its own: whoever hears of a change may put up or take away others in the same moment.
local function all()
    local out = {}
    for _, stand in pairs(stands) do out[#out + 1] = stand end
    table.sort(out, function(a, b) return a.id < b.id end)
    return out
end

local function forScripts(stand) return { id = stand.id, size = stand.size, x = stand.x, y = stand.y, z = stand.z, heading = stand.heading, look = stand.look } end

local function forPlayers(stand)
    local out = forScripts(stand)
    out.without, out.used, out.guess = stand.without, {}, stand.script and true or nil       -- guess: a script has given the height
    for line, player in pairs(stand.used) do out.used[#out.used + 1] = { line = line, player = player, person = line == stand.speaking and stand.person or nil } end
    return out
end

-- One line in the console, and an event for scripts of the owner: number, what, player (0 = a script or the server).
local function note(stand, what, player)
    if DONE[what] then
        local who = player ~= 0 and ('%s (%d)'):format(nameOf(player), player) or stand.script or 'The server'
        print(('%s %s press conference %d at %.1f, %.1f, %.1f'):format(who, DONE[what], stand.id, stand.x, stand.y, stand.z))
    end
    TriggerEvent('gi0rgi0_press:changed', stand.id, what, player)
end

-- He is no longer at his place. told = nobody has to hear of it, because the whole thing goes.
local function free(player, told)
    local his = places[player]
    if not his then return end
    local stand, line = his.stand, his.line
    places[player], stand.used[line] = nil, nil
    if not told then say(-1, 'used', stand.id, line, false) end
    if stand.speaking == line then
        stand.speaking, stand.person = nil, nil
        note(stand, 'silent', player)
    end
end

local function remove(stand, what, player)
    if stands[stand.id] ~= stand then return end
    stands[stand.id] = nil
    say(-1, 'stand', stand.id, false, what, player)
    local there = {}
    for _, who in pairs(stand.used) do there[#there + 1] = who end
    for _, who in ipairs(there) do free(who, true) end
    note(stand, what, player)
end

-- Is he still where he should be? His game says so itself when he gets up, dies or is moved away. This is for the one that says nothing.
local function lost(player, his)
    local line = Plan.lines[his.stand.size][his.line]
    local x, y = Plan.spot(his.stand, line.right, line.ahead)
    return not isNear(player, x, y, his.stand.z, STRAY) or Bridge.helpless(player)
end

local watching = false
local function watch()
    if watching then return end
    watching = true
    CreateThread(function()
        while next(stands) do
            Wait(LOOK)
            local there, now = {}, GetGameTimer()
            for player in pairs(places) do there[#there + 1] = player end
            for _, player in ipairs(there) do          -- one in a tick, because the framework hands over all that it knows about him every time
                if places[player] and lost(player, places[player]) then free(player) end
                Wait(0)
            end
            for _, stand in ipairs(all()) do
                if stand.left and now - stand.left >= STAYS then
                    remove(stand, 'left', 0)
                elseif Config.Hours > 0 and not stand.script and now - stand.since >= Config.Hours * 3600000 then
                    remove(stand, 'late', 0)
                end
            end
        end
        watching = false
    end)
end

local function add(stand, player)
    number = number + 1
    stand.id, stand.used, stand.out, stand.since, stands[number] = number, {}, {}, GetGameTimer(), stand
    say(-1, 'stand', stand.id, forPlayers(stand), 'put', player)
    note(stand, 'put', player)
    watch()
    return stand.id
end

-- A number as the game can use it, or nothing. NaN is not equal to itself.
local function metres(value) return type(value) == 'number' and value == value and value < 20000 and value > -20000 and value + 0.0 or nil end

-- A press conference out of what a game or a script says, or nil and what is wrong with it.
local function make(data)
    local size = type(data.size) == 'string' and data.size:lower()
    local stand = { size = size, x = metres(data.x), y = metres(data.y), z = metres(data.z), heading = metres(data.heading), without = {} }
    if not Plan.lines[size] or not (stand.x and stand.y and stand.z and stand.heading) then return nil, 'failed' end
    stand.heading = stand.heading % 360
    local lines, out = Plan.lines[size], {}
    if data.without ~= nil and type(data.without) ~= 'table' then return nil, 'failed' end
    for _, n in pairs(data.without or {}) do
        local line = lines[n]
        if not line or line.must or out[n] then return nil, 'failed' end
        out[n], stand.without[#stand.without + 1] = true, math.floor(n)
        if #stand.without > #lines / 3 then return nil, 'no_room' end
    end
    table.sort(stand.without)
    return stand
end

-- Is there no place for one more? Those of scripts do not count, and his own does not either, because the new one takes its place.
local function full(his)
    local count = 0
    for _, stand in pairs(stands) do
        if not stand.script and stand.by ~= his then count = count + 1 end
    end
    return count >= Config.Total
end

-- Those that a player has put up are his until they go, also when he comes back after a lost connection.
local function own(his)
    for _, stand in pairs(stands) do if stand.by == his then return stand end end
end

-- What players ask for -------------------------------------------------------------------------------------------------------------

-- His game has started: the language and everything that stands. If it knew of a place that he had, it has forgotten it.
listen('hello', function(player)
    if again(player, 'hello', 3000) then return end
    free(player)
    local list, mine = {}, own(licence(player))
    if mine then mine.player, mine.left = player, nil end      -- he is back
    for n, stand in ipairs(all()) do list[n] = forPlayers(stand) end
    say(player, 'list', language(), list, mine and mine.id or false, rights(player) == 'staff')
end)

-- He stands at a lectern where somebody else speaks: is he staff? His game asks again and again, because an owner gives and takes rights while people play.
listen('rights', function(player) if not again(player, 'rights', 2000) then say(player, 'staff', rights(player) == 'staff') end end)

-- On ESX an admin has his rights only with his character, and that comes long after "hello", or with /setgroup while he plays. ESX tells of the second before
-- the rights have changed, so we look when it is through with it.
for _, event in ipairs({ 'esx:playerLoaded', 'esx:setGroup' }) do
    AddEventHandler(event, function(player)
        SetTimeout(0, function() say(player, 'staff', rights(player) == 'staff') end)
    end)
end

listen('put', function(player, data)
    if again(player, 'put', 1000) then return say(player, 'no', 'failed') end
    local how, job = rights(player)
    if not how or Config.Command == '' then return say(player, 'no', 'no_right') end        -- without a command only scripts may
    if Bridge.helpless(player) then return say(player, 'no', 'not_now') end
    local stand, wrong = nil, 'failed'
    if type(data) == 'table' then stand, wrong = make(data) end
    if not stand then return say(player, 'no', wrong) end
    if not isNear(player, stand.x, stand.y, stand.z, REACH) then return say(player, 'no', 'too_far') end
    if GetVehiclePedIsIn(GetPlayerPed(player), false) ~= 0 then return say(player, 'no', 'in_vehicle') end

    local his = licence(player)
    for _, other in ipairs(all()) do
        if other.by ~= his and (other.x - stand.x) ^ 2 + (other.y - stand.y) ^ 2 < APART ^ 2 and math.abs(other.z - stand.z) < APART then return say(player, 'no', 'too_close') end
    end
    if full(his) then return say(player, 'no', 'limit', Config.Total) end
    local before = own(his)
    if before then remove(before, 'away', player) end  -- everybody has one, and this one takes its place
    stand.by, stand.player, stand.job, stand.look = his, player, job, Looks.of(job)         -- job: whose colleagues may take it away
    say(player, 'mine', add(stand, player))
end)

-- Who may send somebody away from this lectern: whoever has put it up, and staff.
local function rules(player, stand) return stand.by == licence(player) or rights(player) == 'staff' end

-- He wants to sit down, to speak or to film.
listen('use', function(player, id, n)
    local stand = stands[id]
    local line = stand and Plan.lines[stand.size][n]
    if not line or not line.kind then return say(player, 'no', 'gone') end
    for _, out in ipairs(stand.without) do if out == n then return say(player, 'no', 'gone') end end
    local there = stand.used[n]
    if there == player then return end
    if again(player, 'use', 250) then return say(player, 'no', 'failed') end               -- everybody is told about every change
    if Bridge.helpless(player) then return say(player, 'no', 'not_now') end
    local x, y = Plan.spot(stand, line.right, line.ahead)
    if not isNear(player, x, y, stand.z, STEP) then return say(player, 'no', 'too_far') end
    if there then
        if line.kind ~= 'lectern' or not rules(player, stand) then return say(player, 'no', 'taken') end
        stand.out[there] = GetGameTimer()              -- E at a lectern where somebody else speaks: he has to go, and not to come back at once
        free(there)
        return say(there, 'no', 'sent_away')
    end
    if line.kind == 'lectern' then
        if Config.Speakers == 'jobs' and not rights(player) then return say(player, 'no', 'no_right') end
        if stand.out[player] and math.abs(GetGameTimer() - stand.out[player]) < OUT then return say(player, 'no', 'sent_away') end
    end

    free(player)
    if stands[id] ~= stand or stand.used[n] then return end        -- a script of the owner has heard that he left, and has done something about it
    stand.used[n], places[player] = player, { stand = stand, line = n }
    if line.kind == 'lectern' then
        stand.speaking = n
        if Config.Names then
            local name, work = Bridge.person(player)
            stand.person = { name = clean(name or GetPlayerName(player), 40), work = work and clean(work, 60) or nil }
        end
    end
    say(-1, 'used', stand.id, n, player, stand.speaking == n and stand.person or nil)
    if line.kind == 'lectern' then note(stand, 'speaks', player) end
end)

listen('leave', function(player) free(player) end)

AddEventHandler('playerDropped', function()
    local player = tonumber(source) or 0
    free(player)
    last[player] = nil
    for _, stand in pairs(stands) do
        stand.out[player] = nil
        if stand.player == player then stand.player, stand.left = nil, GetGameTimer() end
    end
end)

-- The command ---------------------------------------------------------------------------------------------------------------------

local function clear(player)
    local count = 0
    for _, stand in ipairs(all()) do
        remove(stand, 'away', player)
        count = count + 1
    end
    if player ~= 0 then say(player, 'no', 'cleared', count) end
end

-- /press off: the nearest one beside him, his own, that of a colleague with the same job, for staff that of every player. While somebody speaks there, a
-- colleague cannot take it away.
local function off(player, how, job)
    local his, me, found, best, busy = licence(player), GetEntityCoords(GetPlayerPed(player)), nil, math.huge, false
    for _, stand in ipairs(all()) do
        local mine = stand.by == his
        if isNear(player, stand.x, stand.y, stand.z, NEAR) and (mine or not stand.script and (how == 'staff' or how == 'job' and stand.job == job)) then
            local away = (stand.x - me.x) ^ 2 + (stand.y - me.y) ^ 2
            if stand.speaking and not mine and how ~= 'staff' then busy = true elseif away < best then found, best = stand, away end
        end
    end
    if found then remove(found, 'away', player) end
    say(player, 'no', found and 'away' or busy and 'busy' or 'none_near')
end

-- Every command gets an answer. There is no limit in time here, because FiveM itself takes only seven commands a second from one player. With a limit of our own
-- the second of two that arrive together would be lost without a word, and they do arrive together when the server has hung for a moment.
local function command(player, args)
    local word = type(args[1]) == 'string' and args[1]:lower() or nil
    if player == 0 then
        if word == 'clear' then return clear(0) end
        return print(('%d press conference%s on the server. %s clear = take all of them away.'):format(#all(), #all() == 1 and '' or 's', Config.Command))
    end
    local how, job = rights(player)
    if not how or word == 'clear' and how ~= 'staff' then return say(player, 'no', 'no_right') end
    if word == 'clear' then return clear(player) end
    if word and word ~= 'off' and not Plan.lines[word] then return say(player, 'no', 'usage', Config.Command) end
    if Bridge.helpless(player) then return say(player, 'no', 'not_now') end
    if word == 'off' then return off(player, how, job) end
    local his = licence(player)
    local mine = own(his)
    if mine and not word then
        remove(mine, 'away', player)
        return say(player, 'no', 'away')
    end
    if not Plan.lines[word or Config.Size] then return say(player, 'no', 'broken') end      -- there is nothing in layout.lua
    if full(his) then return say(player, 'no', 'limit', Config.Total) end
    say(player, 'look', word or Config.Size, Looks.of(job))        -- his old one goes when the new one has got its place
end
if Config.Command ~= '' then RegisterCommand(Config.Command, command, false) end

-- For other scripts: README, "For your other scripts". Rights, limits and hours do not count here.
-- "No" is false and never nil: FiveM loses everything that an export returns after a nil, so nobody would hear the reason. -----------

-- A vector3, a vector4 or a table with the same names: whatever has this part.
local function part(value, name)
    local ok, found = pcall(function() return value[name] end)
    if ok then return found end
end

-- at = vector4: where the lectern stands and where the audience looks, size = 'small' or 'large', look = a name out of Config.Looks. Returns the number.
exports('Put', function(at, size, look)
    local stand = make({ size = size == nil and 'large' or size, x = part(at, 'x'), y = part(at, 'y'), z = part(at, 'z'), heading = part(at, 'w') or part(at, 'heading') or 0.0 })
    if not stand then return false, 'failed' end
    if look ~= nil and not Looks.find(look) then return false, 'no_look' end
    stand.look = Looks.of(look)
    stand.script = GetInvokingResource() or GetCurrentResourceName()
    return add(stand, 0)
end)

exports('Remove', function(id)
    local stand = stands[id]
    if stand then remove(stand, 'away', 0) end
    return stand ~= nil
end)

exports('Get', function(id) return stands[id] and forScripts(stands[id]) or nil end)

exports('List', function()
    local out = {}
    for n, stand in ipairs(all()) do out[n] = forScripts(stand) end
    return out
end)

-- The player at the lectern, or false.
exports('Speaker', function(id)
    local stand = stands[id]
    return stand and stand.speaking and stand.used[stand.speaking] or false
end)

-- Those of a script go with it: it puts them up again when it starts.
AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then return end
    for _, stand in ipairs(all()) do
        if stand.script == name then remove(stand, 'away', 0) end
    end
end)

-- The start -----------------------------------------------------------------------------------------------------------------------

local resource = GetCurrentResourceName()
if not LoadResourceFile(resource, 'stream/gi0_press_lectern.ydr') then
    print('^1The 3D objects are missing: there is nothing in the folder "stream". Take the ZIP from the Releases page, not the source code.^7')
end
for _, text in ipairs(Settings.mistakes) do print('^3' .. text .. '^7') end
for _, text in ipairs(Looks.mistakes(function(file) return LoadResourceFile(resource, 'pictures/' .. file) ~= nil end)) do print('^3' .. text .. '^7') end

-- "%s" and "%d" stand where a name or a number comes. Translation programs like to make "% s" out of them.
for code, words in pairs(Texts) do
    for key, text in pairs(words) do
        local gap = type(Texts.en[key]) == 'string' and Texts.en[key]:match('%%[sd]')
        if gap and not pcall(string.format, text, gap == '%s' and '' or 1) then
            print(("texts.lua: \"%s\" of '%s' has a mistake in its percent sign, it has to be %s. Until then the English text is used."):format(key, code, gap))
        end
    end
end
