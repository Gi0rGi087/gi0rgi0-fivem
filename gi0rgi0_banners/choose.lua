-- The admin chooses. The banners hang at once, for him only, a list stands on the screen, and the arrow keys change it while he can walk and drive on.
-- Enter: the server hangs them for everybody. Backspace: nothing has happened.

Choose = {}

local UP, DOWN, LEFT, RIGHT, ENTER, BACKSPACE, ESC, MORE, LESS = 188, 187, 189, 190, 191, 194, 200, 15, 14  -- the arrow keys; MORE and LESS are the mouse wheel
-- What these keys and the mouse wheel do otherwise: phone, weapon, radio, pause menu
local QUIET = { UP, DOWN, LEFT, RIGHT, ENTER, BACKSPACE, ESC, MORE, LESS, 27, 172, 173, 174, 175, 199, 16, 17, 37, 99, 100, 81, 82, 261, 262, 332, 333 }
local HOLD, NEXT, FAR = 400, 120, 400.0                -- milliseconds until a key that is held counts again, and between two steps then; metres that he may go away
local LATE, REST, AGAIN = 15000, 500, 1500             -- milliseconds: how long the search goes on; between two looks; until the second look when the first saw nothing

-- What he is choosing right now: rows = { { key, values, stop = it does not go round } ... }, data = what is chosen in each row, row = where he is, name of the
-- street, try() shows it in his game, send() is what the server gets, word(key, value) is what stands in the list, count() what stands below it.
local open

-- Down or handcuffed: on QBCore and Qbox that is an animation, and for the game he is alive and free. They tell his game about every change, QBCore
-- since 2026 with an event of another name. ESX and ars_ambulancejob write it into his state.
local his = {}
local function hear(about) his = type(about) == 'table' and about or {} end
RegisterNetEvent('QBCore:Player:SetPlayerData', function(data) hear(type(data) == 'table' and data.metadata) end)
RegisterNetEvent('QBCore:Client:OnPlayerUpdated', function(what, value)
    if what == 'metadata' then hear(value) elseif what == 'all' then hear(type(value) == 'table' and value.metadata) end
end)

function Choose.helpless()
    local ped, state = PlayerPedId(), LocalPlayer.state
    return IsPedDeadOrDying(ped, true) or IsPedCuffed(ped) or his.isdead or his.inlaststand or his.ishandcuffed or state.isDead or state.dead
end

local function quiet() for _, control in ipairs(QUIET) do DisableControlAction(0, control, true) end end

-- Esc has closed something of ours: it must not open the pause menu as well. That one opens when the key is let go, however long that takes.
function Choose.calm()
    CreateThread(function()
        local ends = GetGameTimer() + 500
        while GetGameTimer() < ends do
            quiet()
            if IsDisabledControlPressed(0, ESC) or IsDisabledControlPressed(0, ENTER) then ends = math.max(ends, GetGameTimer() + 250) end
            Wait(0)
        end
    end)
end

-- The list on the screen -------------------------------------------------------------------------------------------------------------

local function show(note)
    local rows, street = {}, Show.streets.choice
    open.note = note
    for n, row in ipairs(open.rows) do rows[n] = { name = Show.text(row.key), value = street and open.word(row.key, open.data[row.key]) or '' } end
    SendNUIMessage({
        list = {
            title = Show.text(open.title), street = open.name or Show.text('searching'), rows = rows, chosen = open.row,
            count = street and open.count(street) or '', instead = street and open.instead and Show.text('instead', open.instead) or '',
            pictures = street and street.pictures or {}, wide = street and street.road and true or false, note = note and Show.text(note) or '',
            keys = { choose = Show.text('choose'), change = Show.text('change'), hang = Show.text('hang'), cancel = Show.text('cancel') },
        },
    })
end

function Choose.close()
    if not open then return end
    open = nil
    SendNUIMessage({ list = false })
    Show.leave('choice')
end

-- It does not work here: the reason stands above the map.
function Choose.failed(why) Show.say(why) end

