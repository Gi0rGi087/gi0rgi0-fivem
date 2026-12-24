-- The panel, the command and the keys. While he writes, his sign already stands on the roof and shows every letter, but only in his own game. "Put it on the
-- roof", and the server looks at it and tells everybody. Whatever happens on the way, at the end the mouse, the camera and the draft are gone.

local COMMAND = Config.Command
local FOV, STILL = 40.0, 1.0                           -- the angle of the camera; metres per second: slower than that is standing
local VIEW = { classic = 1.55, wedge = 1.70, wide = 2.10 }                                                  -- metres from the camera to the sign
local MIDDLE = { classic = .13, wedge = .19, wide = .16 }                                                   -- metres: the middle of the letters above the roof

Show.command = COMMAND

local busy, wish, asking = false, nil, false           -- wish = 'close', as soon as he wants to; asking = the server is looking at it
local draft, info                                      -- the sign that he writes, and what he does it on: { car, net, has, places }
local camera, share                                    -- the camera before the sign, and how much of the screen the panel takes

-- This shape if it has a place on the car, or the first of the others that has one. Or nothing.
local function fitting(car, shape)
    for _, name in ipairs({ shape, table.unpack(Signs.SHAPES) }) do if Roof.place(car, Shapes[name]) then return name end end
end

-- Where this shape stands on his roof, or false. He sits in the same car as long as the panel is open, so once is enough: that takes many rays.
local function placeOf(shape)
    if info.places[shape] == nil then info.places[shape] = Roof.place(info.car, Shapes[shape]) or false end
    return info.places[shape]
end

-- The car at whose wheel he sits, or nothing and why he cannot have a sign there.
local function carOf()
    local ped = PlayerPedId()
    local car = GetVehiclePedIsIn(ped, false)
    if car == 0 or GetPedInVehicleSeat(car, -1) ~= ped then return nil, 'no_seat' end
    if not fitting(car, 'classic') then return nil, 'no_roof' end
    return car
end

-- The camera ----------------------------------------------------------------------------------------------------------------------

-- It hangs over the bonnet and looks straight at the sign, which stands in the middle of what the panel leaves free.
local function glide()
    local place = placeOf(draft.shape)
    if not place then return end
    local away, up = VIEW[draft.shape], place.z + MIDDLE[draft.shape]
    local side = away * math.tan(math.rad(FOV / 2)) * GetAspectRatio(false) * share
    local at, from = GetOffsetFromEntityInWorldCoords(info.car, side, place.y, up), GetOffsetFromEntityInWorldCoords(info.car, side, place.y + away, up + .06)
    local old = camera
    camera = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', from.x, from.y, from.z, 0.0, 0.0, 0.0, FOV, false, 2)
    PointCamAtCoord(camera, at.x, at.y, at.z)
    if old then
        SetCamActiveWithInterp(camera, old, 400, 1, 1)
        SetTimeout(500, function() DestroyCam(old, false) end)
    else
        SetCamActive(camera, true)
        RenderScriptCams(true, true, 500, true, true)
    end
end

local function back(ease)
    if not camera then return end
    local old = camera
    camera, share = nil, nil
    RenderScriptCams(false, ease, 400, true, true)
    if ease then SetTimeout(500, function() DestroyCam(old, false) end) else DestroyCam(old, false) end
end

-- What he writes --------------------------------------------------------------------------------------------------------------------

-- What the page sends. The sign on the roof shows it, unless it is too long: then it keeps what it could show last. Returns what is wrong, and at which line.
local function read(data)
    local look = Signs.look(data, draft)
    local shape = draft.shape
    draft.shape, draft.colour, draft.letters = look.shape, look.colour, look.letters
    if type(data.light) == 'boolean' then draft.light = data.light end
    local sign, why, line = Signs.read({ shape = look.shape, colour = look.colour, letters = look.letters, lines = data.lines })
    if sign or why == 'empty' then draft.lines = sign and sign.lines or {} end
    if not Paint.fits(draft) then draft.lines = {} end                       -- it was the smaller shape that has made it too long
    if why ~= 'too_long' and not placeOf(draft.shape) then why = 'no_roof' end
    draft.stamp = draft.stamp + 1
    Show.wake()
    if camera and draft.shape ~= shape then glide() end
    return why, line
