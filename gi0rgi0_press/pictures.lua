-- Puts the look of a press conference onto the wall, the lectern and the flags. The page draws the pictures out of the logo and the name (html/draw.js), the
-- game takes them instead of those in our file. All walls near a player show the same: the look of the nearest press conference.

Pictures = {}

local OURS = 'gi0_press_prints'                        -- the file with our pictures
-- Made while the game runs, with a new name at every start: FiveM keeps the old ones until the player leaves, and lets nobody put anything into them again.
local YOURS = 'gi0_press_own_' .. GetGameTimer()
local PATIENCE = 15000                                 -- milliseconds: so long we wait for the page and for the file
-- What the page draws, and for which pictures of the objects. The second and third are the smaller ones for farther away.
local PARTS = {
    { what = 'wall', names = { 'gi0_press_wall', 'gi0_press_wall_2', 'gi0_press_wall_3' } },
    { what = 'lectern', names = { 'gi0_press_lectern', 'gi0_press_lectern_2' } },
    { what = 'flag', names = { 'gi0_press_flag_right', 'gi0_press_flag_right_2' } },
    { what = 'flag', names = { 'gi0_press_flag_left', 'gi0_press_flag_left_2' }, flag = true },         -- that of the server, the same everywhere
}

local ready, arrived = false, {}                       -- the page has said that it is there; [look/what] = its pictures
local folder, made, worn, current = nil, {}, {}, nil   -- made[look/what] = they are pictures of the game; worn[name] = true: exchanged; current: the look
local tries = {}                                       -- [look] = how often it has not worked

RegisterNUICallback('ready', function(_, done) ready = true done({}) end)
RegisterNUICallback('picture', function(data, done)
    if type(data) == 'table' and data.key then arrived[data.key] = type(data.pictures) == 'table' and data.pictures or {} end
    done({})
end)

local function wait(condition)
    local ends = GetGameTimer() + PATIENCE
    while not condition() do
        if GetGameTimer() > ends then return false end
        Wait(50)
    end
    return true
end

-- The pictures of one part, drawn only once for each look. Whoever wants them while they are being drawn waits for them.
local drawing = {}
local function draw(key, part, look)
    if made[key] then return true end
    if drawing[key] then return wait(function() return not drawing[key] end) and made[key] end
    drawing[key] = true
    if wait(function() return ready end) then
        SendNUIMessage({ action = 'draw', key = key, what = part.what, look = look })
        if wait(function() return arrived[key] end) then
            folder = folder or CreateRuntimeTxd(YOURS)
            for n, picture in ipairs(arrived[key]) do
                CreateRuntimeTextureFromImage(folder, ('%s/%d'):format(key, n), picture)
                Wait(0)                                -- one in a frame, so that nobody notices
            end
            made[key] = #arrived[key] > 0
        end
    end
    arrived[key], drawing[key] = nil, nil
    return made[key]
end

local function keyOf(name, part) return (part.flag and 'the flag' or name) .. '/' .. part.what end

-- FiveM exchanges two pictures only if both are in memory at that moment, and the exchange is lost when ours leaves the memory. So we ask for our file in
-- any case, also when an object has already brought it: only then it stays when he goes far away.
local holding = false
local function hold()
    holding = true
    RequestStreamedTextureDict(OURS, false)
    return HasStreamedTextureDictLoaded(OURS)
end

local function exchange(name, part)
    for n, ours in ipairs(part.names) do
        AddReplaceTexture(OURS, ours, YOURS, ('%s/%d'):format(keyOf(name, part), n))
        worn[ours] = true
    end
end

local function dress(name)
    local all = true
    for _, part in ipairs(PARTS) do
        local there = draw(keyOf(name, part), part, part.flag and Looks.flag() or Looks.get(name)) and wait(hold)
        if current ~= name then return end             -- he has come to another one in the meantime
        all = all and there
        if there then exchange(name, part) end
    end
    if not all then                                    -- the page or the file was too slow: twice more, then ours stay
        tries[name] = (tries[name] or 0) + 1
        if tries[name] < 3 then current = nil end
    end
end

-- The objects of a press conference have come into sight, perhaps not for the first time: whatever is exchanged is exchanged once more, in case the file was
-- out of the memory all the same.
function Pictures.again()
    local name = current
    if not name or not next(worn) then return end
    CreateThread(function()
        if not wait(hold) or current ~= name then return end
        for _, part in ipairs(PARTS) do
            if made[keyOf(name, part)] then exchange(name, part) end
        end
    end)
end

-- The nearest press conference has this look. Does nothing if the pictures show it already.
function Pictures.wear(name)
    if name == current then return end
    current = name
    CreateThread(function() dress(name) end)
end

function Pictures.stop()
    current = nil
    for name in pairs(worn) do RemoveReplaceTexture(OURS, name) end
    if holding then SetStreamedTextureDictAsNoLongerNeeded(OURS) end
    worn, holding = {}, false
end