-- The next value or the one before
local function turn(row, way)
    local list, at = row.values, 1
    for n, value in ipairs(list) do if value == open.data[row.key] then at = n end end
    if row.stop then at = math.max(1, math.min(#list, at + way)) else at = (at - 1 + way) % #list + 1 end
    if list[at] == open.data[row.key] then return end
    open.data[row.key] = list[at]
    open.try()
end

-- Keys -------------------------------------------------------------------------------------------------------------------------------

local held = {}                                        -- [key] = when it counts again

-- Has he pressed it, or does he hold it long enough for one more step?
local function hit(control)
    local now = GetGameTimer()
    if IsDisabledControlJustPressed(0, control) then
        held[control] = now + HOLD
        return true
    end
    if not IsDisabledControlPressed(0, control) then held[control] = nil end
    if held[control] and now >= held[control] then
        held[control] = now + NEXT
        return true
    end
    return false
end

-- Asks the server to hang them. Returns why not, or nothing. many: how many it is about
local function ask()
    local mine = open
    mine.answer, mine.asks, mine.many = nil, true, #Show.streets.choice.banners                             -- asks: until the answer is there nothing changes
    TriggerServerEvent('gi0rgi0_banners:hang', mine.send())
    local ends = GetGameTimer() + 5000
    while not mine.answer and GetGameTimer() < ends do
        quiet()
        Wait(0)
    end
    mine.asks = false
    return mine.answer and mine.answer.why or not mine.answer and 'failed' or nil
end

-- While the server hangs he may press Enter more than once, and every one of them gets an answer. Once they hang, the no to a later one means nothing.
local hangs = false                                    -- the server has said yes since this list was opened
RegisterNetEvent('gi0rgi0_banners:answer', function(_, why)
    hangs = hangs or not why
    if hangs then why = nil end
    if open then open.answer = { why = why } elseif why then Show.say(why) end
end)

-- Goes on until he has decided. Returns why it ended, or nothing, and how many banners hang now.
local function run(mine, prepare)
    local start = GetEntityCoords(PlayerPedId())
    if Choose.helpless() then return 'not_now' end
    show()
    if not Show.installed('a') then return 'broken' end
    local why = prepare(mine)
    if open ~= mine then return end                    -- typed again in the meantime
    if why then return why end
    open.try()
    show()

    while open == mine do
        Wait(0)
        quiet()
        if mine.answer and not mine.answer.why then return nil, mine.many end                               -- the server was slow, and they hang after all
        local me, changed = GetEntityCoords(PlayerPedId()), true
        if Choose.helpless() then return 'not_now' end
        if (me.x - start.x) ^ 2 + (me.y - start.y) ^ 2 > FAR ^ 2 then return 'too_far' end
        if IsPauseMenuActive() then
            changed = false
        elseif hit(UP) then open.row = (open.row - 2) % #open.rows + 1
        elseif hit(DOWN) then open.row = open.row % #open.rows + 1
        elseif hit(RIGHT) or hit(MORE) then turn(open.rows[open.row], 1)
        elseif hit(LEFT) or hit(LESS) then turn(open.rows[open.row], -1)
        elseif IsDisabledControlJustPressed(0, BACKSPACE) or IsDisabledControlJustPressed(0, ESC) then
            return nil
        elseif IsDisabledControlJustPressed(0, ENTER) then
            local wrong = ask()
            if open ~= mine then return end
            if not wrong then return nil, mine.many end
            show(wrong)
            changed = false
        else
            changed = false
        end
        if changed then show() end
    end
end

-- Begins a choice. prepare(mine) fills in what is chosen (see above), it may take its time, and returns why it does not work here. Whoever begins one while
-- another is open closes that one.
function Choose.start(mine, prepare)
    if open then return Choose.close() end
    mine.row = 1
    open, hangs = mine, false
    local ok, why, count = pcall(run, mine, prepare)
    if not ok then print('^1' .. tostring(why) .. '^7') why = 'failed' end
    if open ~= mine then return end
    Choose.close()
    Choose.calm()
    if why then Choose.failed(why) elseif count then Show.say('hung', mine.name, count) end
end

-- The banners of a street --------------------------------------------------------------------------------------------------------------

-- All sets for a row of the list: by the date, his own ones, then the others by name
function Choose.sets(sets)
    local out = {}
    for name in pairs(sets) do if name ~= 'own' then out[#out + 1] = name end end
    table.sort(out)
    table.insert(out, 1, 'own')
    table.insert(out, 1, 'auto')
    return out
end

function Choose.setWord(value, today)
    return value == 'auto' and ('%s: %s'):format(Show.text('set_auto'), Show.setName(today)) or Show.setName(value)
end

-- The server says that he may choose. what.more: about which street, if he has not only typed the command
RegisterNetEvent('gi0rgi0_banners:choose', function(what)
    local heights = {}
    for n = -4, 8 do heights[#heights + 1] = n * .25 end                                                    -- metres lower or higher
    local mine = {
        title = 'title',
        rows = { { key = 'every', values = { 1, 2, 3 } }, { key = 'sides', values = { 'both', 'road', 'walk' } }, { key = 'shape', values = { 'a', 'b' } },
            { key = 'up', values = heights, stop = true }, { key = 'set', values = Choose.sets(what.sets) } },
        data = { every = 1, sides = 'both', shape = 'a', up = 0, set = what.set },
    }
    local more, lamps, same, where = what.more or {}, nil, nil, nil    -- same: the street that this one takes the place of; where: as in find.lua

    function mine.word(key, value)
        if key == 'up' then return value == 0 and '0 m' or ('%+.2f m'):format(value) end
        return key == 'set' and Choose.setWord(value, what.today) or Show.text(key .. '_' .. value)
    end
    function mine.count(street) return Show.text('count', street.posts, #street.banners) end
    function mine.try()
        local data = mine.data
        Show.take('choice', {
            name = mine.name, lamps = lamps, every = data.every, sides = data.sides, shape = data.shape, up = data.up,
            pictures = what.sets[data.set == 'auto' and what.today or data.set], alone = what.alone, hides = same and same.id,
        })
    end
    function mine.send()
        local data = mine.data
        return { name = mine.name, lamps = lamps, at = where and where.at, every = data.every, sides = data.sides, shape = data.shape, up = data.up, set = data.set }
    end

    -- In Pro another street may have its banners on this post already. In the free edition that one comes down.
    local function free(lamp)
        for id, other in pairs(what.alone and {} or Show.streets) do
            if id ~= 'choice' and not (same and id == same.id) then
                for _, one in ipairs(other.lamps or {}) do if (one[1] - lamp[1]) ^ 2 + (one[2] - lamp[2]) ^ 2 < 1 then return false end end
            end
        end
        return true
    end

    -- When he has only just arrived the game does not know all lamps yet. So the search goes on while he chooses, and those that have come are added.
    local function goOn()
        local ends = GetGameTimer() + LATE
        while open == mine and GetGameTimer() < ends do
            Wait(REST)
            local longer = open == mine and Find.more(lamps, where, what.length, free)
            if longer and open == mine and not mine.asks then
                lamps = longer
                mine.try()
                show(mine.note)
            end
        end
    end

    Choose.start(mine, function()
        local street, why = more.street, nil
        if street then                                 -- + 0.0: for the game a whole number would be another one
            where = street.at and { at = { x = street.at.x + 0.0, y = street.at.y + 0.0, z = street.at.z + 0.0 } }
        else
            street, why, where = Find.street(what.length)
            if not street then                         -- perhaps nothing at all is there yet
                Wait(AGAIN)
                if open ~= mine then return end
                street, why, where = Find.street(what.length)
            end
        end
        if not street then return why end
        mine.name, lamps = street.name, street.lamps
        if where then CreateThread(goOn) end
        -- Does this street hang already? Then the choice begins with what was chosen there.
        local before = what.before
        if more.id then same = more elseif before and what.alone and before.near and before.name == street.name then same = before end
        if same then
            for key in pairs(mine.data) do if same[key] ~= nil then mine.data[key] = same[key] end end
        elseif before and what.alone then
            mine.instead = before.name
        end
        for _, up in ipairs(heights) do if math.abs(up - mine.data.up) < .13 then mine.data.up = up end end  -- a height that is none of ours: the next one
    end)
end)

AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then open = nil end
end)
