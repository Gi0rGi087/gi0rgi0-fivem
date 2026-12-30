-- What he can do where he stands: "E  Sit down", "E  Speak at the lectern", "E  Look through the camera". With ox_target or qb-target it stands in the list
-- of that script instead. What he may do the server decides when he asks for it.

local REACH = { lectern = 1.7, chair = 1.15, camera = 1.4 }        -- metres
local AWAY = 2.2                                       -- metres for the target scripts, which look from the eyes
local E = 38                                           -- INPUT_PICKUP
local AGAIN = 5000                                     -- milliseconds: so often he asks whether he is staff, while he stands where somebody else speaks
local TEXTS = { lectern = 'speak', chair = 'sit', camera = 'film', send = 'send' }                          -- send: a lectern where somebody else speaks
local ICONS = { lectern = 'fas fa-microphone', chair = 'fas fa-chair', camera = 'fas fa-video', send = 'fas fa-microphone-slash' }

local knows                                            -- when he last asked whether he is staff
local standing, asked = nil, 0                         -- the place whose hint is on the screen: { stand =, n =, what = }; when he last asked for one

-- Down or handcuffed: on QBCore and Qbox that is an animation, and for the game he is alive and free. They tell his game about every change, QBCore
-- since 2026 with an event of another name. ESX and ars_ambulancejob write it into his state.
local his = {}
local function hear(about) his = type(about) == 'table' and about or {} end
RegisterNetEvent('QBCore:Player:SetPlayerData', function(data) hear(type(data) == 'table' and data.metadata) end)
RegisterNetEvent('QBCore:Client:OnPlayerUpdated', function(what, value)
    if what == 'metadata' then hear(value) elseif what == 'all' then hear(type(value) == 'table' and value.metadata) end
end)

-- Why he can do nothing right now, or nothing.
function Press.unable(ped)
    if IsPedInAnyVehicle(ped, false) then return 'in_vehicle' end
    if IsPedDeadOrDying(ped, true) or IsPedCuffed(ped) or his.isdead or his.inlaststand or his.ishandcuffed then return 'not_now' end
    local state = LocalPlayer.state
    if state.isDead or state.dead then return 'not_now' end
end

-- The words of the game, as soon as the server has said which language it speaks.
function Press.words()
    for kind, text in pairs(TEXTS) do AddTextEntry('gi0_press_' .. kind, '~INPUT_PICKUP~ ' .. Press.text(text)) end
    AddTextEntry('gi0_press_quiet', '~INPUT_PICKUP~ ' .. Press.text('quiet') .. '~n~' .. Press.text('heard', math.floor(Config.Reach)))
    AddTextEntry('gi0_press_alone', '~INPUT_PICKUP~ ' .. Press.text('quiet'))
    AddTextEntry('gi0_press_rise', '~INPUT_PICKUP~ ' .. Press.text('rise'))
    for _, name in ipairs({ 'put', 'turn', 'size', 'stop', 'look', 'zoom', 'words', 'leave' }) do AddTextEntry('gi0_press_' .. name, Press.text(name)) end
    for _, name in ipairs({ 'too_far', 'too_close', 'in_water', 'in_vehicle', 'no_ground', 'too_steep', 'blocked', 'no_room' }) do AddTextEntry('gi0_press_' .. name, '~r~' .. Press.text(name)) end
    if Config.Command ~= '' then TriggerEvent('chat:addSuggestion', '/' .. Config.Command, Press.text('help'), { { name = 'small / large / off', help = Press.text('help_size') } }) end
end

-- What he can do at this place right now: take it, or send somebody away from the lectern of his own press conference. Staff may do that at every one. The
-- server decides it once more. Nothing: somebody else is there.
local function can(stand, n)
    local kind = Plan.lines[stand.size][n].kind
    if not stand.used[n] then return kind end
    if kind == 'lectern' and stand.used[n] ~= Press.id() and not (knows and GetGameTimer() - knows < AGAIN) then
        knows = GetGameTimer()
        TriggerServerEvent('gi0rgi0_press:rights')
    end
    return kind == 'lectern' and (Press.staff or Press.own == stand.id) and stand.used[n] ~= Press.id() and 'send' or nil
end

local function want(stand, n)
    local now = GetGameTimer()
    if Press.busy or People.kind() or now - asked < 400 or not can(stand, n) then return end
    asked = now
    TriggerServerEvent('gi0rgi0_press:use', stand.id, n)
