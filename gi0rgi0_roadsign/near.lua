-- What a player can do at a sign: "E  Change the text", "hold G  Pack up", only for those who may. With ox_target or qb-target both stand in its list
-- instead. What he may do the server says, and it looks again when he does it.

local REACH, ASK, AGAIN, LOST = 2.5, 6.0, 10000, 1000  -- metres: the hint, the question to the server; after so many milliseconds we ask once more, and so soon if no answer has come
local HOLD, PACK = 600, 1.5                            -- G has to be held so long (milliseconds), then he works so long (seconds)
local E, G = 38, 47                                    -- INPUT_PICKUP and INPUT_DETONATE

local asked, standing = -AGAIN, nil                    -- when we last asked; the sign whose hint is on the screen: { sign = it }

-- Words of the game: hints, reasons, the name of the key. As soon as the server has said which language it speaks.
function Board.words()
    local key = ('~INPUT_PICKUP~ %s')
    AddTextEntry('gi0_sign_change', key:format(Board.text('change')) .. '~n~' .. Board.text('hold', '~INPUT_DETONATE~'))
    AddTextEntry('gi0_sign_tamper', key:format(Board.text('tamper')))
    for _, name in ipairs({ 'put', 'turn', 'back' }) do AddTextEntry('gi0_sign_' .. name, Board.text(name)) end
    for _, name in ipairs({ 'too_far', 'too_steep', 'in_water', 'in_vehicle', 'no_ground', 'taken', 'blocked' }) do AddTextEntry('gi0_sign_' .. name, '~r~' .. Board.text(name)) end

    if Config.Command ~= '' then TriggerEvent('chat:addSuggestion', '/' .. Config.Command, Board.text('help'), { { name = 'clear', help = Board.text('help_staff') } }) end
    if Config.Key ~= '' and not Board.key then
        Board.key = 'gi0rgi0_roadsign'
        RegisterCommand(Board.key, function() TriggerServerEvent('gi0rgi0_roadsign:ask') end, false)
        RegisterKeyMapping(Board.key, Board.text('key'), 'keyboard', Config.Key)
    end
end

local function change(sign)
    if not Board.busy then TriggerServerEvent('gi0rgi0_roadsign:change', sign.id) end
end

local function pack(sign)
    Board.during(function()
        if not Place.work(PACK, sign) then return end
        local why, count = Board.ask('remove', sign.id)
        if why then Board.say(why, count) end
    end)
end

local function away(me, sign)
    if math.abs(me.z - 1.0 - sign.z) > 3.0 then return math.huge end         -- another floor, or the bridge above
    return math.sqrt((me.x - sign.x) ^ 2 + (me.y - sign.y) ^ 2)
end

-- With a target script ----------------------------------------------------------------------------------------------------------

local function target()
    if Config.Target == false then return nil end
    return GetResourceState('ox_target') == 'started' and 'ox' or GetResourceState('qb-target') == 'started' and 'qb' or nil
end

local OFFERS = {
    { text = 'change', icon = 'fas fa-pen', how = 'change', pick = change },
    { text = 'pack', icon = 'fas fa-box', how = 'change', pick = pack },
    { text = 'tamper', icon = 'fas fa-screwdriver', how = 'tamper', pick = change },
}

-- A sign has come near: its options go into the list of the target script.
function Board.offer(sign)
    local with, options, names = target(), {}, {}
    if not with then return end
    for n, offer in ipairs(OFFERS) do
        local label = Board.text(offer.text)
        names[n] = with == 'ox' and 'gi0rgi0_roadsign_' .. offer.text or label
        options[n] = { icon = offer.icon, label = label, canInteract = function() return sign.may == offer.how and not Board.busy and not Place.unable(PlayerPedId()) end }
        local function pick() CreateThread(function() offer.pick(sign) end) end           -- it is the other script that calls this
        if with == 'ox' then
            options[n].name, options[n].distance, options[n].onSelect = names[n], REACH, pick
        else
            options[n].action = pick
        end
    end
    local ok = pcall(function()
        if with == 'ox' then exports.ox_target:addLocalEntity(sign.body, options)
        else exports['qb-target']:AddTargetEntity(sign.body, { options = options, distance = REACH }) end
    end)
    sign.offered = ok and { with = with, names = names } or nil
end

function Board.withdraw(sign)
    local offered = sign.offered
    if not offered then return end
    sign.offered = nil
    pcall(function()                                   -- the target script may have stopped before us
        if offered.with == 'ox' then exports.ox_target:removeLocalEntity(sign.body, offered.names)
        else exports['qb-target']:RemoveTargetEntity(sign.body, offered.names) end
    end)
end

-- The target script has started after us, or once more: its list is empty, and the hint on the screen is not needed any more.
AddEventHandler('onClientResourceStart', function(name)
    if name ~= 'ox_target' and name ~= 'qb-target' or not target() then return end
    standing = nil
    for _, sign in pairs(Board.signs) do
        if sign.body and not sign.ghost then Board.offer(sign) end
    end
end)

-- Without one -------------------------------------------------------------------------------------------------------------------

-- The game wants the hint on every frame, so this runs on every frame, but only while he stands there. If another sign is nearer, that one has the
-- keys from then on: at an accident there is one for each direction, and he is within reach of both.
local function stand(sign)
    local mine = { sign = sign }
    standing = mine
    CreateThread(function()
        local ped, look, held = PlayerPedId(), 0, nil
        while standing == mine and Board.signs[sign.id] == sign and sign.may and not Board.busy do
            local now = GetGameTimer()
            if now >= look then
                look = now + 250
                if away(GetEntityCoords(ped), sign) >= REACH or Place.unable(ped) then break end
            end
            DisplayHelpTextThisFrame(sign.may == 'tamper' and 'gi0_sign_tamper' or 'gi0_sign_change', false)
            if IsControlJustReleased(0, E) then        -- released, not pressed: a held E would write into the panel
                change(sign)
            elseif sign.may == 'change' then
                held = IsControlPressed(0, G) and (held or now) or nil
                if held and now - held >= HOLD then pack(sign) end
            end
            Wait(0)
        end
        if standing == mine then standing = nil end
    end)
end

-- Part of every look around in client.lua while a sign is near: which one does he stand at, and what may he do there?
function Board.visit()
    if Board.busy then return end
    local ped, now = PlayerPedId(), GetGameTimer()
    local me, ids, nearest, best = GetEntityCoords(ped), {}, nil, REACH
    for id, sign in pairs(Board.signs) do
        local metres = sign.body and not sign.ghost and away(me, sign) or math.huge
        if metres >= ASK then
            sign.asked, sign.may = nil, nil
        else
            if #ids < 8 and (not sign.asked or now - sign.asked >= (sign.heard and AGAIN or LOST)) then ids[#ids + 1] = id end
            if metres < best then nearest, best = sign, metres end
        end
    end
    if #ids > 0 and now - asked >= 500 then
        asked = now
        for _, id in ipairs(ids) do Board.signs[id].asked, Board.signs[id].heard = now, false end
        TriggerServerEvent('gi0rgi0_roadsign:near', ids)
    end
    if nearest and nearest.may and not (standing and standing.sign == nearest) and not target() and not Place.unable(ped) then stand(nearest) end
end

RegisterNetEvent('gi0rgi0_roadsign:may', function(list)
    for _, sign in pairs(Board.signs) do
        if sign.asked == asked then sign.may, sign.heard = nil, true end
    end
    for _, entry in ipairs(list) do
        if Board.signs[entry.id] then Board.signs[entry.id].may = entry.how end
    end
    Board.wake()
end)
