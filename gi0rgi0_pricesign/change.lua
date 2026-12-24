-- Somebody changes the prices at a sign. No menu: the camera goes in front of the sign, one line blinks, and its digits go up and down while he holds a key.

Change = {}

local FOV = 40.0
-- Metres that the camera shows of the tall sign, the height of its middle, and that of the camera itself: before the middle of the second line. Level with
-- the edge of a line one looks through the slit between two of them and sees the sky.
local VIEW = { high = 4.9, middle = 4.0, eye = 3.65 }
local ENTER, BACKSPACE, ESC, LEFT, RIGHT, WHEEL_UP, WHEEL_DOWN, UP, DOWN, G = 191, 194, 200, 189, 190, 15, 14, 188, 187, 47
local STILL = { 30, 31, 21, 22, 23 }                   -- meanwhile he does not walk, jump or get into a car
local HAND = { 'anim@heists@keypad@', 'idle_a' }       -- the others see him type
local FASTER = { { 0, 1 }, { 1300, 5 }, { 3000, 25 } } -- held so many milliseconds: so many steps at once

local camera, typing

-- It glides in front of the sign, on the side where he stands.
local function glide(sign)
    local share, me = Objects.SIZES[sign.size].share, GetEntityCoords(PlayerPedId())
    local turn = math.rad(sign.h)
    if (me.x - sign.x) * math.sin(turn) - (me.y - sign.y) * math.cos(turn) < 0 then turn = turn + math.pi end
    local away, z = VIEW.high * share / 2 / math.tan(math.rad(FOV / 2)), sign.z + VIEW.eye * share
    local x, y = sign.x + math.sin(turn) * away, sign.y - math.cos(turn) * away
    -- A wall, a roof or a truck may stand in between. Then the camera stands before it and takes a wider view: the sign looks as large.
    local _, hit, at = GetShapeTestResult(StartExpensiveSynchronousShapeTestLosProbe(sign.x + math.sin(turn) * .5, sign.y - math.cos(turn) * .5, z, x, y, z, 1 + 2 + 16, sign.parts and sign.parts[1] or 0, 4))
    if hit == 1 or hit == true then
        away = math.max(1.2, .92 * math.sqrt((at.x - sign.x) ^ 2 + (at.y - sign.y) ^ 2))
        x, y = sign.x + math.sin(turn) * away, sign.y - math.cos(turn) * away
    end
    local up = math.deg(math.atan((VIEW.middle - VIEW.eye) * share / away))
    camera = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', x, y, z, up, 0.0, math.deg(turn) % 360, math.deg(math.atan(VIEW.high * share / 2 / away)) * 2, false, 2)
    SetCamActive(camera, true)
    RenderScriptCams(true, true, 700, true, true)
end

local function back(ease)
    if camera then
        local old = camera
        camera = nil
        RenderScriptCams(false, ease, 500, true, true)
        if ease then SetTimeout(600, function() DestroyCam(old, false) end) else DestroyCam(old, false) end
    end
    if typing then
        if typing.on then StopAnimTask(PlayerPedId(), HAND[1], HAND[2], 4.0) end
        RemoveAnimDict(HAND[1])
        typing = nil
    end
end

-- First he turns to the sign, then his hand begins.
local function hands(ped, sign)
    typing = { since = GetGameTimer() }
    TaskTurnPedToFaceCoord(ped, sign.x, sign.y, sign.z, 900)
    RequestAnimDict(HAND[1])
end
local function hand(ped)
    if not typing.on and GetGameTimer() - typing.since > 900 and HasAnimDictLoaded(HAND[1]) then
        typing.on = true
        TaskPlayAnim(ped, HAND[1], HAND[2], 4.0, -4.0, -1, 1, 0.0, false, false, false)
    end
end

