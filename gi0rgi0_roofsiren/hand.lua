-- The key, and the arm that comes out of the window. The game's own movement brings the arm out; where the hand goes we say in every frame
-- (SetIkTarget), so it meets the light on every car. Every game that sees him does this for itself.

Hand = {}

local HOLD = 500                                       -- milliseconds: from here on the key counts as held
-- The movement is that of somebody who aims out of the window without a gun. window, arm and hand: the numbers that the game has for them. light and
-- turn: how the light lies in his hand, so that it stands upright when the arm is out. wrist: where the wrist is then, counted from the light: to the
-- right, ahead, above the roof. All measured in the game, on 24 December 2026.
local SIDES = {                                        -- on which side of the car his window is
    left = { dict = 'veh@drivebystd_ds_unarmed', out = 'intro_90l', back = 'outro_90l', window = 0, arm = 3, hand = 18905,
        light = { .026, -.085, .112 }, turn = { 36.4, -115.4, -121.4 }, wrist = { -.02, -.12, .075 } },
    right = { dict = 'veh@drivebystd_ps_unarmed', out = 'intro_90r', back = 'outro_90r', window = 1, arm = 4, hand = 57005,
        light = { .026, -.086, -.112 }, turn = { -36.4, -64.7, -121.7 }, wrist = { .02, -.12, .075 } },
}
local LONGEST = 1.4                                    -- metres from the seat to the roof: higher than that (a bus) no arm reaches
-- Milliseconds from the start: the arm goes out, the hand is pulled to the light, it comes down, it is on the roof, it leaves it, the arm goes in, all is over, the window goes up
local OUT, PULL, DOWN, ON, OFF, BACK, OVER, UP = 100, 250, 430, 640, 700, 800, 1150, 1500
local INSIDE = 900                                     -- here his hand comes through the window again
local PATIENCE = 600                                   -- so long the arm waits for the light and for its own movement, the first time
local ABOVE = 0.25                                     -- metres: so high over the roof the hand comes and goes

local busy, down = {}, {}                              -- [body] = what it does right now; [window that we have rolled down] = how it goes up again

-- His body, if this game sees him in this car and his arm may come out.
local function bodyOf(player, car, side)
    if Config.Arm == false or not car or player == 0 then return end
    local index = GetPlayerFromServerId(player)
    local ped = index ~= -1 and GetPlayerPed(index) or 0
    return ped ~= 0 and GetVehiclePedIsIn(ped, false) == car and ped or nil
end

-- Is all there that this movement needs? dict = only for himself, the others see how he moves over the network. It is small and stays in memory: the next
-- time his arm comes out at once.
local function ready(dict, colour)
    if dict then RequestAnimDict(dict) end
    local till = GetGameTimer() + PATIENCE
    while GetGameTimer() < till do
        local light, moves = Light.loaded(colour), not dict or HasAnimDictLoaded(dict)                       -- both at once, not one after the other
        if light and moves then return true end
        Wait(0)
    end
    return not dict or HasAnimDictLoaded(dict)
end

local function between(a, b, share) return a + (b - a) * math.max(0.0, math.min(1.0, share)) end

