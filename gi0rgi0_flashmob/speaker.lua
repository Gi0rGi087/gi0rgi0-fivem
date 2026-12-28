-- The loudspeaker on the ground. The rings around its cones and the street before it light up with every beat, in the colour of the style.

Speaker = {}

local MODEL = 'gi0_flashmob_speaker'
local LAMPS, RING = 'gi0_flashmob_light', 'gi0_flashmob_ring'       -- the white picture of the rings lies in a file of its own. Ours takes its place
local FOLDER, OURS = 'gi0_flashmob_run', 'ring'
local DOWN = 2200                                      -- milliseconds before the first beat it stands on the ground: the leader has just put it there
local PATIENCE = 3000                                  -- milliseconds: after that it stands there also with white rings
local LIGHT = 60.0                                     -- metres
local SIZE, STEPS = 8, 24                              -- pixels; so many kinds of bright
local FADE = 700                                       -- milliseconds in which it goes at the end

local picture                                          -- ours: { handle =, gap = zeros for the end of each row, colour =, step = } what is in it now
local asked, exchanged                                 -- since when the white picture is being loaded; ours is in its place
local going = {}                                       -- loudspeakers whose flash mob is over: { object =, start = }
local leads                                            -- whose beat the rings show. All loudspeakers have the same picture, so it is the flash mob nearest to this player

function Speaker.at(mob)
    local x, y = Plan.point(mob, -1.7, -1.0)           -- to his left, a step before him
    return x, y, mob.z
end

-- FiveM exchanges a picture only while the original is in memory. So that one is loaded first, and held for as long as there is a loudspeaker.
local function exchange()
    if exchanged then return true end
    asked = asked or GetGameTimer()
    RequestStreamedTextureDict(LAMPS, false)
    if not HasStreamedTextureDictLoaded(LAMPS) then return GetGameTimer() - asked > PATIENCE end
    if not picture then
        local handle = CreateRuntimeTexture(CreateRuntimeTxd(FOLDER), OURS, SIZE, SIZE)
        picture = { handle = handle, gap = ('\0'):rep(GetRuntimeTexturePitch(handle) - SIZE * 4) }
    end
    AddReplaceTexture(LAMPS, RING, FOLDER, OURS)
    exchanged = true
    return true
end

-- bright: 0 = off, 1 = the brightest beat, and that one is nearly white
local function paint(colour, bright)
    local step = math.floor(bright * STEPS + .5)
    if picture.colour == colour and picture.step == step then return end
    picture.colour, picture.step = colour, step
    local part = step / STEPS
    local function shade(value) return math.floor((value + (255 - value) * .5 * part ^ 3) * part + .5) end
    local row = string.char(shade(colour[3]), shade(colour[2]), shade(colour[1]), 255):rep(SIZE) .. picture.gap        -- the game wants blue, green, red
    SetRuntimeTextureArgbData(picture.handle, row:rep(SIZE), #row * SIZE)
end

local function stand(mob, now)
    local hash = joaat(MODEL)
    if not Config.Speaker or not IsModelInCdimage(hash) then return end
    local ready = exchange()
    if mob.speaker or not Crew.model(mob, hash) or not ready or now < mob.zero - DOWN then return end
    local x, y, z = Speaker.at(mob)
    local object = CreateObjectNoOffset(hash, x, y, Crew.ground(x, y, z), false, false, false)
    if object == 0 then return end
    mob.speaker = object
    SetEntityRotation(object, 0.0, 0.0, (mob.heading + 180.0 - 25.0) % 360, 2, true)          -- its front looks where he looks, a little to the middle
    FreezeEntityPosition(object, true)
end

-- With every picture.
function Speaker.frame(mob, now)
    stand(mob, now)
    if mob.away > LIGHT then return end
    local beats, colour = Plan.beats(mob, now), Styles[mob.track.style].colour
    local plays = beats >= 0 and not mob.stopped
    local glow = plays and (1.0 - beats % 1.0) ^ 2 * (math.floor(beats) % mob.track.beats == 0 and 1.0 or .6) or 0.0
    local from, ends = Plan.still(mob.track, beats, beats)
    if plays and from then glow = ((beats - from) / (ends - from)) ^ 2 * .8 end                   -- while they stand still it rises until the drop
    if exchanged and (not leads or leads == mob or not leads.shown or mob.away < leads.away) then
        leads = mob
        paint(colour, not plays and .1 or not Config.Light and .5 or .2 + .8 * glow)
    end
    if not plays or not Config.Light then return end
    local x, y, z = Speaker.at(mob)
    DrawLightWithRange(x, y, z + .9, colour[1], colour[2], colour[3], 8.0, .5 + 6.0 * glow)
end

local function take(object) if DoesEntityExist(object) then DeleteEntity(object) end end

-- When the last loudspeaker has gone, the white picture comes back into its place, and the game may forget it.
local function giveBack()
    if #going > 0 then return end
    for _, mob in pairs(Flash.mobs) do if mob.shown then return end end
    if exchanged then RemoveReplaceTexture(LAMPS, RING) end
    if asked then SetStreamedTextureDictAsNoLongerNeeded(LAMPS) end
    asked, exchanged = nil, nil
end

-- At once: he is far away, or the script stops.
function Speaker.hide(mob)
    if mob.speaker then take(mob.speaker) end
    mob.speaker = nil
    if leads == mob then leads = nil end
    giveBack()
end

-- It is over: it goes softly.
function Speaker.leave(mob)
    if mob.speaker then going[#going + 1] = { object = mob.speaker, start = GetGameTimer() } end
    mob.speaker = nil
end
-- With every picture. Returns whether one is still going.
function Speaker.fade()
    if #going == 0 then return false end
    for i = #going, 1, -1 do
        local part = (GetGameTimer() - going[i].start) / FADE
        if part < 1.0 and DoesEntityExist(going[i].object) then
            SetEntityAlpha(going[i].object, math.floor(255 * (1.0 - part)), false)
        else
            take(going[i].object)
            table.remove(going, i)
        end
    end
    giveBack()
    return #going > 0
end
function Speaker.stop()
    for _, one in ipairs(going) do take(one.object) end
    going = {}
    giveBack()
end
