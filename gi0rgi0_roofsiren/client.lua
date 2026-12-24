-- Shows the lights to this player. The server says which cars have one; here an object of our own hangs on each of these cars that is near.
-- While there is no light, nothing runs here.

Light = { all = {}, language = 'en' }                  -- for roof.lua and hand.lua. all = [network number of the car] = light

local LOOK, SOON, PATIENCE = 1000, 150, 60000          -- milliseconds between two looks at the cars, and while a file is on its way; after so long the console says that it is missing
local SIGHT = 400                                      -- metres: so far away the object is drawn, small as it is
local TRIES = 10                                       -- so many times we start a sound that is over at once, before the console says so

local all, objects = Light.all, {}                     -- objects = everything of ours that hangs somewhere, so that nothing is left when we stop
local looking, flashing = false, false

-- Words --------------------------------------------------------------------------------------------------------------------------

-- If a translation has a mistake in its percent sign ("% s"), the English text takes its place. The server console names it at the start.
function Light.text(key, ...)
    local english = (Texts.en or {})[key]
    local text = (Texts[Light.language] or {})[key] or english or key
    if select('#', ...) == 0 then return text end
    for _, try in ipairs({ text, english }) do
        local ok, done = pcall(string.format, try, ...)
        if ok then return done end
    end
    return text
end

-- A short line in the game's own style, above the map
function Light.say(key, ...)
    AddTextEntry('gi0_roofsiren_say', Light.text(key, ...))
    BeginTextCommandThefeedPost('gi0_roofsiren_say')
    EndTextCommandThefeedPostTicker(false, false)
end

-- Objects ------------------------------------------------------------------------------------------------------------------------

local asked, complained = {}, false

-- Is the file of this colour here? If not, the game is asked for it, and we look again later.
function Light.loaded(colour)
    local name = 'gi0_roofsiren_' .. colour
    local hash = joaat(name)
    asked[name] = asked[name] or GetGameTimer()
    if IsModelInCdimage(hash) then
        if HasModelLoaded(hash) then
            asked[name] = nil
            return hash
        end
        RequestModel(hash)
    end
    if GetGameTimer() - asked[name] > PATIENCE and not complained then
        complained = true
        Light.say('broken')
        print(('^1The game does not know the object "%s". Is the folder "stream" of %s complete? Take the ZIP from the Releases page, not the source code.^7'):format(name, GetCurrentResourceName()))
    end
end

-- A light in this colour, dark, somewhere near this car. Or nothing while its file is not here.
function Light.make(light, car)
    local hash = Light.loaded(light.colour)
    if not hash then return end
    local at = GetOffsetFromEntityInWorldCoords(car, 0.0, 0.0, 0.0)
    local object = CreateObjectNoOffset(hash, at.x, at.y, at.z, false, false, false)
    SetModelAsNoLongerNeeded(hash)
    SetEntityCollision(object, false, false)
    SetEntityLodDist(object, SIGHT)
    SetEntityLights(object, true)                      -- true = dark
    objects[object], light.object, light.lit, light.painted = true, object, false, light.colour
    return object
end

function Light.delete(light)
    local object = light.object
    light.object, light.car, light.lit = nil, nil, false
    if not object then return end
    objects[object] = nil
    if DoesEntityExist(object) then DeleteEntity(object) end
end

-- Its lamps on or off, if they are not yet.
local function switch(light, on)
    if light.lit == on then return end
    light.lit = on
    if DoesEntityExist(light.object) then SetEntityLights(light.object, not on) end                            -- another script may have deleted it
end

function Light.dark(light) if light.lit then switch(light, false) end end

-- Its place on this car. The roof stays where it is, so we ask only once. But a car that has just come near may still be loading: then a ray goes right
-- through it, and we ask again at the next look. Nothing: there is no roof, or not yet.
function Light.spot(light, car)
    if light.placed ~= car or not light.place then light.place, light.placed = Roof.place(car, light.side), car end
    return light.place
end

function Light.hang(light, car)
    local place = light.place
    AttachEntityToEntity(light.object, car, 0, place.x, place.y, place.z, place.pitch, place.roll, 0.0, false, false, false, false, 2, true)
    light.car = car
end

-- The car of this light, if it is in this game right now and can carry one: not blown up, and its roof is closed (0, or 5 = stuck, but closed).
function Light.carOf(net, light)
    if not NetworkDoesEntityExistWithNetworkId(net) then return end
    local car = NetworkGetEntityFromNetworkId(net)
    if car == 0 or GetEntityModel(car) ~= light.model or IsEntityDead(car) then return end
    local top = GetConvertibleRoofState(car)
    return (top == 0 or top == 5) and car or nil
end

-- Flashing -----------------------------------------------------------------------------------------------------------------------

local round = 0                                        -- how long one round of siren.lua takes
for _, ms in ipairs(Rhythm) do round = round + ms end

-- Is it on at this moment, and for how many milliseconds more? All games go by the clock of the network, so everybody sees the same flash.
local function now()
    local time, on = GetNetworkTime() % round, true
    for _, ms in ipairs(Rhythm) do
        if time < ms then return on, math.ceil(ms - time) end
        time, on = time - ms, not on
    end
    return false, 1
