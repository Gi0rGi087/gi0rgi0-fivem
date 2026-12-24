-- Putting stickers on. The player walks around the car and looks at it, a see-through sticker lies on the metal where he looks, and one click puts it on.
-- The see-through one is no sticker of the game, that one would leave a trail. It is a net of small pictures that is drawn in every frame, and rays bend it over the body.

Place = {}

local ARM, AWAY = 3.5, 9.0                             -- metres: from his body to the place where he looks; from there on he has left the car
local START = .45                                      -- metres: how large the first one is
local CELL, MOST = .15, 100                            -- metres: how wide a piece of the net is; so many pieces at most, then they are wider
local PULL = .1                                        -- metres: so far the net is pulled towards his eye. On his screen that changes nothing, but no bulge of the body hides it
local TOP = .8                                         -- from here on a surface counts as flat: bonnet, roof
local ENOUGH = .35                                     -- so much of it has to lie on metal
local THIN, SLIM = 75, .4                              -- his own body, while it hides the place where he looks: how solid it is then (of 255), and half its width in metres
local TURN, GROW = 75.0, 1.07                          -- degrees in a second, and how much larger with one step of the wheel
local PUT, DONE, BACK, ESC = 24, 25, 194, 200          -- left mouse button, right one, Backspace
local BIGGER, SMALLER, LEFT, RIGHT = 15, 14, 44, 38    -- the wheel, Q and E
local NEXT, BEFORE, SET_NEXT, SET_BEFORE = 190, 189, 187, 188                -- the arrows
local OTHER, MIRROR, TAKE = 22, 23, 47                 -- Space, F, G
-- What these keys and the mouse do otherwise: shoot, aim, hit, change the weapon, take cover, jump, get into the car, phone, pause menu
local QUIET = { PUT, DONE, BACK, ESC, BIGGER, SMALLER, LEFT, RIGHT, NEXT, BEFORE, SET_NEXT, SET_BEFORE, OTHER, MIRROR, TAKE, 16, 17, 27, 37, 46, 51, 58, 68, 69, 70, 91, 92, 99, 100, 140, 141, 142, 143, 199, 241, 242, 257, 261, 262, 263, 264 }

local LIMITS = Settings.limits
local dot, cross, unit = Metal.dot, Metal.cross, Metal.unit
local hand = { set = 1, at = {}, size = START, turn = 0.0, flip = false, other = 0 }     -- what he holds. It stays as it is for the next time. other = 1: the same on the other side, 2: mirrored
local running = false                                  -- the car on which he works: { net, most }

-- Down or handcuffed: on QBCore and Qbox that is an animation, and for the game he is alive and free. They tell his game about every change, QBCore
-- since 2026 with an event of another name. ESX and ars_ambulancejob write it into his state.
local his = {}
local function hear(about) his = type(about) == 'table' and about or {} end
RegisterNetEvent('QBCore:Player:SetPlayerData', function(data) hear(type(data) == 'table' and data.metadata) end)
RegisterNetEvent('QBCore:Client:OnPlayerUpdated', function(what, value)
    if what == 'metadata' then hear(value) elseif what == 'all' then hear(type(value) == 'table' and value.metadata) end
end)

local function unable(ped)
    if IsPedInAnyVehicle(ped, false) then return 'in_car' end
    local state = LocalPlayer.state
    if IsPedDeadOrDying(ped, true) or IsPedCuffed(ped) or his.isdead or his.inlaststand or his.ishandcuffed or state.isDead or state.dead then return 'not_now' end
end

local function quiet()
    for _, control in ipairs(QUIET) do DisableControlAction(0, control, true) end
end

-- Esc has ended it: it must not open the pause menu as well. That one opens when the key is let go, however long that takes.
local function calm()
    CreateThread(function()
        local ends = GetGameTimer() + 500
        while GetGameTimer() < ends do
            DisableControlAction(0, ESC, true)
            DisableControlAction(0, 199, true)
            if IsDisabledControlPressed(0, ESC) then ends = math.max(ends, GetGameTimer() + 250) end
            Wait(0)
        end
    end)
