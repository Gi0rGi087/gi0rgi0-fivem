-- Where a new shutter goes. A see-through one follows the view of the admin and fits itself into the opening that he looks at (fit.lua). With the arrow
-- keys, Ctrl and the mouse wheel he can do it by hand. The keys stand at the bottom.

Place = {}

local FAR, NOTHING = 12.0, 3.5                         -- metres: so far away it may hang, and so far ahead it stands where there is no wall
local WIDE, HIGH = 3.0, 2.6                            -- metres: its size then
local ROOMS = { 1.0, 1.75, 2.5 }                       -- metres before and behind the wall: does the ground there belong to a room?
local ENTER, BACKSPACE, ESC, LEFT, RIGHT, UP, DOWN, WHEEL_UP, WHEEL_DOWN, CTRL, SHIFT, SPACE, G = 191, 194, 200, 189, 190, 188, 187, 15, 14, 36, 21, 22, 47
-- What these keys and the mouse do otherwise: change the weapon, shoot, hit, take cover, phone, pause menu, crouch, jump
local QUIET = { ENTER, BACKSPACE, ESC, 199, LEFT, RIGHT, UP, DOWN, WHEEL_UP, WHEEL_DOWN, CTRL, SPACE, G, 16, 17, 261, 262, 37, 24, 25, 257, 140, 141, 142, 263, 264, 44, 27, 172, 173, 174, 175 }

local inside = false                                   -- G: between the sides of the opening instead of before the wall. It stays for the next one

function Place.words()
    for _, name in ipairs({ 'next', 'moves', 'sizes', 'turns', 'fits', 'depth', 'cancel' }) do AddTextEntry('gi0_shutter_' .. name, Roll.text(name)) end
    for _, name in ipairs({ 'too_far', 'taken', 'in_vehicle' }) do AddTextEntry('gi0_shutter_' .. name, '~r~' .. Roll.text(name)) end
end

local function quiet()
    for _, control in ipairs(QUIET) do DisableControlAction(0, control, true) end
end

-- Esc has closed something of ours: it must not open the pause menu as well. That one opens when the key is let go, however long that takes.
function Place.calm()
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

-- Something of the map between two points, and where its surface looks to. People, cars and doors do not count.
local function ray(ax, ay, az, bx, by, bz)
    local _, hit, at, normal = GetShapeTestResult(StartExpensiveSynchronousShapeTestLosProbe(ax, ay, az, bx, by, bz, 1, PlayerPedId(), 4))
    if hit == 1 or hit == true then return at.x, at.y, at.z, normal.x, normal.y, normal.z end
end

-- How much of the ground on this side of the opening belongs to a room of a building, 0 to 3? side: 1 = where he stands, -1 = beyond it. The game knows that as long
-- as he is near. (GetInteriorAtCoords is of no use: it counts the street as part of the shop, up to 8 metres before it.)
local function indoors(opening, side)
    local many = 0
    for _, far in ipairs(ROOMS) do
        if GetInteriorFromCollision(opening.x + opening.nx * far * side, opening.y + opening.ny * far * side, opening.z + 1.0) ~= 0 then many = many + 1 end
    end
    return many
end

-- The place that he looks at: fitted into the opening, or in front of him where there is no wall. The picture looks at him, unless he stands in the shop and
-- looks out: the picture belongs to the street, and what is behind it counts as inside. The panel says so, and can turn it round. out = it looks away from him.
local function find(ped)
    local me, eye, turn = GetEntityCoords(ped), GetGameplayCamCoord(), GetGameplayCamRot(2).z
    local opening = Fit.opening(ray, { x = me.x, y = me.y, z = me.z - 1.0 }, eye, turn)
    if opening then
        local to = Fit.mount(opening, inside)
        -- "More" and not "a room here and none there": in a thick wall, or with a step before the door, the shop does not begin where the wall does
        if indoors(opening, 1) > indoors(opening, -1) then to.turn, to.out = (to.turn + 180) % 360, true end
        return to
    end
    local r = math.rad(turn)
    return { x = me.x - math.sin(r) * NOTHING, y = me.y + math.cos(r) * NOTHING, z = me.z - 1.0, turn = turn % 360, wide = WIDE, high = HIGH }