end

local function flash()
    if flashing then return end
    flashing = true
    CreateThread(function()
        while true do
            local on, left, any = nil, nil, false
            for _, light in pairs(all) do
                if light.car and light.flashing then                         -- while it is in his hand, it has no car
                    if not any then on, left = now() end
                    any = true
                    switch(light, on)
                end
            end
            if not any then break end
            Wait(left)
        end
        flashing = false
    end)
end

-- The sound ------------------------------------------------------------------------------------------------------------------------

local bells = {}                                       -- [number that the game has given us for a sound] = true, so that none goes on when we stop

local function quiet(light)
    if not light.bell then return end
    local id = light.bell.id
    light.bell, bells[id] = nil, nil
    StopSound(id)
    ReleaseSoundId(id)
end

-- Is it to be heard, and is it? It comes from the car, and the game plays it on and on until we stop it, however far away the car is. What the game does not
-- know is over at once: then we try again at every look, because a sound pack may still be on its way, and after a few of them we say so.
local function ring(light, car)
    local sound, bell = light.sound and car and Sounds[light.colour] or nil, light.bell
    if bell then
        local over = HasSoundFinished(bell.id)
        bell.sound.over = over and (bell.sound.over or 0) + 1 or 0
        if bell.sound.over == TRIES then
            print(('^1The game does not know the sound "%s"%s. Look at Config.Sound in config.lua, and whether your sound pack runs.^7'):format(bell.sound[1], bell.sound[2] == 0 and '' or (' of "%s"'):format(bell.sound[2])))
        end
        if bell.sound == sound and bell.car == car and not over then return end
        quiet(light)
    end
    if not sound then return end
    local id = GetSoundId()
    if id == -1 then return end                                               -- all numbers are taken: at the next look, perhaps
    light.bell, bells[id] = { id = id, car = car, sound = sound }, true
    PlaySoundFromEntity(id, sound[1], car, sound[2], false, 0)
end

-- Every light where it belongs -----------------------------------------------------------------------------------------------------

local function burn(light) if light.flashing then flash() else Light.dark(light) end end

-- Returns true while its file is still on the way.
function Light.show(net, light)
    if all[net] ~= light then return end                                      -- it is gone
    local car = Light.carOf(net, light)
    ring(light, car)
    if light.held then return end                                             -- somebody has it in his hand right now
    if light.object and (not car or not DoesEntityExist(light.object) or not IsEntityAttachedToEntity(light.object, car)) then Light.delete(light) end
    if not car then return end
    if light.object and light.painted ~= light.colour then                    -- the old colour stays until the new one is here
        if not Light.loaded(light.colour) then
            burn(light)
            return not complained
        end
        Light.delete(light)
    end
    if not light.object then
        if not Light.spot(light, car) then return end
        if not Light.make(light, car) then return not complained end
        Light.hang(light, car)
    end
    burn(light)
end

-- Now, and again and again while its file is on the way.
local function show(net, light)
    if Light.show(net, light) then SetTimeout(SOON, function() show(net, light) end) end
end

-- A look around every second, while there are lights: cars come near and go away, and convertibles open their roofs.
local function look()
    if looking then return end
    looking = true
    CreateThread(function()
        while next(all) do
            local soon = false
            for net, light in pairs(all) do soon = Light.show(net, light) or soon end
            Wait(soon and SOON or LOOK)
        end
        looking = false
    end)
end

-- What the server says -------------------------------------------------------------------------------------------------------------

RegisterNetEvent('gi0rgi0_roofsiren:light', function(net, data, what, player)
    local light = all[net]
    if not data then
        all[net] = nil
        if not light then return end
        quiet(light)
        return Hand.take(net, light, what == 'remove' and player or 0)
    end
    light = light or {}
    light.model, light.colour, light.flashing, light.side, light.sound = data.model, data.colour, data.flashing, data.side, data.sound
    all[net] = light
    if what ~= 'put' or not Hand.put(net, light, player) then show(net, light) end
    look()
end)

local heard = false                                    -- has the server answered?
RegisterNetEvent('gi0rgi0_roofsiren:list', function(language, list)
    Light.language, heard = language, true
    Hand.words()
    for _, entry in ipairs(list) do
        if not all[entry.net] then all[entry.net] = { model = entry.model, colour = entry.colour, flashing = entry.flashing, side = entry.side, sound = entry.sound } end
    end
    look()
end)

RegisterNetEvent('gi0rgi0_roofsiren:no', function(why, more) Light.say(why, more) end)

-- FiveM throws events away when very many come at once, and then nobody would answer: without the list he has no keys and sees no light.
CreateThread(function()
    repeat
        TriggerServerEvent('gi0rgi0_roofsiren:hello')
        Wait(10000)
    until heard
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for object in pairs(objects) do if DoesEntityExist(object) then DeleteEntity(object) end end
    for id in pairs(bells) do
        StopSound(id)
        ReleaseSoundId(id)
    end
end)
