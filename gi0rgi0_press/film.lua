-- Through the television camera: the mouse turns it slowly, the wheel zooms, and at the bottom of the picture stands who is speaking. Only he sees it.

Film = {}

local LENS = { ahead = -.42, up = 1.457 }              -- metres: the middle of the lens, from the foot of the tripod
local HEAD = 1.62                                      -- metres: so high over the ground is what it looks at first, the head of whoever speaks
local WIDE, CLOSE, FIRST = 52.0, 6.0, 26.0             -- degrees that the picture is high
local ROUND, UPDOWN = 80.0, 30.0                       -- degrees to each side, from the first look
local SPEED, SOFT = 42.0, 4.0                          -- degrees a second at the widest; how quickly it follows the hand
local STEP, HINT, LOOK = 1.14, 8000, 250               -- one notch of the wheel; milliseconds of the hint, and between two looks at who speaks
local LONG = { name = 40, line = 60 }                  -- letters

local on                                               -- while he looks through: { me =, cam =, yaw =, pitch =, fov =, ... }
local own = {}                                         -- his own words, for as long as he plays: name, line
local writing = false                                  -- the panel is open

-- What stands in the picture: LIVE and the hour of the game, and at the bottom his own words, or name and work of whoever speaks. The page hears of it only
-- when something is different.
local function words()
    local person = on.me.stand.person or {}
    local name, line = person.name, person.work
    if own.name or own.line then name, line = own.name, own.line end
    local clock = ('%02d:%02d'):format(GetClockHours(), GetClockMinutes())
    local what = table.concat({ clock, name or '', line or '' }, '\n')
    if on.shown == what then return end
    on.shown = what
    SendNUIMessage({ action = 'air', on = true, clock = clock, words = (name or line) and { name = name, line = line } or nil, look = Looks.get(on.me.stand.look) })
end

local function towards(from, to)
    local dx, dy, dz = to.x - from.x, to.y - from.y, to.z - from.z
    return math.deg(math.atan(-dx, dy)), math.deg(math.atan(dz, math.sqrt(dx * dx + dy * dy)))
end

function Film.begin(me)
    local x, y = People.point(me.spot, 0.0, LENS.ahead)
    local eye = { x = x, y = y, z = me.spot.z + LENS.up }
    local yaw, pitch = (me.spot.turn + 180.0) % 360, 0.0
    for n, line in ipairs(Plan.lines[me.stand.size]) do
        if line.kind == 'lectern' then
            local spot = me.stand.spots[n]
            local tx, ty = People.point(spot, 0.0, .45)
            yaw, pitch = towards(eye, { x = tx, y = ty, z = spot.z + HEAD })
            break
        end
    end
    local cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', eye.x, eye.y, eye.z, pitch + 0.0, 0.0, yaw + 0.0, FIRST, false, 2)
    on = { me = me, cam = cam, yaw = yaw, pitch = pitch, round = 0.0, up = 0.0, turning = 0.0, rising = 0.0, fov = FIRST, wanted = FIRST, start = GetGameTimer(), look = 0 }
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 0, true, true)
    Press.shutEye()
    local mine = on
    CreateThread(function()
        local bar = Keys.bar({ { 'gi0_press_leave', Keys.E }, { 'gi0_press_words', Keys.G }, { 'gi0_press_zoom', table.unpack(Keys.WHEEL) }, { 'gi0_press_look', Keys.MOUSE } })
        if on == mine then on.bar = bar else Keys.drop(bar) end
    end)
    TriggerEvent('gi0rgi0_press:filming', true)        -- so that a script of the owner can take its own display off the screen
end

local function close()
    if not writing then return end
    writing = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'shut' })
end

function Film.finish()
    if not on then return end
    close()
    local cam, bar = on.cam, on.bar
    on = nil
    SendNUIMessage({ action = 'air', on = false })
    RenderScriptCams(false, false, 0, true, true)
    DestroyCam(cam, false)
    Keys.drop(bar)
    TriggerEvent('gi0rgi0_press:filming', false)
end

local function limit(value, most) return math.max(-most, math.min(most, value)) end

-- One frame. Returns true when he wants to leave.
function Film.frame(now)
    if not on then return false end
    HideHudAndRadarThisFrame()
    ThefeedHideThisFrame()                             -- the lines above the map stand where the name of the speaker is, whoever sends them
    DisableAllControlActions(0)
    EnableControlAction(0, 249, true)                  -- the key for speaking
    EnableControlAction(0, 245, true)                  -- the chat
    if now >= on.look then
        on.look = now + LOOK
        words()
    end
    local time = math.min(.1, GetFrameTime())
    local slow, soft = on.fov / WIDE, math.min(1.0, time * SOFT)
    local aside, up = 0.0, 0.0
    if not writing then
        aside, up = GetDisabledControlNormal(0, 1), GetDisabledControlNormal(0, 2)
        if Keys.hit(Keys.WHEEL_UP) then on.wanted = math.max(CLOSE, on.wanted / STEP) elseif Keys.hit(Keys.WHEEL_DOWN) then on.wanted = math.min(WIDE, on.wanted * STEP) end
        if Keys.let(Keys.E) or Keys.hit(Keys.BACKSPACE) then return true end
        if Keys.hit(Keys.ESC) then Keys.calm() return true end
        if Keys.let(Keys.G) then
            writing = true
            SetNuiFocus(true, true)
            local texts = {}
            for _, key in ipairs({ 'title', 'name', 'line', 'show', 'empty' }) do texts[key] = Press.text('page_' .. key) end
            SendNUIMessage({ action = 'write', texts = texts, name = own.name or '', line = own.line or '', long = LONG })
        end
    end
    on.turning = on.turning + (-aside * SPEED * 8 * slow - on.turning) * soft
    on.rising = on.rising + (-up * SPEED * 6 * slow - on.rising) * soft
    on.round = limit(on.round + on.turning * time, ROUND)
    on.up = limit(on.up + on.rising * time, UPDOWN)
    on.fov = on.fov + (on.wanted - on.fov) * math.min(1.0, time * 5.0)
    SetCamRot(on.cam, on.pitch + on.up, 0.0, on.yaw + on.round, 2)
    SetCamFov(on.cam, on.fov + 0.0)
    if on.bar and not writing and now - on.start < HINT then Keys.draw(on.bar) end
    return false
end

-- Without what a text of the game or of the page could take for something else, and not too long.
local function clean(text, most)
    text = type(text) == 'string' and text:gsub('[%c~<>]', ''):match('^%s*(.-)%s*$') or ''
    local cut = utf8.len(text) and utf8.offset(text, most + 1)
    text = cut and text:sub(1, cut - 1) or text
    return text ~= '' and text or nil
end

RegisterNUICallback('words', function(data, done)
    done({})
    if not writing then return end
    data = type(data) == 'table' and data or {}
    own.name, own.line = clean(data.name, LONG.name), clean(data.line, LONG.line)
    close()
    if on then words() end
end)
RegisterNUICallback('shut', function(_, done)
    done({})
    if writing then close() Keys.calm() end
end)