end

-- One line in the middle, above the keys: the size, or why it cannot hang there. The game has a place of its own for such a line, but the keys at the bottom
-- cover it. It stands on a dark box as they do, or nobody could read it on a bright pavement. Drawn anew in every frame.
local function line(key)
    local function letters()
        SetTextFont(0)
        SetTextScale(0.0, .5)
        SetTextColour(255, 255, 255, 255)
        SetTextCentre(true)
    end
    BeginTextCommandGetWidth('gi0_shutter_' .. key)
    letters()
    DrawRect(.5, .818, EndTextCommandGetWidth(true) + .02, .048, 0, 0, 0, 215)         -- in parts of the screen
    letters()
    BeginTextCommandDisplayText('gi0_shutter_' .. key)
    EndTextCommandDisplayText(.5, .80)
end

-- The see-through shutter goes there. While it fits itself a change of some millimetres does not count: it would tremble.
local function follow(ghost, to, fits)
    local same = fits and ghost.x ~= nil
    for _, name in ipairs({ 'x', 'y', 'z', 'turn', 'wide', 'high' }) do same = same and math.abs(ghost[name] - to[name]) < .004 end
    if same then return end
    for _, name in ipairs({ 'x', 'y', 'z', 'turn', 'wide', 'high' }) do ghost[name] = to[name] end
    if fits or not ghost.half then ghost.out = to.out end
    ghost.half = ghost.high * .55                      -- so far it is down: one sees the opening and the curtain
    Roll.move(ghost)
end

-- A new see-through one, where he looks. client.lua builds it.
function Place.ghost(like)
    local ghost = { id = 'ghost', ghost = true, shut = false }
    follow(ghost, like or find(PlayerPedId()))
    return ghost
end

-- Why it cannot hang there, or nothing. old = the one whose place is changed.
local function problem(ped, ghost, old)
    if IsPedInAnyVehicle(ped, false) then return 'in_vehicle' end
    local me = GetEntityCoords(ped)
    if (me.x - ghost.x) ^ 2 + (me.y - ghost.y) ^ 2 + (me.z - 1.0 - ghost.z) ^ 2 > FAR ^ 2 then return 'too_far' end
    for _, other in pairs(Roll.all) do
        if other ~= ghost and other ~= old and Moves.overlap(ghost, other) then return 'taken' end
    end
end

-- The opening as a frame of light: so he sees what is measured, also from the side.
local function frame(ghost, red, green, blue)
    local w, h = ghost.wide / 2, ghost.high
    local corners = { { -w, .02 }, { -w, h }, { w, h }, { w, .02 } }
    for n, a in ipairs(corners) do
        local b = corners[n % 4 + 1]
        local ax, ay, az = Moves.place(ghost, a[1], -.06, a[2])
        local bx, by, bz = Moves.place(ghost, b[1], -.06, b[2])
        DrawLine(ax, ay, az, bx, by, bz, red, green, blue, 255)
    end
end

-- The keys at the bottom, in the game's own style. From right to left. nil = the game does not get them, then it goes without.
local function hints()
    local bar, ends = RequestScaleformMovie('instructional_buttons'), GetGameTimer() + 2000
    while not HasScaleformMovieLoaded(bar) do
        if GetGameTimer() > ends then return nil end
        quiet()
        Wait(0)
    end
    BeginScaleformMovieMethod(bar, 'CLEAR_ALL')
    EndScaleformMovieMethod()
    for slot, hint in ipairs({ { 'next', ENTER }, { 'moves', RIGHT, LEFT }, { 'sizes', RIGHT, CTRL }, { 'turns', 242, 241 }, { 'fits', SPACE }, { 'depth', G }, { 'cancel', BACKSPACE } }) do
        BeginScaleformMovieMethod(bar, 'SET_DATA_SLOT')
        ScaleformMovieMethodAddParamInt(slot - 1)
        for n = 2, #hint do ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(2, hint[n], true)) end
        BeginTextCommandScaleformString('gi0_shutter_' .. hint[1])
        EndTextCommandScaleformString()
        EndScaleformMovieMethod()
    end
    BeginScaleformMovieMethod(bar, 'DRAW_INSTRUCTIONAL_BUTTONS')
    EndScaleformMovieMethod()
    return bar
