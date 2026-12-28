-- What a player does at a shutter: "E  Pull it down", "E  Push it up", only for those who may. With ox_target or qb-target both stand in its list as well.
-- He steps up to it, the server lets it move for everybody, and his body does what the curtain does. What he may do the server says, and it looks
-- again when he does it.

Near = {}

local REACH, SIDE, ASK = 1.5, .4, 6.0                  -- metres before and behind it, and beside it: the hint. Metres: the question to the server
local AGAIN, LOST = 10000, 1000                        -- after so many milliseconds we ask once more, and so soon if no answer has come
local EYE = 2.5                                        -- metres before and behind it for the target eye. He walks up to it by himself
local E = 38                                           -- INPUT_PICKUP
local STAND, HANDS = .53, .42                          -- metres: so far he stands before the curtain (assets/shutter/body.py), and so far from its side at least
local BODY = 'gi0_shutter_body'                        -- the movements of his body
-- While he does it: walking, running, jumping, weapons, cars, cover
local QUIET = { 30, 31, 21, 22, 23, 24, 25, 37, 44, 45, 140, 141, 142, 257, 263, 264 }

local all = Roll.all
local asked, standing = -AGAIN, nil                    -- when we last asked; the shutter whose hint is on the screen: { sh = it }

-- Words of the game: hints, reasons, the names of the keys. As soon as the server has said which language it speaks. command = what staff type.
function Near.words(command)
    AddTextEntry('gi0_shutter_down', '~INPUT_PICKUP~ ' .. Roll.text('down'))
    AddTextEntry('gi0_shutter_up', '~INPUT_PICKUP~ ' .. Roll.text('up'))
    Place.words()
    TriggerEvent('chat:addSuggestion', '/' .. command, Roll.text('help'))
end

-- Down or handcuffed: on QBCore and Qbox that is an animation, and for the game he is alive and free. They tell his game about every change, QBCore
-- since 2026 with an event of another name. ESX and ars_ambulancejob write it into his state.
local his = {}
local function hear(about) his = type(about) == 'table' and about or {} end
RegisterNetEvent('QBCore:Player:SetPlayerData', function(data) hear(type(data) == 'table' and data.metadata) end)
RegisterNetEvent('QBCore:Client:OnPlayerUpdated', function(what, value)
    if what == 'metadata' then hear(value) elseif what == 'all' then hear(type(value) == 'table' and value.metadata) end
end)

-- Why he can do nothing with a shutter right now, or nothing.
function Near.unable(ped)
    if IsPedInAnyVehicle(ped, false) then return 'in_vehicle' end
    if IsPedDeadOrDying(ped, true) or IsPedCuffed(ped) or IsPedRagdoll(ped) or his.isdead or his.inlaststand or his.ishandcuffed then return 'not_now' end
    local state = LocalPlayer.state
    if state.isDead or state.dead then return 'not_now' end
end

-- Does he stand at it? Then: how far he is from it, and whether he is behind it (inside).
local function at(sh, me, reach)
    local right, behind, up = Moves.seen(sh, me.x, me.y, me.z - 1.0)
    if math.abs(up) > 1.5 or math.abs(right) > sh.wide / 2 + SIDE or math.abs(behind) > (reach or REACH) then return nil end
    return math.abs(behind) + math.max(0, math.abs(right) - sh.wide / 2), behind > 0
end

-- Whoever may only leave can push it up from inside, when it is shut.
local function allowed(sh, inside) return sh.may == 'use' or sh.may == 'exit' and sh.shut and inside end

-- He pulls or pushes ------------------------------------------------------------------------------------------------------------------

local function quiet()
    for _, control in ipairs(QUIET) do DisableControlAction(0, control, true) end
end

