-- Where the prices come from. If a petrol script runs that we can read, the signs show what its pumps charge and never something else. We only read: its
-- settings file runs once more in a room of its own, where it reaches nothing of the server.
-- You run something else? It can tell us its prices: README, "For your other scripts".

Petrol = { now = {} }                                  -- now: what Petrol.look() has found last

local US = GetCurrentResourceName()
-- The petrol scripts that we look for, by their names. If several of them run, the first one here that says a price counts. Any other name: Config.Petrol.
local LIST = { 'ox_fuel', 'qb-fuel', 'ps-fuel', 'cdn-fuel', 'lc_fuel', 'mnr_fuel', 'pixel-fuelco', 'cc-fuel', 'LegacyFuel' }
-- Whoever has one of these words in his name and is not in the list is a petrol script that we cannot read, most likely.
local WORDS = { 'fuel', 'petrol', 'gasoline', 'gas[_%-]?station' }
local FILES = { 'config.lua', 'Config.lua', 'shared/config.lua', 'shared/settings.lua', 'config/config.lua' }
local PUMP = '@' .. US .. '/pump.lua'                  -- this line in the manifest of a petrol script: its pumps ask the sign for the price
local AGAIN = 30000                                    -- milliseconds. Some keep the prices of their stations in the database: we look there so often
local ENOUGH = 100000                                  -- so often a settings file may ask for something that we do not have

-- Reading a settings file ---------------------------------------------------------------------------------------------------------

-- Stands for everything that a settings file may ask for and that we do not have: a table with nothing in it, a function that does nothing, zero.
-- A file that waits for another script asks for it again and again, and in here nothing ever comes. The whole server would stand still, so at some point it gets an error.
local nothing, asked = {}, 0
local function gives(answer)
    return function()
        asked = asked + 1
        if asked > ENOUGH then error('it waits for something', 0) end
        return answer
    end
end
local same, zero, no, empty = gives(nothing), gives(0), gives(false), gives('')
setmetatable(nothing, { __index = same, __newindex = same, __call = same, __concat = empty, __len = zero, __unm = zero,
    __add = zero, __sub = zero, __mul = zero, __div = zero, __mod = zero, __pow = zero, __idiv = zero, __lt = no, __le = no, __tostring = empty })

local function place(x, y, z, w) return { x = x, y = y, z = z, w = w } end

-- The settings of a file: the table that it returns, or its Config.
local function run(text, name)
    local room = { Config = {}, vector2 = place, vector3 = place, vector4 = place, vec2 = place, vec3 = place, vec4 = place, vec = place, joaat = joaat, GetHashKey = joaat }
    for _, key in ipairs({ 'math', 'string', 'table' }) do
        room[key] = {}
        for part, value in pairs(_G[key]) do room[key][part] = value end
    end
    for _, key in ipairs({ 'pairs', 'next', 'type', 'tonumber', 'tostring', 'select', 'setmetatable' }) do room[key] = _G[key] end
    function room.ipairs(list) return ipairs(list == nothing and {} or list) end
    setmetatable(room, { __index = same })
    asked = 0
    local ok, result = pcall(load(text, '@' .. name, 't', room) or error)
    if not ok then return nil end
    local own = rawget(room, 'Config')
    return type(result) == 'table' and result ~= nothing and result or type(own) == 'table' and own ~= nothing and own or nil
end

-- What we know --------------------------------------------------------------------------------------------------------------------

local function number(value) return type(value) == 'number' and value == value and value or nil end

