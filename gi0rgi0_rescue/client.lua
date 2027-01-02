-- What everybody sees and hears of a crash: the smoke, the horn, the fist against the window, the mark over the car, the glass. The server says who is trapped.
-- While nobody is, nothing runs here.

Rescue = { all = {}, language = 'en', asks = false }   -- for the other files. all = [number] = somebody who is trapped; asks = not everybody may help

local all = Rescue.all
local LOOK = 500                                       -- milliseconds between two looks at the cars
local SMOKE, SOUND, HEARD = 150, 70, 60                -- metres: so near the smoke is made, the page fetches our sounds, a call is heard and its mark is seen
local AFTER, MARK = 25000, 5000                        -- milliseconds: so long it smokes on when he is out, so long the mark stands over the car
local LONGEST = 275000 + Config.Unconscious * 1000     -- milliseconds: longer than that no scene lasts
local PICTURES, FOLDER = { 'ring', 'spot', 'mark' }, 'gi0_rescue_pictures'
local EFFECTS, STEAM = 'core', 'ent_amb_steam'         -- of the game: a column of steam, chosen by eye out of nine

-- Words --------------------------------------------------------------------------------------------------------------------------

function Rescue.text(key, ...) return Settings.text(Rescue.language, key, ...) end

-- A short line in the game's own style, above the map
local function line(text)
    AddTextEntry('gi0_rescue_say', text)
    BeginTextCommandThefeedPost('gi0_rescue_say')
    EndTextCommandThefeedPostTicker(false, false)
end
function Rescue.say(key, ...) line(Rescue.text(key, ...)) end
RegisterNetEvent('gi0rgi0_rescue:line', line)

-- The hint in the corner of the screen. It has to be said in every frame. The game gets a text only when it is another one.
local shown
function Rescue.hint(text)
    if text ~= shown then
        shown = text
        AddTextEntry('gi0_rescue_hint', text)
    end
    DisplayHelpTextThisFrame('gi0_rescue_hint', false)
end

-- Pictures: a ring that closes, the spot in its middle, the mark over the car -------------------------------------------------------------

local folder
function Rescue.draw(name, at, high, colour, alpha)
    if not folder then
        folder = CreateRuntimeTxd(FOLDER)
        for _, picture in ipairs(PICTURES) do CreateRuntimeTextureFromImage(folder, picture, ('pictures/%s.png'):format(picture)) end
    end
    if at then SetDrawOrigin(at.x, at.y, at.z, false) end
    DrawSprite(FOLDER, name, at and 0.0 or .5, at and 0.0 or .86, high / GetAspectRatio(false), high, 0.0, colour[1], colour[2], colour[3], math.floor(alpha))
    if at then ClearDrawOrigin() end
end

-- Sounds --------------------------------------------------------------------------------------------------------------------------

-- The page plays them (sound.lua). It fetches them the first time that somebody is trapped near by, so that the first knock comes without a delay.
local fetched = false
local function hear(metres)
    if fetched or metres > SOUND then return end
    fetched = true
    Sound.prepare('fist1', 'fist2', 'fist3', 'tap1', 'tap2', 'bend1', 'bend2', 'bend3')
end
function Rescue.sound(name, at, range) Sound.play(name, at, range or 40.0) end

-- Cars ----------------------------------------------------------------------------------------------------------------------------

-- The car of this scene, and who sits at its wheel, if this game sees them right now.
function Rescue.carOf(scene)
    if not NetworkDoesEntityExistWithNetworkId(scene.net) then return nil end
    local car = NetworkGetEntityFromNetworkId(scene.net)
    return car ~= 0 and DoesEntityExist(car) and car or nil
end
function Rescue.driverOf(scene, car)
    if scene.player ~= 0 then
        local index = GetPlayerFromServerId(scene.player)
        local ped = index ~= -1 and GetPlayerPed(index) or 0
        return ped ~= 0 and ped or nil
    end
    if car and not (scene.ped and DoesEntityExist(scene.ped)) then
        local ped = GetPedInVehicleSeat(car, -1)
        scene.ped = ped ~= 0 and ped or nil
    end
    return scene.ped
