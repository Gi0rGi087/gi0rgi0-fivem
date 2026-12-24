-- What is painted on the shutters: colour, picture, name of the shop, and the wear of some years. The page of this script draws it (html/paint.js), because
-- a browser can do that. Here the drawing becomes a texture, and that one takes the place of the empty picture on a coat of paint, a thin object before the steel.
-- There are six coats, each with a picture of its own. The nearest six shutters get them, the others are plain steel until he comes nearer.

Paint = {}

local COATS, SIGHT, EDGE, AHEAD = 6, 90.0, 1.04, 8.0   -- so many coats; up to so many metres; another shutter must be so much nearer to take the coat of one that has it
local WIDE, SHORT, TALL, RAIL = 4.0, 3.2, 5.0, .10     -- metres: how wide a coat is made, how high the two kinds are, and the lower rail, which stays steel
local ROWS = { 128, 256, 512, 1024 }                   -- the same drawing in four sizes: far away a large one would flicker, near by a small one would be blurred
local BROAD = 5.0                                      -- metres: from this width on a drawing has twice as many points across
local PATIENCE = 4000                                  -- milliseconds: after that we ask the page once more. At the start it may not be there yet

-- The folder of our pictures. A new name for every start: FiveM keeps the old folder until the player leaves, and lets nobody put anything into it again.
local FOLDER = 'gi0_shutter_' .. GetGameTimer()
local folder

local all = Roll.all
local coats = {}                                       -- [1 to 6] = { number, sh = who has it, textures, key, asked, ready = { [size] = name of the texture }, shown }
local tickets, told = 0, {}                            -- pictures that the console has named already

local function wanted(sh) return sh.colour or sh.picture or sh.text end

-- Everything that the drawing depends on. If it changes, it has to be drawn again.
local function key(sh) return table.concat({ sh.colour or '', sh.picture or '', sh.text or '', ('%.2f %.2f'):format(sh.wide, sh.high), tostring(sh.id) }, '\n') end

local function tall(sh) return sh.high - RAIL > SHORT end

-- How much the coat has to be stretched to reach from rail to rail.
function Paint.stretch(sh) return (sh.wide - .012) / WIDE end

-- Textures ----------------------------------------------------------------------------------------------------------------------------

-- A texture of this coat with so many rows. It is made once and used again and again. Some graphics cards want longer rows than a small picture has: then it gets them.
local function texture(coat, rows, broad)
    local wide = broad and rows * 2 or rows
    local id = wide .. ' ' .. rows
    if coat.textures[id] then return coat.textures[id] end
    folder = folder or CreateRuntimeTxd(FOLDER)
    for _ = 1, 4 do
        local made = { name = ('%d %d %d'):format(coat.number, wide, rows), wide = wide, high = rows }
        made.handle = CreateRuntimeTexture(folder, made.name, wide, rows)
        if GetRuntimeTexturePitch(made.handle) == wide * 4 then
            coat.textures[id] = made
            return made
        end
        wide = wide * 2
    end
end