end

local function between(value, limits) return math.max(limits[1], math.min(limits[2], value)) end

-- He looks for the place until he goes on ('next') or stops ('stop'). old = the shutter whose place he changes: then it begins where that one hangs, and
-- nothing fits itself until he presses Space.
function Place.choose(ghost, old)
    local ped, bar = PlayerPedId(), hints()
    local start, measured, told, how = GetGameTimer(), 0, nil, nil
    local byHand, since = old ~= nil, {}               -- since: when an arrow key went down
    while not how do
        Wait(0)
        quiet()
        local time = GetGameTimer()
        local function hit(control) return IsDisabledControlJustPressed(0, control) end
        local function down(control) return IsDisabledControlPressed(0, control) end
        -- One press is a centimetre. Whoever keeps the key down goes slowly at first and then faster. Returns metres.
        local function far(control)
            if hit(control) then
                since[control] = time
                return .01
            end
            if not down(control) or not since[control] or time - since[control] < 300 then return 0.0 end
            return math.min(1.2, .15 + (time - since[control] - 300) / 1000) * GetFrameTime()
        end

        if hit(SPACE) then byHand, measured = false, 0 end
        if hit(G) then
            inside = not inside
            if byHand then                             -- as deep as it would hang then
                local deep = (Fit.BEFORE + Fit.BEHIND) * (inside and 1 or -1) * (ghost.out and -1 or 1)
                local x, y = Moves.place(ghost, 0.0, deep, 0.0)
                follow(ghost, { x = x, y = y, z = ghost.z, turn = ghost.turn, wide = ghost.wide, high = ghost.high })
            end
            measured = 0
        end
        local turn = hit(WHEEL_UP) and 1 or hit(WHEEL_DOWN) and -1 or 0
        local across, along = far(RIGHT) - far(LEFT), far(UP) - far(DOWN)
        if turn ~= 0 or across ~= 0 or along ~= 0 then
            byHand = true
            local to = { x = ghost.x, y = ghost.y, z = ghost.z, turn = (ghost.turn + turn * (down(SHIFT) and 1 or 5)) % 360, wide = ghost.wide, high = ghost.high }
            if down(CTRL) then
                to.wide, to.high = between(to.wide + across * 2, Moves.WIDE), between(to.high + along, Moves.HIGH)
            elseif down(SHIFT) then
                to.z = to.z + along
            else
                to.x, to.y = Moves.place(ghost, across, along, 0.0)
            end
            follow(ghost, to)
        elseif not byHand and time - measured >= 100 then
            measured = time
            follow(ghost, find(ped), true)
        end

        local why = problem(ped, ghost, old)
        if not told or time - told > 100 then
            told = time
            AddTextEntry('gi0_shutter_size', Roll.text('size_now', ghost.wide, ghost.high))
        end
        line(why or 'size')
        frame(ghost, why and 230 or 255, why and 60 or 190, why and 50 or 60)
        if bar then DrawScaleformMovieFullscreen(bar, 255, 255, 255, 255, 0) end

        if hit(ESC) or hit(BACKSPACE) or Near.unable(ped) == 'not_now' then
            how = 'stop'
        elseif hit(ENTER) and not why and ghost.parts and time - start > 700 then
            how = 'next'                               -- not in the first moment: the Enter that has sent the command may still be held, and Windows repeats it
        end
    end
    if bar then SetScaleformMovieAsNoLongerNeeded(bar) end
    if how == 'stop' then Place.calm() end
    return how
end