-- He steps before it, on the side that he comes from, and looks at it. Returns where he stands then, or nothing: something stands in his way.
local function step(sh, ped)
    local me = GetEntityCoords(ped)
    local right, behind = Moves.seen(sh, me.x, me.y, me.z)
    local inside = behind > 0
    if math.abs(behind) < .2 then inside = math.cos(math.rad(GetEntityHeading(ped) - sh.turn)) < 0 end           -- right below it: then it counts where he looks
    local room = math.max(0.0, sh.wide / 2 - HANDS)
    local x, y = Moves.place(sh, math.max(-room, math.min(room, right)), inside and STAND or -STAND, 0.0)
    local turn = (sh.turn + (inside and 180.0 or 0.0)) % 360
    local function away(from) return math.sqrt((from.x - x) ^ 2 + (from.y - y) ^ 2) end
    local function off() return (turn - GetEntityHeading(ped) + 180) % 360 - 180 end
    local function far() return away(me) > .12 or math.abs(off()) > 25 end

    local walks = far()
    if walks then
        -- Milliseconds to turn round and walk there. The task gets more: when its time is over the game puts him there, through whatever is in his way.
        local long = 1800 + math.floor(away(me) * 500)
        local ends = GetGameTimer() + long
        TaskGoStraightToCoord(ped, x, y, me.z, 1.0, long + 2000, turn, .05)
        while GetGameTimer() < ends and all[sh.id] and far() do
            Wait(0)
            quiet()
            if Near.unable(ped) then return nil end
            me = GetEntityCoords(ped)
        end
        ClearPedTasks(ped)
        if away(me) > .3 then return nil end
    end
    -- The last centimetres: his hands have to meet the rail. true, true, false = he keeps what he is doing. Without that the game shows him turned round and
    -- with spread arms for as long as it lasts.
    local start, from, heading, by = GetGameTimer(), me, GetEntityHeading(ped), off()
    repeat
        Wait(0)
        quiet()
        local part = math.min(1.0, (GetGameTimer() - start) / 160)
        SetEntityCoordsNoOffset(ped, from.x + (x - from.x) * part, from.y + (y - from.y) * part, GetEntityCoords(ped).z, true, true, false)
        SetEntityHeading(ped, (heading + by * part) % 360)
    until part >= 1.0
    return { sh = sh, x = x, y = y, ends = walks and GetGameTimer() + 1000 or 0 }
end

-- In the game nobody stops dead: a walk goes on for a moment after it is over, and that has carried him below the curtain that he was pulling. So he is held
-- where he stands until his hands have done it, and after a walk for a second at least. If he is suddenly somewhere else, another script has taken him away.
local held
local function hold(ped, spot)
    held = spot
    CreateThread(function()
        while held == spot and not (spot.done and GetGameTimer() >= spot.ends) and not Near.unable(ped) do
            local me = GetEntityCoords(ped)
            if math.abs(me.x - spot.x) + math.abs(me.y - spot.y) > 1.5 then break end
            quiet()
            SetEntityCoordsNoOffset(ped, spot.x, spot.y, me.z, true, true, false)
            Wait(0)
        end
        if held == spot then held = nil end
    end)
end

-- Is this the body that stands before this shutter and does it right now?
function Near.pulls(ped, sh) return held ~= nil and held.sh == sh and ped == PlayerPedId() end

-- His body does what the curtain does: both count from the same moment. hold() keeps him there meanwhile.
local function body(sh, ped)
    local path, name = sh.path, ('%s_%s'):format(sh.shut and 'pull' or 'push', IsPedMale(ped) and 'm' or 'f')
    if not path or not path.body or not HasAnimDictLoaded(BODY) then return end
    local begins, long = sh.since + path.body, GetAnimDuration(BODY, name) * 1000
    while GetGameTimer() < begins do Wait(0) end
    TaskPlayAnim(ped, BODY, name, 8.0, -8.0, -1, 0, 0.0, false, false, false)
    local start = GetGameTimer()
    while GetGameTimer() - start < long - 150 do
        Wait(0)
        if Near.unable(ped) or GetGameTimer() - start > 400 and not IsEntityPlayingAnim(ped, BODY, name, 3) then break end
    end
end

local function use(sh)
    local spot
    Roll.during(function()
        local ped = PlayerPedId()
        if Near.unable(ped) then return end
        Roll.moves(BODY)
        -- ox_inventory puts a weapon that it has given out back into his hand every 200 milliseconds, unless it hears of this.
        if GetResourceState('ox_inventory') == 'started' then TriggerEvent('ox_inventory:disarm', true) end
        SetCurrentPedWeapon(ped, joaat('WEAPON_UNARMED'), true)
        spot = step(sh, ped)
        if all[sh.id] ~= sh or Near.unable(ped) then return end
        if spot then hold(ped, spot) end
        local why = Roll.ask('use', sh.id)
        if why then
            if why ~= 'moving' then Roll.say(why) end
        elseif spot then
            body(sh, ped)
        end
    end)
    if spot then spot.done = true end
end

-- The server lets it move, and he is the one who does it (client.lua). use() has been waiting for that.
function Near.pull() Roll.answered('use') end

-- With a target script ------------------------------------------------------------------------------------------------------------------

local function target()
    if Config.Target == false then return nil end
    return GetResourceState('ox_target') == 'started' and 'ox' or GetResourceState('qb-target') == 'started' and 'qb' or nil
end

-- The key and its hint are there in any case, unless the owner wants only the eye: through an open doorway the eye meets the wall behind it, and whoever does
-- not look at the ground would never find out how to shut it.
function Near.key() return Config.Target ~= 'only' or not target() end