-- How many rows the drawing should have so that he sees neither single points nor a flicker.
local function rowsFor(sh)
    local _, screen = GetActualScreenResolution()
    local sharp = screen / (2 * math.max(1.0, sh.away) * math.tan(math.rad(GetFinalRenderedCamFov() / 2)))         -- points of the screen for a metre of the shutter
    local cover = tall(sh) and TALL or SHORT
    for _, rows in ipairs(ROWS) do
        if rows / cover > sharp * .75 then return rows end
    end
    return ROWS[#ROWS]
end

-- Asks the page for a drawing. The three small sizes come together, the large one only when he is near: it takes a moment.
local function draw(coat, sh, sizes)
    tickets = tickets + 1
    local list, textures = {}, {}
    for n, rows in ipairs(sizes) do
        textures[n] = texture(coat, rows, sh.wide > BROAD)
        if not textures[n] then return end
        list[n] = { wide = textures[n].wide, high = rows }
    end
    coat.asked = { ticket = tickets, at = GetGameTimer(), key = key(sh), sizes = sizes, textures = textures }
    SendNUIMessage({ action = 'paint', ticket = tickets, sizes = list,
        what = { wide = sh.wide, high = sh.high - RAIL, cover = tall(sh) and TALL or SHORT, colour = sh.colour, picture = sh.picture, text = sh.text, id = tonumber(sh.id) or 1 } })
end

RegisterNUICallback('painted', function(data, answer)
    answer({})
    for _, coat in ipairs(coats) do
        local asked = coat.asked
        if asked and asked.ticket == data.ticket and type(data.urls) == 'table' then
            if data.found == false and coat.sh and coat.sh.picture and not told[coat.sh.picture] then
                told[coat.sh.picture] = true
                print(('^3The picture "%s" did not come. Is it in the folder "pictures", and was the script restarted since then?^7'):format(coat.sh.picture))
            end
            if coat.key ~= asked.key then coat.key, coat.ready = asked.key, {} end                                -- something else is painted now
            for n, rows in ipairs(asked.sizes) do
                if coat.asked ~= asked then return end                                                            -- meanwhile somebody else has got this coat
                SetRuntimeTextureImage(asked.textures[n].handle, data.urls[n])
                coat.ready[rows] = asked.textures[n].name
                Wait(0)                                                                                           -- one picture in a frame
            end
            if coat.asked == asked then coat.asked = nil end
            return Roll.wake()
        end
    end
end)

-- Coats -------------------------------------------------------------------------------------------------------------------------------

local function name(coat, sh) return ('gi0_shutter_paint_%d%s'):format(coat.number, tall(sh) and '_tall' or '') end

-- He gets no paint any more, or another shutter needs the coat.
function Paint.off(sh)
    local coat = sh.coat
    if not coat then return end
    if sh.paint then
        Curtain.drop(sh, 'paint')
        Roll.delete(sh.paint)
    end
    sh.paint, sh.coat, coat.sh, coat.asked, coat.key, coat.ready, coat.shown = nil, nil, nil, nil, nil, {}, nil
end

local function coatFor(sh)
    for n = 1, COATS do
        coats[n] = coats[n] or { number = n, textures = {}, ready = {} }
        if not coats[n].sh then
            coats[n].sh, sh.coat = sh, coats[n]
            return
        end
    end
end

-- First the picture, then the object: a coat never shows what it has shown somewhere else before. Returns whether something is still on its way.
local function paint(sh)
    local coat, rows = sh.coat, rowsFor(sh)
    if coat.asked and GetGameTimer() - coat.asked.at > PATIENCE then coat.asked = nil end
    if not coat.asked then
        if coat.key ~= key(sh) then
            draw(coat, sh, sh.away < 12 and { ROWS[4], ROWS[3], ROWS[2], ROWS[1] } or { ROWS[3], ROWS[2], ROWS[1] })
        elseif not coat.ready[rows] then
            draw(coat, sh, { rows })
        end
    end
    -- as many rows as he needs, or the next best that is there
    local best
    for _, there in ipairs(ROWS) do
        if coat.ready[there] and (not best or math.abs(there - rows) < math.abs(best - rows)) then best = there end
    end
    if not best then return coat.asked ~= nil end
    if sh.paint and sh.painted ~= name(coat, sh) then  -- it is higher now, or lower: that takes the other kind of coat
        Curtain.drop(sh, 'paint')
        Roll.delete(sh.paint)
        sh.paint = nil
    end
    local original = 'gi0_shutter_paint_' .. coat.number
    if not sh.paint or coat.shown ~= coat.ready[best] then                   -- a new object gets it once more, whatever has happened to the exchange since then
        if not Roll.original(original) or not sh.paint and not Roll.loaded(name(coat, sh)) then return true end
        AddReplaceTexture(original, 'gi0_picture', FOLDER, coat.ready[best])
        coat.shown = coat.ready[best]
    end
    if not sh.paint then
        sh.painted = name(coat, sh)
        sh.paint = Roll.make(sh.painted, sh)
        if not sh.paint then return true end
        Curtain.add(sh, 'paint', sh.paint, { sh.painted, 0.0, sh.high, Paint.stretch(sh), 1.0 })
    end
    return coat.asked ~= nil
end

-- Part of every look around: who gets a coat, and what is on it. Returns whether something is still on its way.
function Paint.look()
    local near, due = {}, false
    for _, sh in pairs(all) do
        if sh.parts and sh.paint and not DoesEntityExist(sh.paint) then Paint.off(sh) end                          -- another script has deleted it
        if sh.parts and wanted(sh) and sh.away < (sh.coat and SIGHT * EDGE or SIGHT) then
            sh.rank = sh.away - (sh.coat and AHEAD or 0) - ((sh.ghost or sh.preview) and 1000 or 0)                 -- what staff are working on comes first
            near[#near + 1] = sh
        else
            Paint.off(sh)
        end
    end
    table.sort(near, function(a, b) return a.rank < b.rank end)
    for n = #near, COATS + 1, -1 do
        Paint.off(near[n])
        near[n] = nil
    end
    for _, sh in ipairs(near) do
        if not sh.coat then coatFor(sh) end
        due = paint(sh) or due
    end
    return due
end

-- When the script stops ------------------------------------------------------------------------------------------------------------------

function Paint.names()
    local out = {}
    for n = 1, COATS do out[2 * n - 1], out[2 * n] = 'gi0_shutter_paint_' .. n, ('gi0_shutter_paint_%d_tall'):format(n) end
    return out
end

function Paint.stop()
    for _, coat in ipairs(coats) do
        local original = 'gi0_shutter_paint_' .. coat.number
        RemoveReplaceTexture(original, 'gi0_picture')
        SetStreamedTextureDictAsNoLongerNeeded(original)
    end
end
