-- The panel for staff, and the way of a new shutter: look for the place, choose picture and settings, done. While the panel is open the shutter shows
-- everything that is chosen, but only for him. Whatever happens on the way, at the end the mouse, the camera and the see-through shutter are gone.

local FOV = 40.0
local FIELDS = { 'colour', 'picture', 'text', 'who', 'exit', 'hours', 'name' }

local draft = { who = 'all', exit = true }             -- what is chosen for the next new one. It stays for the one after it, only the name does not
local subject, original, info                          -- the shutter that shows it; the one that is changed, or nothing: it is a new one; jobs and pictures for the page
local fresh                                            -- somebody else has just changed that one: who may use it now, its hours, its name
local wish, asking                                     -- 'save', 'place', 'close' or 'gone', as soon as he wants to; the server looks at it
local camera, share                                    -- the camera before the shutter, and how much of the screen the panel takes

-- The camera ----------------------------------------------------------------------------------------------------------------------------

-- It glides in front of the side with the picture. The shutter stands in the middle of what the panel leaves free, all of it, however wide it is.
local function glide()
    local half, aspect, middle = math.tan(math.rad(FOV / 2)), GetAspectRatio(false), (subject.high + Fit.BOX) / 2
    local away = math.max((middle * 2 + .5) / 2 / half, (subject.wide + .8) / 2 / (half * aspect * (1 - share)))
    local side, view = away * half * aspect * share, away * half                 -- view: half the height of what it shows, metres
    local x, y, z = Moves.place(subject, -side, -away, middle)
    -- A wall or a car may stand in between. Then the camera stands before it and takes a wider view: the shutter looks as large.
    local ax, ay, az = Moves.place(subject, 0.0, -.4, middle)
    local _, hit, at = GetShapeTestResult(StartExpensiveSynchronousShapeTestLosProbe(ax, ay, az, x, y, z, 1 + 2 + 16, 0, 4))
    if hit == 1 or hit == true then
        away = away * math.max(.3, .9 * math.sqrt(((at.x - subject.x) ^ 2 + (at.y - subject.y) ^ 2) / (away ^ 2 + side ^ 2)))
        x, y, z = Moves.place(subject, -side, -away, middle)
    end
    local old = camera
    camera = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', x, y, z, 0.0, 0.0, subject.turn, math.min(120.0, math.deg(math.atan(view / away)) * 2), false, 2)
    SetCamActive(camera, true)
    if old then DestroyCam(old, false) else RenderScriptCams(true, true, 600, true, true) end                -- to the other side it does not glide, there is a wall in between
end

-- Does he stand inside? That is the side without the picture.
local function stands()
    local me = GetEntityCoords(PlayerPedId())
    local _, behind = Moves.seen(subject, me.x, me.y, me.z)
    return behind > 0
end

local function back(ease)
    if not camera then return end
    local old = camera
    camera, share = nil, nil
    RenderScriptCams(false, ease, 500, true, true)
    if ease then SetTimeout(600, function() DestroyCam(old, false) end) else DestroyCam(old, false) end
end

-- What he chooses ------------------------------------------------------------------------------------------------------------------------

local function read(data)
    for _, name in ipairs(FIELDS) do draft[name] = data[name] end
    if data.text == '' then draft.text = nil end
    if data.name == '' then draft.name = nil end
end

-- The shutter shows it. paint.lua lets the page draw it.
local function display()
    subject.colour, subject.picture, subject.text = draft.colour, draft.picture, draft.text
    Roll.wake()
end

RegisterNUICallback('draft', function(data, answer)
    answer({})
    if not subject or asking or wish then return end
    read(data)
    display()
    if not camera then                                 -- the page has just opened, and now it knows how large it is
        share = math.max(0, math.min(.6, tonumber(data.share) or .3))
        glide()
    end
end)

-- "Turn it round": the picture looks to the other side, and what was inside is outside now.
RegisterNUICallback('turn', function(_, answer)
    if subject and camera and not asking and not wish then
        subject.turn, subject.out = (subject.turn + 180) % 360, not subject.out
        Roll.move(subject)
        glide()
    end
    answer({ inside = subject ~= nil and stands() })
end)

-- Asks the server and says what it thinks of it. Whoever has closed the panel in the meantime, and perhaps opened it again, gets no answer that is meant for the last time.
local function ask(answer, done, ...)
    local mine = info
    asking = true
    local why = Roll.ask(...)
    if info ~= mine then return answer({ ok = true }) end
    asking = false
    if why then return answer({ why = why }) end
    wish = done
    answer({ ok = true })
end

RegisterNUICallback('save', function(data, answer)
    if not subject or asking or wish then return answer({ why = 'quick' }) end
    read(data)
    local wanted = { x = subject.x, y = subject.y, z = subject.z, turn = subject.turn, wide = subject.wide, high = subject.high }
    for _, name in ipairs(FIELDS) do wanted[name] = draft[name] end
    if original then ask(answer, 'save', 'change', original.id, wanted) else ask(answer, 'save', 'put', wanted) end
end)

RegisterNUICallback('remove', function(_, answer)
    if not original or asking or wish then return answer({ why = 'quick' }) end
    ask(answer, 'gone', 'remove', original.id)
end)

-- "Another place": back to the see-through shutter, and what he has chosen stays.
RegisterNUICallback('place', function(data, answer)
    answer({})
    if not subject or asking or wish then return end
    read(data)
    wish = 'place'
end)

RegisterNUICallback('close', function(_, answer)
    wish = wish or 'close'
    answer({})
end)

