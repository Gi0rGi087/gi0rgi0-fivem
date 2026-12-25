-- Shows the banners to this player. The server says which streets have some, street.lua says where each of them hangs, and here they become objects: only
-- near him, each with one of eight pictures (pictures.lua). While no street has banners, nothing runs here.

Show = { streets = {}, language = 'en', command = 'banners' }                                               -- streets.choice is what an admin tries out (choose.lua)

-- What hangs, by the shape of a street: the names of the objects and of the files with their pictures, both without the number of the copy, and how many
-- copies there are. So many different pictures can hang near a player at the same time.
Show.shapes = {
    a = { object = 'gi0_banner_a_', pictures = 'gi0_banner_', copies = 8 },
    b = { object = 'gi0_banner_b_', pictures = 'gi0_banner_', copies = 8 },
}
local FAR = math.max(50, math.min(1000, tonumber(Config.Distance) or 350)) + 0.0                            -- metres
local EDGE, CLOSE = 1.04, 60.0                         -- what is there goes a little later than it comes; up to here we look after posts that are knocked over
local FEW = 8                                          -- so many copies are in use, more only when there are more different pictures near him

local streets = Show.streets

-- Words --------------------------------------------------------------------------------------------------------------------------

Texts.en = Texts.en or {}                              -- if the owner has lost them, the server console says so

-- If a translation has a mistake in its percent sign ("% s"), the English text takes its place. The server console names it at the start.
function Show.text(key, ...)
    local text = (Texts[Show.language] or {})[key] or Texts.en[key] or key
    if select('#', ...) == 0 then return text end
    for _, try in ipairs({ text, Texts.en[key] or key }) do
        local ok, done = pcall(string.format, try, ...)
        if ok then return done end
    end
    return text
end

-- What a set of pictures is called: 'christmas' = 'Weihnachten'. A set of the owner has the name that he gave it.
function Show.setName(set)
    local key = 'set_' .. set
    local name = Show.text(key)
    return name ~= key and name or (set:gsub('_', ' '):gsub('^%l', string.upper))
end

-- A short line in the game's own style, above the map
function Show.say(key, ...)
    AddTextEntry('gi0_banner_say', Show.text(key, ...))
    BeginTextCommandThefeedPost('gi0_banner_say')
    EndTextCommandThefeedPostTicker(false, false)
end

-- Models -------------------------------------------------------------------------------------------------------------------------

local PATIENCE, LATER = 60000, 30000                   -- after so many milliseconds the console says that a file is missing; from then on we look for it only so often
local missing, complained = {}, false                  -- files that have not come, and when we last looked for them
local asked, held, since = {}, {}, nil                 -- when we asked for a file; models that we hold until all banners hang; since when something is due

local function gone(name) return missing[name] ~= nil and GetGameTimer() - missing[name] < LATER end

-- Have we waited long enough for it? On the first visit to a large server thousands of files can be in front of ours.
local function late(name)
    asked[name] = asked[name] or GetGameTimer()
    return missing[name] ~= nil or GetGameTimer() - asked[name] > PATIENCE
end

local function give(name, why)
    missing[name] = GetGameTimer()
    if complained then return end                      -- once is enough, the others are missing for the same reason
    complained = true
    print(('^1%s "%s". Is the folder "stream" of %s complete? Take the ZIP from the Releases page, not the source code.^7'):format(why, name, GetCurrentResourceName()))
end

-- Is this model loaded? If not, the game is asked for it, and we look again later. While a player joins, the script may run before the game has
-- heard of our objects at all.
local function loaded(name)
    if gone(name) then return false end
    local hash = joaat(name)
    if not IsModelInCdimage(hash) then
        if late(name) then give(name, 'The game does not know the object') end
    elseif HasModelLoaded(hash) then
        missing[name] = nil
        return true
    else
        RequestModel(hash)
        held[hash] = true
    end
    return false
end

-- The pictures of the objects stay loaded until the script stops: FiveM exchanges a picture only while the original is in memory. So we ask for each of them
-- once, even if it is there already. Then an object has brought it along, and it would go again with the object, and our picture with it.
local kept = {}
local function dressed(name)
    if gone(name) then return false end
    local there = HasStreamedTextureDictLoaded(name)
    if not there or not kept[name] then
        RequestStreamedTextureDict(name, false)
        kept[name] = true
    end
    if there then missing[name] = nil elseif late(name) then give(name, 'The game does not get the picture of the object') end
    return there
end

-- Is this shape installed? If not, the console says so. The player has been in the game for a while when somebody asks this.
function Show.installed(shape)
    local name = Show.shapes[shape].object .. 1
    if IsModelInCdimage(joaat(name)) then return true end
    give(name, 'The game does not know the object')
    return false
