-- Which car had which sign, by its number plate: in the small store that every resource has, one entry for each plate. No database.

Memory = {}

local DAYS = Config.Remember
local MOST, HIS = 5000, 10                             -- cars altogether, and cars of one player. Then the one goes that nobody has seen for the longest time
local DAY, PAUSE = 86400, 10000                        -- seconds; milliseconds until what is new is on the disk

local cars, count, waiting = {}, 0, false              -- [plate] = { shape, lines, colour, letters, light, by, model, seen }. stored = nobody has looked at it since the start
local allowed                                          -- allowed(entry) = a sign as it may stand on a roof, or nothing

-- "  46eek572" and "46EEK572" are the same plate.
function Memory.plate(car)
    local text = GetVehicleNumberPlateText(car)
    text = type(text) == 'string' and text:gsub('^%s+', ''):gsub('%s+$', ''):upper() or ''
    return text ~= '' and text or nil
end

-- Not after every change: everybody waits for the disk.
local function write()
    if waiting then return end
    waiting = true
    SetTimeout(PAUSE, function()
        waiting = false
        FlushResourceKvp()
    end)
end

function Memory.forget(plate)
    if not plate or not cars[plate] then return end
    cars[plate], count = nil, count - 1
    DeleteResourceKvpNoSync('car:' .. plate)
    write()
end

-- Who has written it, as a number. It is enough to count his cars, and nobody can read out of it who he is.
function Memory.who(player) return GetHashKey(GetPlayerIdentifierByType(player, 'license') or 'player:' .. player) end

-- The car that nobody has seen for the longest time, of this player or of all, and how many there are.
local function oldest(by)
    local found, many = nil, 0
    for plate, entry in pairs(cars) do
        if not by or entry.by == by then
            many = many + 1
            if not found or entry.seen < cars[found].seen then found = plate end
        end
    end
    return found, many
end

-- Returns the plate of the car that had to make room for this one, if one had to.
function Memory.keep(plate, model, sign)
    if DAYS <= 0 or not plate then return end
    local gone
    if sign.by and not (cars[plate] and cars[plate].by == sign.by) then
        local his, many = oldest(sign.by)
        if many >= HIS then gone = his end             -- so nobody can push out the cars of the others
    end
    if not gone and not cars[plate] and count >= MOST then gone = oldest() end
    Memory.forget(gone)
    if not cars[plate] then count = count + 1 end
    cars[plate] = { shape = sign.shape, lines = sign.lines, colour = sign.colour, letters = sign.letters, light = sign.light, by = sign.by, model = model, seen = os.time() }
    SetResourceKvpNoSync('car:' .. plate, json.encode(cars[plate]))
    write()
    return gone
end

function Memory.knows(plate) return cars[plate] ~= nil end
function Memory.any() return count > 0 end

-- The sign of this car, or nothing. The same plate on another kind of car is another car. The first time after a start its words are looked at once more:
-- the owner may have changed his list.
function Memory.find(plate, model)
    local entry = plate and cars[plate]
    if not entry or entry.model ~= model then return end
    if entry.stored then
        local sign = allowed(entry.stored)
        if not sign then return Memory.forget(plate) end
        sign.light, sign.by, sign.model, sign.seen = entry.stored.light ~= false, entry.by, model, entry.seen
        cars[plate], entry = sign, sign
    end
    return entry
end

-- The start: read what is there, without what is too old. More than that would keep everybody waiting for a second when there are 5,000 cars.
function Memory.open(ok)
    allowed = ok
    local keys, handle = {}, StartFindKvp('car:')
    while true do
        local key = FindKvp(handle)
        if not key then break end
        keys[#keys + 1] = key
    end
    EndFindKvp(handle)
    local now, gone = os.time(), 0
    for _, key in ipairs(keys) do
        local read, entry = pcall(json.decode, GetResourceKvpString(key) or '')
        if read and type(entry) == 'table' and now - (tonumber(entry.seen) or 0) < DAYS * DAY then
            cars[key:sub(5)], count = { stored = entry, by = tonumber(entry.by), model = tonumber(entry.model), seen = tonumber(entry.seen) or 0 }, count + 1
        else
            DeleteResourceKvpNoSync(key)
            gone = gone + 1
        end
    end
    if gone > 0 then write() end
end

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() and waiting then FlushResourceKvp() end
end)
