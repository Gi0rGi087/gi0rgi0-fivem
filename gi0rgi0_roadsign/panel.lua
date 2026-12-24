-- The panel, and the way from the text to the sign on the road: write, place, work. While he writes, every letter shows on the see-through sign (or on
-- the sign that he changes, but only for him). Whatever happens on the way, at the end the mouse, the camera and the see-through sign are gone.

local FOV = 40.0
local VIEW = { trailer = { high = 4.5, middle = 1.85 }, tripod = { high = 2.3, middle = 0.9 } }              -- metres that the camera shows, and the height of its middle

local new = { kind = 'trailer', page = 1, pages = {}, colour = 'amber', flash = false, slow = true, keep = false }      -- the next new sign. It stays for the one after it
local draft, subject, info                             -- what he writes, the sign that shows it, what the server said about it
local wish, asking                                     -- 'place' or 'close', as soon as he wants to; the server looks at the text
local camera, share                                    -- the camera before the sign, and how much of the screen the panel takes

-- The camera ----------------------------------------------------------------------------------------------------------------------

-- It glides in front of the sign. That one stands in the middle of what the panel leaves free, and nobody looks at it from an angle.
local function glide()
    local view, turn = VIEW[subject.kind], math.rad(subject.rz)
    local away, z = view.high / 2 / math.tan(math.rad(FOV / 2)), subject.z + view.middle
    local side = view.high / 2 * GetAspectRatio(false) * share
    local function place()
        return subject.x + math.sin(turn) * away - math.cos(turn) * side, subject.y - math.cos(turn) * away - math.sin(turn) * side
    end
    -- A wall, or the van that he has come with, may stand in between. Then the camera stands before it and takes a wider view: the sign looks as large.
    local x, y = place()
    local _, hit, at = GetShapeTestResult(StartExpensiveSynchronousShapeTestLosProbe(subject.x, subject.y, z, x, y, z, 1 + 2 + 16, subject.body or 0, 4))
    if hit == 1 or hit == true then
        away = away * math.max(.35, .92 * math.sqrt(((at.x - subject.x) ^ 2 + (at.y - subject.y) ^ 2) / (away ^ 2 + side ^ 2)))
        x, y = place()
    end
    local old = camera
    camera = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', x, y, z, 0.0, 0.0, subject.rz, math.deg(math.atan(view.high / 2 / away)) * 2, false, 2)
    if old then
        SetCamActiveWithInterp(camera, old, 500, 1, 1)
        SetTimeout(600, function() DestroyCam(old, false) end)
    else
        SetCamActive(camera, true)
        RenderScriptCams(true, true, 600, true, true)
    end
end

local function back(ease)
    if not camera then return end
    local old = camera
    camera, share = nil, nil
    RenderScriptCams(false, ease, 500, true, true)
    if ease then SetTimeout(600, function() DestroyCam(old, false) end) else DestroyCam(old, false) end
end

-- What he writes --------------------------------------------------------------------------------------------------------------------

-- All LEDs of a page as one text, for the small screens of the panel. An arrow that runs is complete there.
local function field(page, colour)
    local coloured = { lines = page.lines, arrow = page.arrow, colour = colour }
    return table.concat(Picture.field(coloured, Picture.steps(coloured) - 1))
end

-- What the page sends, made into what a sign can show. All three pages stay, also the empty ones.
local function read(data)
    draft.page = math.max(1, math.min(Pages.MOST, math.floor(tonumber(data.page) or 1)))
    draft.colour = Pages.COLOURS[data.colour] and data.colour or 'amber'
    draft.flash, draft.slow, draft.keep = data.flash == true, data.slow == true, data.keep == true
    for n = 1, Pages.MOST do draft.pages[n] = Pages.page(type(data.pages) == 'table' and data.pages[n] or nil) end
    if not info.id and VIEW[data.kind] then draft.kind = data.kind end
end

-- The sign shows this. While he writes it is the page he works on, later all of them.
local function display(pages)
    subject.pages, subject.colour, subject.flash = {}, draft.colour, draft.flash
    for n, page in ipairs(pages) do subject.pages[n] = { lines = page.lines, arrow = page.arrow } end
    Board.dress(subject)
    Board.wake()
end

-- With every letter. What the server is looking at does not change any more.
RegisterNUICallback('draft', function(data, answer)
    if not subject or asking or wish then return answer({}) end
    read(data)
    local page = draft.pages[draft.page]
    local out = { lines = page.lines }
    if Picture.fits(page) then                         -- otherwise the sign keeps what it could show last
        out.field = field(page, draft.colour)
        display({ page })
    end
    for n = 1, Pages.MOST do
        local fits, line = Picture.fits(draft.pages[n])
        if not fits and not out.problem then out.problem = { page = n, line = line, why = 'too_long' } end
    end

    if subject.ghost and subject.kind ~= draft.kind then
        Board.clear(subject)
        subject.kind = draft.kind
        Board.wake()
        if camera then glide() end
    end
    if not camera then
        share = math.max(0, math.min(.6, tonumber(data.share) or .3))
        glide()
    end
    answer(out)
end)

