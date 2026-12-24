-- The keys at the bottom of the screen, in the game's own style, and what the keys do not do meanwhile.

Keys = { E = 38, G = 47, ENTER = 191, BACKSPACE = 194, ESC = 200, WHEEL_UP = 15, WHEEL_DOWN = 14, WHEEL = { 242, 241 }, MOUSE = 1 }

-- What the mouse and these keys do otherwise: shoot, hit, change the weapon, take cover, jump, get into a car, the phone
local QUIET = { 24, 25, 257, 263, 264, 140, 141, 142, 37, 16, 17, 14, 15, 261, 262, 44, 22, 23, 27, 36, 38, 47, 58, 45 }
local WALK = { 21, 30, 31, 32, 33, 34, 35 }

function Keys.quiet(still)
    for _, control in ipairs(QUIET) do DisableControlAction(0, control, true) end
    if still then for _, control in ipairs(WALK) do DisableControlAction(0, control, true) end end
end

function Keys.hit(control) return IsDisabledControlJustPressed(0, control) end
function Keys.let(control) return IsDisabledControlJustReleased(0, control) end

-- Esc has closed something of ours: it must not open the pause menu as well. That one opens when the key is let go, however long that takes.
function Keys.calm()
    CreateThread(function()
        local ends = GetGameTimer() + 500
        while GetGameTimer() < ends do
            DisableControlAction(0, Keys.ESC, true)
            DisableControlAction(0, 199, true)
            if IsDisabledControlPressed(0, Keys.ESC) then ends = math.max(ends, GetGameTimer() + 250) end
            Wait(0)
        end
    end)
end

-- hints: from right to left { name of the text, control, ... }. nil = the game does not get the bar, then it goes without. busy() runs while we wait.
function Keys.bar(hints, busy)
    local bar, ends = RequestScaleformMovie('instructional_buttons'), GetGameTimer() + 2000
    while not HasScaleformMovieLoaded(bar) do
        if GetGameTimer() > ends then return nil end
        if busy then busy() end
        Wait(0)
    end
    BeginScaleformMovieMethod(bar, 'CLEAR_ALL')
    EndScaleformMovieMethod()
    for slot, hint in ipairs(hints) do
        BeginScaleformMovieMethod(bar, 'SET_DATA_SLOT')
        ScaleformMovieMethodAddParamInt(slot - 1)
        for n = 2, #hint do ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(2, hint[n], true)) end
        BeginTextCommandScaleformString(hint[1])
        EndTextCommandScaleformString()
        EndScaleformMovieMethod()
    end
    BeginScaleformMovieMethod(bar, 'DRAW_INSTRUCTIONAL_BUTTONS')
    EndScaleformMovieMethod()
    return bar
end

function Keys.draw(bar) if bar then DrawScaleformMovieFullscreen(bar, 255, 255, 255, 255, 0) end end
function Keys.drop(bar) if bar then SetScaleformMovieAsNoLongerNeeded(bar) end end