-- A shutter has come near: its options go into the list of the target script. An open one has nothing that the eye could meet, so it is a zone around the
-- opening: the box, the rails and the ground below count.
function Near.offer(sh)
    local with, options = target(), {}
    if not with then return end
    for n, text in ipairs({ 'down', 'up' }) do
        local function may()
            local metres, inside = at(sh, GetEntityCoords(PlayerPedId()), EYE)
            return metres ~= nil and sh.shut == (text == 'up') and not sh.path and not Roll.busy and allowed(sh, inside) and not Near.unable(PlayerPedId())
        end
        local function pick() CreateThread(function() use(sh) end) end       -- it is the other script that calls this
        options[n] = { icon = text == 'down' and 'fas fa-arrow-down' or 'fas fa-arrow-up', label = Roll.text(text), canInteract = may }
        if with == 'ox' then
            options[n].name, options[n].distance, options[n].onSelect = 'gi0rgi0_shutter_' .. text, 4.0, pick
        else
            options[n].action = pick
        end
    end
    local name, wide, high = 'gi0rgi0_shutter_' .. sh.id, sh.wide + .6, sh.high + .6
    local ok, id = pcall(function()
        if with == 'ox' then
            return exports.ox_target:addBoxZone({ coords = vector3(sh.x, sh.y, sh.z + sh.high / 2 + .1), size = vector3(wide, 1.8, high), rotation = sh.turn, options = options })
        end
        exports['qb-target']:AddBoxZone(name, vector3(sh.x, sh.y, sh.z), 1.8, wide, { name = name, heading = sh.turn, minZ = sh.z - .2, maxZ = sh.z + sh.high + .4 }, { options = options, distance = 4.0 })
        return name
    end)
    sh.offered = ok and { with = with, id = id } or nil
end

function Near.withdraw(sh)
    local offered = sh.offered
    if not offered then return end
    sh.offered = nil
    pcall(function()                                   -- the target script may have stopped before us
        if offered.with == 'ox' then exports.ox_target:removeZone(offered.id) else exports['qb-target']:RemoveZone(offered.id) end
    end)
end

-- The target script has started after us, or once more: its list is empty.
AddEventHandler('onClientResourceStart', function(name)
    if name ~= 'ox_target' and name ~= 'qb-target' then return end
    for _, sh in pairs(all) do
        if sh.parts and not sh.ghost then Near.offer(sh) end
    end
end)

-- With the key --------------------------------------------------------------------------------------------------------------------------

-- The game wants the hint on every frame, so this runs on every frame, but only while he stands there. If he is nearer to another one, that has the key from then on.
local function stand(sh)
    local mine = { sh = sh }
    standing = mine
    CreateThread(function()
        local ped, look, inside = PlayerPedId(), 0, false
        while standing == mine and all[sh.id] == sh and not Roll.busy do
            local time = GetGameTimer()
            if time >= look then
                look = time + 200
                local metres, behind = at(sh, GetEntityCoords(ped))
                inside = behind
                if not metres or Near.unable(ped) then break end
            end
            if not sh.path and allowed(sh, inside) then
                DisplayHelpTextThisFrame(sh.shut and 'gi0_shutter_up' or 'gi0_shutter_down', false)
                if IsControlJustPressed(0, E) then CreateThread(function() use(sh) end) end
            end
            Wait(0)
        end
        if standing == mine then standing = nil end
    end)
end

-- Part of every look around in client.lua while a shutter is near: which one does he stand at, and what may he do there?
function Near.visit()
    if Roll.busy then return end
    local ped, time = PlayerPedId(), GetGameTimer()
    local me, ids, nearest, best = GetEntityCoords(ped), {}, nil, math.huge
    for id, sh in pairs(all) do
        local right, behind = Moves.seen(sh, me.x, me.y, me.z)
        if not sh.parts or sh.ghost or math.abs(behind) > ASK or math.abs(right) > sh.wide / 2 + ASK then
            sh.asked, sh.may = nil, nil
        else
            if #ids < 8 and (not sh.asked or time - sh.asked >= (sh.known and AGAIN or LOST)) then ids[#ids + 1] = id end
            local metres = at(sh, me)
            if metres and metres < best then nearest, best = sh, metres end
        end
    end
    if #ids > 0 and time - asked >= 500 then
        asked = time
        for _, id in ipairs(ids) do all[id].asked, all[id].known = time, false end
        TriggerServerEvent('gi0rgi0_shutter:near', ids)
    end
    if nearest and nearest.may and not (standing and standing.sh == nearest) and Near.key() and not Near.unable(ped) then
        Roll.moves(BODY)                               -- so that his body knows it when he presses E
        stand(nearest)
    end
end

RegisterNetEvent('gi0rgi0_shutter:may', function(list)
    for _, sh in pairs(all) do
        if sh.asked == asked then sh.may, sh.known = nil, true end
    end
    for _, entry in ipairs(list) do
        if all[entry.id] then all[entry.id].may = entry.how end
    end
    Roll.wake()
end)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then RemoveAnimDict(BODY) end
end)