end

-- With every letter.
RegisterNUICallback('draft', function(data, answer)
    if not draft or asking or wish then return answer({}) end
    local why, line = read(data)
    if not camera then
        share = math.max(0, math.min(.6, tonumber(data.share) or .3))
        glide()
    end
    local typed = type(data.lines) == 'table' and data.lines or {}
    answer({ why = why ~= 'empty' and why or nil, line = line, letters = draft.letters, missing = { Signs.missing(typed[1]) ~= '', Signs.missing(typed[2]) ~= '' } })
end)

-- Every ready sign, for the buttons.
RegisterNUICallback('signs', function(_, answer) answer(Signs.ready(Show.language)) end)

RegisterNUICallback('close', function(_, answer)
    wish = wish or 'close'
    answer({})
end)

RegisterNUICallback('put', function(data, answer)
    if not draft or asking or wish then return answer({ why = 'quick' }) end
    local why, line = read(data)
    if why then return answer({ why = why, line = line }) end
    local mine = info
    asking = true
    why, line = Show.ask('put', { shape = draft.shape, lines = draft.lines, colour = draft.colour, letters = draft.letters, light = draft.light })
    if info ~= mine then return answer({ ok = true }) end                    -- the panel has been closed since then
    asking = false
    if why then return answer({ why = why, line = line }) end
    SetResourceKvp('last', json.encode({ shape = draft.shape, lines = draft.lines, colour = draft.colour, letters = draft.letters }))
    wish = 'done'
    answer({ ok = true })
end)

RegisterNUICallback('off', function(_, answer)
    if not draft or asking or wish then return answer({ why = 'quick' }) end
    local mine = info
    asking = true
    local why = Show.ask('remove')
    if info ~= mine then return answer({ ok = true }) end
    asking = false
    if why and why ~= 'none' then return answer({ why = why }) end
    wish = 'off'
    answer({ ok = true })
end)

-- Open and close -------------------------------------------------------------------------------------------------------------------

-- Esc has closed the panel: it must not open the pause menu as well. That one opens when the key is let go, however long that takes.
local function calm()
    local ESC, P = 200, 199                            -- both open it
    CreateThread(function()
        local ends = GetGameTimer() + 500
        while GetGameTimer() < ends do
            DisableControlAction(0, ESC, true)
            DisableControlAction(0, P, true)
            if IsDisabledControlPressed(0, ESC) then ends = math.max(ends, GetGameTimer() + 250) end
            Wait(0)
        end
    end)
end

local function finish(ease)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    if ease then calm() end
    back(ease)
    if info then
        if DoesEntityExist(info.car) then SetVehicleHandbrake(info.car, false) end
        Show.hidden = nil
        if draft then
            if wish == 'done' and ease then            -- the draft stays until the real sign is there
                draft.closing, draft.till = info.net, GetGameTimer() + 2500
                Show.wake()
            else
                Show.remove('draft')
            end
        end
    end
    draft, info, wish, asking = nil, nil, nil, false
end

-- The sign that he starts with: what is on the roof, or what he has written last, or the word that everybody understands.
local function first(sign)
    if not sign then
        local ok, last = pcall(json.decode, GetResourceKvpString('last') or '')
        sign = Signs.read(ok and last or nil) or Signs.ready(Show.language)[1] or Signs.read({ lines = 'TAXI' })
    end
    return { shape = sign.shape, lines = { sign.lines[1], sign.lines[2] }, colour = sign.colour, letters = sign.letters, light = sign.light ~= false }
end