-- Which script is it? What stands in its settings says so: names change, and many are copies of each other. What comes back:
--   one = one price for everything, or prices = { regular = 1.55, ... }
--   asks = its pumps can ask the sign (pump.lua), server = but its server works out what a player pays, and has to ask as well
--   table = the prices of stations that belong to players stand in this table of the database, places = where these stations are
local function known(c)
    local cost, tax, kinds = number(c.CostMultiplier), number(c.GlobalTax), type(c.DefaultValues) == 'table' and c.DefaultValues.fuelPrice
    if number(c.priceTick) and number(c.refillValue) and c.refillValue > 0 then
        if c.exploitdrop ~= nil then return nil end                                         -- LNS_Fuel: its stations have prices that only it knows
        return { one = c.priceTick / c.refillValue, asks = true }                             -- ox_fuel
    elseif type(kinds) == 'table' then                                                       -- lc_fuel
        local info, owned = { prices = {} }, c.PlayerOwnedGasStations
        for fuel, price in pairs(kinds) do info.prices[fuel] = number(price) end
        local electric = type(c.Electric) == 'table' and c.Electric.enabled and c.Electric.chargeTypes
        if type(electric) == 'table' and type(electric.fast) == 'table' then info.prices.electric = number(electric.fast.price) end
        if type(owned) == 'table' and owned.enabled == true then
            info.places = {}
            for id, station in pairs(owned.gasStations or {}) do info.places[id] = station.vector end
            info.table = 'SELECT gas_station_id AS id, price / 100 AS regular, price_plus / 100 AS plus, price_premium / 100 AS premium, '
                .. 'price_diesel / 100 AS diesel, price_electricfast / 100 AS electric FROM gas_station_business'
        end
        return info
    elseif cost and tax then
        local info = { one = cost * (1 + tax / 100), asks = true }                            -- ps-fuel
        if c.PlayerOwnedGasStationsEnabled ~= nil then                                        -- cdn-fuel
            if c.ElectricVehicleCharging == true then info.electric = number(c.ElectricChargingPrice) and c.ElectricChargingPrice * (1 + tax / 100) end
            if c.PlayerOwnedGasStationsEnabled == true and type(c.GasStations) == 'table' then
                info.asks, info.places = false, {}
                for id, station in pairs(c.GasStations) do info.places[id] = station.pedcoords end
                info.table = ('SELECT location AS id, fuelprice * %s AS regular FROM fuel_stations'):format(1 + tax / 100)
            end
        end
        return info
    elseif cost then
        return { one = cost / 1.5, asks = true }                                              -- LegacyFuel, cc-fuel
    elseif number(c.FuelPrice) then
        return { one = c.FuelPrice, asks = true, server = 'server/main.lua' }                 -- qb-fuel
    elseif number(c.fuelPrice) then
        return { one = c.fuelPrice }                                                          -- mnr_fuel
    elseif type(c.Promos) == 'table' and type(c.Stations) == 'table' then
        local info = { prices = {}, places = {}, tells = true }                               -- pixel-fuelco
        for _, station in pairs(c.Stations) do
            if type(station) == 'table' and station.id then info.places[station.id] = station.center end
        end
        return info
    end
end

-- Does this script have the line with pump.lua in its manifest?
local function linked(name, info)
    if not info.asks then return false end
    local there = false
    for _, kind in ipairs({ 'shared_script', 'client_script' }) do
        for n = 0, GetNumResourceMetadata(name, kind) - 1 do there = there or GetResourceMetadata(name, kind, n) == PUMP end
    end
    if there and info.server then
        local text = LoadResourceFile(name, info.server)
        info.half = not (text and text:find('exports[%p\'"]+' .. US .. '[\'"%]]*:Price'))      -- only one of the two changes has been made
        there = not info.half
    end
    return there
end

