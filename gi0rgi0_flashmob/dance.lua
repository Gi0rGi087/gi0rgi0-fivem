-- What he himself does: he dances in step with everybody, and if it is his flash mob he says with the arrow keys which move comes next. Every step ends it, for him:
-- nobody is ever held here.

Dance = {}

local JOIN, HINT = 15.0, 9000                          -- metres from the middle of the crowd; milliseconds that the hint says how to stop
local LOOK = 250                                       -- milliseconds between two looks whether he can still dance
local SPEAKS = 1250                                    -- milliseconds that it takes to put down the loudspeaker
local E, LEFT, RIGHT, BACKSPACE = 38, 189, 190, 194    -- the numbers of the game for these keys
-- Walk, jump, duck, cover, get into a car: whoever does one of these wants to go. And what the mouse and other keys must not do while he dances: hit, shoot, change the weapon, phone
local GO, QUIET = { 22, 36, 44, 23 }, { 24, 25, 257, 263, 264, 140, 141, 142, 37, 27, 14, 15, 16, 17 }
local DOWN = { 'random@domestic', 'pickup_low' }

local mine                                             -- he dances: { mob =, body =, leads = }
local hinting = false

function Dance.where() return mine and mine.mob.id end

-- The words of the game, as soon as the server has said which language it speaks.
function Dance.words()
    AddTextEntry('gi0_flashmob_join', '~INPUT_PICKUP~ ' .. Flash.text('join'))
    AddTextEntry('gi0_flashmob_stop', Flash.text('walk_away'))
    AddTextEntry('gi0_flashmob_other', Flash.text('other_move'))
    AddTextEntry('gi0_flashmob_end', Flash.text('end_it'))
    if Config.Command ~= '' then
        local words = Settings.words()
        words[#words + 1] = 'stop / volume 40'
        TriggerEvent('chat:addSuggestion', '/' .. Config.Command, Flash.text('help'), { { name = table.concat(words, ' / '), help = Flash.text('help_word') } })
        if Config.Key ~= '' then
            RegisterCommand('+gi0rgi0_flashmob', function() if not IsPauseMenuActive() then ExecuteCommand(Config.Command) end end, false)
            RegisterCommand('-gi0rgi0_flashmob', function() end, false)
            RegisterKeyMapping('+gi0rgi0_flashmob', Flash.text('key'), 'keyboard', Config.Key)
        end
    end
end

-- Esc has closed the menu: it must not open the pause menu as well. That one opens when the key is let go, however long that takes.
function Dance.calm()
    CreateThread(function()
        local ends = GetGameTimer() + 500
        while GetGameTimer() < ends do
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 199, true)
            if IsDisabledControlPressed(0, 200) then ends = math.max(ends, GetGameTimer() + 250) end
            Wait(0)
        end
    end)
end

-- The keys at the bottom of the screen, in the game's own style. nil = the game does not get the bar, then it goes without.
local function bar(hints)
    local movie, ends = RequestScaleformMovie('instructional_buttons'), GetGameTimer() + 3000
    while not HasScaleformMovieLoaded(movie) do
        if GetGameTimer() > ends then return nil end
        Wait(0)
    end
    BeginScaleformMovieMethod(movie, 'CLEAR_ALL')
    EndScaleformMovieMethod()
    for slot, hint in ipairs(hints) do
        BeginScaleformMovieMethod(movie, 'SET_DATA_SLOT')
        ScaleformMovieMethodAddParamInt(slot - 1)
        for n = 2, #hint do ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(2, hint[n], true)) end
        BeginTextCommandScaleformString(hint[1])
        EndTextCommandScaleformString()
        EndScaleformMovieMethod()
    end
    BeginScaleformMovieMethod(movie, 'DRAW_INSTRUCTIONAL_BUTTONS')
    EndScaleformMovieMethod()
    return movie
end

-- Does he want to go? me.still: he has stood still since he began, so whoever still has a finger on W does not stop at once.
local function goes(me)
    local walks = math.abs(GetControlNormal(0, 30)) > .35 or math.abs(GetControlNormal(0, 31)) > .35
    if not walks then me.still = true end
    if walks and me.still then return true end
    for _, control in ipairs(GO) do if IsControlJustPressed(0, control) then return true end end
    return false
end

-- tell = the server does not know it yet.
local function leave(tell)
    local me = mine
    if not me then return end
    mine = nil
    if tell then TriggerServerEvent('gi0rgi0_flashmob:leave') end
    if DoesEntityExist(me.body.ped) and me.body.dance then StopAnimTask(me.body.ped, me.body.dance.dict, me.body.dance.clip, 2.5) end
    if me.clap then StopAnimTask(me.body.ped, me.clap[1], me.clap[2], 2.5) end
end

-- He puts the loudspeaker on the ground: it stands there when he gets up again.
local function putDown(ped, me)
    RequestAnimDict(DOWN[1])
    local ends = GetGameTimer() + 800
    while not HasAnimDictLoaded(DOWN[1]) and GetGameTimer() < ends do Wait(0) end
    if mine == me and HasAnimDictLoaded(DOWN[1]) then TaskPlayAnim(ped, DOWN[1], DOWN[2], 4.0, -4.0, SPEAKS, 0, 0.0, false, false, false) end
    RemoveAnimDict(DOWN[1])
end