end
function Rescue.me() return GetPlayerServerId(PlayerId()) end

-- Out of the seat bones: is his seat on the left side of the car? Cars for the left lane have it on the right.
function Rescue.seat(car)
    local bone = GetEntityBoneIndexByName(car, 'seat_dside_f')
    if bone == -1 then return vector3(-.4, 0.0, 0.0) end
    local at = GetWorldPositionOfEntityBone(car, bone)
    return GetOffsetFromEntityGivenWorldCoords(car, at.x, at.y, at.z)
end

-- He cannot be pulled out as one steals a car, with F at his door (helper.lua has the key itself). on = false gives it back, and so does every end. Whoever could not be pulled out before,
-- because another script wants it, is left alone.
local STAYS = 26                                       -- "do not drag me out of the car", as the game counts what it knows about a person
local function seated(scene, on, ped)
    if scene.seated and scene.seated ~= ped then
        if DoesEntityExist(scene.seated) then SetPedCanBeDraggedOut(scene.seated, true) end
        scene.seated = nil
    end
    if on and ped and not scene.seated and not GetPedConfigFlag(ped, STAYS, true) then
        SetPedCanBeDraggedOut(ped, false)
        scene.seated = ped
    end
end

-- Smoke ---------------------------------------------------------------------------------------------------------------------------

local smoking = {}                                     -- [number of a scene] = { car, fx, ends }

local function stop(id)
    local smoke = smoking[id]
    smoking[id] = nil
    if smoke.fx then StopParticleFxLooped(smoke.fx, false) end
end

-- Every game makes the smoke by itself, for the cars that are near. An effect of the game ends far away, so we look again and again. It stands in the world above the engine and does
-- not hang on the car: so it rises to the sky from a car on its roof, too. If somebody pulls the car away, it begins anew where the car is.
local function smoke(id, car, at)
    if smoking[id] and smoking[id].car ~= car then stop(id) end
    local mine = smoking[id] or { car = car }
    smoking[id] = mine
    local bone = GetEntityBoneIndexByName(car, 'engine')
    local low, high = GetModelDimensions(GetEntityModel(car))
    local p = bone ~= -1 and GetWorldPositionOfEntityBone(car, bone) or GetOffsetFromEntityInWorldCoords(car, 0.0, high.y * .75, 0.0)
    if mine.fx and DoesParticleFxLoopedExist(mine.fx) and #(p - mine.at) < 1.0 or #(p - at) > SMOKE then return end
    RequestNamedPtfxAsset(EFFECTS)
    if not HasNamedPtfxAssetLoaded(EFFECTS) then return end                                                 -- at the next look
    if mine.fx then StopParticleFxLooped(mine.fx, false) end
    UseParticleFxAsset(EFFECTS)
    mine.at, mine.fx = p, StartParticleFxLoopedAtCoord(STEAM, p.x, p.y, p.z + .25, 0.0, 0.0, 0.0, .8, false, false, false, false)
end

-- It is over: every file cleans up behind it.
local function over(id, how)
    local scene = all[id]
    if not scene then return end
    all[id] = nil
    if smoking[id] then smoking[id].ends = GetGameTimer() + AFTER end
    seated(scene, false)
    Trapped.over(scene, how)
    Out.over(scene, how)
    Helper.over(scene)
    Try.over(scene)
end