-- From one step to the next ---------------------------------------------------------------------------------------------------------------

local function solid(sh, alpha)
    sh.alpha = alpha
    for _, object in pairs(sh.parts or {}) do SetEntityAlpha(object, alpha, false) end
    if sh.paint then SetEntityAlpha(sh.paint, alpha, false) end
end

local function noGhost()
    if not Roll.all.ghost then return end
    Roll.clear(Roll.all.ghost)
    Roll.all.ghost = nil
end

-- What is chosen for one that hangs. The look of it every player's game knows, the rest the server says (what).
local function chosen(sh, what)
    return { colour = sh.told.colour, picture = sh.told.picture, text = sh.told.text, who = what.who, exit = what.exit, hours = what.hours, name = what.name }
end

RegisterNetEvent('gi0rgi0_shutter:settings', function(what)
    if original and original.id == what.id then fresh = what end
end)

-- Somebody else has changed it while its panel is open. What he has saved counts, so the panel shows that and says why.
local function renew(sh, message)
    noGhost()
    original, subject, draft, fresh = sh, sh, chosen(sh, fresh), nil
    subject.preview = true
    display()
    message.draft, message.wide, message.high, message.inside, message.note = draft, sh.wide, sh.high, stands(), 'changed'
    SendNUIMessage(message)
    if camera then glide() end
end

-- Opens the panel and waits until he wants to go on. Returns what he wants.
local function choose()
    local texts = {}
    for key in pairs(Texts.en) do texts[key] = Roll.text(key) end
    wish, subject.preview = nil, true
    if subject.ghost then solid(subject, 255) end
    display()
    SetNuiFocus(true, true)
    local message = { action = 'open', mode = original and 'change' or 'new', lang = Roll.language, texts = texts, draft = draft, jobs = info.jobs, pictures = info.pictures,
        wide = subject.wide, high = subject.high, inside = stands() }

    local ped, look, sent, times = PlayerPedId(), 0, -1000, 0
    while not wish do
        SetEntityLocallyInvisible(ped)                 -- he would stand in his own picture
        HideHudAndRadarThisFrame()                     -- and so would the map
        local time = GetGameTimer()
        if not camera and time - sent >= 1000 and times < 5 then             -- the page answers at once (draft), unless the game is still loading it
            SendNUIMessage(message)
            sent, times = time, times + 1
        end
        local there = original and Roll.all[original.id]
        if there ~= original and there and fresh and not asking then renew(there, message) end                -- when he saves himself, the new one comes first and then the answer
        if time >= look then
            look = time + 250
            local me, why = GetEntityCoords(ped), Near.unable(ped)
            if original and Roll.all[original.id] ~= original and not asking then
                why = there and 'changed' or 'gone'
            elseif (me.x - subject.x) ^ 2 + (me.y - subject.y) ^ 2 > 400.0 then
                why = 'too_far'
            elseif not camera and time - sent >= 1000 then
                why = 'failed'                         -- a mouse cursor without a panel is the last thing he needs
            end
            if why then
                Roll.say(why)
                wish = 'close'
            end
        end
        Wait(0)
    end
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    Place.calm()
    back(true)
    subject.preview = nil
    Roll.wake()
    return wish
end

local function ghost(like)
    subject = Place.ghost(like)
    Roll.all.ghost = subject
    Roll.wake()
end

-- A new one: place, settings, and once more the place if he likes. Returns true when it hangs.
local function put()
    ghost()
    local old
    while Place.choose(subject, old) == 'next' do
        local how = choose()
        if how ~= 'place' then
            if how == 'save' then draft.name = nil end
            return how == 'save'
        end
        old = subject                                  -- from now on nothing fits itself any more, unless he presses Space
        solid(subject, 170)
    end
end

-- One that hangs already: settings first. For another place a see-through one takes over from it.
local function change()
    while true do
        local how = choose()
        if how ~= 'place' then return end
        local from = subject
        if not from.ghost then
            ghost(from)
            original.hidden = true
        else
            solid(subject, 170)
        end
        if Place.choose(subject, original) == 'stop' then                    -- it stays where it was
            noGhost()
            subject, original.hidden = original, nil
        end
    end
end

local function finish(ease)
    SetNuiFocus(false, false)
    back(ease)
    noGhost()
    if original and Roll.all[original.id] == original then
        original.preview, original.hidden = nil, nil
        Roll.restore(original)                         -- what the server says, not what he has tried
    end
    subject, original, info, wish, asking = nil, nil, nil, nil, false
    Roll.wake()
end

RegisterNetEvent('gi0rgi0_shutter:open', function(what, jobs, pictures)
    if IsPauseMenuActive() then return end
    Roll.during(function()
        local sh, why = what.id and Roll.all[what.id], Near.unable(PlayerPedId())
        if not why and what.id and not sh then         -- his game has not heard of it: the list got lost, or is still on its way
            why = 'failed'
            TriggerServerEvent('gi0rgi0_shutter:hello')
        end
        if not why and not Roll.installed() then why = 'broken' end
        if why then return Roll.say(why) end

        info, original, fresh = { jobs = jobs, pictures = pictures }, sh, nil
        local kept = draft
        if sh then subject, draft = sh, chosen(sh, what) end
        local ok, hangs = pcall(sh and change or put)
        if sh then draft = kept end
        finish(true)
        if not ok then error(hangs, 0) end
        if hangs then Roll.say(Near.key() and 'hangs' or 'hangs_eye') end    -- a new one: what comes next?
    end)
end)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() and Roll.busy then finish(false) end
end)