local function write(car, net)
    local sign = Show.all[net]
    info, wish = { car = car, net = net, has = sign ~= nil, places = {} }, nil
    draft = first(sign)
    draft.shape = fitting(car, draft.shape) or draft.shape
    draft.draft, draft.on, draft.stamp = true, car, 0
    if Show.all.draft then Show.remove('draft') end    -- the last one is still waiting for its sign
    Show.all.draft = draft
    Show.hidden = net
    Show.wake()

    local texts = {}
    for key, text in pairs(Texts.en) do if type(text) == 'string' then texts[key] = Show.text(key) end end
    SetNuiFocus(true, true)
    SetVehicleHandbrake(car, true)
    local message = { action = 'open', lang = Show.language, texts = texts, has = info.has, draft = { shape = draft.shape, lines = draft.lines, colour = draft.colour, letters = draft.letters, light = draft.light } }
    local ped, sent, times = PlayerPedId(), -1000, 0
    while not wish do
        HideHudAndRadarThisFrame()                     -- the map would lie over the panel
        local now, why = GetGameTimer(), nil
        if not camera and now - sent >= 1000 then      -- the page answers at once (draft), unless the game is still loading it
            if times < 5 then
                SendNUIMessage(message)
                sent, times = now, times + 1
            else
                why = 'failed'                         -- a mouse cursor without a panel is the last thing he needs
            end
        end
        if GetVehiclePedIsIn(ped, false) ~= car or IsEntityDead(ped) or not DoesEntityExist(car) then why = 'no_seat' end
        if why then
            Show.say(why)
            wish = 'close'
        end
        Wait(0)
    end
end

function Show.open()
    if busy or IsPauseMenuActive() then return end
    busy = true
    local ok, problem = pcall(function()
        local car, why = carOf()
        if not car then return Show.say(why) end
        if not Show.installed() then return Show.say('broken') end
        if GetEntitySpeed(car) > STILL then return Show.say('moving') end
        local no, net = Show.ask('open')
        if no then return Show.say(no) end
        local fine, wrong = pcall(write, car, net)
        finish(true)
        if not fine then error(wrong, 0) end
    end)
    busy = false
    if not ok then print('^1' .. tostring(problem) .. '^7') end
end

-- The command and the keys --------------------------------------------------------------------------------------------------------

-- What he types after the command. Everything but "clear" is about the car in which he sits. FiveM cuts the line into words and leaves out the rest from a
-- word that begins with # or //, so CAB #7 would be CAB. The line itself still has everything.
local function command(_, args, line)
    local words = type(line) == 'string' and line:match('^%s*%S+%s+(.-)%s*$') or table.concat(args, ' ')
    if words == '' then return Show.open() end
    local what = words:lower()
    local metres = (what .. ' '):match('^clear%s+(.-)%s*$')
    if metres == '' or tonumber(metres) then return TriggerServerEvent('gi0rgi0_roofsign:clear', metres ~= '' and metres or nil) end
    if busy then return end
    local car, why = carOf()
    if not car then return Show.say(why) end
    if what == 'off' then TriggerServerEvent('gi0rgi0_roofsign:remove')
    elseif what == 'light' then TriggerServerEvent('gi0rgi0_roofsign:light')
    else TriggerServerEvent('gi0rgi0_roofsign:put', { words = words }) end
end

local function key(name, setting, text, fn)
    RegisterCommand(name, fn, false)
    RegisterKeyMapping(name, Show.text(text), 'keyboard', setting)
    TriggerEvent('chat:removeSuggestion', '/' .. name)
end

-- As soon as the server has said in which language. staff = he belongs to them: only their chat has the line about "clear".
function Show.words(staff)
    key('gi0_roofsign_panel', Config.Key, 'key', Show.open)
    key('gi0_roofsign_light', Config.LightKey, 'key_light', function()
        local ped = PlayerPedId()
        local car = GetVehiclePedIsIn(ped, false)
        -- Without a sign on his car the key does nothing and says nothing: on this server it may be for something else as well.
        if busy or car == 0 or GetPedInVehicleSeat(car, -1) ~= ped or not NetworkGetEntityIsNetworked(car) or not Show.all[NetworkGetNetworkIdFromEntity(car)] then return end
        TriggerServerEvent('gi0rgi0_roofsign:light')
    end)
    if COMMAND == '' then return end
    RegisterCommand(COMMAND, command, false)
    TriggerEvent('chat:addSuggestion', '/' .. COMMAND, Show.text('help'), { { name = 'taxi', help = Show.text('help_words') }, staff and { name = 'clear 50', help = Show.text('help_staff') } or nil })
end

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() and busy then finish(false) end
end)
