-- What a player can do at a sign: "E  Change the prices", "hold G  Pack up", only for those who may. With ox_target or qb-target both stand in its list
-- instead. What he may do the server says, and it looks again when he does it.

local ASK, AGAIN, LOST = 6.0, 10000, 1000              -- metres: from here on we ask the server; after so many milliseconds we ask once more; and so soon if it has not answered
local REACH = { tall = 3.0, small = 2.2 }              -- metres to the middle of the foot
local SIGHT = { tall = 5.0, small = 3.0 }              -- with a target script: metres to the spot on the sign that he looks at. The upper lines hang high
local HOLD = 700                                       -- G has to be held so long (milliseconds)
local E, G = 38, 47                                    -- INPUT_PICKUP and INPUT_DETONATE

local asked, standing = -AGAIN, nil                    -- when we last asked; the sign whose hint is on the screen: { sign = it }

-- Words of the game: hints, reasons, the names of the keys. As soon as the server has said which language it speaks.
function Board.words()
    local change, hold = '~INPUT_PICKUP~ ' .. Board.text('change'), Board.text('hold', '~INPUT_DETONATE~')
    AddTextEntry('gi0_price_both', change .. '~n~' .. hold)
    AddTextEntry('gi0_price_change', change)
    AddTextEntry('gi0_price_pack', hold)
    for _, name in ipairs({ 'put', 'turn', 'size', 'stop', 'line', 'price', 'normal', 'done' }) do AddTextEntry('gi0_price_' .. name, Board.text(name)) end
    for _, name in ipairs({ 'too_far', 'too_steep', 'in_water', 'in_vehicle', 'no_ground', 'taken', 'blocked' }) do AddTextEntry('gi0_price_' .. name, '~r~' .. Board.text(name)) end
    if Config.Command ~= '' then TriggerEvent('chat:addSuggestion', '/' .. Config.Command, Board.text('help'), { { name = 'small', help = Board.text('help_more') } }) end
end

local function change(sign)
    if not Board.busy then TriggerServerEvent('gi0rgi0_pricesign:change', sign.id) end
end
local function pack(sign)
    Board.during(function()
        local why, more = Board.ask('remove', sign.id)
        if why then Board.say(why, more) end
    end)
end

local function away(me, sign)
    if math.abs(me.z - 1.0 - sign.z) > 3.0 then return math.huge end         -- another floor, or the bridge above
    return math.sqrt((me.x - sign.x) ^ 2 + (me.y - sign.y) ^ 2)
end

-- With a target script ----------------------------------------------------------------------------------------------------------

local function target()
    if not Config.Target then return nil end
    return GetResourceState('ox_target') == 'started' and 'ox' or GetResourceState('qb-target') == 'started' and 'qb' or nil
end

local OFFERS = {
    { text = 'change', icon = 'fas fa-gas-pump', what = 'price', pick = change },
    { text = 'pack', icon = 'fas fa-box', what = 'pack', pick = pack },
}

-- A sign has come near: its options go into the list of the target script. On every part of it: people look at the prices, and each line is an object of
-- its own.
function Board.offer(sign)
    local with, options, names, bodies = target(), {}, {}, {}
    if not with then return end
    for _, object in pairs(sign.parts) do bodies[#bodies + 1] = object end
    for n, offer in ipairs(OFFERS) do
        local label = Board.text(offer.text)
        names[n] = with == 'ox' and 'gi0rgi0_pricesign_' .. offer.text or label
        options[n] = { icon = offer.icon, label = label, canInteract = function() return sign.may ~= nil and sign.may[offer.what] == true and not Board.busy and not Place.unable(PlayerPedId()) end }
        local function pick() CreateThread(function() offer.pick(sign) end) end           -- it is the other script that calls this
        if with == 'ox' then
            options[n].name, options[n].distance, options[n].onSelect = names[n], SIGHT[sign.size], pick
        else
            options[n].num, options[n].action = n, pick          -- num: qb-target would put them into any order
        end
    end
    local ok = pcall(function()
        if with == 'ox' then exports.ox_target:addLocalEntity(bodies, options)
        else exports['qb-target']:AddTargetEntity(bodies, { options = options, distance = SIGHT[sign.size] }) end
    end)
    sign.offered = ok and { with = with, names = names, bodies = bodies } or nil
end

function Board.withdraw(sign)
    local offered = sign.offered
    if not offered then return end
    sign.offered = nil
    pcall(function()                                   -- the target script may have stopped before us
        if offered.with == 'ox' then exports.ox_target:removeLocalEntity(offered.bodies, offered.names)
        else exports['qb-target']:RemoveTargetEntity(offered.bodies, offered.names) end
    end)
end

-- The target script has started after us, or once more: its list is empty.
AddEventHandler('onClientResourceStart', function(name)
    if name ~= 'ox_target' and name ~= 'qb-target' then return end
    for _, sign in pairs(Board.signs) do
        if sign.parts and not sign.ghost then Board.offer(sign) end
    end
    standing = nil                                     -- no hint beside its list
end)

-- Without one -------------------------------------------------------------------------------------------------------------------

-- The game wants the hint on every frame, so this runs on every frame, but only while he stands there. If another sign is nearer, that one has the
-- keys from then on.
local function stand(sign)
    local mine = { sign = sign }
    standing = mine
    CreateThread(function()
        local ped, look, held = PlayerPedId(), 0, nil
        while standing == mine and Board.signs[sign.id] == sign and sign.may and not Board.busy do
            local now, may = GetGameTimer(), sign.may
            if now >= look then
                look = now + 250
                if away(GetEntityCoords(ped), sign) >= REACH[sign.size] or Place.unable(ped) then break end
            end
            DisplayHelpTextThisFrame(may.price and may.pack and 'gi0_price_both' or may.price and 'gi0_price_change' or may.from and 'gi0_price_from' or 'gi0_price_pack', false)
            if may.price and IsControlJustReleased(0, E) then
                change(sign)
            elseif may.pack then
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
    local me, ids, nearest, best = GetEntityCoords(ped), {}, nil, math.huge
    for id, sign in pairs(Board.signs) do
        local metres = sign.parts and not sign.ghost and away(me, sign) or math.huge
        if metres >= ASK then
            sign.asked, sign.may = nil, nil
        else
            if #ids < 8 and (not sign.asked or now - sign.asked >= (sign.told and AGAIN or LOST)) then ids[#ids + 1] = id end
            if metres < REACH[sign.size] and metres < best then nearest, best = sign, metres end
        end
    end
    if #ids > 0 and now - asked >= 500 then
        asked = now
        for _, id in ipairs(ids) do Board.signs[id].asked, Board.signs[id].told = now, false end
        TriggerServerEvent('gi0rgi0_pricesign:near', ids)
    end
    if nearest and nearest.may and not (standing and standing.sign == nearest) and not target() and not Place.unable(ped) then stand(nearest) end
end

RegisterNetEvent('gi0rgi0_pricesign:may', function(list)
    for _, sign in pairs(Board.signs) do
        if sign.asked == asked then sign.may, sign.told = nil, true end
    end
    for _, entry in ipairs(list) do
        if Board.signs[entry.id] then Board.signs[entry.id].may = entry end
        if entry.from then AddTextEntry('gi0_price_from', Board.text(entry.locked and 'locked' or 'from', entry.from) .. (entry.pack and '~n~' .. Board.text('hold', '~INPUT_DETONATE~') or '')) end
    end
    Board.wake()
end)