-- One look after the other: smoke, sounds, and what the player can do here (helper.lua). Ends when nobody is trapped and nothing smokes.
local looking = false
local function look()
    if looking then return end
    looking = true
    CreateThread(function()
        while next(all) or next(smoking) do
            local me, nearest, now = GetEntityCoords(PlayerPedId()), math.huge, GetGameTimer()
            for id, scene in pairs(all) do
                local car = Rescue.carOf(scene)
                if now - scene.since > LONGEST then
                    over(id, 'gone')                   -- the server should have said so long ago
                elseif car then
                    nearest = math.min(nearest, #(GetEntityCoords(car) - me))
                    smoke(id, car, me)
                    local ped = Rescue.driverOf(scene, car)
                    if ped and #(GetEntityCoords(car) - me) < HEARD and GetVehiclePedIsIn(ped, false) == car then seated(scene, true, ped) end
                    if scene.player == 0 then Trapped.keep(scene, car, ped) end
                elseif smoking[id] then
                    stop(id)
                end
            end
            for id, mine in pairs(smoking) do
                if not all[id] and (now > (mine.ends or 0) or not DoesEntityExist(mine.car) or GetEntitySpeed(mine.car) > 3.0) then stop(id) end
            end
            hear(nearest)
            Helper.visit(me)
            Wait(LOOK)
        end
        looking = false
        RemoveNamedPtfxAsset(EFFECTS)
    end)
end

-- He calls for help: his fist beats against the window three times, and a mark stands over the car --------------------------------------------

local BEAT, KNOCKS, UP = 440, 3, .24                   -- milliseconds from one knock to the next, how many, metres from his body to the glass
local LEFT, RIGHT = 3, 4                               -- the arms, as the game counts them
local AHEAD, BELOW = .36, .14                          -- metres from his head to where he hits: so far ahead his forearm points at the glass and his wrist is straight

local function beat(scene, car, ped)
    local seat, bone = Rescue.seat(car), nil
    local left = seat.x < 0
    bone = GetEntityBoneIndexByName(car, left and 'window_lf' or 'window_rf')
    local pane = seat.x + (left and -.35 or .35)
    if bone ~= -1 then
        local p = GetWorldPositionOfEntityBone(car, bone)
        pane = GetOffsetFromEntityGivenWorldCoords(car, p.x, p.y, p.z).x
    end
    -- The hand is led in every frame, as by the roof siren: whatever the car looks like, it meets the glass.
    local head = GetPedBoneCoords(ped, 31086, 0.0, 0.0, 0.0)
    local h = GetOffsetFromEntityGivenWorldCoords(car, head.x, head.y, head.z)
    local start, knocked = GetGameTimer(), 0
    CreateThread(function()
        while all[scene.id] == scene and not scene.out and DoesEntityExist(car) and DoesEntityExist(ped) and GetVehiclePedIsIn(ped, false) == car do
            local t = GetGameTimer() - start
            if t > BEAT * KNOCKS then break end
            local near = .5 - .5 * math.cos(t / BEAT * 2 * math.pi)                                          -- 0 = at his body, 1 = at the glass
            SetIkTarget(ped, left and LEFT or RIGHT, car, -1, pane + (left and 1 or -1) * (.09 + UP * (1 - near)), h.y + AHEAD, h.z - BELOW, 0, 60, 60)
            if t >= BEAT * (knocked + .5) then
                knocked = knocked + 1
                Rescue.sound('fist' .. (knocked - 1) % 3 + 1, GetOffsetFromEntityInWorldCoords(car, pane, h.y + AHEAD, h.z - BELOW), HEARD)
            end
            Wait(0)
        end
    end)
end

local marks = {}                                       -- [number] = until when
local function mark(scene, car)
    local on = marks[scene.id]
    marks[scene.id] = GetGameTimer() + MARK
    if on then return end
    local _, high = GetModelDimensions(GetEntityModel(car))
    CreateThread(function()
        while all[scene.id] == scene and not scene.out and DoesEntityExist(car) and GetGameTimer() < marks[scene.id] do
            local at, rest = GetEntityCoords(car), marks[scene.id] - GetGameTimer()
            local metres = #(at - GetEntityCoords(PlayerPedId()))
            if metres <= HEARD and metres > 3.0 then
                Rescue.draw('mark', vector3(at.x, at.y, at.z + high.z + .55), .055 * (1 + .12 * math.sin(rest / 160)), { 255, 255, 255 }, math.min(1.0, rest / 700) * 235)
            end
            Wait(0)
        end
        marks[scene.id] = nil
    end)
end

RegisterNetEvent('gi0rgi0_rescue:call', function(id)
    local scene = all[id]
    local car = scene and Rescue.carOf(scene)
    if not car or #(GetEntityCoords(car) - GetEntityCoords(PlayerPedId())) > HEARD + 20 then return end
    local ped = Rescue.driverOf(scene, car)
    if ped and not scene.asleep then beat(scene, car, ped) end
    mark(scene, car)                                   -- not for himself: the game says that he is where his car is, and so near nobody sees it
end)

-- What the server says --------------------------------------------------------------------------------------------------------------

-- A step at the car, in every game: the hammer meets the glass, the door gives way; and at the third time it is open.
RegisterNetEvent('gi0rgi0_rescue:hit', function(id, place, kind, hits, player)
    local scene = all[id]
    local car = scene and Rescue.carOf(scene)
    if not car then return end
    local spot = Where.place(car, place)
    if hits < 3 then
        if player ~= Rescue.me() then Rescue.sound(kind == 'window' and 'tap' .. hits or 'bend' .. hits, spot.pane) end           -- he himself hears it when his hand is there
    elseif kind == 'window' then
        if spot.window then SmashVehicleWindow(car, spot.window) end
    else
        Rescue.sound('bend3', spot.pane)
        if spot.door then SetVehicleDoorOpen(car, spot.door, false, false) end
    end
end)

local function hold(id, data)
    if all[id] and (all[id].net ~= data.net or all[id].player ~= data.player) then over(id, 'gone') end   -- the server has started again and counts from one: this is somebody else
    local scene, now = all[id] or {}, GetGameTimer()
    for _, name in ipairs({ 'id', 'player', 'net', 'asleep', 'open', 'kind', 'out', 'drag', 'pull', 'way', 'danger' }) do scene[name] = data[name] end
    scene.since, scene.free = now - data.gone, now + data.left
    local new = not all[id]
    all[id] = scene
    if scene.player == Rescue.me() then Trapped.begin(scene) end
    if scene.pull or scene.out or scene.drag then Out.go(scene) end
    look()
    return scene, new
end

RegisterNetEvent('gi0rgi0_rescue:scene', function(id, data)
    local scene, new = hold(id, data)
    if not new then return end
    local car = Rescue.carOf(scene)
    if car then StartVehicleHorn(car, 2000, joaat('HELDDOWN'), false) end                                   -- it sticks for two seconds
end)

RegisterNetEvent('gi0rgi0_rescue:over', over)

local heard = false                                    -- has the server answered?
RegisterNetEvent('gi0rgi0_rescue:list', function(language, list, asks)
    Rescue.language, Rescue.asks = language, asks
    if not heard then
        heard = true
        if Config.Command ~= '' then TriggerEvent('chat:addSuggestion', '/' .. Config.Command, Rescue.text('help')) end
    end
    local there = {}
    for _, data in ipairs(list) do
        there[data.id] = true
        hold(data.id, data)
    end
    for id in pairs(all) do if not there[id] then over(id, 'gone') end end                               -- what the server does not know any more is over
end)

-- FiveM throws events away when very many come at once. So we ask until the server has answered; and as long as he is trapped, we ask every ten seconds whether that is still true.
function Rescue.ask() TriggerServerEvent('gi0rgi0_rescue:hello') end
CreateThread(function()
    repeat
        Rescue.ask()
        Wait(10000)
    until heard
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for id in pairs(smoking) do stop(id) end
    for _, scene in pairs(all) do seated(scene, false) end
    hear(math.huge)
end)