-- One movement of the arm to the roof and back. acts: start() when it begins, meet() when the hand is on the roof, inside() when it comes back through
-- the window, and done() at the end, also when something comes in between. Returns what ends it at once.
local function reach(ped, car, side, place, colour, acts)
    local how, own = SIDES[side], ped == PlayerPedId()
    local window = car .. '/' .. how.window
    local mine = { how = how, window = window }
    if busy[ped] then busy[ped].stop() end
    local ended = false
    function mine.stop()
        if ended then return end
        ended = true
        if busy[ped] == mine then busy[ped] = nil end
        acts.done()
    end
    busy[ped] = mine
    CreateThread(function()
        local step = 0
        local function there() return DoesEntityExist(car) and GetVehiclePedIsIn(ped, false) == car end
        if ready(own and how.dict, colour) and there() and not ended then
            if acts.start then acts.start() end
            if IsVehicleWindowIntact(car, how.window) then
                RollDownWindow(car, how.window)
                down[window] = function() if DoesEntityExist(car) then RollUpWindow(car, how.window) end end
            end
            local start = GetGameTimer()
            while not ended do
                local time = GetGameTimer() - start
                if not there() or time >= OVER then break end
                if step == 0 and time >= OUT then
                    step = 1
                    if own then TaskPlayAnim(ped, how.dict, how.out, 6.0, -4.0, -1, 50, 0.0, false, false, false) end       -- 50 = only the upper body, he goes on driving, and stays in the last picture
                end
                if step == 1 and time >= ON then
                    step = 2
                    acts.meet()
                end
                if step == 2 and time >= BACK then
                    step = 3
                    if own then TaskPlayAnim(ped, how.dict, how.back, 6.0, -4.0, -1, 48, 0.0, false, false, false) end
                end
                if step == 3 and time >= INSIDE and acts.inside then
                    acts.inside()
                    acts.inside = nil
                end
                if step >= 1 and time >= PULL and time < BACK then
                    local over = time < ON and between(ABOVE, 0.0, (time - DOWN) / (ON - DOWN - 40)) or between(0.0, ABOVE, (time - OFF) / (BACK - OFF))
                    SetIkTarget(ped, how.arm, car, -1, place.x + how.wrist[1], place.y + how.wrist[2], place.z + how.wrist[3] + over, 0, 150, 200)
                end
                Wait(0)
            end
        end
        local whole = not ended
        mine.stop()
        if own and step > 0 and step < 3 then StopAnimTask(ped, how.dict, how.out, 3.0) end
        if whole and there() then Wait(UP - OVER) end
        if down[window] and (not busy[ped] or busy[ped].window ~= window) then        -- if he goes on at the same window, it is left to that
            down[window]()
            down[window] = nil
        end
    end)
    return mine.stop
end

local function inHand(light, ped, side)
    local how = SIDES[side]
    local at, turn = how.light, how.turn
    AttachEntityToEntity(light.object, ped, GetPedBoneIndex(ped, how.hand), at[1], at[2], at[3], turn[1], turn[2], turn[3], false, false, false, false, 2, true)
end

-- He puts it on the roof. False: nobody to be seen who does it, the light just appears.
function Hand.put(net, light, player)
    if player == GetPlayerServerId(PlayerId()) then Hand.tip(light) end
    local car = Light.carOf(net, light)
    local ped = bodyOf(player, car, light.side)
    local place = ped and Roof.place(car, light.side)
    if not place or place.up > LONGEST then return false end
    light.held = true
    Light.delete(light)
    light.place, light.placed = place, car
    local _, side = Roof.seat(car, light.side)
    light.held = reach(ped, car, side, place, light.colour, {
        start = function() if Light.make(light, car) then inHand(light, ped, side) end end,
        meet = function()
            if not light.object and not Light.make(light, car) then return end
            Light.hang(light, car)
            light.held = nil
            PlaySoundFromEntity(-1, 'Place_Prop_Success', light.object, 'DLC_Dmod_Prop_Editor_Sounds', false, 0)
            Light.show(net, light)
        end,
        done = function()
            if not light.held then return end                                 -- it sits on the roof already, and somebody may just be taking it off
            light.held = nil
            if Light.all[net] == light then Light.show(net, light) else SetTimeout(INSIDE - OFF, function() Light.delete(light) end) end       -- taken away: it comes in with his hand
        end,
    })
    return true
end

-- The light is gone from the list. If he is to be seen, his hand takes it in.
function Hand.take(net, light, player)
    if light.held then return light.held() end                                 -- it is still on its way up: his arm comes in again, and that was it
    local car = light.car
    local ped = light.object and bodyOf(player, car, light.side)
    Light.dark(light)
    if not ped then return Light.delete(light) end
    -- He may sit on the other side than the one who has put it there.
    local _, side = Roof.seat(car, GetPedInVehicleSeat(car, -1) == ped and 'left' or 'right')
    if not side or light.place.up > LONGEST then return Light.delete(light) end
    local function gone() Light.delete(light) end
    reach(ped, car, side, light.place, light.colour, { meet = function() inHand(light, ped, side) end, inside = gone, done = gone })
