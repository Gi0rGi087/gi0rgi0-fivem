-- The lines of a sign, and how a price is written on it. No natives here: the server works out the prices with it, and the game draws them.

Prices = { LINES = 4, HERE = 90.0, lines = {}, takes = {} }                 -- lines on a sign; a station reaches so many metres, for its signs and for its pumps; the owner's lines that can be used; [class of vehicles] = fuel

-- The colour of the digits if the owner names none, and the colour of the panel with the name beside them.
local COLOUR = { regular = 'red', plus = 'red', premium = 'red', diesel = 'green', electric = 'amber', kerosene = 'white' }
Prices.PANEL = { red = 'A5121B', green = '0E7A3C', amber = 'B86E00', white = '1D4E9E' }
Prices.NAMES = { gas = 'regular', gasoline = 'regular', petrol = 'regular', super = 'plus', kerosin = 'kerosene', kwh = 'electric' }      -- what others call them

local DECIMALS = Config.Decimals
local ROOM = 4                                         -- digits

function Prices.fuel(name)
    name = type(name) == 'string' and name:lower() or ''
    name = Prices.NAMES[name] or name
    return COLOUR[name] and name or nil
end

-- A number that can be a price, or nothing. NaN is not equal to itself.
function Prices.number(value)
    value = tonumber(value)
    return value and value == value and value >= 0 and value < 10 ^ ROOM - .5 and value + 0.0 or nil
end

-- '1.99', '12.50', '125.0', '1250': as many digits after the point as there is room for.
function Prices.text(price)
    for decimals = DECIMALS, 0, -1 do
        local text = ('%%.%df'):format(decimals):format(price)
        if #text - (decimals > 0 and 1 or 0) <= ROOM then return text end
    end
    return ('-'):rep(ROOM)
end

-- A price is always what the sign can show, so that nobody pays something else than he reads.
function Prices.round(price) return tonumber(Prices.text(price)) + 0.0 end

-- The smallest step of a price: 0.01, or more if it has fewer digits after the point.
function Prices.step(price) return 10.0 ^ -#(Prices.text(price):match('%.(%d+)') or '') end

-- What stands on a sign with these prices: the first four lines that have one. { { line = it, price = 1.79 }, ... }
function Prices.shown(prices)
    local out = {}
    for _, line in ipairs(Prices.lines) do
        if prices[line.fuel] and #out < Prices.LINES then out[#out + 1] = { line = line, price = prices[line.fuel] } end
    end
    return out
end

-- What the owner has written, also when he has written it a little differently. For each mistake the server console has a line (settings.lua).
local function wrong(text, ...) Settings.say('config.lua: ' .. text, ...) end
local function word(value) return type(value) == 'string' or type(value) == 'number' end
if Config.Unit ~= nil and not word(Config.Unit) then wrong("Config.Unit has to be a text, for example '$/L'. Until then nothing stands there.") end

local there = {}
for n, his in ipairs(type(Config.Lines) == 'table' and Config.Lines or {}) do
    if type(his) == 'string' then his = { fuel = his } end
    local fuel = type(his) == 'table' and Prices.fuel(his.fuel)
    if not fuel then
        wrong('Config.Lines: line %d is left out. fuel has to be regular, plus, premium, diesel, electric or kerosene.', n)
    elseif there[fuel] then
        wrong('Config.Lines: line %d is left out, "%s" is there twice.', n, fuel)
    else
        there[fuel] = true
        local line = { fuel = fuel, price = Prices.number(his.price), colour = his.colour and Prices.PANEL[his.colour] and his.colour or COLOUR[fuel] }
        if type(his[1]) == 'number' then               -- price = 1,79: for Lua that is a price of 1, and a 79 without a name
            line.price = nil
            wrong('Config.Lines: line %d: a number needs a point and no comma, like 1.79. Until then this line has no price.', n)
        elseif his.price ~= nil and not line.price then
            wrong('Config.Lines: the price of line %d cannot be used. It has to be a number with up to four digits before the point.', n)
        end
        if his.colour ~= nil and his.colour ~= line.colour then wrong('Config.Lines: the colour of line %d has to be red, green, amber or white.', n) end
        if his.name ~= nil and not word(his.name) then wrong('Config.Lines: the name of line %d has to be a text.', n) end
        if his.unit ~= nil and not word(his.unit) then wrong('Config.Lines: the unit of line %d has to be a text.', n) end
        line.name = word(his.name) and tostring(his.name) or nil
        local unit = his.unit == nil and Config.Unit or his.unit
        line.unit = word(unit) and tostring(unit) or ''
        Prices.lines[#Prices.lines + 1] = line
    end
end
if #Prices.lines == 0 then
    wrong('Config.Lines has no line that can be used. The signs show regular petrol for 1.79.')
    Prices.lines[1] = { fuel = 'regular', price = 1.79, colour = 'red', unit = type(Config.Unit) == 'string' and Config.Unit or '' }
end

if Config.Takes ~= nil and type(Config.Takes) ~= 'table' then wrong('Config.Takes has to be a list like { diesel = { 10, 20 } }. Until then every vehicle takes regular.') end
for name, classes in pairs(type(Config.Takes) == 'table' and Config.Takes or {}) do
    local fuel, strange = Prices.fuel(name), false
    for _, class in pairs(type(classes) == 'table' and classes or { classes }) do
        class = tonumber(class)
        if class and class >= 0 and class <= 22 and class % 1 == 0 then Prices.takes[math.floor(class)] = fuel else strange = true end
    end
    if not fuel then
        wrong('Config.Takes: "%s" is left out. It has to be regular, plus, premium, diesel, electric or kerosene.', tostring(name))
    elseif strange then
        wrong('Config.Takes: %s: a class of vehicles is a whole number from 0 to 22.', fuel)
    end
end