end

-- Banners ------------------------------------------------------------------------------------------------------------------------

local trash, falling = {}, {}                          -- objects that go in the next frame, when the new ones are to be seen; objects that fall

local function delete(object)
    if object and DoesEntityExist(object) then DeleteEntity(object) end
end

-- Puts it where it belongs, or for a moment somewhere else.
function Show.place(banner, at)
    at = at or banner
    SetEntityCoordsNoOffset(banner.object, at.x, at.y, at.z, false, false, false)
    SetEntityRotation(banner.object, at.rx, at.ry, at.rz, 2, true)
end

-- A local object: only this player's game has it. If the game has no room for it right now, one of the next looks tries again.
local function make(banner, shape, slot)
    local object = CreateObjectNoOffset(joaat(Show.shapes[shape].object .. slot), banner.x, banner.y, banner.z, false, false, false)
    if object == 0 then return end
    banner.object, banner.slot = object, slot
    Show.place(banner)
    FreezeEntityPosition(object, true)
    SetEntityLodDist(object, math.floor(FAR * EDGE) + 10)
end

local function drop(banner)
    if banner.object then trash[#trash + 1] = banner.object end
    banner.object, banner.slot = nil, nil
end

local function clear(street) for _, banner in ipairs(street.banners) do drop(banner) end end

-- Its post has been knocked over: the banner falls down and is gone.
local function fall(banner)
    local object, start = banner.object, GetGameTimer()
    banner.object, banner.slot, falling[object] = nil, nil, true
    CreateThread(function()
        local time = 0
        while time < .9 and DoesEntityExist(object) do
            SetEntityCoordsNoOffset(object, banner.x, banner.y, banner.z - 4.9 * time * time, false, false, false)
            SetEntityRotation(object, banner.rx, banner.ry + 70.0 * time, banner.rz + 40.0 * time, 2, true)
            Wait(0)
            time = (GetGameTimer() - start) / 1000
        end
        delete(object)
        falling[object] = nil
    end)
end

-- Is the post of this banner down? The game remembers that also when he has been away, and when it puts up the post again, the banner is back.
local function knocked(street, banner)
    local lamp = street.lamps[banner.lamp]
    local high = lamp[8]
    local down = HasClosestObjectOfTypeBeenBroken(lamp[1] - lamp[5] * high, lamp[2] - lamp[6] * high, lamp[3] - high, 1.5, lamp[10], 0)
    return down == 1 or down == true
end

-- Which copy of the objects shows which picture? The pictures are dealt like cards: with three of them each has two or three copies, so neighbours move
-- differently in the wind. Returns { the pictures, one after the other } and { [picture] = its first copy }, and whether some have found no copy.
-- A street that is "tight" is about to get other pictures: its banners use only the first copy of each, so that the others are free for the new ones. While it
-- "waits" the new ones are not dealt yet.
local function deal(streets, copies)
    local cards, first, left = {}, {}, false
    local function add(files)
        for _, file in ipairs(files) do
            if not first[file] and #cards < copies then cards[#cards + 1], first[file] = file, #cards + 1 end
            left = left or not first[file]
        end
    end
    for _, street in ipairs(streets) do
        for _, banner in ipairs(street.near) do if banner.files then add(banner.files) end end
        if street.tight ~= 'waits' then add(street.shown) end
    end
    return cards, first, left
end

-- More different pictures near him than there are copies: the nearest streets get theirs, in steps of 60 metres so that it does not change with every step of his.
-- A street that gets none of its own shows those of another one. Its posts are never bare.
local function share(streets, copies)
    table.sort(streets, function(a, b) return a.away // CLOSE < b.away // CLOSE or a.away // CLOSE == b.away // CLOSE and tostring(a.id) < tostring(b.id) end)
    local cards, first = deal(streets, copies)
    local function dealt(street)                       -- how many of its pictures have a copy
        local count = 0
        for _, file in ipairs(street.shown) do if first[file] then count = count + 1 end end
        return count
    end
    for _, street in ipairs(streets) do
        local before = street.instead
        street.instead = nil
        if #street.shown > 0 and dealt(street) == 0 and street.tight ~= 'waits' then
            for _, other in ipairs(streets) do
                if #other.shown > 0 and dealt(other) == #other.shown then street.instead = other.shown break end
            end
            if not before then
                print(('^3There are more than %d different pictures near here. So the banners in %s show those of another street.^7'):format(copies, tostring(street.name)))
            end
        end
    end
    return cards, first
end

-- The copy for this banner. It shows the pictures of its street, or for a moment those that it had before.
local function copyFor(banner, street, cards, first, copies)
    local files = banner.files or street.instead or street.shown
    for n = banner.n - 1, banner.n + #files - 2 do     -- more different pictures near him than copies: then the next one of the street
        local slot = first[files[n % #files + 1]]
        if slot then return street.tight and slot or slot + #cards * ((banner.n - 1) // #files % ((copies - slot) // #cards + 1)) end
    end
end

-- Files are still on their way: look again soon, or after a while less often, because the first download can take its time.
-- Is all there, the game may forget the models that nothing shows any more.
local function patience(due)
    if due then
        since = since or GetGameTimer()
        return GetGameTimer() - since < 5000 and 50 or 500
    end
    since = nil
    if next(missing) then return 1000 end              -- something may still be on its way: what we have asked for stays asked for
    for hash in pairs(held) do
        SetModelAsNoLongerNeeded(hash)
        held[hash] = nil
    end
    return 1000
end

-- While an admin tries out something, the street that it would take the place of is not to be seen.
local function hidden(street)
    local choice = streets.choice
    return choice and choice ~= street and (choice.alone or choice.hides == street.id)
end

-- What of a street is near enough: street.near. Returns how far the nearest banner is.
local function near(street, eye)
    local closest, seen = math.huge, nil
    street.near = {}
    for _, banner in ipairs(street.banners) do
        local away = math.sqrt((eye.x - banner.x) ^ 2 + (eye.y - banner.y) ^ 2 + (eye.z - banner.z) ^ 2)
        if banner.object and not DoesEntityExist(banner.object) then banner.object, banner.slot = nil, nil end                -- another script has deleted it
        if away < CLOSE and seen ~= banner.lamp and street.lamps then
            seen = banner.lamp                         -- two banners of one post come one after the other
            street.down[seen] = knocked(street, banner) or nil
        end
        if hidden(street) or away >= (banner.object and FAR * EDGE or FAR) then
            drop(banner)
        elseif street.down[banner.lamp] then
            if banner.object then fall(banner) end
        else
            street.near[#street.near + 1] = banner
        end
        closest = math.min(closest, away)
    end
    return closest
end

-- The files with pictures that there are, and how many copies of each
local function families()
    local out = {}
    for _, shape in pairs(Show.shapes) do out[shape.pictures] = shape.copies end
    return out
end

local function same(a, b) return a and table.concat(a, '\n') == table.concat(b, '\n') end

-- One look around: what comes near, what goes, which picture is where. It never waits. What is not ready yet comes with one of the next looks.
-- Returns after how many milliseconds the next look is due, and whether everything hangs as it should.
function Show.look()
    local eye, closest, some, due = GetFinalRenderedCamCoord(), math.huge, {}, false
    for _, street in pairs(streets) do
        street.away = near(street, eye)
        closest = math.min(closest, street.away)
        if #street.near > 0 then
            if same(street.shown, street.pictures) then street.shown = street.pictures end
            if street.shown ~= street.pictures and Pictures.ready(street.pictures, Show.shapes[street.shape]) then Show.change(street) end
            due = due or street.shown ~= street.pictures
            if street.shown then some[#some + 1] = street end
        end
    end
    table.sort(some, function(a, b) return tostring(a.id) < tostring(b.id) end)

    -- What has to change? Until all files for it are there, everything stays as it is.
    local ready, tight, new, dress = true, false, {}, {}
    for pictures, copies in pairs(families()) do
        local mine = {}
        for _, street in ipairs(some) do if Show.shapes[street.shape].pictures == pictures then mine[#mine + 1] = street end end
        local cards, first, left = deal(mine, copies)
        for _, street in ipairs(mine) do street.instead = left and street.instead or nil end
        if left then cards, first = share(mine, copies) end
        local used = math.max(math.min(copies, FEW), #cards)
        for _, street in ipairs(mine) do
            for slot = 1, street.tight and used or 0 do
                tight, ready = true, loaded(Show.shapes[street.shape].object .. slot) and ready
            end
            for _, banner in ipairs(street.near) do
                local slot = copyFor(banner, street, cards, first, used)
                if slot ~= banner.slot then
                    new[#new + 1] = { banner = banner, shape = street.shape, slot = slot }
                    ready = (not slot or loaded(Show.shapes[street.shape].object .. slot)) and ready
                end
            end
        end
        for slot = 1, copies do
            local name, file = pictures .. slot, #cards > 0 and slot <= used and cards[(slot - 1) % #cards + 1] or nil
            if not file then
                Pictures.shown[name] = nil             -- nothing of it is in sight any more: the next time it gets its picture anew
            elseif Pictures.shown[name] ~= file then
                dress[name] = file
                ready = dressed(name) and ready
            end
        end
    end
    if ready then
        for name, file in pairs(dress) do Pictures.put(name, file) end
        for _, one in ipairs(new) do
            drop(one.banner)
            if one.slot then make(one.banner, one.shape, one.slot) end
        end
    end
    return math.min(patience(due or tight or not ready), closest < CLOSE and 250 or 1000), ready and not due
end

-- The new pictures of a street are ready: from now on it shows them.
function Show.change(street) street.shown = street.pictures end

function Show.sweep()
    for n = #trash, 1, -1 do
        delete(trash[n])
        trash[n] = nil
    end
end

-- Starts the looks, or lets the next one come at once. They end by themselves when the last street has gone.
local shift = 0
function Show.wake()
    shift = shift + 1
    local mine = shift
    CreateThread(function()
        local start = GetGameTimer()
        while shift == mine and (next(streets) or #trash > 0) do
            local rest, done = Show.look()
            if #trash > 0 and (done or GetGameTimer() - start > 2000) then                                  -- the old ones go when the new ones are there
                Wait(0)
                Show.sweep()
            end
            Wait(rest)
        end
    end)
end

-- Streets ------------------------------------------------------------------------------------------------------------------------

-- A street as the server tells it, or as an admin tries it out. What already hangs at the same place of the same post moves instead of coming anew.
function Show.take(id, data)
    local old, hangs = streets[id], {}
    data.id = id
    data.banners, data.posts = Street.banners(data)
    data.down, data.near = old and #(old.lamps or {}) == #(data.lamps or {}) and old.down or {}, {}           -- down: by the number of the lamp
    if old then
        data.shown = old.shown
        if old.shape == data.shape and #old.banners > 0 then
            for _, banner in ipairs(old.banners) do hangs[banner.lamp * 2 + banner.way] = banner end
        end
        for _, banner in ipairs(data.banners) do
            local before = hangs[banner.lamp * 2 + banner.way]
            if before and before.object and DoesEntityExist(before.object) then
                banner.object, banner.slot, before.object, before.slot = before.object, before.slot, nil, nil
                Show.place(banner)
            end
        end
        clear(old)
    end
    streets[id] = data
    Show.wake()
end

function Show.leave(id)
    if not streets[id] then return end
    clear(streets[id])
    streets[id] = nil
    Show.wake()
end

-- What the server says ----------------------------------------------------------------------------------------------------------

local heard = false                                    -- has the server answered?
RegisterNetEvent('gi0rgi0_banners:list', function(language, list, command)
    Show.language, Show.command, heard = language, command, true
    for id in pairs(streets) do if id ~= 'choice' then Show.leave(id) end end
    for _, data in ipairs(list or {}) do Show.take(data.id, data) end
    if command ~= '' then TriggerEvent('chat:addSuggestion', '/' .. command, Show.text('help'), { { name = '...', help = Show.text('help_word') } }) end
end)

RegisterNetEvent('gi0rgi0_banners:street', function(id, data)
    if data then Show.take(id, data) else Show.leave(id) end
end)

RegisterNetEvent('gi0rgi0_banners:pictures', function(id, files)
    if not streets[id] then return end
    streets[id].pictures = files
    Show.wake()
end)

RegisterNetEvent('gi0rgi0_banners:say', function(key, value)
    if key == 'now_shows' or key == 'now_auto' then value = Show.setName(value) end
    Show.say(key, value)
end)

-- FiveM throws events away when very many come at once, and then nobody would answer: without the list he sees no banner.
CreateThread(function()
    repeat
        TriggerServerEvent('gi0rgi0_banners:hello')
        Wait(10000)
    until heard
end)

-- The game crashes when a script goes while one of its objects still stands near the player. So all of them go first.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    shift = shift + 1
    for _, street in pairs(streets) do clear(street) end
    Show.sweep()
    for object in pairs(falling) do delete(object) end
    local ours = {}
    for _, shape in pairs(Show.shapes) do for slot = 1, shape.copies do ours[joaat(shape.object .. slot)] = true end end
    for _, object in ipairs(GetGamePool('CObject')) do
        if ours[GetEntityModel(object)] then
            SetEntityAsMissionEntity(object, true, true)
            DeleteEntity(object)
        end
    end
    for pictures, copies in pairs(families()) do
        for slot = 1, copies do
            Pictures.off(pictures .. slot)
            SetStreamedTextureDictAsNoLongerNeeded(pictures .. slot)
        end
    end
end)