-- pixel-fuelco has a price for every station, which can change at any time, and says it to whoever asks.
local function listen(info)
    local stations = {}
    for id, at in pairs(info.places) do
        local ok, price = pcall(function() return exports[info.script]:GetPriceForStation(id) end)
        if ok and number(price) then stations[#stations + 1] = { at = at, prices = { regular = price } } end
    end
    info.stations = stations
end

local function read(name)
    for _, file in ipairs(FILES) do
        local text = LoadResourceFile(name, file)
        local settings = text and run(text, name .. '/' .. file)
        local info = settings and known(settings)
        if info then
            info.script, info.linked = name, linked(name, info)
            return info
        end
    end
end

-- What the console says about it, each thing once ------------------------------------------------------------------------------------

local function listed(name)
    for _, known in ipairs(LIST) do if known:lower() == name:lower() then return true end end
    return false
end

local said = {}
local function say(text, ...)
    text = text:format(...)
    if not said[text] then print(text) end
    said[text] = true
end

-- It has told us its prices: exports Set and SetAll in server.lua.
function Petrol.told(script) say('Petrol script: %s. It tells the signs its prices.', script) end

-- told(name): has this script told us prices before? We may have started again since then.
local function report(info, told)
    if info.absent then
        SetTimeout(60000, function()                   -- it may still start
            if Petrol.now == info then say('^3config.lua: Config.Petrol: no script with the name "%s" runs. The signs show Config.Lines, and nobody can change a price.^7', info.script) end
        end)
    elseif info.strange and told(info.script) then
        Petrol.told(info.script)
    elseif info.strange then
        say('^3We cannot read the prices of "%s". Until it tells them to us, the signs show Config.Lines, and nobody can change a price: the pumps would not charge it. README, "Your petrol script".^7',
            table.concat(info.strange, '" and "'))
        if Config.Petrol == 'auto' and not listed(info.script) then
            say("^3Is it a script from our list with another name? Then write Config.Petrol = '%s' into config.lua. Is it no petrol script, or one of your own that asks the signs? Then write Config.Petrol = false.^7", info.script)
        end
    elseif info.half then
        say('^3%s: the line with pump.lua is there, but %s does not ask the sign yet. Until then the signs show its one price. README, "Your petrol script".^7', info.script, info.server)
    elseif info.linked then
        say('Petrol script: %s. Its pumps charge what the signs say.', info.script)
    elseif info.asks then
        say('Petrol script: %s. The signs show its one price for everything, %s. With one more line in its manifest every station and every kind of petrol can have a price of its own: README, "Your petrol script".',
            info.script, Prices.text(info.one))
    elseif not info.table then
        say('Petrol script: %s. The signs show its prices.', info.script)
    end
end

-- The database --------------------------------------------------------------------------------------------------------------------

local waiting                                          -- since when we wait for its answer

local function ask(info, done)
    if waiting then return end
    if GetResourceState('oxmysql') ~= 'started' then
        return say('^3The stations of %s belong to players, and without oxmysql we cannot read their prices. The signs show those from its settings.^7', info.script)
    end
    waiting = GetGameTimer()
    pcall(function()
        exports.oxmysql:query(info.table, {}, function(rows)
            waiting = nil
            if type(rows) ~= 'table' or Petrol.now ~= info then return end
            say('Petrol script: %s. The signs show its prices, also those of every owner.', info.script)
            info.stations = {}
            for _, row in ipairs(rows) do
                local prices, at = {}, info.places[row.id] or info.places[tonumber(row.id)] or info.places[tostring(row.id)]
                for fuel, price in pairs(row) do
                    if fuel ~= 'id' then prices[fuel] = number(tonumber(price)) end
                end
                prices.electric = prices.electric or info.electric
                if at then info.stations[#info.stations + 1] = { at = at, prices = prices } end
            end
            done()
        end)
    end)
end

-- Which one runs? ------------------------------------------------------------------------------------------------------------------

-- Whatever goes wrong with the settings of another script: ours goes on, and takes it for one that it cannot read.
local function try(name)
    local fine, info = pcall(read, name)
    if fine then return info end
    say('^3Reading the settings of "%s" went wrong: %s^7', name, info)
end

-- Can this be the petrol script?
local function maybe(name)
    if name == US or not Config.Petrol then return false end
    if Config.Petrol ~= 'auto' then return name:lower() == Config.Petrol:lower() end
    for _, word in ipairs(WORDS) do if name:lower():find(word) then return true end end
    return false
end

-- Has it to do with our prices when this script starts or stops? Beside a petrol script that we read, others with such a name do not count.
function Petrol.concerns(name)
    local now = Petrol.now
    return name == now.script or maybe(name) and (not now.script or now.strange ~= nil or listed(name))
end

-- Looks which petrol script runs. done: called whenever prices come later or change. told: see report().
function Petrol.look(done, told)
    local running, others, found, first = {}, {}, nil, nil
    for n = 0, GetNumResources() - 1 do                -- not by asking for each name: a script can also answer to the names of others ("provide")
        local name = GetResourceByFindIndex(n)
        if name and maybe(name) and GetResourceState(name) == 'started' then
            running[name:lower()], others[#others + 1] = name, name
        end
    end
    for _, name in ipairs(Config.Petrol == 'auto' and LIST or { Config.Petrol or nil }) do
        local his = running[name:lower()]
        first, found = first or his, found or his and try(his)
    end
    table.sort(others)
    if not found and (#others > 0 or Config.Petrol and Config.Petrol ~= 'auto') then
        found = { script = first or others[1] or Config.Petrol, strange = others, absent = #others == 0 }
    end
    waiting, Petrol.now = nil, found or {}
    if not found then return end
    report(found, told)
    if found.table or found.tells then
        CreateThread(function()
            while Petrol.now == found do
                if found.tells then
                    listen(found)
                    done()
                elseif waiting and GetGameTimer() - waiting > 2 * AGAIN then
                    return say('^3The database does not say the prices of %s. The signs show the prices from its settings.^7', found.script)
                else
                    ask(found, done)
                end
                Wait(AGAIN)
            end
        end)
    end
end
