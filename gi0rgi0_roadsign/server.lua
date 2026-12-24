-- The server keeps all signs and decides everything. A player's game only asks, and whatever it sends is looked at again here.
-- Whom a sign belongs to stays on the server: no player ever gets that.

local KINDS = { trailer = true, tripod = true }
local REACH, TILT, APART = 12.0, 15.0, 1.5             -- metres to the player, degrees, metres to the next sign
local DONE = { put = 'put up', write = 'changed', tamper = 'tampered with', remove = 'took away' }

local signs, number = {}, 0                            -- [number] = sign, and the last number
local last, work = {}, {}                              -- for each player: when he did what, and the sign he tampers with

-- The owner's settings, as settings.lua has made them usable. Minutes, 0 = they stay; seconds of work, 0 = nobody may.
local PER_PLAYER, TOTAL, AWAY, TAMPER, COMMAND = Config.PerPlayer, Config.Total, Config.RemoveAfter, math.ceil(Config.Tamper), Config.Command
local JOBS = {}                                                                                             -- [name in small letters] = lowest grade
for name, grade in pairs(type(Config.Jobs) == 'table' and Config.Jobs or { Config.Jobs }) do
    if type(name) == 'number' then name, grade = grade, grade and true end                                  -- { 'police', 'ambulance' }
    local lowest = grade == true and 0 or tonumber(grade)                                                   -- true = every grade
    if type(name) == 'string' and not name:find(',') and lowest then
        JOBS[name:lower():match('^%s*(.-)%s*$')] = lowest
    elseif grade then                                  -- false = not this one. In doubt nobody gets a right that was meant for the boss
        print(('^3config.lua: there is a mistake in Config.Jobs (%s), so nobody may put up signs by it. Write it like { police = 2, ambulance = 0 }, the lowest grade as a number.^7')
            :format(type(name) == 'table' and 'a bracket too many' or ('"%s"'):format(tostring(name))))
    end
end

-- The language of the texts, or nothing if there are none for it. "pt-BR" is "pt".
local function language()
    local code = tostring(Config.Language or 'auto'):lower()
    if code == 'auto' then code = GetConvar('txAdmin-version', '') ~= '' and GetConvar('txAdmin-locale', 'en'):lower() or 'en' end
    local short = code:match('^(%a%a)[-_]')
    return Texts[code] and code or Texts[short] and short or nil
end

-- Players ------------------------------------------------------------------------------------------------------------------------

local function say(player, event, ...) TriggerClientEvent('gi0rgi0_roadsign:' .. event, player, ...) end

-- Has he done this within so many milliseconds? If not, it counts from now on.
local function again(player, what, wait)
    local his, now = last[player] or {}, GetGameTimer()
    if his[what] and now - his[what] < wait then return true end
    his[what], last[player] = now, his
    return false
end

local function licence(player) return GetPlayerIdentifierByType(player, 'license') or 'player:' .. player end

-- Without colours and line breaks: a name must not be able to write lines of its own into the console.
local function nameOf(player) return ((GetPlayerName(player) or '?'):gsub('[%c%^]', '')) end

-- What a player's game says. Events that another script on the server makes up do not count. A changed game can send things that we cannot read, a function
-- in the place of a text for example: then nothing happens, and once a minute the console says whose game it was.
local function listen(event, fn)
    RegisterNetEvent('gi0rgi0_roadsign:' .. event, function(...)
        local player = tonumber(source)
        if not player or player <= 0 then return end
        local ok, problem = pcall(fn, player, ...)
        if not ok and not again(player, 'broken', 60000) then
            print(('Something from the game of %s (%d) could not be read: %s'):format(nameOf(player), player, problem))
        end
    end)
end

local function isNear(player, at, metres)
    local ped = GetPlayerPed(player)
    if not ped or ped == 0 then return false end
    local his = GetEntityCoords(ped)
    return (his.x - at.x) ^ 2 + (his.y - at.y) ^ 2 + (his.z - at.z) ^ 2 <= metres ^ 2
end

-- 'staff', 'job' (may change every sign), 'own' (only his own) or nil. An admin who may use every command also has "command.roadsignstaff".
local function rights(player)
    if IsPlayerAceAllowed(player, 'roadsign.staff') or IsPlayerAceAllowed(player, 'command.roadsignstaff') then return 'staff' end
    if IsPlayerAceAllowed(player, 'roadsign.use') then return 'job' end
    local job, grade = Bridge.job(player)
    local lowest = job and JOBS[job:lower()]
    if lowest and (tonumber(grade) or 0) >= lowest then return 'job' end
    return Config.Everyone and 'own' or nil
