-- The server knows which car has a light and decides everything. A player's game only says that he has tapped or held the key.
-- Where exactly the light sits on the roof every game finds out for itself (roof.lua), so nobody can send a place that is wrong.

local COLOURS = {} for _, colour in ipairs(Colours) do COLOURS[colour] = true end
local WRECK, LOOK = -3999.0, 5000                      -- what the game says about an engine that has blown up; milliseconds between two looks at the cars
local TOGETHER = 900                                   -- milliseconds: within that time both in front have reached for it at once

local lights, any = {}, false                          -- [network number of the car] = light, and whether somebody looks after them
local last = {}                                        -- for each player: when he did what

-- The owner's settings, also when he has written them a little differently.
local unknown = {}                                     -- what stands in the place of a colour, and is none
local function shown(value) return type(value) == 'table' and 'a list' or ('"%s"'):format(tostring(value)) end
local function complain(setting)
    if #unknown > 0 then print(('^3config.lua: %s: there is no light in %s. The colours are %s.^7'):format(setting, table.concat(unknown, ', '), table.concat(Colours, ', '))) end
    unknown = {}
end
local function colours(value)
    local out, seen = {}, {}
    local function add(colour)
        local name = type(colour) == 'string' and colour:lower()
        if not COLOURS[name] then unknown[#unknown + 1] = shown(colour)
        elseif not seen[name] then out[#out + 1], seen[name] = name, true end
    end
    if type(value) ~= 'table' then value = { value } end
    for _, colour in ipairs(value) do add(colour) end                                                       -- { 'blue', 'red' }
    for _, colour in ipairs(Colours) do if value[colour] then add(colour) end end                             -- { blue = true }
    for name, on in pairs(value) do if on and type(name) == 'string' and name ~= 'grade' and not COLOURS[name] then add(name) end end        -- { colour = 'red' }
    return out
end

-- Can everything be read that stands there about a job? Not a grade that is a word, nor a name before the colours: in doubt nobody gets what was meant for
-- others, no recruit the siren of the boss and no mechanic the blue light of the police.
local function clear(job, value)
    if type(job) ~= 'string' or job:find(',') then return false end
    for name, what in pairs(type(value) == 'table' and value or {}) do
        if name == 'grade' then what = tonumber(what) elseif type(name) == 'string' then what = COLOURS[name:lower()] else what = type(what) == 'string' end
        if not what then return false end
    end
    return true
end

local JOBS = {}                                        -- [name in small letters] = { colours = list, grade = lowest grade }
for name, value in pairs(type(Config.Jobs) == 'table' and Config.Jobs or { Config.Jobs }) do
    if type(name) == 'number' then name, value = value, value and true end                                  -- { 'police', 'ambulance' }
    if value and not clear(name, value) then
        print(("^3config.lua: there is a mistake in Config.Jobs (%s), so nobody gets a siren by it. Write it like police = { 'blue', 'red', grade = 2 }, the grade as a number.^7")
            :format(type(name) == 'table' and 'a bracket too many' or shown(name)))
    elseif value then
        local grade, before = tonumber(type(value) == 'table' and value.grade or value), #unknown           -- police = 2 means: from this grade on
        local his = (value == true or tonumber(value)) and {} or colours(value)
        if #his == 0 and #unknown == before then his = { 'blue' } end                                       -- not a word about colours
        if #his > 0 then JOBS[name:lower():match('^%s*(.-)%s*$')] = { colours = his, grade = grade or 0 } end      -- only colours that do not exist: then no light at all
    end
end
complain('Config.Jobs')
local EVERYONE = Config.Everyone == true and Colours or Config.Everyone and colours(Config.Everyone) or {}
complain('Config.Everyone')

-- The language of the texts, or nothing if there are none for it. "pt-BR" is "pt".
local function language()
    local code = tostring(Config.Language or 'auto'):lower()
    if code == 'auto' then code = GetConvar('txAdmin-version', '') ~= '' and GetConvar('txAdmin-locale', 'en'):lower() or 'en' end
    local short = code:match('^(%a%a)[-_]')
    return Texts[code] and code or Texts[short] and short or nil
end

-- Players ------------------------------------------------------------------------------------------------------------------------

local function say(player, event, ...) TriggerClientEvent('gi0rgi0_roofsiren:' .. event, player, ...) end

-- Has he done this within so many milliseconds? If not, it counts from now on.
local function again(player, what, wait)
    local his, now = last[player] or {}, GetGameTimer()
    if his[what] and now - his[what] < wait then return true end
    his[what], last[player] = now, his
    return false
end

-- What a player's game says. Events that another script on the server makes up do not count, and what we cannot read does nothing.
local function listen(event, fn)
    RegisterNetEvent('gi0rgi0_roofsiren:' .. event, function(...)
        local player = tonumber(source)
        if not player or player <= 0 then return end
        local ok, problem = pcall(fn, player, ...)
        if not ok and not again(player, 'broken', 60000) then
            print(('Something from the game of player %d could not be read: %s'):format(player, problem))
        end
    end)
end

local function has(list, colour)
    for _, one in ipairs(list) do if one == colour then return true end end
    return false
end

-- The colours that he may use, the first one is that of the key: those of his job, then those for everybody, and with the permission all there are. Or
-- nothing. An admin who may use every command also has "command.roofsirenstaff".
local function coloursOf(player)
    local job, grade = Bridge.job(player)
    local his = job and JOBS[job:lower()]
    local all = IsPlayerAceAllowed(player, 'roofsiren.use') or IsPlayerAceAllowed(player, 'command.roofsirenstaff')
    local out = {}
    for _, list in ipairs({ his and (tonumber(grade) or 0) >= his.grade and his.colours or {}, EVERYONE, all and Colours or {} }) do
        for _, colour in ipairs(list) do if not has(out, colour) then out[#out + 1] = colour end end
    end
    return #out > 0 and out or nil
end

local function licence(player) return GetPlayerIdentifierByType(player, 'license') or 'player:' .. player end

-- The car in which he sits at the wheel or beside the driver, and on which side. Or nothing, and why not.
local function carOf(player)
    local ped = GetPlayerPed(player)
    local car = ped ~= 0 and GetVehiclePedIsIn(ped, false) or 0
    local side = car ~= 0 and (GetPedInVehicleSeat(car, -1) == ped and 'left' or GetPedInVehicleSeat(car, 0) == ped and 'right')
    if not side then return nil, 'no_seat' end
    if GetVehicleType(car) ~= 'automobile' then return nil, 'no_roof' end
    return car, side
end

-- Lights -------------------------------------------------------------------------------------------------------------------------

local function forPlayers(light) return { model = light.model, colour = light.colour, flashing = light.flashing, side = light.side, sound = light.sound or nil } end

-- Everybody hears of a change, and so do scripts of the owner: network number of the car, what, player (0 = a script or the server).
local function tell(net, what, player)
    say(-1, 'light', net, lights[net] and forPlayers(lights[net]) or false, what, player)
    TriggerEvent('gi0rgi0_roofsiren:changed', net, what, player)
end

local function drop(net, what, player)
    lights[net] = nil
    tell(net, what, player)
end

-- Is his car still there, and whole? If it goes between two of these questions, the server answers with an error.
local function whole(net, light)
    return DoesEntityExist(light.car) and NetworkGetNetworkIdFromEntity(light.car) == net and GetVehicleEngineHealth(light.car) > WRECK
end

-- While there are lights: a look now and then whether their cars are all right.
local function watch()
    if any then return end
    any = true
    CreateThread(function()
        while next(lights) do
            Wait(LOOK)
            local gone = {}
            for net, light in pairs(lights) do
                local ok, fine = pcall(whole, net, light)
                if not ok or not fine then gone[#gone + 1] = net end
            end
            for _, net in ipairs(gone) do drop(net, 'gone', 0) end
        end
        any = false
    end)
end

local function put(car, colour, side, player)
    local net = NetworkGetNetworkIdFromEntity(car)
    lights[net] = { car = car, model = GetEntityModel(car), colour = colour, flashing = true, side = side, by = player ~= 0 and licence(player) or nil, since = GetGameTimer() }
    tell(net, 'put', player)
    watch()
end

-- Without the flashing there is no sound either, and it does not come back by itself.
local function flash(net, on, player)
    local light = lights[net]
    light.flashing, light.sound = on, on and light.sound
    tell(net, on and 'on' or 'off', player)
end

local function paint(net, colour, player)
    local light = lights[net]
    light.colour, light.flashing, light.sound = colour, true, Sounds[colour] and light.sound
    tell(net, 'colour', player)
end

local function sound(net, on, player)
    local light = lights[net]
    light.sound, light.flashing = on, on or light.flashing
    tell(net, on and 'sound' or 'silent', player)
end

-- A car that goes takes its light along: the game soon gives its number to another one.
AddEventHandler('entityRemoved', function(entity)
    for net, light in pairs(lights) do
        if light.car == entity then return drop(net, 'gone', 0) end
    end
end)

-- What players ask for -------------------------------------------------------------------------------------------------------------

listen('tap', function(player, colour)
    if again(player, 'tap', 300) then return end
    local his = coloursOf(player)
    if not his then return say(player, 'no', 'no_right') end
    local car, side = carOf(player)
    if not car then return say(player, 'no', side) end
    if Bridge.helpless(player) then return say(player, 'no', 'not_now') end
    colour = type(colour) == 'string' and colour ~= '' and colour:sub(1, 20):lower() or nil
    if colour and not has(his, colour) then return say(player, 'no', 'no_colour', table.concat(his, ', ')) end

    local net = NetworkGetNetworkIdFromEntity(car)
    local light = lights[net]
    if not light then
        put(car, colour or his[1], side, player)
    elseif colour and colour ~= light.colour then
        paint(net, colour, player)
    elseif not light.by or light.by == licence(player) or GetGameTimer() - light.since > TOGETHER then        -- or else the second one wants it up there as well
        flash(net, not light.flashing, player)
    end
end)

listen('hold', function(player)
    if again(player, 'hold', 300) then return end
    local car, why = carOf(player)
    if not car then return say(player, 'no', why) end
    local net = NetworkGetNetworkIdFromEntity(car)
    local light = lights[net]
    if not light then return end
    if light.by ~= licence(player) and not coloursOf(player) then return say(player, 'no', 'no_right') end
    if Bridge.helpless(player) then return say(player, 'no', 'not_now') end
    drop(net, 'remove', player)
end)

-- The other key. If there is no siren on his car it does nothing and says nothing: on this server the key may be for something else as well.
listen('sound', function(player)
    if again(player, 'sound', 300) then return end
    local car = carOf(player)
    local net = car and NetworkGetNetworkIdFromEntity(car)
    local light = net and lights[net]
    if not light then return end
    if not coloursOf(player) then return say(player, 'no', 'no_right') end
    if Bridge.helpless(player) then return say(player, 'no', 'not_now') end
    if not Sounds[light.colour] then return say(player, 'no', 'no_sound') end
    sound(net, not light.sound, player)
end)

-- His game has started: the language and all lights.
listen('hello', function(player)
    if again(player, 'hello', 3000) then return end
    local list = {}
    for net, light in pairs(lights) do
        local entry = forPlayers(light)
        entry.net = net
        list[#list + 1] = entry
    end
    say(player, 'list', language() or 'en', list)
end)

AddEventHandler('playerDropped', function() last[tonumber(source) or 0] = nil end)

-- For other scripts on the server. car = the entity, as CreateVehicleServerSetter or GetVehiclePedIsIn give it. ---------------------

local function known(car)
    if type(car) ~= 'number' or car == 0 or not DoesEntityExist(car) then return nil, 'no_car' end
    if GetVehicleType(car) ~= 'automobile' then return nil, 'no_roof' end
    return NetworkGetNetworkIdFromEntity(car)
end

-- Puts a light on the roof, flashing, or gives the one that is there another colour. side = 'left' (over the driver) or 'right'.
exports('Put', function(car, colour, side)
    local net, why = known(car)
    if not net then return false, why end
    colour = colour == nil and 'blue' or type(colour) == 'string' and colour:lower() or colour
    if not COLOURS[colour] then return false, 'no_colour' end
    if not lights[net] then put(car, colour, side == 'right' and 'right' or 'left', 0)
    elseif lights[net].colour ~= colour then paint(net, colour, 0)
    elseif not lights[net].flashing then flash(net, true, 0) end
    return true
end)

-- Starts and stops the flashing.
exports('Flash', function(car, on)
    local net = known(car)
    if not net or not lights[net] then return false end
    on = on ~= false
    if lights[net].flashing ~= on then flash(net, on, 0) end
    return true
end)

-- Starts and stops the sound. With the sound it flashes, too. False: no light on this car, or its colour has no sound.
exports('Sound', function(car, on)
    local net = known(car)
    local light = net and lights[net]
    on = on ~= false
    if not light or on and not Sounds[light.colour] then return false end
    if (light.sound or false) ~= on then sound(net, on, 0) end
    return true
end)

exports('Remove', function(car)
    local net = known(car)
    if not net or not lights[net] then return false end
    drop(net, 'remove', 0)
    return true
end)

-- { colour, flashing, side, sound } or nothing
exports('Get', function(car)
    local net = known(car)
    local light = net and lights[net]
    return light and { colour = light.colour, flashing = light.flashing, side = light.side, sound = light.sound or false } or nil
end)

-- The start: what the owner has written that nobody can use ------------------------------------------------------------------------

if Config.Language and tostring(Config.Language):lower() ~= 'auto' and not language() then
    local codes = {}
    for code in pairs(Texts) do codes[#codes + 1] = ("'%s'"):format(code) end
    table.sort(codes)
    print(('^3config.lua: Config.Language: there are no texts for %s. Write one of these: %s. Until then they are English.^7'):format(shown(Config.Language), table.concat(codes, ', ')))
end

if not Texts.en then print('^3texts.lua: the English texts (Texts.en) are gone. They take the place of every line that another language does not have, so copy a block and do not change it.^7') end

-- "%s" stands where the colours or a key come. Translation programs like to make "% s" out of it, or lose it.
for code, words in pairs(Texts) do
    for _, key in ipairs({ 'no_colour', 'tip_tap', 'tip_hold', 'tip_sound' }) do
        local text = words[key]
        if text and not (type(text) == 'string' and text:find('%s', 1, true) and pcall(string.format, text, '')) then
            print(('^3texts.lua: "%s" of \'%s\' has to have %%s in it, written exactly like this. The colours or a key come there.^7'):format(key, code))
        end
    end
end
