-- The server knows who is trapped and decides everything: who helps, which step comes next, how long it takes at least, and when it is over. A player's game only asks, and
-- whatever it sends is looked at again here. Only the crash itself is seen by the game of the driver alone: if it lies, it harms nobody but him.

local REACH, NEAR, WARN = 8.0, 60.0, 100.0             -- metres from the middle of the car: whoever helps (a truck is long), whoever could help, whoever aims at him
local HITS, GAP, IDLE = 3, 400, 6000                   -- so many hits open the car; milliseconds between two of them at least; after so many without a sign of him somebody else may go on
local RINGS = 15                                       -- so many rings he may miss before that
local PULL, LEAVE, LAST = 1800, 9000, 180000           -- milliseconds: pulling takes so long at least, coming out so long at most, and all of it so long at most
local MORE = 135000                                    -- milliseconds: so much longer than Config.Unconscious it goes on when somebody is at him
local DRAG, CARRY = 15.0, 120000                       -- metres from the car, and milliseconds: so far and so long somebody unconscious can be dragged
local RAMMED, EVENING = 12.0, 6 * 3600000              -- metres between two cars that have hit each other; milliseconds in which the same one cannot trap the same one twice
local RESTS = 3000                                     -- milliseconds: somebody half out of the car waits so long for the one who has let go of him. Then he does the rest by himself
local WAYS = { drag = true, leave = true } -- how he comes out, see out.lua
local LOOK, MISSING = 500, 2000                        -- milliseconds between two looks at a scene; so long he may be out of his seat (ambulance scripts put him back)
local PLACES = 4                                       -- driver's window, the other one, windscreen, anywhere
local UNARMED = joaat('WEAPON_UNARMED') & 0xFFFFFFFF

local scenes, number = {}, 0                           -- [number] = somebody who is trapped
local last, paused = {}, {}                            -- [player] = when he did what; [player] = true: another script does not want him trapped
local rested, rammed = {}, {}                          -- [licence] = when he was trapped last; [licence of both] = when the second one has trapped the first
local watching = false

-- Players ------------------------------------------------------------------------------------------------------------------------

local function say(player, event, ...) TriggerClientEvent('gi0rgi0_rescue:' .. event, player, ...) end

-- Has he done this within so many milliseconds? If not, it counts from now on.
local function again(player, what, wait)
    local his, now = last[player] or {}, GetGameTimer()
    if his[what] and now - his[what] < wait then return true end
    his[what], last[player] = now, his
    return false
end

-- Without colours and line breaks: a name must not be able to write lines of its own into the console.
local function nameOf(player) return ((GetPlayerName(player) or '?'):gsub('[%c%^]', '')) end
local function licence(player) return GetPlayerIdentifierByType(player, 'license') or 'player:' .. player end

-- What a player's game says. Events that another script on the server makes up do not count. A changed game can send things that we cannot read: then nothing happens, and
-- once a minute the console says whose game it was.
local function listen(event, fn)
    RegisterNetEvent('gi0rgi0_rescue:' .. event, function(...)
        local player = tonumber(source)
        if not player or player <= 0 then return end
        local ok, problem = pcall(fn, player, ...)
        if not ok and not again(player, 'broken', 60000) then
            print(('Something from the game of %s (%d) could not be read: %s'):format(nameOf(player), player, problem))
        end
    end)
end

local function pedOf(player)
    local ped = GetPlayerPed(player)
    return ped and ped ~= 0 and ped or nil
end
local function yes(value) return value == true or value == 1 end
local function far(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2) end

-- An admin who may use every command also has "command.trappedstaff".
local function isStaff(player) return IsPlayerAceAllowed(player, 'rescue.staff') or IsPlayerAceAllowed(player, 'command.trappedstaff') end