-- Returns the prices that he wants, or nothing. limits: { [fuel] = { least, most, normal } }, as the server says.
local function adjust(sign, station, limits)
    local lines, his, at = {}, {}, 1                   -- his: only the lines that he has touched. The others may move by themselves meanwhile
    for _, it in ipairs(station.lines) do
        if limits[it.line.fuel] then lines[#lines + 1] = it.line.fuel end
    end
    if #lines == 0 then return nil end
    local ped, held, look = PlayerPedId(), nil, 0
    local bar = Place.bar({ { 'done', ENTER }, { 'price', RIGHT, LEFT }, { 'line', DOWN, UP }, { 'normal', G }, { 'stop', BACKSPACE } })
    local function pick(n)
        at = (n - 1) % #lines + 1
        station.try = { prices = his, fuel = lines[at], since = GetGameTimer() }
        Board.wake()
    end
    local function change(by)
        local fuel, limit = lines[at], limits[lines[at]]
        local price = his[fuel] or station.prices[fuel] or limit[3]
        local step = Prices.step(price)
        his[fuel] = Prices.round(math.max(limit[1], math.min(limit[2], (math.floor(price / step + .5) + by) * step)))
        station.try.since = GetGameTimer()             -- while it moves it does not blink
        Board.wake()
    end
    pick(1)
    hands(ped, sign)
    local result
    while result == nil do
        Wait(0)
        Place.quiet()
        for _, control in ipairs(STILL) do DisableControlAction(0, control, true) end
        HideHudAndRadarThisFrame()
        hand(ped)
        local now = GetGameTimer()
        local function hit(control) return IsDisabledControlJustPressed(0, control) end
        if #lines > 1 and hit(UP) then pick(at - 1) elseif #lines > 1 and hit(DOWN) then pick(at + 1) end
        if hit(WHEEL_UP) then change(1) elseif hit(WHEEL_DOWN) then change(-1) end
        local way = IsDisabledControlPressed(0, RIGHT) and 1 or IsDisabledControlPressed(0, LEFT) and -1 or 0
        if way == 0 then
            held = nil
        elseif not held or held.way ~= way then
            held = { way = way, since = now, last = now + 300 }          -- the first step at once, the others after a short wait
            change(way)
        elseif now - held.last >= 45 then
            held.last = now
            local steps = 1
            for _, it in ipairs(FASTER) do if now - held.since >= it[1] then steps = it[2] end end
            change(way * steps)
        end
        if hit(G) then
            his[lines[at]] = limits[lines[at]][3]
            change(0)
        end
        if bar then DrawScaleformMovieFullscreen(bar, 255, 255, 255, 255, 0) end

        if now >= look then
            look = now + 250
            local me, why = GetEntityCoords(ped), Place.unable(ped)
            if Board.signs[sign.id] ~= sign then why = 'gone' elseif (me.x - sign.x) ^ 2 + (me.y - sign.y) ^ 2 > 144.0 then why = 'too_far' end
            if why then
                Board.say(why)
                result = false
            end
        end
        if hit(ENTER) then result = next(his) and his or false elseif hit(ESC) or hit(BACKSPACE) then result = false end
    end
    if bar then SetScaleformMovieAsNoLongerNeeded(bar) end
    Place.calm()
    return result or nil
end

RegisterNetEvent('gi0rgi0_pricesign:open', function(id, limits)
    if IsPauseMenuActive() then return end
    Board.during(function()
        local sign = Board.signs[id]
        local station, why = sign and Board.stations[sign.station], Place.unable(PlayerPedId())
        if why or not station then return Board.say(why or 'gone') end
        glide(sign)
        local ok, prices = pcall(adjust, sign, station, limits)
        local more
        if ok and prices then why, more = Board.ask('price', id, prices) end
        -- What he has typed stays on the sign until the server says the same, so the digits do not jump back for a moment.
        station.try, station.since, station.old = nil, nil, nil
        Board.wake()
        back(true)
        if not ok then error(prices, 0) end
        if why then Board.say(why, more) end
    end)
end)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then back(false) end
end)