end

-- The script stops while somebody has his arm out: in with it, or he would drive on like that.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    local mine = busy[PlayerPedId()]
    if mine then StopAnimTask(PlayerPedId(), mine.how.dict, mine.how.out, 3.0) end
    for _, up in pairs(down) do up() end
end)

-- The key and the command ----------------------------------------------------------------------------------------------------------

local function tap(colour)
    local ped = PlayerPedId()
    local car = GetVehiclePedIsIn(ped, false)
    local has = car == 0
    for _, light in pairs(Light.all) do has = has or light.car == car end
    if not has and not Roof.place(car, GetPedInVehicleSeat(car, -1) == ped and 'left' or 'right') then return Light.say('no_roof') end
    TriggerServerEvent('gi0rgi0_roofsiren:tap', colour)
end

local function hold() TriggerServerEvent('gi0rgi0_roofsiren:hold') end

-- The sound on and off. Only if there is a siren of ours on his car: he may have pressed the key for something else. Returns whether there is one.
local function sound()
    local car = GetVehiclePedIsIn(PlayerPedId(), false)
    for net, light in pairs(Light.all) do
        if car ~= 0 and Light.carOf(net, light) == car then
            TriggerServerEvent('gi0rgi0_roofsiren:sound')
            return true
        end
    end
    return false
end

local pressed
RegisterCommand('+gi0_roofsiren', function()
    local mine = {}
    pressed = mine
    SetTimeout(HOLD, function()
        if pressed ~= mine then return end
        pressed = nil
        hold()
    end)
end, false)
RegisterCommand('-gi0_roofsiren', function()
    if not pressed then return end
    pressed = nil
    tap()
end, false)

local TAP, SOUND = '+gi0_roofsiren', 'gi0_roofsiren_sound'
RegisterCommand(SOUND, function() sound() end, false)

local command = (type(Config.Command) == 'string' and Config.Command or Config.Command == nil and 'roofsiren' or ''):gsub('^/', '')
if command ~= '' then
    RegisterCommand(command, function(_, args)
        local word = (args[1] or ''):lower()
        if word == 'off' then hold()
        elseif word ~= 'sound' then tap(args[1])
        elseif not sound() then Light.say('none') end
    end, false)
end

-- The keys that the owner wants. The players can choose others, so we never write "J": the game shows the key that this player has set.
local keys = {}
if type(Config.Key) == 'string' and Config.Key ~= '' then keys.tap = Config.Key end
if type(Config.SoundKey) == 'string' and Config.SoundKey ~= '' and next(Sounds) then keys.sound = Config.SoundKey end
local function picture(name) return ('~INPUT_%08X~'):format(joaat(name) & 0xFFFFFFFF) end         -- the plain hash. With the highest bit set, half of them show nothing

-- What the keys can do. He reads it the first time he puts it on the roof.
local told = false
function Hand.tip(light)
    if told then return end
    told = true
    local lines = {}
    if keys.tap then lines = { Light.text('tip_tap', picture(TAP)), Light.text('tip_hold', picture(TAP)) } end
    if keys.sound and Sounds[light.colour] then lines[#lines + 1] = Light.text('tip_sound', picture(SOUND)) end
    if #lines == 0 then return end
    AddTextEntry('gi0_roofsiren_tip', table.concat(lines, '~n~'))
    BeginTextCommandDisplayHelp('gi0_roofsiren_tip')
    EndTextCommandDisplayHelp(0, false, true, 8000)
end

-- As soon as the server has said which language it speaks.
local named = false
function Hand.words()
    if named then return end
    named = true
    if command ~= '' then TriggerEvent('chat:addSuggestion', '/' .. command, Light.text('help'), { { name = 'colour', help = Light.text('help_colour') } }) end
    if keys.tap then RegisterKeyMapping(TAP, Light.text('key'), 'keyboard', keys.tap) end
    if keys.sound then RegisterKeyMapping(SOUND, Light.text('key_sound'), 'keyboard', keys.sound) end
end
