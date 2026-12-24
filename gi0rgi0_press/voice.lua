-- The voice at the lectern. A listener hears somebody only within the smaller of two ranges, his own and that of the speaker (MumbleAudioOutput.cpp in
-- FiveM). So the speaker's game raises his range, and the game of everybody in the room plays him at a loudness of its own: whoever has set his own voice
-- to "whisper" hears him too. Without a direction, as from loudspeakers.

Voice = {}

local REACH, LOUD = Config.Reach + 0.0, Config.Volume / 100
local FULL = 2 / 3                                     -- up to this part of the reach he is equally loud everywhere, then he gets quieter
local AGAIN = 2000                                     -- milliseconds: radio and telephone reset the loudness of a player, so we say it again
-- A little less low and high, as a loudspeaker in a hall
local FILTER = { freq_low = 120.0, freq_hi = 7000.0, rm_mod_freq = 0.0, rm_mix = 0.0, fudge = 0.0, o_freq_lo = 100.0, o_freq_hi = 8000.0 }

local function pma() return GetResourceState('pma-voice') == 'started' end

-- The speaker ---------------------------------------------------------------------------------------------------------------------

local mine                                             -- while he speaks: { pma = with its export, before = the range that he gets back }

local function raise()
    if mine.pma then
        -- With native audio pma-voice reaches everybody within three times this range.
        local range = GetConvar('voice_useNativeAudio', 'false') == 'true' and REACH / 3 or REACH
        local own = LocalPlayer.state.proximity
        range = math.max(range, type(own) == 'table' and own.mode ~= 'Custom' and tonumber(own.distance) or 0)      -- never less than he has himself
        mine.pma = pcall(function() exports['pma-voice']:overrideProximityRange(range + 0.0, true) end)
    end
    if not mine.pma and MumbleIsConnected() then
        local now = MumbleGetTalkerProximity()
        mine.before = mine.before or now
        if now > 0.0 and now < REACH then MumbleSetTalkerProximity(REACH) end      -- 0 and very large numbers: he is heard everywhere anyway
    end
end

function Voice.speak()
    if REACH <= 0 or mine then return end
    mine = { pma = pma() }
    raise()
end

-- Is he heard farther away right now? Not while his voice chat is switched off in the settings of the game.
function Voice.carries() return mine ~= nil and MumbleIsConnected() end

function Voice.quiet()
    if not mine then return end
    local his = mine
    mine = nil
    if his.pma then pcall(function() exports['pma-voice']:clearProximityOverride() end) end
    if his.before then MumbleSetTalkerProximity(his.before) end
end

-- After a lost connection, or when pma-voice starts again, his range is the usual one.
AddEventHandler('mumbleConnected', function() SetTimeout(1500, function() if mine then raise() end end) end)
AddEventHandler('onClientResourceStart', function(name)
    if name == 'pma-voice' then SetTimeout(3000, function() if mine then mine.pma = true raise() end end) end
end)

-- Everybody else ------------------------------------------------------------------------------------------------------------------

local heard = {}                                       -- [player] = { loud =, at = }: whom we play louder right now
local filter

local function sound()
    if not Config.Loudspeakers then return -1 end
    if not filter then
        filter = CreateAudioSubmix('gi0rgi0_press')    -- after a restart of the script the same one again
        if filter ~= -1 then
            SetAudioSubmixEffectRadioFx(filter, 0)
            SetAudioSubmixEffectParamInt(filter, 0, joaat('default'), 1)
            for name, value in pairs(FILTER) do SetAudioSubmixEffectParamFloat(filter, 0, joaat(name), value) end
            AddAudioSubmixOutput(filter, 0)
        end
    end
    return filter
end

-- Players whom he has muted stay muted.
local function muted(player)
    if not pma() then return false end
    local ok, is = pcall(function() return exports['pma-voice']:isPlayerMuted(player) end)
    return ok and is and true or false
end

-- Is he on the telephone with this player? pma-voice sets loudness and sound of a call only once, when it begins. So whoever leaves the lectern, or his
-- listener who walks away, gets both back from us: how loud, and with which filter. Without a call: as always.
local function usual(player)
    local mine = LocalPlayer.state.callChannel
    if not (pma() and mine and mine ~= 0 and Player(player).state.callChannel == mine) then return -1.0, -1 end
    local ok, loud = pcall(function() return exports['pma-voice']:getCallVolume() / 100 end)
    return ok and loud or -1.0, ok and GetConvarInt('voice_enableSubmix', 1) == 1 and CreateAudioSubmix('Call') or -1          -- the same one that pma-voice has made
end

local function forget(player)
    heard[player] = nil
    if muted(player) then return end
    local loud, through = usual(player)
    MumbleSetVolumeOverrideByServerId(player, loud)
    if filter and filter ~= -1 or through ~= -1 then MumbleSetSubmixForServerId(player, through) end
end

-- How loud is somebody who speaks so far away? nil: he is not heard any more.
function Voice.loudness(metres)
    if metres >= REACH then return nil end
    local part = metres <= REACH * FULL and 1.0 or (REACH - metres) / (REACH * (1 - FULL))
    return math.max(0.05, math.floor(part * LOUD * 20 + .5) / 20)      -- in steps, so that not every metre is a change
end

-- Part of every look around in client.lua: who speaks near him, and how loud? Returns whether anybody does.
function Voice.hear()
    local me, now, there = Press.id(), GetGameTimer(), {}
    if REACH > 0 then
        for _, stand in pairs(Press.stands) do
            local player = stand.speaker
            local loud = player and player ~= me and Voice.loudness(stand.away or math.huge)
            if loud then there[player] = math.max(there[player] or 0, loud) end
        end
    end
    for player in pairs(heard) do if not there[player] then forget(player) end end
    if next(there) and not MumbleIsConnected() then return true end
    for player, loud in pairs(there) do
        local last = heard[player]
        if (not last or last.loud ~= loud or now - last.at >= AGAIN) and not muted(player) then
            heard[player] = { loud = loud, at = now }
            MumbleSetVolumeOverrideByServerId(player, loud)
            local through = sound()
            if through ~= -1 then MumbleSetSubmixForServerId(player, through) end
        end
    end
    return next(there) ~= nil
end