-- Ready messages with their pictures, the owner's own first. One picture in a frame, and only the first time.
local ready = {}
RegisterNUICallback('messages', function(_, answer)
    local kind = info and info.work and 'jokes' or 'ready'
    if not ready[kind] then
        local out, texts = {}, Texts[Board.language] or Texts.en
        local own = kind == 'ready' and type(Config.Messages) == 'table' and Config.Messages or {}
        for _, list in ipairs({ own, texts[kind] or Texts.en[kind] or {} }) do
            for _, message in ipairs(list) do
                local page, something = Pages.page(Pages.short(message)[1])
                if something and Picture.fits(page) then
                    page.colour = type(message) == 'table' and Pages.COLOURS[message.colour] and message.colour or nil      -- otherwise his colour stays
                    page.field = field(page, page.colour or 'amber')
                    out[#out + 1] = page
                    Wait(0)
                end
            end
        end
        ready[kind] = out
    end
    answer(ready[kind])
end)

RegisterNUICallback('close', function(_, answer)
    wish = wish or 'close'
    answer({})
end)

-- "Place it", or "Show it" on a sign that stands. The server looks at the text first, so that nobody carries around what is not allowed.
RegisterNUICallback('place', function(data, answer)
    if not subject or asking or wish then return answer({ why = 'quick' }) end
    read(data)
    local pages, wrong = Pages.read(draft.pages)
    if not pages then return answer(wrong) end
    local mine, why = info, nil
    asking = true
    if info.id then
        why = Board.ask('write', info.id, { pages = pages, colour = draft.colour, flash = draft.flash, slow = draft.slow, keep = draft.keep })
    else
        why = Board.ask('check', pages)
    end
    if info ~= mine then return answer({ ok = true }) end                    -- he has closed the panel since then, and perhaps opened it again
    asking = false
    if why then return answer({ why = why }) end
    wish = 'place'
    answer({ ok = true })
end)

-- From one step to the next -----------------------------------------------------------------------------------------------------------

-- Opens the panel and waits until he wants to go on. Returns 'place' or 'close'.
local function write()
    local fields, texts = {}, {}
    for n = 1, Pages.MOST do
        draft.pages[n] = Pages.page(draft.pages[n])
        fields[n] = field(draft.pages[n], draft.colour)
    end
    for _, words in ipairs({ Texts.en, Texts[Board.language] or {} }) do
        for key in pairs(words) do
            if key ~= 'ready' and key ~= 'jokes' then texts[key] = Board.text(key) end
        end
    end
    display({ draft.pages[draft.page] })
    wish = nil
    SetNuiFocus(true, true)
    local message = { action = 'open', mode = info.work and 'tamper' or info.id and 'change' or 'new', staff = info.staff == true, slows = Board.slows,
        lang = Board.language, texts = texts, draft = draft, fields = fields }

    local ped, look, sent, times = PlayerPedId(), 0, -1000, 0
    local typing = info.id and Place.hands('type', subject)                  -- the others see him type
    while not wish do
        SetEntityLocallyInvisible(ped)                 -- he would stand in his own picture
        HideHudAndRadarThisFrame()                     -- and so would the map
        if typing then typing() end
        local now = GetGameTimer()
        if not camera and now - sent >= 1000 and times < 5 then              -- the page answers at once (draft), unless the game is still loading it
            SendNUIMessage(message)
            sent, times = now, times + 1
        end
        if now >= look then
            look = now + 250
            local me, why = GetEntityCoords(ped), Place.unable(ped)
            if info.id and Board.signs[info.id] ~= subject then
                why = 'gone'
            elseif (me.x - subject.x) ^ 2 + (me.y - subject.y) ^ 2 > 144.0 then
                why = 'too_far'
            elseif not camera and now - sent >= 1000 then
                why = 'failed'                         -- a mouse cursor without a panel is the last thing he needs
            end
            if why then
                Board.say(why)
                wish = 'close'
            end
        end
        Wait(0)
    end
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    Place.rest()
    Place.calm()
    back(true)
    return wish
end

-- A new sign: write, carry it around, back to the text if he likes, two seconds of work, and there it stands.
local function put()
    while write() == 'place' do
        local pages = Pages.read(draft.pages)
        display(pages)
        local how = Place.choose(subject)
        if how == 'stop' then return Place.calm() end
        if how == 'put' then
            if not Place.work(2, subject) then return end
            local why, count = Board.ask('put', { kind = subject.kind, x = subject.x, y = subject.y, z = subject.z, rx = subject.rx, ry = subject.ry, rz = subject.rz,
                pages = pages, colour = draft.colour, flash = draft.flash, slow = draft.slow, keep = draft.keep })
            if why then Board.say(why, count) end
            return
        end
        for key, value in pairs(Place.ahead()) do subject[key] = value end
        Board.move(subject)
    end
end

local function finish(ease)
    SetNuiFocus(false, false)
    Place.rest()
    back(ease)
    if subject and subject.ghost then
        Board.clear(subject)
        Board.signs.ghost = nil
    elseif subject and Board.signs[subject.id] == subject then
        Board.restore(subject)                         -- what the server says, not what he has tried
        Board.wake()
    end
    subject, info, wish, asking = nil, nil, nil, false
end

RegisterNetEvent('gi0rgi0_roadsign:open', function(what)
    if IsPauseMenuActive() then return end
    Board.during(function()
        local sign, why = what.id and Board.signs[what.id], Place.unable(PlayerPedId())
        if not why and what.id and not sign then why = 'gone' end
        if not why and not Board.installed(sign and sign.kind or new.kind) then why = 'broken' end
        if why then return Board.say(why) end
        if what.work and not Place.work(what.work, sign, true) then return end         -- tampering costs time first

        info = what
        if sign then
            draft, subject = { kind = sign.kind, page = 1, pages = {}, colour = sign.colour, flash = sign.flash, slow = sign.slow, keep = what.keep == true }, sign
            for n, page in ipairs(sign.told.pages) do draft.pages[n] = page end
        else
            draft, subject = new, Place.ahead()
            subject.id, subject.ghost, subject.kind, subject.pages = 'ghost', true, new.kind, {}
            Board.signs.ghost = subject
        end
        local ok, problem = pcall(sign and write or put)
        finish(true)
        if not ok then error(problem, 0) end
    end)
end)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() and Board.busy then finish(false) end
end)
