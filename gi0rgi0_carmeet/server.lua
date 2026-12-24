-- Puts the ready-made meet up and takes it away. Where it stands goes into the server's shared state,
-- so every player sees the same one, also those who join later. The objects themselves are made in meet.lua.

local KEY = 'gi0_carmeet'
local asked = {}   -- players who used the command and whose game is checking the place right now
local mistake      -- what is wrong in layout.lua

-- The owner's settings, also when he has written them a little differently. What nobody can use is named in the server console.
local function wrong(name, what)
    local value = Config[name]
    print(('^3config.lua: Config.%s cannot be %s, %s^7'):format(name, type(value) == 'table' and 'a list' or ('"%s"'):format(tostring(value)), what))
end
local function word(value)                             -- the command: one word, '' = none
    if value == true then return 'carmeet' end
    local text = type(value) == 'string' and value:gsub('^%s*/?', ''):gsub('%s+$', '') or not value and ''
    if text and not text:find('%s') then return text end
    wrong('Command', 'a command is one word. Until then it is /carmeet.')
    return 'carmeet'
end
local COMMAND = word(Config.Command)
if Config.Distance ~= nil and (tonumber(Config.Distance) or 0) <= 0 then wrong('Distance', 'it has to be a number of metres. Until then it is 150.') end
if Config.ScreenPage and type(Config.ScreenPage) ~= 'string' then wrong('ScreenPage', "it has to be an address in quotation marks. Until then the LED wall shows its picture.") end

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
    elseif line[4] and not tonumber(line[4]) then
        mistake = ('layout.lua: object %d: the turn has to be a number of degrees, without quotation marks.'):format(i)
        break
    end
end
if mistake then print(mistake) end

-- Numbers of lines in layout.lua, each once and in order. Everything else in the list is dropped.
local function lines(list)
    local out, seen = {}, {}
    for _, i in pairs(type(list) == 'table' and list or { list }) do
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
        TriggerClientEvent('gi0rgi0_carmeet:look', player, force, COMMAND)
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

-- A place as people write it: vector4, vector3, { x = ..., y = ..., z = ..., heading = ... } or only the numbers. Without a heading it looks north.
local function read(at)
    local found = {}
    for n, names in ipairs({ { 'x' }, { 'y' }, { 'z' }, { 'w', 'h', 'heading' } }) do
        names[#names + 1] = n
        for _, name in ipairs(names) do
            local ok, value = pcall(function() return at[name] end)
            found[n] = found[n] or ok and tonumber(value) or nil
        end
    end
    return place(found[1], found[2], found[3], found[4] or 0.0)
end

-- For other scripts: exports.gi0rgi0_carmeet:open(vector4(x, y, z, heading)) and exports.gi0rgi0_carmeet:close()
exports('open', function(at, without)
    local x, y, z, heading = read(at)
    return open(x, y, z, heading, without)
end)
exports('close', close)

-- The shared state outlives a restart of this resource, so it starts clean.
close()
if Config.Place then
    local x, y, z, heading = read(Config.Place)
    if x then open(x, y, z, heading, Config.Without)
    else wrong('Place', 'it has to be a place, for example vector4(673.0, -1474.0, 8.73, 15.0). The console prints the right line when you put a meet up.') end
end

-- The owner's own pictures: the game asks for the exact name, in small letters. A name that is only nearly right shows our picture, and nobody would tell him.
-- Servers from before December 2024 (12078) cannot look into a folder.
local OURS = {}
for _, short in ipairs(Pictures) do OURS['gi0_' .. short] = true end
local folder = io.readdir and io.readdir(GetResourcePath(GetCurrentResourceName()) .. '/pictures')
for file in folder and folder:lines() or function() end do
    local lower = file:lower()
    if lower:find('%.png$') or lower:find('%.jpe?g$') or lower:find('%.webp$') or lower:find('%.bmp$') or lower:find('%.gif$') then
        local name = lower:gsub('%.%w+$', ''):gsub('[%.%s%(].*$', ''):gsub('%-', '_')          -- without "(1)", " - Copy" and a second ending
        if not name:find('^gi0_') then name = 'gi0_' .. name end
        if not OURS[name] then
            print(('^3pictures/%s: no object has a picture of this name. The right names stand in the folder "templates".^7'):format(file))
        elseif file ~= name .. '.png' then
            print(('^3pictures/%s: the game does not find it. Call it "%s.png"%s.^7'):format(file, name, lower:find('%.png$') and '' or ' and save it as PNG'))
        end
    end
end