end

-- With a target script ----------------------------------------------------------------------------------------------------------

local function target()
    if not Config.Target then return nil end
    return GetResourceState('ox_target') == 'started' and 'ox' or GetResourceState('qb-target') == 'started' and 'qb' or nil
end

-- An object has come near: what he can do there goes into the list of the target script.
function Press.offer(stand, n)
    local with, object, kind = target(), stand.objects[n], Plan.lines[stand.size][n].kind
    if not with or not object then return end
    local options, names = {}, {}
    for _, what in ipairs({ kind, kind == 'lectern' and 'send' or nil }) do
        local option = { label = Press.text(TEXTS[what]), icon = ICONS[what], canInteract = function() return can(stand, n) == what and not (Press.busy or People.kind() or Press.unable(PlayerPedId())) end }
        local function pick() want(stand, n) end
        if with == 'ox' then
            option.name, option.distance, option.onSelect = 'gi0rgi0_press_' .. what, AWAY, pick
        else
            option.action = pick
        end
        options[#options + 1], names[#names + 1] = option, with == 'ox' and option.name or option.label
    end
    local ok = pcall(function()
        if with == 'ox' then exports.ox_target:addLocalEntity(object, options) else exports['qb-target']:AddTargetEntity(object, { options = options, distance = AWAY }) end
    end)
    stand.offered = stand.offered or {}
    stand.offered[n] = ok and { with = with, names = names } or nil
end

function Press.withdraw(stand, n)
    local offered = stand.offered and stand.offered[n]
    if not offered then return end
    stand.offered[n] = nil
    pcall(function()                                   -- the target script may have stopped before us
        if offered.with == 'ox' then exports.ox_target:removeLocalEntity(stand.objects[n], offered.names)
        else exports['qb-target']:RemoveTargetEntity(stand.objects[n], offered.names) end
    end)
end

-- With ox_target:toggleHotkey the eye of ox_target stays open after the click, in the middle of the television picture. Only an open eye is shut here: then
-- nobody has switched it off, and no other script loses what it has set.
function Press.shutEye()
    if target() ~= 'ox' then return end
    pcall(function()
        if not exports.ox_target:isActive() then return end
        exports.ox_target:disableTargeting(true)
        exports.ox_target:disableTargeting(false)
    end)
end

-- The target script has started after us, or once more: its list is empty.
AddEventHandler('onClientResourceStart', function(name)
    if name ~= 'ox_target' and name ~= 'qb-target' then return end
    for _, stand in pairs(Press.stands) do
        for n in pairs(stand.objects or {}) do
            if Plan.lines[stand.size][n].kind then Press.offer(stand, n) end
        end
    end
end)

-- Without one -------------------------------------------------------------------------------------------------------------------

-- The place that is nearest to him and where he can do something, or nothing.
local function nearest(me)
    local found, best = nil, 1.0
    for _, stand in pairs(Press.stands) do
        if stand.spots and stand.away and stand.away < 25.0 then
            for n, line in ipairs(Plan.lines[stand.size]) do
                local spot = line.kind and stand.objects[n] and stand.spots[n]
                local what = spot and math.abs(me.z - 1.0 - spot.z) < 1.5 and can(stand, n)
                if what then
                    local part = math.sqrt((me.x - spot.x) ^ 2 + (me.y - spot.y) ^ 2) / REACH[line.kind]
                    if part < best then found, best = { stand = stand, n = n, what = what }, part end
                end
            end
        end
    end
    return found
end

-- The game wants the hint in every frame, so this runs in every frame, but only while he stands there.
local function hint(place)
    standing = place
    CreateThread(function()
        while standing == place and place.stand.objects and can(place.stand, place.n) == place.what and not (Press.busy or People.kind()) do
            DisplayHelpTextThisFrame('gi0_press_' .. place.what, false)
            if IsControlJustReleased(0, E) then want(place.stand, place.n) end
            Wait(0)
        end
        if standing == place then standing = nil end
    end)
end

-- Part of every look around in client.lua while a press conference is near: at which place does he stand?
function Press.visit(me)
    local place = not (Press.busy or People.kind() or target() or Press.unable(PlayerPedId())) and nearest(me) or nil
    if not place then
        standing = nil
    elseif not (standing and standing.stand == place.stand and standing.n == place.n) then
        hint(place)
    end
end