end

-- What he may do at a sign: 'change' (and pack it up), 'tamper' (another text, after some work) or nothing. how = what rights() says about him.
-- Signs that staff keep and those of other scripts are for staff only.
local function may(player, sign, how)
    if how == 'staff' then return 'change' end
    if sign.kept or sign.script then return nil end
    if how == 'job' or how == 'own' and sign.owner == licence(player) then return 'change' end
    return TAMPER > 0 and 'tamper' or nil
end

-- Why there is no room for one more sign of this player, or nothing.
local function noRoom(player, how)
    local all, his, who = 0, 0, licence(player)
    for _, sign in pairs(signs) do
        all = all + 1
        if sign.owner == who and not sign.kept then his = his + 1 end
    end
    if all >= TOTAL then return 'full' end
    if how ~= 'staff' and his >= PER_PLAYER then return 'too_many', his end
end

-- Signs --------------------------------------------------------------------------------------------------------------------------

-- By number, as a list of its own: whoever hears of a change may put up or take away others in the same moment.
local function all()
    local out = {}
    for _, sign in pairs(signs) do out[#out + 1] = sign end
    table.sort(out, function(a, b) return a.id < b.id end)
    return out
end

local function forPlayers(sign)
    return { id = sign.id, kind = sign.kind, x = sign.x, y = sign.y, z = sign.z, rx = sign.rx, ry = sign.ry, rz = sign.rz,
        pages = sign.pages, colour = sign.colour, flash = sign.flash, slow = sign.slow }
end

-- What the sign can show of a text, or nil and why not.
local function textOf(value)
    local pages, wrong = Pages.read(value)
    if not pages then return nil, wrong.why end
    if Words.bad(pages) then return nil, 'bad_word' end
    return pages
end

local function colourOf(value) return Pages.COLOURS[value] and value or nil end

-- A sign out of what a game, a script or the store says, or nil and what is wrong with it.
local function make(data)
    if type(data) ~= 'table' or not KINDS[data.kind] then return nil, 'failed' end
    local sign = { kind = data.kind, colour = colourOf(data.colour) or 'amber', flash = data.flash == true, slow = data.slow ~= false }
    for _, name in ipairs({ 'x', 'y', 'z', 'rx', 'ry', 'rz' }) do
        local n = data[name]
        if type(n) ~= 'number' or n ~= n or n > 20000 or n < -20000 then return nil, 'failed' end      -- NaN is not equal to itself
        sign[name] = n + 0.0
    end
    sign.rz = sign.rz % 360
    if math.deg(math.acos(math.cos(math.rad(sign.rx)) * math.cos(math.rad(sign.ry)))) > TILT then return nil, 'too_steep' end
    local why
    sign.pages, why = textOf(data.pages)
    if not sign.pages then return nil, why end
    return sign
end

-- Signs that staff keep, in the small store that every resource has. Nothing else is stored.
local function save()
    local list = {}
    for _, sign in ipairs(all()) do
        if sign.kept then
            local copy = forPlayers(sign)
            copy.id, copy.name = nil, sign.name
            list[#list + 1] = copy
        end
    end
    SetResourceKvp('signs', #list > 0 and json.encode(list) or '[]')
end

-- One line in the console, and an event for scripts of the owner: number, what, player (0 = a script or the server), lines.
local function note(sign, what, player, quiet)
    if not quiet then
        local texts = {}
        for n, page in ipairs(sign.pages) do
            texts[n] = table.concat(Pages.lines({ page }), ' / ') .. (page.arrow and (' [%s]'):format(page.arrow) or '')
        end
        local who = player ~= 0 and ('%s (%d)'):format(nameOf(player), player) or sign.script or 'The server'
        print((('%s %s sign %d: %s'):format(who, DONE[what], sign.id, table.concat(texts, ' | ')):gsub('%^', '')))
    end
    TriggerEvent('gi0rgi0_roadsign:changed', sign.id, what, player, Pages.lines(sign.pages))
end

local function add(sign, player)
    number = number + 1
    sign.id, signs[number] = number, sign
    say(-1, 'sign', sign.id, forPlayers(sign), 'put')
    if sign.kept then save() end
    note(sign, 'put', player)
    return sign.id
end

local function changed(sign, what, player, quiet)
    say(-1, 'sign', sign.id, forPlayers(sign), 'write')
    note(sign, what, player, quiet)
end

local function remove(sign, player, quiet)
    if signs[sign.id] ~= sign then return end
    signs[sign.id] = nil
    say(-1, 'sign', sign.id, false, 'remove')
    if sign.kept and not quiet then save() end
    note(sign, 'remove', player, quiet)
end

-- What players ask for -------------------------------------------------------------------------------------------------------------

local function open(player)
    local how = rights(player)
    if not how then return say(player, 'answer', 'open', 'no_right') end
    if Bridge.helpless(player) then return say(player, 'answer', 'open', 'not_now') end
    local why, count = noRoom(player, how)
    if why then return say(player, 'answer', 'open', why, count) end
    say(player, 'open', { staff = how == 'staff' })
end

listen('ask', function(player)                         -- the key
    if not again(player, 'ask', 500) then open(player) end
end)

-- His game has started: all signs. If he comes back in time, his own ones stay.
listen('hello', function(player)
    if again(player, 'hello', 3000) then return end
    local list, who = {}, licence(player)
    for n, sign in ipairs(all()) do
        list[n] = forPlayers(sign)
        if sign.owner == who then sign.left = nil end
    end
    say(player, 'list', language() or 'en', list)
end)

-- He stands near these signs: what may he do there?
listen('near', function(player, ids)
    if type(ids) ~= 'table' or again(player, 'near', 400) then return end
    local out, his = {}, rights(player)
    for n = 1, 8 do
        local sign = signs[ids[n]]
        local how = sign and may(player, sign, his)
        if how then out[#out + 1] = { id = sign.id, how = how } end
    end
    say(player, 'may', out)
end)

-- Is this text allowed? The panel asks before he carries the sign around.
listen('check', function(player, pages)
    if again(player, 'action', 1000) then return say(player, 'answer', 'check', 'quick') end
    if not rights(player) then return say(player, 'answer', 'check', 'no_right') end
    local _, why = textOf(pages)
    say(player, 'answer', 'check', why)
end)

listen('put', function(player, data)
    local function no(why, count) say(player, 'answer', 'put', why, count) end
    if again(player, 'action', 1000) then return no('quick') end
    local how = rights(player)
    if not how then return no('no_right') end
    if Bridge.helpless(player) then return no('not_now') end
    local sign, wrong = make(data)
    if not sign then return no(wrong) end
    if not isNear(player, sign, REACH) then return no('too_far') end
    if GetVehiclePedIsIn(GetPlayerPed(player), false) ~= 0 then return no('in_vehicle') end
    for _, other in pairs(signs) do
        if (other.x - sign.x) ^ 2 + (other.y - sign.y) ^ 2 + (other.z - sign.z) ^ 2 < APART ^ 2 then return no('taken') end
    end
    local why, count = noRoom(player, how)
    if why then return no(why, count) end

    sign.owner, sign.name, sign.kept = licence(player), nameOf(player), how == 'staff' and data.keep == true
    add(sign, player)
    no(nil)                                            -- nothing is wrong
end)

-- The sign that he wants to change, or nil. The reason has been told then.
local function wanted(player, id, event)
    local function no(why) say(player, 'answer', event, why) end
    if again(player, 'action', 1000) then return no('quick') end
    local sign = signs[id]
    if not sign then return no('gone') end
    local his = rights(player)
    local how = may(player, sign, his)
    if not how or how == 'tamper' and event == 'remove' then return no('no_right') end
    if Bridge.helpless(player) then return no('not_now') end
    if not isNear(player, sign, REACH) then return no('too_far') end
    return sign, how, his == 'staff'
end

-- He wants to write on this sign: open the panel. Whoever tampers has to work first, and the time runs from now on.
listen('change', function(player, id)
    local sign, how, staff = wanted(player, id, 'change')
    if not sign then return end
    work[player] = how == 'tamper' and { sign = sign, since = GetGameTimer() } or nil
    say(player, 'open', { id = sign.id, staff = staff, keep = sign.kept or nil, work = how == 'tamper' and TAMPER or nil })
end)

listen('write', function(player, id, data)
    local sign, how, staff = wanted(player, id, 'write')
    if not sign then return end
    local his = work[player]
    if how == 'tamper' and not (his and his.sign == sign and GetGameTimer() - his.since >= TAMPER * 1000 - 500) then
        return say(player, 'answer', 'write', 'not_now')
    end
    data = type(data) == 'table' and data or {}
    local pages, why = textOf(data.pages)
    if not pages then return say(player, 'answer', 'write', why) end

    sign.pages, sign.colour, sign.flash, sign.name = pages, colourOf(data.colour) or sign.colour, data.flash == true, nameOf(player)
    if how == 'change' and type(data.slow) == 'boolean' then sign.slow = data.slow end
    local kept = sign.kept
    if staff and type(data.keep) == 'boolean' then
        if kept and not data.keep then sign.owner, sign.left = licence(player), nil end        -- a sign like any other from now on, and his
        sign.kept = data.keep
        if sign.kept then sign.script = nil end                                -- it belongs to the staff now, and stays when the script stops
    end
    if kept or sign.kept then save() end
    work[player] = nil
    changed(sign, how == 'tamper' and 'tamper' or 'write', player)
    say(player, 'answer', 'write')
end)

listen('remove', function(player, id)
    local sign = wanted(player, id, 'remove')
    if not sign then return end
    remove(sign, player)
    say(player, 'answer', 'remove')
end)

-- His signs go some time after him, unless he comes back.
AddEventHandler('playerDropped', function()
    local player, who, left, any = tonumber(source), licence(source), {}, false
    last[player], work[player] = nil, nil
    for _, sign in pairs(signs) do
        if sign.owner == who then sign.left, any = left, true end
    end
    if not any or AWAY <= 0 then return end
    SetTimeout(math.floor(AWAY * 60000), function()
        for _, sign in ipairs(all()) do
            if sign.left == left and not sign.kept then remove(sign, 0) end
        end
    end)
end)

-- The command ---------------------------------------------------------------------------------------------------------------------

local function clear(player, metres)
    if player ~= 0 and rights(player) ~= 'staff' then return say(player, 'answer', 'clear', 'no_right') end
    local reach = tonumber(metres)
    if metres and not (reach and reach > 0 and reach < 100000) then return say(player, 'answer', 'clear', 'failed') end
    local count, kept = 0, false
    for _, sign in ipairs(all()) do
        if not metres or isNear(player, sign, reach) then
            remove(sign, player, true)
            count, kept = count + 1, kept or sign.kept
        end
    end
    if kept then save() end                            -- once: everybody waits for the disk
    print(('%s took away %d signs.'):format(player == 0 and 'The console' or ('%s (%d)'):format(nameOf(player), player), count))
    if player ~= 0 then say(player, 'answer', 'clear', 'cleared', count) end
end

if COMMAND ~= '' then
    RegisterCommand(COMMAND, function(player, args)
        if player == 0 and (args[1] ~= 'clear' or args[2]) then
            return print(('%d signs stand on the server. %s clear = take all of them away.'):format(#all(), COMMAND))
        end
        if args[1] == 'clear' then clear(player, args[2]) else open(player) end
    end, false)
end

-- For other scripts: README, "For your other scripts". Rights and limits do not count here, the check of the text does.
-- "No" is false and never nil: FiveM loses everything that an export returns after a nil, so nobody would hear the reason. -----------

-- A vector3, a vector4 or a table with the same names: whatever has this part.
local function part(value, name)
    local ok, found = pcall(function() return value[name] end)
    if ok then return found end
end

exports('Put', function(kind, at, turn, pages, options)
    local flat = type(turn) == 'number'
    local sign, why = make({ kind = kind, x = part(at, 'x'), y = part(at, 'y'), z = part(at, 'z'), rx = flat and 0 or part(turn, 'x'), ry = flat and 0 or part(turn, 'y'),
        rz = flat and turn or part(turn, 'z'), pages = Pages.short(pages), colour = part(options, 'colour'), flash = part(options, 'flash'), slow = part(options, 'slow') })
    if not sign then return false, why end
    sign.script = GetInvokingResource() or GetCurrentResourceName()
    return add(sign, 0)
end)

exports('Write', function(id, pages, options)
    local sign = signs[id]
    if not sign then return false, 'gone' end
    local read, why = textOf(Pages.short(pages))
    if not read then return false, why end
    local flash, slow = part(options, 'flash'), part(options, 'slow')
    sign.pages, sign.colour, sign.name = read, colourOf(part(options, 'colour')) or sign.colour, nil
    if type(flash) == 'boolean' then sign.flash = flash end
    if type(slow) == 'boolean' then sign.slow = slow end
    if sign.kept then save() end
    changed(sign, 'write', 0, true)                    -- no line in the console, it may be a countdown
    return true
end)

exports('Remove', function(id)
    local sign = signs[id]
    if sign then remove(sign, 0) end
    return sign ~= nil
end)

exports('List', function()
    local out = {}
    for n, sign in ipairs(all()) do
        out[n] = forPlayers(sign)
        out[n].kept, out[n].name, out[n].script = sign.kept == true, sign.name, sign.script
    end
    return out
end)

-- The signs of a script go with it: it puts them up again when it starts. When we stop ourselves, the last number is stored: another script may still
-- have an old one, and it must not hit a new sign.
AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then return SetResourceKvp('number', tostring(number)) end
    for _, sign in ipairs(all()) do
        if sign.script == name then remove(sign, 0) end
    end
end)

-- The start -----------------------------------------------------------------------------------------------------------------------

if not LoadResourceFile(GetCurrentResourceName(), 'stream/gi0_sign_trailer.ydr') then
    print('^1The 3D objects are missing: there is nothing in the folder "stream". Take the ZIP from the Releases page, not the source code.^7')
end

if Config.Language and tostring(Config.Language):lower() ~= 'auto' and not language() then
    local codes = {}
    for code in pairs(Texts) do codes[#codes + 1] = ("'%s'"):format(code) end
    table.sort(codes)
    print(('^3config.lua: Config.Language: there are no texts for "%s". Write one of these: %s. Until then they are English.^7'):format(tostring(Config.Language), table.concat(codes, ', ')))
end

-- "%s" and "%d" stand where a key or a number comes. Translation programs like to make "% s" out of them, or lose them.
for code, words in pairs(Texts) do
    for key, gap in pairs({ hold = '%s', too_many = '%d', working = '%d', cleared = '%d', page = '%d', line = '%d' }) do
        local text = words[key]
        if text and not (type(text) == 'string' and text:find(gap, 1, true) and pcall(string.format, text, gap == '%s' and '' or 1)) then
            print(('^3texts.lua: "%s" of \'%s\' has to have %s in it, written exactly like this. A key or a number comes there.^7'):format(key, code, gap))
        end
    end
end

-- What is wrong with a ready message, or nothing. The panel leaves out what does not fit, and takes no notice of a colour that there is not.
local WRONG = { too_long = 'it is too long for the sign', bad_word = 'it has one of Config.BadWords in it', empty = 'it is empty' }
local function mistake(message)
    local page = type(message) == 'table' and message or { message }
    if type(page[1]) == 'table' then return 'there is a bracket too many' end
    for name, value in pairs(page) do
        if name == 'arrow' and not Pages.ARROWS[value] or name == 'colour' and not colourOf(value) then return ('there is no %s "%s"'):format(name, tostring(value)) end
        if type(name) == 'string' and name ~= 'arrow' and name ~= 'colour' and name ~= 'lines' then return ('"%s" means nothing, there are only arrow and colour'):format(name) end
    end
    if #page > Pages.MOST then return 'it has more than three lines' end
    local _, why = textOf(Pages.short(page))
    return WRONG[why]
end
local function check(list, where)
    for n, message in ipairs(type(list) == 'table' and list or {}) do
        local what = mistake(message)
        if what then print(('^3%s: number %d cannot be used as it is, %s.^7'):format(where, n, what)) end
    end
end

local own, spoken, named = Config.Messages, language() or 'en', false
for name in pairs(type(own) == 'table' and own or {}) do named = named or type(name) ~= 'number' end
if own and type(own) ~= 'table' then
    print("^3config.lua: Config.Messages has to be a list, for example { { 'ROAD', 'CLOSED' } }. Until then there are only our own messages.^7")
elseif named then
    print("^3config.lua: Config.Messages: each message has a pair of brackets of its own, and no name before it: { { 'ROAD', 'CLOSED', arrow = 'left' } }.^7")
else
    check(own, 'config.lua: Config.Messages')
end
for _, kind in ipairs({ 'ready', 'jokes' }) do check(Texts[spoken][kind], ("texts.lua: %s of '%s'"):format(kind, spoken)) end

number = tonumber(GetResourceKvpString('number')) or 0
local stored = GetResourceKvpString('signs')
if stored and stored ~= '' then
    local ok, list = pcall(json.decode, stored)
    local lost = 0
    for _, data in pairs(ok and type(list) == 'table' and list or {}) do
        local sign, why = make(data)
        if sign then
            sign.kept, sign.name = true, type(data.name) == 'string' and data.name or nil
            number = number + 1
            sign.id, signs[number] = number, sign
        else
            lost = lost + 1
            print(('A stored sign is left out: %s'):format(why))
        end
    end
    if not ok or type(list) ~= 'table' or lost > 0 then
        SetResourceKvp('signs_broken', stored)         -- nothing is thrown away
        print(lost > 0 and ('%d stored signs could not be read. The others stand.'):format(lost) or 'The stored signs could not be read. The script starts without them.')
    end
end