local function keys(me, mob, now)
    local style = Styles[mob.track.style]
    for control, way in pairs({ [LEFT] = -1, [RIGHT] = 1 }) do
        if IsDisabledControlJustPressed(0, control) then
            local last = me.wants or Plan.move(mob, math.max(0, math.floor(Plan.beats(mob, now) / mob.track.beats) + 1))
            me.wants, me.wanted = (last - 1 + way) % #style.moves + 1, GetGameTimer()
            TriggerServerEvent('gi0rgi0_flashmob:move', mob.id, me.wants)
        end
    end
    if me.wants and GetGameTimer() - me.wanted > 2500 then me.wants = nil end                   -- from here on what is really danced counts
    if IsDisabledControlJustPressed(0, BACKSPACE) then TriggerServerEvent('gi0rgi0_flashmob:stop', mob.id) end
end

local function dance(me)
    local mob, ped, look = me.mob, me.body.ped, 0
    local start, movie = GetGameTimer(), nil
    if me.leads then
        SetEntityHeading(ped, mob.heading)
        SetGameplayCamRelativeHeading(180.0)           -- he sees himself, and behind him how they come
        SetGameplayCamRelativePitch(-7.0, 1.0)
        CreateThread(function()
            putDown(ped, me)
            movie = bar({ { 'gi0_flashmob_end', BACKSPACE }, { 'gi0_flashmob_other', RIGHT, LEFT } })
        end)
    else
        TaskAchieveHeading(ped, mob.heading, 600)
    end
    while mine == me do
        local now, time = Clock.now(), GetGameTimer()
        for _, control in ipairs(QUIET) do DisableControlAction(0, control, true) end
        if PlayerPedId() ~= ped or goes(me) then return leave(true) end
        if time >= look then
            look = time + LOOK
            if Flash.unable(ped) then return leave(true) end
        end
        if mob.stopped then                            -- the end: he claps with the others
            if not me.clap and mob.over ~= 'shot' and mob.last > 0 then
                me.clap = { 'amb@world_human_cheering@' .. (me.body.woman and 'female_a' or 'male_a'), 'base' }
                TaskPlayAnim(ped, me.clap[1], me.clap[2], 3.0, -3.0, 5000, 1, 0.0, false, false, false)
            end
        elseif now and now >= mob.zero - 160 and time - start > (me.leads and SPEAKS or 500) then
            local body = me.body
            if body.dance and not body.fresh and not IsEntityPlayingAnim(ped, body.dance.dict, body.dance.clip, 3) then return leave(true) end        -- another script or he himself has ended it
            Crew.step(mob, body, now, true)
        end
        if me.leads and now then
            keys(me, mob, now)
            for _, control in ipairs({ LEFT, RIGHT, BACKSPACE }) do DisableControlAction(0, control, true) end
            if movie and not mob.stopped then DrawScaleformMovieFullscreen(movie, 255, 255, 255, 255, 0) end
        end
        if time - start < HINT then DisplayHelpTextThisFrame('gi0_flashmob_stop', false) end
        Wait(0)
    end
    if movie then SetScaleformMovieAsNoLongerNeeded(movie) end
end

-- Nobody dances with a weapon in his hand. ox_inventory puts one that it has given out back into it every 200 milliseconds, unless it hears of this.
function Dance.unarm(ped)
    if GetResourceState('ox_inventory') == 'started' then TriggerEvent('ox_inventory:disarm', true) end
    SetCurrentPedWeapon(ped, joaat('WEAPON_UNARMED'), true)
end

-- The server says that he dances: with his own flash mob, or because he has pressed E.
function Dance.begin(mob)
    local ped = PlayerPedId()
    if mine and mine.mob == mob then return end
    leave(false)
    if Flash.unable(ped) then return TriggerServerEvent('gi0rgi0_flashmob:leave') end          -- something has happened to him in the meantime
    local me = { mob = mob, leads = mob.player == Flash.id() and not mob.rules, body = { ped = ped, woman = not IsPedMale(ped) } }
    mine = me
    Dance.unarm(ped)
    CreateThread(function() dance(me) end)
end

-- The server says that he dances no more, or the whole flash mob has gone.
function Dance.gone(mob) if mine and mine.mob == mob then leave(false) end end
function Dance.stop() leave(true) end

-- "E Dance along" -----------------------------------------------------------------------------------------------------------------

local function near(me)
    for _, mob in pairs(Flash.mobs) do
        if mob.away and mob.away < 40.0 and not mob.over and not mob.stopped and not mob.rules then
            local x, y = Plan.point(mob, 0.0, 5.0)
            if (me.x - x) ^ 2 + (me.y - y) ^ 2 < JOIN ^ 2 and math.abs(me.z - 1.0 - mob.z) < 4.0 then return mob end
        end
    end
end

-- Part of every look around in client.lua while one is near. The game wants the hint in every frame, so this runs in every frame, but only while he stands there.
function Dance.near(me)
    if hinting or mine or not near(me) or Flash.unable(PlayerPedId()) then return end
    hinting = true
    CreateThread(function()
        local mob, look, asked = near(me), 0, -1000
        while mob and not mine and Flash.mobs[mob.id] == mob do
            local time = GetGameTimer()
            if time >= look then
                look = time + LOOK
                mob = near(GetEntityCoords(PlayerPedId()))
                if not mob or Flash.unable(PlayerPedId()) then break end
            end
            DisplayHelpTextThisFrame('gi0_flashmob_join', false)
            if IsControlJustReleased(0, E) and time - asked > 600 then
                asked = time
                TriggerServerEvent('gi0rgi0_flashmob:join', mob.id)
            end
            Wait(0)
        end
        hinting = false
    end)
end
