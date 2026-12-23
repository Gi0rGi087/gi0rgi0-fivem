-- Puts the ready-made meet up and takes it away. Where it stands goes into the server's shared state,
-- so every player sees the same one, also those who join later. The objects themselves are made in meet.lua.

local KEY = 'gi0_carmeet'
local COMMAND = Config.Command or ''
local asked = {}   -- players who used the command and whose game is checking the place right now
local mistake      -- what is wrong in layout.lua

local function tell(player, text)
    if player == 0 then return print(text) end
    TriggerClientEvent('chat:addMessage', player, { args = { 'Car meet', text } })
end

if type(Layout) ~= 'table' then
    Layout, mistake = {}, 'layout.lua cannot be read, the server console says why.'
end
for i, line in ipairs(Layout) do
    if type(line) ~= 'table' or type(line[1]) ~= 'string' or not tonumber(line[2]) or not tonumber(line[3]) then
        mistake = ('layout.lua: object %d is not complete. It needs a name, metres to the right and metres ahead.'):format(i)
        break
    end
end
if mistake then print(mistake) end

-- Numbers of lines in layout.lua, each once and in order. Everything else in the list is dropped.
local function lines(list)
    local out, seen = {}, {}
    for _, i in pairs(type(list) == 'table' and list or {}) do
        if math.type(i) == 'integer' and Layout[i] and not seen[i] then seen[i] = true; out[#out + 1] = i end
    end
    table.sort(out)
    return out
end

-- The names behind those numbers: { '2 gi0_barrier_banner', 'gi0_tent_black' }
local function names(without)
    local out, count = {}, {}
    for _, i in ipairs(without) do
        local name = Layout[i][1]
        if not count[name] then out[#out + 1] = name end
        count[name] = (count[name] or 0) + 1
    end
    for i, name in ipairs(out) do
        if count[name] > 1 then out[i] = ('%d %s'):format(count[name], name) end
    end
    return out
end

-- Returns whether it worked.
local function open(x, y, z, heading, without)
    if not x or mistake then return false end
    without = lines(without)
    GlobalState[KEY] = { x = x, y = y, z = z, heading = heading, without = without }
    print(('Car meet is up. To have it from the start: Config.Place = vector4(%.2f, %.2f, %.2f, %.1f)%s'):format(x, y, z, heading,
        #without > 0 and ('; Config.Without = { %s }'):format(table.concat(without, ', ')) or ''))
    if #without > 0 then print('Left out: ' .. table.concat(names(without), ', ')) end
    return true
end

-- What the admin hears about things that had no room.
local function missing(without)
    local kinds = names(without)
    if #kinds == 0 then return '' end
    local text = #kinds > 6 and ('%d of its %d objects (the server console names them)'):format(#without, #Layout) or table.concat(kinds, ', ')
    return (', but without %s, because something stands there'):format(text)
end

local function close()
    GlobalState[KEY] = false
end

-- Four real numbers, or nothing. NaN is the only number that is not equal to itself.
local function place(x, y, z, heading)
    local numbers = { tonumber(x), tonumber(y), tonumber(z), tonumber(heading) }
    for i = 1, 4 do
        local n = numbers[i]
        if not n or n ~= n or math.abs(n) > 20000 then return end
    end
    return numbers[1] + 0.0, numbers[2] + 0.0, numbers[3] + 0.0, numbers[4] + 0.0
end

if COMMAND ~= '' then
    RegisterCommand(COMMAND, function(player, args)
        if mistake then return tell(player, mistake) end
        local x, y, z, heading = place(args[1], args[2], args[3], args[4])
        if x then
            open(x, y, z, heading)
            if player ~= 0 then tell(player, ('The meet is up at that place. /%s takes it away.'):format(COMMAND)) end
            return
        end

        local force = args[1] == 'force' and player ~= 0
        if GlobalState[KEY] and not force then
            close()
            return tell(player, 'The meet is gone.')
        end
        if player == 0 then
            return print(('Use: %s x y z heading'):format(COMMAND))
        end
        asked[player] = force and 'force' or 'look'
        TriggerClientEvent('gi0rgi0_carmeet:look', player, force)
    end, true)
end

-- The player's game has looked at the place. problem = why it does not work there.
RegisterNetEvent('gi0rgi0_carmeet:place', function(here, problem, without)
    local player = source
    local how = asked[player]
    if not how then return end
    asked[player] = nil

    if type(here) ~= 'table' then return end
    local x, y, z, heading = place(here.x, here.y, here.z, here.heading)
    if not x then return end
    if type(problem) == 'string' then return tell(player, problem:sub(1, 400)) end
    if GlobalState[KEY] and how ~= 'force' then return tell(player, 'Somebody else has put a meet up in the meantime.') end
    if open(x, y, z, heading, without) then
        tell(player, ('The meet is up%s. /%s takes it away.'):format(missing(lines(without)), COMMAND))
    end
end)

AddEventHandler('playerDropped', function() asked[source] = nil end)

-- For other scripts: exports.gi0rgi0_carmeet:open(vector4(x, y, z, heading)) and exports.gi0rgi0_carmeet:close()
exports('open', function(at, without)
    local x, y, z, heading = place(at.x, at.y, at.z, at.w)
    return open(x, y, z, heading, without)
end)
exports('close', close)

-- The shared state outlives a restart of this resource, so it starts clean.
if Config.Place then
    open(Config.Place.x, Config.Place.y, Config.Place.z, Config.Place.w, Config.Without)
else
    close()
end