end

-- The pictures, folder by folder -------------------------------------------------------------------------------------------------------

local sets = {}
local function sort()
    sets = {}
    local known = {}
    for _, picture in ipairs(Stickers.list) do
        local set = picture[1]:match('^(.-)/') or ''
        if not known[set] then
            known[set] = { name = set, list = {} }
            sets[#sets + 1] = known[set]
        end
        known[set].list[#known[set].list + 1] = picture[1]
    end
end

-- Our own folders have a name in every language, those of the owner show theirs. A name cannot have a space (pictures.lua), so an underscore shows as one.
local OURS = { numbers = true, stripes = true, flames = true, shapes = true, words = true }
local function title(set)
    if set == '' then return Stickers.text('own') end
    local word = set:lower()
    return OURS[word] and Stickers.text(word) or (set:gsub('_', ' '))
end

local function held()
    local set = sets[hand.set] or sets[1]
    return set.list[hand.at[set.name] or 1] or set.list[1]
end

local function hold(name)
    for s, set in ipairs(sets) do
        for n, one in ipairs(set.list) do if one == name then hand.set, hand.at[set.name] = s, n return end end
    end
end

-- Width and height of this picture. The area stays the same from picture to picture, so a long stripe is as much sticker as a number.
local function measure(name)
    local picture = Stickers.pictures[name]
    local share = math.sqrt(picture.wide / picture.high)
    local longer = math.max(share, 1 / share)
    hand.size = math.max(LIMITS.smallest / longer, math.min(LIMITS.largest / longer, hand.size))
    return hand.size * share, hand.size / share
end

-- Where he looks ---------------------------------------------------------------------------------------------------------------------

-- His eye, the direction, and where the look ends: a little beyond what he can reach, however far his camera stands behind him.
local function view()
    local eye, turn = GetGameplayCamCoord(), GetGameplayCamRot(2)
    local up, round = math.rad(turn.x), math.rad(turn.z)
    local looks = vector3(-math.sin(round) * math.cos(up), math.cos(round) * math.cos(up), math.sin(up))
    return eye, looks, eye + looks * (#(eye - GetEntityCoords(PlayerPedId())) + 6.0)
end

-- Where the picture's right-hand side points to on this surface, before he turns it. On the side of a car its upper edge is up. On the bonnet or roof it points away
-- from him, along the car or across it, so that he can always read it.
local across = false
local function level(n, looks)
    local top = vector3(0.0, 0.0, 1.0)
    if n.z > TOP then
        across = math.abs(looks.x) > math.abs(looks.y) * (across and .8 or 1.25)
        top = across and vector3(looks.x > 0 and 1.0 or -1.0, 0.0, 0.0) or vector3(0.0, looks.y > 0 and 1.0 or -1.0, 0.0)
    end
    return unit(cross(-n, top))
end

-- Turned by so many degrees, clockwise for whoever looks at it
local function turned(n, right, degrees)
    local a = math.rad(degrees)
    return right * math.cos(a) - cross(n, right) * math.sin(a)
end

local function reach(sheet) return .15 + math.min(.35, .15 * math.max(sheet.wide, sheet.high)) end

-- The wheels, as seen from the car: no sticker holds on them. A wheel stands on the ground, so it is as large as its middle is high. On a lift or a stage that is too much,
-- there the number counts that the game has for its tyres.
local WHEELS = { 'wheel_lf', 'wheel_rf', 'wheel_lm1', 'wheel_rm1', 'wheel_lm2', 'wheel_rm2', 'wheel_lm3', 'wheel_rm3', 'wheel_lr', 'wheel_rr' }
local function wheelsOf(car)
    local out, stand, tyre = {}, Metal.stand(car), GetVehicleNumberOfWheels(car) > 0 and GetVehicleWheelTireColliderSize(car, 0) or 0.0
    for _, name in ipairs(WHEELS) do
        local bone = GetEntityBoneIndexByName(car, name)
        if bone ~= -1 then
            local middle = GetWorldPositionOfEntityBone(car, bone)
            local found, ground = GetGroundZFor_3dCoord(middle.x, middle.y, middle.z, false)
            local high = found and middle.z - ground or 0.0
            local large = high > .1 and tyre > .1 and math.min(high, tyre) or math.max(high, tyre)
            if large > .1 and large < 2.0 then out[#out + 1] = { at = Metal.into(stand, middle - stand.at), large = large } end
        end
    end
    return out
end
local function onWheel(wheels, at)
    for _, its in ipairs(wheels) do
        if at.x * its.at.x > 0 and (at.y - its.at.y) ^ 2 + (at.z - its.at.z) ^ 2 < its.large ^ 2 then return true end
    end
    return false
end

-- The net: points on the body under the sticker, the triangles between them, and how many of a hundred lie on metal.
local function net(stand, sheet, wheels)
    local cell = math.max(CELL, math.sqrt(sheet.wide * sheet.high / MOST))
    local columns, rows = math.max(2, math.ceil(sheet.wide / cell)), math.max(2, math.ceil(sheet.high / cell))
    local points, found, far = { columns = columns, rows = rows, pieces = {} }, 0, sheet.n * reach(sheet)
    for i = 0, columns do
        points[i] = {}
        for j = 0, rows do
            local at = sheet.at + sheet.right * ((i / columns - .5) * sheet.wide) + sheet.up * ((.5 - j / rows) * sheet.high)
            local on, _, glass = Metal.touch(stand, Metal.point(stand, at + far), Metal.point(stand, at - far))
            points[i][j] = { at = on or at, u = i / columns, v = j / rows, on = on ~= nil and not glass and not onWheel(wheels, on) }
            if points[i][j].on then found = found + 1 end
        end
    end
    -- Two triangles for four points, one where only three of them have metal. Against the clock: the game does not draw their other side.
    for i = 1, columns do
        for j = 1, rows do
            local on = {}
            for _, point in ipairs({ points[i - 1][j - 1], points[i - 1][j], points[i][j], points[i][j - 1] }) do if point.on then on[#on + 1] = point end end
            for n = 3, #on do points.pieces[#points.pieces + 1] = { on[1], on[n - 1], on[n] } end
        end
    end
    return points, found / ((columns + 1) * (rows + 1))
end

-- The sticker where he looks right now, or nothing, and what is wrong with the place.
local function aim(stand, ped, name)
    local eye, looks, far = view()
    local at, n, glass = Metal.touch(stand, eye, far)
    if not at then return nil, 'aim' end
    if n.z < -.5 then return nil, 'edge' end
    local wide, high = measure(name)
    local seen = Metal.into(stand, looks)
    local right = level(n, seen)
    -- Four more looks around the middle: a large sticker lies on the body as a whole and does not lean with one small edge.
    local up, sum = cross(n, right), n
    for _, corner in ipairs({ { -.35, -.35 }, { .35, -.35 }, { -.35, .35 }, { .35, .35 } }) do
        local near = at + right * (corner[1] * wide) + up * (corner[2] * high)
        local _, other = Metal.touch(stand, Metal.point(stand, near + n * .25), Metal.point(stand, near - n * .35))
        if other and dot(other, n) > .6 then sum = sum + other end
    end
    n = unit(sum)
    right = turned(n, level(n, seen), hand.turn)
    local sheet = { at = at, n = n, right = right, up = cross(n, right), wide = wide, high = high }
    local wrong = #(GetEntityCoords(ped) - Metal.point(stand, at)) > ARM and 'far' or glass and 'glass' or nil
    return sheet, wrong
end

-- The same place on the other side of the car, or nothing: there is no metal, or both would lie on each other.
local function opposite(stand, sheet)
    local function turn(v) return vector3(-v.x, v.y, v.z) end
    if math.abs(sheet.n.x) < .5 and math.abs(sheet.at.x) < .4 * math.max(sheet.wide, sheet.high) then return end
    local n, right = turn(sheet.n), -turn(sheet.right)
    local at = Metal.touch(stand, Metal.point(stand, turn(sheet.at) + n * .4), Metal.point(stand, turn(sheet.at) - n * .4))
    return at and { at = at, n = n, right = right, up = cross(n, right), wide = sheet.wide, high = sheet.high }
end

-- The sticker of this car at which he looks: of several that lie on each other the smallest.
local function under(car, sheet)
    local best, least
    for _, sticker in ipairs(sheet and car and car.list or {}) do
        local other = Metal.sheet(sticker, Stickers.pictures[sticker.picture])
        local off = sheet.at - other.at
        local size = other.wide * other.high
        if math.abs(dot(off, other.n)) < reach(other) and math.abs(dot(off, other.right)) < other.wide / 2 and math.abs(dot(off, other.up)) < other.high / 2 and (not least or size < least) then
            best, least = { sticker = sticker, sheet = other }, size
        end
    end
    return best
end

-- Drawing ----------------------------------------------------------------------------------------------------------------------------

local function draw(stand, points, wrong)
    local where, called = Stickers.glance(held())
    local eye, red, green, blue, alpha = GetFinalRenderedCamCoord(), 255, 255, 255, 205
    if wrong then green, blue, alpha = 80, 70, 150 end
    local columns, rows = points.columns, points.rows
    for i = 0, columns do
        for j = 0, rows do
            local at = Metal.point(stand, points[i][j].at)
            points[i][j].seen = at + unit(eye - at) * PULL
        end
    end
    local function across(point) return (hand.flip and 1 - point.u or point.u) + 0.0 end
    for _, piece in ipairs(where and points.pieces or {}) do
        local a, b, c = piece[1], piece[2], piece[3]
        DrawTexturedPoly(a.seen.x, a.seen.y, a.seen.z, b.seen.x, b.seen.y, b.seen.z, c.seen.x, c.seen.y, c.seen.z, red, green, blue, alpha, where, called,
            across(a), a.v + 0.0, 1.0, across(b), b.v + 0.0, 1.0, across(c), c.v + 0.0, 1.0)
    end
    -- Its edge, so that he sees it on every colour of paint
    local function line(one, other)
        local a, b = one.seen, other.seen
        DrawLine(a.x, a.y, a.z, b.x, b.y, b.z, 255, wrong and 90 or 255, wrong and 80 or 255, 170)
    end
    for i = 1, columns do
        line(points[i - 1][0], points[i][0])
        line(points[i - 1][rows], points[i][rows])
    end
    for j = 1, rows do
        line(points[0][j - 1], points[0][j])
        line(points[columns][j - 1], points[columns][j])
    end
end

-- An amber frame around the sticker that G would take off
local function frame(stand, sheet)
    local eye, corners = GetFinalRenderedCamCoord(), {}
    for n, corner in ipairs({ { -.5, .5 }, { .5, .5 }, { .5, -.5 }, { -.5, -.5 } }) do
        local at = Metal.point(stand, sheet.at + sheet.n * .02 + sheet.right * (corner[1] * sheet.wide) + sheet.up * (corner[2] * sheet.high))
        corners[n] = at + unit(eye - at) * PULL
    end
    for n = 1, 4 do
        local a, b = corners[n], corners[n % 4 + 1]
        DrawLine(a.x, a.y, a.z, b.x, b.y, b.z, 255, 170, 40, 255)
    end
end

-- His own body stands between the camera and the car in the usual view, and just the place where he looks is behind it. Then it is see-through, only in his own game.
local solid = 255
local function hides(ped, eye, stand, sheet)
    if not sheet or GetFollowPedCamViewMode() == 4 then return false end     -- with his own eyes he sees past himself
    local him, way = GetEntityCoords(ped), Metal.point(stand, sheet.at) - eye
    local long = way.x * way.x + way.y * way.y
    local t = long > .01 and ((him.x - eye.x) * way.x + (him.y - eye.y) * way.y) / long or 0
    if t <= 0 or t >= 1 then return false end          -- he stands behind the camera, or on the other side
    local near, more = eye + way * t, t * math.max(sheet.wide, sheet.high) / 2
    local slim = (solid < 255 and 1.3 or 1.0) * SLIM + more
    return (near.x - him.x) ^ 2 + (near.y - him.y) ^ 2 < slim * slim and math.abs(near.z - him.z) < 1.0 + more
end
local function fade(ped, goal)
    if solid == goal then return end
    local step = 900 * GetFrameTime()
    solid = goal < solid and math.max(goal, solid - step) or math.min(goal, solid + step)
    if solid >= 255 then ResetEntityAlpha(ped) else SetEntityAlpha(ped, math.floor(solid), false) end
end
local function appear()
    if solid == 255 then return end
    solid = 255
    ResetEntityAlpha(PlayerPedId())
end

-- The strip at the bottom ----------------------------------------------------------------------------------------------------------------

-- The letter of a key as this player has it, on every keyboard
local function letter(control, otherwise) return (GetControlInstructionalButton(0, control, true) or ''):match('^t_(.+)$') or otherwise end

local shown                                            -- what the page shows right now
local function open()
    local texts, list = {}, {}
    for key in pairs(Texts.en) do texts[key] = Stickers.text(key) end
    for s, set in ipairs(sets) do
        list[s] = { title = title(set.name), pictures = {} }
        for n, name in ipairs(set.list) do list[s].pictures[n] = { file = 'pictures/' .. name .. '.png', name = name:match('([^/]+)$') } end
    end
    shown = nil
    SendNUIMessage({ action = 'open', texts = texts, sets = list, keys = { left = letter(LEFT, 'Q'), right = letter(RIGHT, 'E'), mirror = letter(MIRROR, 'F'), take = letter(TAKE, 'G') } })
end

local function tell(count, most, why, aimed)
    local set = sets[hand.set]
    local wide, high = measure(held())
    local now = { action = 'show', set = hand.set, picture = hand.at[set.name] or 1, wide = math.floor(wide * 100 + .5), high = math.floor(high * 100 + .5), turn = math.floor(hand.turn + .5) % 360, flip = hand.flip, other = hand.other,
        count = count, most = most, why = why and Stickers.text(why, why == 'full' and most or nil) or '', take = aimed }
    local all = {}
    for _, key in ipairs({ 'set', 'picture', 'wide', 'high', 'turn', 'flip', 'other', 'count', 'most', 'why', 'take' }) do all[#all + 1] = tostring(now[key]) end
    all = table.concat(all, '|')
    if all == shown then return end
    shown = all
    SendNUIMessage(now)
end

-- The whole ------------------------------------------------------------------------------------------------------------------------------

local function whole(v) return math.floor(v + .5) end

local function wire(sheet, flip)
    local function thousand(v) return whole(v.x * 1000), whole(v.y * 1000), whole(v.z * 1000) end
    local out = { picture = held(), flip = flip, wide = whole(sheet.wide * 1000) }
    out.x, out.y, out.z = thousand(sheet.at)
    out.nx, out.ny, out.nz = thousand(sheet.n)
    out.rx, out.ry, out.rz = thousand(sheet.right)
    return out
end

local told, since                                      -- a line that the server has said while he works: it stands in the strip for a moment

local function work(where)
    local ped, body, checked, wrong = PlayerPedId(), Stickers.bodyOf(where.net), 0, nil
    local start, sent, kept, points, metal = GetGameTimer(), 0, nil, nil, 0
    local wheels = body and wheelsOf(body) or {}
    open()
    while true do
        Wait(0)
        quiet()
        Stickers.frame()
        local now = GetGameTimer()
        if now >= checked then                         -- four times a second is enough for what does not depend on where he looks
            checked = now + 250
            body = Stickers.bodyOf(where.net)
            if not body or unable(ped) or #(GetEntityCoords(ped) - GetEntityCoords(body)) > AWAY + 4.0 then return end
            wrong = GetEntitySpeed(body) > 1.0 and 'moving' or not Stickers.shut(body) and 'doors' or nil
        end
        if not DoesEntityExist(body) then return end

        local free = not IsNuiFocused() and not IsPauseMenuActive() and now - start > 200       -- another script has the keyboard
        local function hit(control) return free and IsDisabledControlJustPressed(0, control) end
        local function down(control) return free and IsDisabledControlPressed(0, control) end
        if hit(ESC) then
            calm()
            return
        elseif hit(DONE) or hit(BACK) then
            return
        end

        local set = sets[hand.set]
        local function step(n) hand.at[set.name] = ((hand.at[set.name] or 1) - 1 + n) % #set.list + 1 end
        if hit(NEXT) then step(1) elseif hit(BEFORE) then step(-1) end
        if hit(SET_NEXT) then hand.set = hand.set % #sets + 1 elseif hit(SET_BEFORE) then hand.set = (hand.set - 2) % #sets + 1 end
        if hit(BIGGER) then hand.size = hand.size * GROW elseif hit(SMALLER) then hand.size = hand.size / GROW end
        if down(RIGHT) then hand.turn = hand.turn + TURN * GetFrameTime() elseif down(LEFT) then hand.turn = hand.turn - TURN * GetFrameTime() end
        if free and (IsDisabledControlJustReleased(0, LEFT) or IsDisabledControlJustReleased(0, RIGHT)) then
            local straight = math.floor(hand.turn / 45 + .5) * 45.0                          -- nearly straight is meant to be straight
            if math.abs(hand.turn - straight) < 5 then hand.turn = straight % 360 end
        end
        if hit(MIRROR) then hand.flip = not hand.flip end
        if hit(OTHER) then hand.other = (hand.other + 1) % 3 end

        local name, stand, car = held(), Metal.stand(body), Stickers.cars[where.net]
        local sheet, why = aim(stand, ped, name)
        local count = car and #car.all or 0
        local both = sheet and hand.other > 0 and opposite(stand, sheet) or nil
        if sheet then
            local new = ('%s %.3f %.3f %.3f %.2f %.2f %.2f %.1f %.3f'):format(name, sheet.at.x, sheet.at.y, sheet.at.z, sheet.n.x, sheet.n.y, sheet.n.z, hand.turn, sheet.wide)
            if new ~= kept then                        -- he holds still: the net is still right
                kept = new
                points, metal = net(stand, sheet, wheels)
            end
            why = wrong or why or metal < ENOUGH and 'edge' or count + (both and 2 or 1) > where.most and 'full' or nil
        end
        why = wrong or why
        local aimed = under(car, sheet)
        fade(ped, hides(ped, view(), stand, sheet) and THIN or 255)
        if sheet then draw(stand, points, why) end
        if aimed then frame(stand, aimed.sheet) end
        if told and now - since > 2500 then told = nil end
        tell(count, where.most, told or why, aimed ~= nil)

        if now - sent > 300 then
            if hit(PUT) then
                if sheet and not why then
                    sent = now
                    local list = { wire(sheet, hand.flip) }
                    if both then list[2] = wire(both, hand.flip ~= (hand.other == 2)) end
                    TriggerServerEvent('gi0rgi0_stickers:put', where.net, list)
                end
            elseif hit(TAKE) and aimed then            -- he has it in his hand then, as large and as crooked as it was
                sent = now
                local sticker, its = aimed.sticker, aimed.sheet
                TriggerServerEvent('gi0rgi0_stickers:take', where.net, sticker.id)
                hold(sticker.picture)
                local _, looks = view()
                local right = level(its.n, Metal.into(stand, looks))
                hand.flip, hand.size, hand.turn = sticker.flip, math.sqrt(its.wide * its.high), math.deg(math.atan(-dot(its.right, cross(its.n, right)), dot(its.right, right))) % 360
            end
        end
    end
end

-- Whatever goes wrong on the way, afterwards the player is free again.
RegisterNetEvent('gi0rgi0_stickers:open', function(number, most)
    if running then return end
    if not Stickers.bodyOf(number) or #sets == 0 then return Stickers.say('no_car') end
    running, told = { net = number, most = most }, nil
    local ok, problem = pcall(work, running)
    running = false
    appear()
    SendNUIMessage({ action = 'close' })
    TriggerServerEvent('gi0rgi0_stickers:close')
    if not ok then print('^1' .. tostring(problem) .. '^7') end
end)

AddEventHandler('onResourceStop', function(name) if name == GetCurrentResourceName() then appear() end end)

-- What the server says: in the strip while he works, otherwise above the map.
function Place.line(why, count)
    if running then told, since = why, GetGameTimer() else Stickers.say(why, count) end
end

-- His sticker is on, or off.
function Place.done(what)
    if what == 'put' then PlaySoundFrontend(-1, 'Place_Prop_Success', 'DLC_Dmod_Prop_Editor_Sounds', false)
    elseif what == 'take' or what == 'clear' then PlaySoundFrontend(-1, 'Delete_Placed_Prop', 'DLC_Dmod_Prop_Editor_Sounds', false) end
end

-- The command and the key ----------------------------------------------------------------------------------------------------------------

-- The car at which he looks, or else the nearest one within arm's reach. Cars that only his own game knows (a showroom) are none.
local function find()
    local me, eye, _, far = GetEntityCoords(PlayerPedId()), view()
    local car = Metal.first(eye, far)
    if car and NetworkGetEntityIsNetworked(car) and #(me - GetEntityCoords(car)) < AWAY then return car end
    local best, least = nil, 2.5
    for _, other in ipairs(GetGamePool('CVehicle')) do
        if NetworkGetEntityIsNetworked(other) and #(me - GetEntityCoords(other)) < AWAY then
            local low, high = GetModelDimensions(GetEntityModel(other))
            local at = Metal.into(Metal.stand(other), me - GetEntityCoords(other))
            local x, y = math.max(low.x - at.x, 0.0, at.x - high.x), math.max(low.y - at.y, 0.0, at.y - high.y)
            local away = math.sqrt(x * x + y * y)
            if away < least then best, least = other, away end
        end
    end
    return best
end

local function ask(event)
    if running then return end
    local why = unable(PlayerPedId())
    if why then return Stickers.say(why) end
    local car = find()
    if not car then return Stickers.say('no_car') end
    TriggerServerEvent('gi0rgi0_stickers:' .. event, NetworkGetNetworkIdFromEntity(car))
end

RegisterNetEvent('gi0rgi0_stickers:look', function() ask('open') end)        -- he has used the item

if Settings.command ~= '' then
    RegisterCommand(Settings.command, function(_, args) ask((args[1] or ''):lower() == 'clear' and 'clear' or 'open') end, false)
end

-- As soon as the server has said which language it speaks, and which pictures there are.
local named = false
function Place.words()
    sort()
    if named then return end
    named = true
    if Settings.command ~= '' then TriggerEvent('chat:addSuggestion', '/' .. Settings.command, Stickers.text('help'), { { name = 'clear', help = Stickers.text('help_clear') } }) end
    if Settings.key ~= '' then
        RegisterCommand('gi0rgi0_stickers', function() ask('open') end, false)
        RegisterKeyMapping('gi0rgi0_stickers', Stickers.text('key'), 'keyboard', Settings.key)
    end
end