local function mayHelp(player)
    if Config.Everyone or IsPlayerAceAllowed(player, 'rescue.help') or isStaff(player) then return true end
    local job, grade = Bridge.job(player)
    local lowest = job and Config.Jobs[tostring(job):lower()]
    return lowest ~= nil and (tonumber(grade) or 0) >= lowest
end

-- Scenes -------------------------------------------------------------------------------------------------------------------------

-- Somebody has begun a step at this car, or stops it: every game puts the hammer into his hand, or takes it away.
local function step(scene, place, new)
    local old = scene.steps[place]
    scene.steps[place] = new
    local had, has = old and old.kind == 'window' and old.by, new and new.kind == 'window' and new.by
    if had and had ~= has then say(-1, 'hammer', had, false) end
    if has and has ~= had then say(-1, 'hammer', has, true) end
end

-- By number, as a list of its own: whoever hears of a change may begin or end others in the same moment.
local function all()
    local out = {}
    for _, scene in pairs(scenes) do out[#out + 1] = scene end
    table.sort(out, function(a, b) return a.id < b.id end)
    return out
end
local function sceneOf(player) for _, scene in pairs(scenes) do if scene.player == player then return scene end end end

-- The body at the wheel: a player's, or that of a person of the game
local function driverOf(scene)
    if scene.player ~= 0 then return pedOf(scene.player) end
    return DoesEntityExist(scene.ped) and scene.ped or nil
end

-- In so many milliseconds he can get out by himself. Once his time is up it stays up, whoever drives past.
local function left(scene)
    if scene.danger or scene.may then return 0 end
    return math.max(0, scene.since + (scene.near and Config.FreeAfter or Config.AloneAfter) * 1000 - GetGameTimer())
end

-- The server has no clock that the games know, so they hear how long ago something was.
local function forPlayers(scene)
    return { id = scene.id, player = scene.player, net = scene.net, asleep = scene.asleep, open = scene.open, kind = scene.kind, out = scene.out and scene.out.by, drag = scene.drag, pull = scene.pull and scene.pull.by, way = scene.way,
        gone = GetGameTimer() - scene.since, left = left(scene), danger = scene.danger }
end
local function tell(scene, player) say(player or -1, 'scene', scene.id, forPlayers(scene)) end

-- It is over, for everybody. how: 'pulled', 'self', or why else.
local function finish(scene, how, helper)
    if scenes[scene.id] ~= scene then return end
    scenes[scene.id] = nil
    for place = 1, PLACES do step(scene, place) end
    say(-1, 'over', scene.id, how, helper or 0)
    TriggerEvent('gi0rgi0_rescue:out', scene.player, helper or 0, math.floor(((scene.saved or GetGameTimer()) - scene.since) / 1000 + .5), how)
end

-- He sits at the wheel of a car: which one, or nothing.
local function drives(ped)
    local car = GetVehiclePedIsIn(ped, false)
    if not car or car == 0 or GetPedInVehicleSeat(car, -1) ~= ped or GetVehicleType(car) ~= 'automobile' then return nil end
    return car
end

-- Could he help somebody? Not if he is trapped himself, lies on the ground, may not help or cannot be seen: a driver who waits for him would wait for nothing, and staff who
-- watch unseen would be given away. The driver tells whether the server knows at all who can be seen.
local function seen(ped) return not IsEntityVisible or yes(IsEntityVisible(ped)) end
local function could(player, ped, driver)
    return not sceneOf(player) and mayHelp(player) and not Bridge.helpless(player) and (seen(ped) or not driver or not seen(driver))
end

-- Is there somebody else within so many metres of the car who could help?
local function around(scene, metres)
    local at, bucket = GetEntityCoords(scene.car), GetEntityRoutingBucket(scene.car)
    for _, id in ipairs(GetPlayers()) do
        local player = tonumber(id)
        local ped = player ~= scene.player and pedOf(player)
        if ped and GetPlayerRoutingBucket(player) == bucket and far(GetEntityCoords(ped), at) <= metres and could(player, ped, driverOf(scene)) then return true end
    end
    return false
end

-- He is out of the car. Awake: that was it. Unconscious: whoever has pulled him out holds him now, and may drag him a little.
local function taken(scene)
    scene.saved = GetGameTimer()
    if not scene.asleep or scene.out.by == 0 then return finish(scene, 'pulled', scene.out.by) end
    scene.drag = scene.out.by
    tell(scene)
end

-- Nobody pulls any more. What has been done counts, as long as he is half out. If he still sits there, nothing has happened.
local function rest(scene)
    local ped, now = driverOf(scene), GetGameTimer()
    if ped and GetVehiclePedIsIn(ped, false) == scene.car then
        scene.held, scene.way, scene.last = nil, nil, nil
    else
        scene.held = (scene.held or 0) + now - scene.pull.at
    end
    scene.pull = nil
    tell(scene)
end

local function look(scene, now)
    if not DoesEntityExist(scene.car) then return finish(scene, 'gone') end
    local ped = driverOf(scene)
    if not ped then return finish(scene, 'left') end
    if scene.drag then
        local his = pedOf(scene.drag)
        if not his or now - scene.saved > CARRY or GetEntityRoutingBucket(ped) ~= GetEntityRoutingBucket(his) or far(GetEntityCoords(his), GetEntityCoords(scene.car)) > DRAG or (GetVehiclePedIsIn(his, false) or 0) ~= 0
            or GetSelectedPedWeapon(his) & 0xFFFFFFFF ~= UNARMED or Bridge.helpless(scene.drag) or scene.player ~= 0 and not Bridge.down(scene.player) then finish(scene, 'pulled', scene.drag) end
        return
    end
    local inside = GetVehiclePedIsIn(ped, false) == scene.car
    if scene.out then
        if not inside then return taken(scene) end
        if now - scene.out.at > LEAVE then finish(scene, 'pulled', scene.out.by) end                         -- his game has not done it: from now on he can get out as always
        return
    end
    if scene.pull and now - scene.pull.at > IDLE then rest(scene) end
    -- He is half out of the car, by our movement. If nobody goes on with it, he does.
    if scene.way and not inside then
        scene.rests = not scene.pull and (scene.rests or now) or nil
        if scene.rests and now - scene.rests >= RESTS or now - scene.since > LAST + MORE + Config.Unconscious * 1000 then finish(scene, 'pulled', scene.last) end
        return
    end
    -- Somebody has taken him out: the police with its menu, a garage, a teleport. Or he has got out in a way that we do not know.
    if inside and GetPedInVehicleSeat(scene.car, -1) == ped then scene.missing = nil else scene.missing = scene.missing or now end
    if scene.missing and now - scene.missing >= MISSING then return finish(scene, 'left_car') end
    local asleep, near = scene.asleep, around(scene, NEAR)
    if scene.player ~= 0 then asleep = Bridge.down(scene.player) end
    if now - scene.since > (asleep and Config.Unconscious * 1000 + MORE or LAST) then return finish(scene, 'time') end
    for place = 1, PLACES do
        local his = scene.steps[place]
        if his and now - his.heard > IDLE then
            step(scene, place)
            say(his.by, 'lost', scene.id)              -- or he would go on, and nothing would count
        end
    end
    if left(scene) <= 0 then scene.may = true end
    local news = asleep ~= scene.asleep
    if news or near ~= scene.near then
        scene.asleep, scene.near = asleep, near
        tell(scene, not news and scene.player ~= 0 and scene.player or nil)
    end
    -- Unconscious, and nobody has come: he stays in his seat, and his ambulance script goes on as if we had never been there.
    if asleep and now - scene.since > Config.Unconscious * 1000 and not next(scene.steps) and not scene.pull and not around(scene, 10.0) then return finish(scene, 'nobody') end
    -- A person of the game calls for help by himself.
    if scene.player == 0 and not asleep and now - scene.called > 5000 then
        scene.called = now
        say(-1, 'call', scene.id)
    end
end

-- One look after the other as long as somebody is trapped, and nothing otherwise.
local function watch()
    if watching then return end
    watching = true
    CreateThread(function()
        while next(scenes) do
            Wait(LOOK)
            for _, scene in ipairs(all()) do
                -- An own Bridge.job of the owner can have a mistake in it. Nobody stays trapped for that.
                local ok, problem = true, nil
                if scenes[scene.id] == scene then ok, problem = pcall(look, scene, GetGameTimer()) end
                if not ok and not again(0, 'broken', 60000) then print(('A look at a trapped driver went wrong: %s'):format(problem)) end
                if not ok and GetGameTimer() - scene.since > LAST then finish(scene, 'time') end
            end
        end
        watching = false
    end)
end

-- player = 0: a person of the game sits there
local function begin(player, ped, car, asleep)
    number = number + 1
    local now = GetGameTimer()
    local scene = { id = number, player = player, ped = ped, car = car, net = NetworkGetNetworkIdFromEntity(car), asleep = asleep, since = now, called = now - 3000, steps = {}, danger = false }
    scenes[number] = scene
    scene.near = around(scene, NEAR)
    if player ~= 0 then rested[licence(player)] = now end
    tell(scene)
    TriggerEvent('gi0rgi0_rescue:began', player, scene.net)
    watch()
end

-- The crash ----------------------------------------------------------------------------------------------------------------------

-- Has another player hit him? Those who sit at the wheel of a car right beside his. Whoever has trapped him once this evening cannot do it again.
local function twice(player, car)
    local at, his, now, found = GetEntityCoords(car), licence(player), GetGameTimer(), {}
    for _, id in ipairs(GetPlayers()) do
        local other = tonumber(id)
        local ped = other ~= player and pedOf(other)
        local theirs = ped and drives(ped)
        if theirs and far(GetEntityCoords(theirs), at) <= RAMMED then found[#found + 1] = his .. '|' .. licence(other) end
    end
    for _, both in ipairs(found) do if rammed[both] and now - rammed[both] < EVENING then return true end end
    for _, both in ipairs(found) do rammed[both] = now end
    return false
end

-- A car with its siren on, as the game of a driver has seen it: does it come to arrest him? Not if whoever sits at its wheel, or sat there last, comes to help.
local function arrests(net)
    if math.type(net) ~= 'integer' or net <= 0 or net > 65535 then return false end
    local car = NetworkGetEntityFromNetworkId(net)
    if not car or car == 0 or not DoesEntityExist(car) or GetEntityType(car) ~= 2 then return false end
    local ped = GetPedInVehicleSeat(car, -1)
    if not ped or ped == 0 then ped = GetLastPedInVehicleSeat(car, -1) end
    for _, id in ipairs(GetPlayers()) do
        local player = tonumber(id)
        if ped and ped ~= 0 and pedOf(player) == ped then return not Bridge.saves(player) end
    end
    return true
end

-- His game has seen a hard crash, and a moment later he still sits there. class = the kind of car as his game knows it. sirens = the cars with a siren that are near.
listen('crash', function(player, net, class, sirens)
    if not Config.Crash or paused[player] or again(player, 'crash', 3000) or sceneOf(player) then return end
    local ped, his = pedOf(player), licence(player)
    local car = ped and drives(ped)
    if not car or NetworkGetNetworkIdFromEntity(car) ~= net or math.type(class) ~= 'integer' then return end
    local at = GetEntityCoords(car)
    if Settings.never(GetEntityModel(car), class) or not Settings.here(at.x, at.y) then return end
    if rested[his] and GetGameTimer() - rested[his] < Config.Pause * 60000 then return end
    for n = 1, type(sirens) == 'table' and 8 or 0 do if arrests(sirens[n]) then return end end
    if twice(player, car) then return end
    begin(player, ped, car, Bridge.down(player))
end)

-- What the driver asks for ----------------------------------------------------------------------------------------------------------

listen('call', function(player)
    local scene = sceneOf(player)
    if not scene or scene.asleep or scene.out or again(player, 'call', 1400) then return end
    say(-1, 'call', scene.id)
end)

-- Somebody aims at him or has hit him, a police car comes with its siren on: he can get out at once.
listen('danger', function(player, siren)
    local scene = sceneOf(player)
    if not scene or scene.danger or scene.out or again(player, 'danger', 500) then return end
    if siren ~= nil and math.type(siren) ~= 'integer' then return end
    if siren and not arrests(siren) then return say(player, 'helps', siren) end                            -- his game does not ask again
    scene.danger = true
    tell(scene, player)
end)
listen('aims', function(player, id)
    local scene, ped = scenes[id], pedOf(player)
    if not scene or scene.danger or scene.out or scene.player == 0 or scene.player == player or not ped or again(player, 'aims', 500) or GetSelectedPedWeapon(ped) & 0xFFFFFFFF == UNARMED then return end
    if far(GetEntityCoords(ped), GetEntityCoords(scene.car)) > WARN then return end
    scene.danger = true
    tell(scene, scene.player)
end)

-- He gets out by himself, or his game says why it is over: the car burns, is in the water or somewhere else.
local REASONS = { water = true, fire = true, moved = true, left_car = true }
listen('free', function(player, why)
    local scene = sceneOf(player)
    if scene and scene.drag and why == 'moved' then return finish(scene, 'pulled', scene.drag) end          -- somebody else has taken him over, or he wakes up in hospital
    if not scene or scene.out then return end
    if why == 'self' then
        if not scene.asleep and left(scene) <= 0 then finish(scene, 'self') end
    elseif REASONS[why] then
        finish(scene, why)
    end
end)

-- What those ask for who help --------------------------------------------------------------------------------------------------------

listen('hello', function(player)
    if again(player, 'hello', 3000) then return end
    local list = {}
    for n, scene in ipairs(all()) do list[n] = forPlayers(scene) end
    say(player, 'list', Settings.language() or 'en', list, not Config.Everyone)
end)

-- He comes near: may he help at all? Only asked where not everybody may.
listen('may', function(player)
    if again(player, 'may', 1000) then return end
    say(player, 'may', mayHelp(player) and true or false)
end)

-- Can he do something at this car right now? Otherwise: why not.
local function helps(player, id)
    local scene, ped = scenes[id], pedOf(player)
    if not scene or not ped or scene.out or scene.player == player then return nil, 'gone' end
    if (GetVehiclePedIsIn(ped, false) or 0) ~= 0 or Bridge.helpless(player) or sceneOf(player) then return nil, 'not_now' end
    if GetPlayerRoutingBucket(player) ~= GetEntityRoutingBucket(scene.car) or far(GetEntityCoords(ped), GetEntityCoords(scene.car)) > REACH then return nil, 'too_far' end
    if not mayHelp(player) then return nil, 'no_right' end
    return scene
end
local function letGo(player)
    for _, scene in pairs(scenes) do
        for place = 1, PLACES do if scene.steps[place] and scene.steps[place].by == player then step(scene, place) end end
        if scene.pull and scene.pull.by == player then rest(scene) end
    end
end

-- He begins to open the car at one of its places. Two can do it at the same time, one at each side: the first who is done has done it.
listen('start', function(player, id, place, kind)
    local function no(why, what) say(player, 'answer', id, false, why, what) end
    if again(player, 'start', 300) then return no('not_now') end
    local scene, why = helps(player, id)
    if not scene then return no(why) end
    if math.type(place) ~= 'integer' or place < 1 or place > PLACES or kind ~= 'window' and kind ~= 'door' then return end
    if scene.open then return no('gone') end
    if kind == 'window' and Config.Item and not Bridge.carries(player, Config.Item) then return no('no_item', Bridge.label(Config.Item)) end
    local before, now = scene.steps[place], GetGameTimer()
    if before and before.by ~= player then return no('busy') end                                            -- whoever has stopped has lost it already, see look()
    if not before or before.kind ~= kind then letGo(player) end
    step(scene, place, { by = player, hits = 0, missed = 0, at = now, heard = now, kind = kind })
    say(player, 'answer', id, true)
end)

-- A ring has closed and he has not hit it: he is still at it, so the place stays his.
listen('miss', function(player, id)
    local scene = scenes[id]
    if not scene or again(player, 'miss', 500) then return end
    for place = 1, PLACES do
        local his = scene.steps[place]
        if his and his.by == player and his.missed < RINGS then his.missed, his.heard = his.missed + 1, GetGameTimer() end
    end
end)

listen('hit', function(player, id)
    local scene, now = helps(player, id), GetGameTimer()
    if not scene or scene.open then return end
    for place = 1, PLACES do
        local his = scene.steps[place]
        if his and his.by == player and now - his.at >= GAP then
            his.hits, his.at, his.heard = his.hits + 1, now, now
            say(-1, 'hit', scene.id, place, his.kind, his.hits, player)
            if his.hits >= HITS then
                scene.open, scene.kind = place, his.kind
                for n = 1, PLACES do step(scene, n) end
                tell(scene)
            end
            return
        end
    end
end)

-- He has got hold of the driver, and from now on the driver comes, as long as the key is held. way = how, for the game that moves him
listen('pull', function(player, id, way)
    local function no(why) say(player, 'answer', id, false, why) end
    if again(player, 'pull', 300) then return no('not_now') end
    local scene, why = helps(player, id)
    if not scene then return no(why) end
    if not scene.open or type(way) ~= 'string' or not WAYS[way] then return no('gone') end
    if scene.last and scene.last ~= player then return no('busy') end                                       -- he is half out, in the hands of somebody else
    scene.pull, scene.way, scene.last = { by = player, at = GetGameTimer() }, scene.way or way, player
    say(player, 'answer', id, true)
    tell(scene)
end)

listen('pulled', function(player, id)
    local scene = helps(player, id)
    if not scene or not scene.pull or scene.pull.by ~= player or (scene.held or 0) + GetGameTimer() - scene.pull.at < PULL then return end
    scene.out, scene.pull = { by = player, at = GetGameTimer() }, nil
    local ped = driverOf(scene)
    if ped and GetVehiclePedIsIn(ped, false) ~= scene.car then taken(scene) else tell(scene) end
end)

-- He stops what he is doing: a step, or dragging, or the pulling. away = he goes away from somebody who is half out, so nobody waits for him.
listen('stop', function(player, away)
    letGo(player)
    for _, scene in ipairs(all()) do if scene.drag == player or away == true and scene.way and scene.last == player and not scene.out then finish(scene, 'pulled', player) end end
end)

AddEventHandler('playerDropped', function()
    local player = tonumber(source)
    if not player then return end
    letGo(player)
    for _, scene in ipairs(all()) do
        if scene.player == player then finish(scene, 'left') elseif scene.drag == player then finish(scene, 'pulled', player) end
    end
    last[player], paused[player] = nil, nil
    Bridge.forget(player)
end)

AddEventHandler('entityRemoved', function(entity)
    for _, scene in ipairs(all()) do if scene.car == entity then finish(scene, 'gone') end end
end)

-- For other scripts: README, "For your other scripts". Pauses and forbidden cars do not count here. "No" is false and never nil: FiveM loses everything that an
-- export returns after a nil, so nobody would hear the reason. -----------------------------------------------------------------------

local function trap(player)
    player = math.tointeger(tonumber(player) or 0)
    if not player or player <= 0 or not GetPlayerName(player) then return false, 'no_player' end
    if sceneOf(player) then return false, 'already' end
    local ped = pedOf(player)
    local car = ped and drives(ped)
    if not car then return false, 'no_driver' end
    begin(player, ped, car, Bridge.down(player))
    return true
end

-- The same with a person of the game at the wheel. car = the vehicle as the server knows it.
local function trapCar(car, asleep)
    if math.type(car) ~= 'integer' or car == 0 or not DoesEntityExist(car) or GetEntityType(car) ~= 2 or GetVehicleType(car) ~= 'automobile' then return false, 'no_driver' end
    local ped = GetPedInVehicleSeat(car, -1)
    if not ped or ped == 0 or IsPedAPlayer(ped) then return false, 'no_driver' end
    for _, scene in pairs(scenes) do if scene.car == car then return false, 'already' end end
    begin(0, ped, car, asleep == true)
    return true
end

local function free(player)
    local scene = sceneOf(math.tointeger(tonumber(player) or 0))
    if not scene then return false end
    finish(scene, 'staff')
    return true
end

exports('Trap', trap)
exports('TrapCar', trapCar)
exports('Free', free)
exports('IsTrapped', function(player) return sceneOf(math.tointeger(tonumber(player) or 0)) ~= nil end)
exports('Pause', function(player, on)
    player = math.tointeger(tonumber(player) or 0)
    if player and player > 0 then paused[player] = on ~= false or nil end
end)

-- The command ----------------------------------------------------------------------------------------------------------------------

local function all_out()
    local list = all()
    for _, scene in ipairs(list) do finish(scene, 'staff') end
    return #list > 0 and 'let_out' or 'none'
end
local function text(key, ...) return Settings.text(Settings.language() or 'en', key, ...) end
local function usage() local c = Config.Command return text('usage', c, c, c, c) end

local function command(player, args)
    local what = tostring(args[1] or ''):lower()
    if player ~= 0 and not isStaff(player) then return 'no_right' end
    if what == 'off' then return all_out() end
    if what == 'me' and player ~= 0 then what = player end
    if what == 'test' and player ~= 0 then return say(player, 'try', args[2] == 'asleep') end
    if not tonumber(what) then return nil, true end
    local ok, why = trap(what)
    return ok and 'done' or why
end

local function typed(player, args)
    local key, lost = command(player, args)
    if player ~= 0 then
        if lost then say(player, 'line', usage()) elseif key then say(player, 'line', text(key)) end
    elseif key then
        print(text(key))
    else                                               -- in the server console, without a word behind it: who is trapped
        for _, scene in ipairs(all()) do
            local who = scene.player == 0 and 'a person of the game' or ('%s (%d)'):format(nameOf(scene.player), scene.player)
            print(('%s: %d seconds%s'):format(who, (GetGameTimer() - scene.since) // 1000, scene.asleep and ', unconscious' or ''))
        end
        print(('%s 12 traps player 12, %s off lets everybody out.'):format(Config.Command, Config.Command))
    end
end
if Config.Command ~= '' then RegisterCommand(Config.Command, typed, false) end

-- /trapped test: the game of the staff member has put a car with a driver there.
listen('tried', function(player, net, asleep)
    if not isStaff(player) or again(player, 'tried', 1000) or math.type(net) ~= 'integer' then return end
    local car = NetworkGetEntityFromNetworkId(net)
    local ped = pedOf(player)
    if not car or car == 0 or not DoesEntityExist(car) then return say(player, 'line', text('no_car', Config.Command)) end
    if not ped or far(GetEntityCoords(ped), GetEntityCoords(car)) > 50.0 then return end
    if trapCar(car, asleep == true) then say(player, 'line', text('test')) end
end)

-- The start ------------------------------------------------------------------------------------------------------------------------

if not LoadResourceFile(GetCurrentResourceName(), 'stream/gi0_rescue.ytyp') then
    print('^1The hammer is missing: there is nothing in the folder "stream". Take the ZIP from the Releases page, not the source code.^7')
end
