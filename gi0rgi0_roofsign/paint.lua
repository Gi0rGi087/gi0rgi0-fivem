-- From a text to the picture on the plastic. No natives here: the server uses it to check that a text fits, the game to paint it.
-- The letters are outlines (letters.lua), so they are smooth at every size. Every sign has four pictures, a large one for near by and smaller ones
-- for far away: a large picture far away would flicker. The game itself picks the right one (assets/roofsign/objects.py, STEPS).

Paint = { SHARES = { [0] = 1, 1 / 2, 3 / 16, 3 / 32, 1 / 32 } }                      -- how large the four pictures are. Picture 0 is the full size: only for the one who is writing

local CUTS = { 'bold', 'narrow' }
local GAIN = 1.06                                      -- the narrow letters have to be so much larger to be taken: the bold ones are easier to read
local LEAST = .042                                     -- metres: lower than that no capital may be, nobody could read it
local BETWEEN = .30                                    -- room between two lines, in capitals
local STEPS, SOFT = 96, 16                             -- so many shades has the plastic, and so many steps lie between a letter and the plastic

-- Letters ----------------------------------------------------------------------------------------------------------------------

local SIX_BITS, VALUE = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz+/', {}
for i = 1, 64 do VALUE[SIX_BITS:byte(i)] = i - 1 end
local LEFT, DOWN = 240, 600                            -- tools/letters.py has added them, so that nothing is below zero

-- A packed outline: a list of contours, each of them x, y, on the line or beside it, x, y ... dx and dy move it.
local function unpackOutline(packed, dx, dy, out)
    local at, codes = 1, { packed:byte(1, -1) }
    local function two()
        at = at + 2
        return VALUE[codes[at - 2]] * 64 + VALUE[codes[at - 1]]
    end
    while at <= #codes do
        local contour = {}
        for i = 1, two() * 3, 3 do
            local x, y = two(), two()
            contour[i], contour[i + 1], contour[i + 2] = (x >> 1) - LEFT + dx, y - DOWN + dy, x & 1 == 1
        end
        out[#out + 1] = contour
    end
    return out
end

local ready = { bold = {}, narrow = {} }               -- letters that were needed before

-- A letter of one cut: { wide, up = its highest point, down = its lowest one, contours }
local function letter(cut, code)
    local font, known = Letters[cut], ready[cut][code]
    if known then return known end
    local entry = font[code]
    if type(entry) == 'number' then return letter(cut, entry) end                    -- the same shape as another one: A in three alphabets
    if not entry then return nil end
    if type(entry[2]) == 'string' and #entry == 2 then
        known = { wide = entry[1], contours = unpackOutline(entry[2], 0, 0, {}) }
    else                                               -- a letter with an accent
        local base = font[entry[1]]
        known = { wide = base[1], contours = unpackOutline(font.accents[entry[2]], entry[3], entry[4], unpackOutline(base[2], 0, 0, {})) }
    end
    known.up, known.down = 0, 0
    for _, contour in ipairs(known.contours) do
        for i = 2, #contour, 3 do known.up, known.down = math.max(known.up, contour[i]), math.min(known.down, contour[i]) end
    end
    ready[cut][code] = known
    return known
end

-- How much closer two letters stand (T and A), by their shapes: an accent changes nothing.
local closer = {}
for _, cut in ipairs(CUTS) do
    closer[cut] = {}
    for move, pairs in pairs(Letters[cut].pairs) do
        local first
        for _, code in utf8.codes(pairs) do
            if first then
                closer[cut][first * 65536 + code] = move
                first = nil
            else
                first = code
            end
        end
    end
end
local function shape(cut, code)
    local entry = Letters[cut][code]
    if type(entry) == 'number' then return entry end
    return entry and #entry > 2 and entry[1] or code
end

local function has(code) return Letters.bold[code] ~= nil end

-- What is left of a text that somebody has typed: capitals that the sign has, single spaces, not more than `most` signs.
function Paint.clean(text, most)
    if type(text) ~= 'string' then return '' end
    local out, space, at = {}, false, 1
    while at <= #text and #out < most do
        local ok, code = pcall(utf8.codepoint, text, at)
        if ok then
            code = Letters.small[code] or code
            if has(code) then
                if space and #out > 0 then out[#out + 1] = ' ' end
                space = false
                if #out < most then out[#out + 1] = utf8.char(code) end
            elseif code <= 32 or code == 160 then
                space = true
            end
            at = utf8.offset(text, 2, at) or #text + 1
        else
            at = at + 1                                -- a broken letter
        end
    end
    return table.concat(out)
end

-- Layout -----------------------------------------------------------------------------------------------------------------------

-- A line in thousandths of a capital: how wide, how far above a capital and below the line it goes, and where each letter stands.
local function measure(cut, codes)
    local x, up, down, places, before = 0, 1000, 0, {}, nil
    for _, code in ipairs(codes) do
        if code == 32 then
            x, before = x + Letters[cut].space, nil
        else
            local l, this = letter(cut, code), shape(cut, code)
            x = x + (before and closer[cut][before * 65536 + this] or 0)
            places[#places + 1] = { x, l }
            x, up, down, before = x + l.wide, math.max(up, l.up), math.min(down, l.down), this
        end
    end
    return { wide = x, up = up, down = down, places = places }
end

-- How a text stands on a sign: the cut, how high a capital is (metres), and each line with its place, counted from the middle of the room for letters.
-- Or nothing, and which line is too long.
local function layout(sign)
    local room, lines, number = Shapes[sign.shape].room, {}, {}
    for n = 1, 2 do
        local text = sign.lines[n]
        if type(text) == 'string' and text:find('%S') then
            local codes = {}
            for _, code in utf8.codes(text) do codes[#codes + 1] = code end
            lines[#lines + 1], number[#number + 1] = codes, n
        end
    end
    if #lines == 0 then return { lines = {}, high = 0 } end

    local best
    for _, cut in ipairs(CUTS) do
        local found, wide, longest = { cut = cut, lines = {} }, 0, 1
        for n, codes in ipairs(lines) do
            found.lines[n] = measure(cut, codes)
            if found.lines[n].wide > wide then wide, longest = found.lines[n].wide, n end
        end
        local first, last = found.lines[1], found.lines[#lines]
        -- From one line to the next: a capital, what hangs below it, what stands above the next one, and some room.
        found.step = #lines > 1 and 1000 - first.down + math.max(BETWEEN * 1000, last.up - 1000 + 80) or 0
        found.tall = first.up + found.step - last.down
        found.high = math.min(room.wide / wide, room.high / found.tall, room.most / 1000) * 1000                 -- metres of a capital
        found.longest = number[longest]
        if not best or found.high > best.high * GAIN then best = found end
    end
    if best.high < LEAST then return nil, best.longest end

    -- The capitals stand in the middle, not their accents, as long as those have room.
    local k = best.high / 1000
    local top = (best.step + 1000) / 2 * k             -- the upper edge of the first capitals, metres above the middle
    top = math.min(top, room.high / 2 - (best.lines[1].up - 1000) * k)
    local low = top - (best.step + 1000) * k + best.lines[#lines].down * k
    if low < -room.high / 2 then top = top - room.high / 2 - low end
    for n, line in ipairs(best.lines) do line.x, line.y = -line.wide / 2 * k, top - best.high - (n - 1) * best.step * k end
    return best
end

-- true, or false and the number of the line that is too long
function Paint.fits(sign)
    local found, worst = layout(sign)
    if found then return true end
    return false, worst
end

-- The largest letters that this text can have, one line or cut in two at one of its spaces: { 'JUST', 'MARRIED' }. most = letters in one line.
-- Nil if it is too long either way.
function Paint.split(sign, text, most)
    local best, lines = 0, nil
    local function try(...)
        for _, line in ipairs({ ... }) do if utf8.len(line) > most then return end end
        local found = layout({ shape = sign.shape, lines = { ... } })
        if found and found.high > best * 1.05 then best, lines = found.high, { ... } end
    end
    try(text)
    for at in text:gmatch('() ') do try(text:sub(1, at - 1), text:sub(at + 1)) end
    return lines
end

-- Filling the outlines ---------------------------------------------------------------------------------------------------------

local field = {}                                       -- how much is covered, only where that changes from one point to the next. It is kept, and empty between two pictures

-- One straight piece of an outline. For each row of points that it crosses: how much of the point it covers, and that everything to the right is inside.
local function edge(x0, y0, x1, y1, wide)
    if y0 == y1 then return end
    local way = 1.0
    if y0 > y1 then x0, y0, x1, y1, way = x1, y1, x0, y0, -1.0 end
    local slope, x = (x1 - x0) / (y1 - y0), x0
    for y = y0 // 1 | 0, math.ceil(y1) - 1 do
        local high = (y + 1 < y1 and y + 1 or y1) - (y > y0 and y or y0)
        local after = x + slope * high
        local part, a, b = high * way, x, after
        if a > b then a, b = b, a end
        local first, last = a // 1 | 0, math.ceil(b)
        local at = y * wide + first + 1
        if last <= first + 1 then
            local beside = part * ((x + after) * .5 - first)
            field[at], field[at + 1] = field[at] + part - beside, field[at + 1] + beside
        else                                           -- a flat piece: it runs through several points of this row
            local s, inside, left, before = 1 / (b - a), a - first, b - last + 1, 0.0
            local covered = .5 * s * (1 - inside) * (1 - inside)
            field[at] = field[at] + part * covered
            before = covered
            for n = 1, last - first - 2 do
                covered = s * (n + .5 - inside)
                field[at + n] = field[at + n] + part * (covered - before)
                before = covered
            end
            covered = 1 - .5 * s * left * left
            local n = last - first - 1
            field[at + n] = field[at + n] + part * (covered - before)
            field[at + n + 1] = field[at + n + 1] + part * (1 - covered)
        end
        x = after
    end
end

-- A contour, k points of the picture for each unit, from (ox, oy) on. Bends become so many straight pieces that nobody sees them.
local function fill(contour, ox, oy, k, wide)
    local n = #contour
    local px, py = ox + contour[1] * k, oy - contour[2] * k                        -- a contour begins on the line
    local cx, cy
    local function to(x, y)
        if not cx then
            edge(px, py, x, y, wide)
        else
            local ax, ay = px - 2 * cx + x, py - 2 * cy + y
            local pieces = math.ceil(math.sqrt((math.abs(ax) + math.abs(ay)) * 1.8))
            local bx, by, lx, ly = 2 * (cx - px), 2 * (cy - py), px, py
            for i = 1, pieces - 1 do
                local t = i / pieces
                local qx, qy = (ax * t + bx) * t + px, (ay * t + by) * t + py
                edge(lx, ly, qx, qy, wide)
                lx, ly = qx, qy
            end
            edge(lx, ly, x, y, wide)
        end
        px, py, cx, cy = x, y, nil, nil
    end
    for i = 4, n, 3 do
        local x, y = ox + contour[i] * k, oy - contour[i + 1] * k
        if contour[i + 2] then
            to(x, y)
        else
            if cx then to((cx + x) / 2, (cy + y) / 2) end                            -- two points beside the line: one on it lies between them
            cx, cy = x, y
        end
    end
    to(ox + contour[1] * k, oy - contour[2] * k)
end

-- The plastic --------------------------------------------------------------------------------------------------------------------

local function pixel(r, g, b) return string.char(b // 1 | 0, g // 1 | 0, r // 1 | 0, 255) end                 -- the game wants blue, green, red, alpha

-- How bright the empty plastic is, band by band, one byte for each cell: 0 to STEPS. It is the same in every colour, so it is worked out only once.
-- The lamps are in the middle, towards the ends it gets darker, and it is not quite even.
local shades = {}
local function shadesOf(name, level, pause)
    local known = shades[name .. level]
    if known then return known end
    local wide, high = Paint.size(name, level)
    local cell = level < 3 and 2 or 1                  -- so many points have the same shade
    local across, sudden = wide // cell, Shapes[name].ends
    known = { cell = cell }
    local ends, wave, cosine, sine = {}, {}, {}, {}
    for x = 1, across do
        local u = (x - .5) / across
        ends[x], wave[x], cosine[x], sine[x] = 1 - .62 * math.abs(2 * u - 1) ^ sudden, .035 * math.sin(u * 19 + 1), math.cos(u * 7), math.sin(u * 7)
    end
    for band = 1, high // cell do
        local v = (band - .5) * cell / high
        local down, c, s = 1 - .42 * math.abs(2 * v - 1) ^ 2.6, math.cos(v * 5), math.sin(v * 5)
        local steps = {}
        for x = 1, across do
            local step = (ends[x] * down + wave[x] * (c * cosine[x] - s * sine[x])) * STEPS // 1 | 0
            steps[x] = step < 0 and 0 or step > STEPS and STEPS or step
        end
        for x = 1, across, 100 do steps[x // 100 + 1] = string.char(table.unpack(steps, x, math.min(x + 99, across))) end
        known[band] = table.concat(steps, '', 1, (across + 99) // 100)
        if band % 16 == 0 and level == 0 then pause() end
    end
    shades[name .. level] = known
    return known
end

-- For each shade of the plastic: the plastic itself, a letter there, and what lies between the two. Everything is made when it is needed.
local function palette(sign, bright, cell)
    local face, ink = Colours[sign.colour].face, Colours[sign.letters].ink
    local function mixed(share, times)
        return function(row, step)
            local s = (.40 + .60 * (type(step) == 'string' and step:byte() or step) / STEPS) * bright
            row[step] = pixel((face[1] + (ink[1] - face[1]) * share) * s, (face[2] + (ink[2] - face[2]) * share) * s, (face[3] + (ink[3] - face[3]) * share) * s):rep(times)
            return row[step]
        end
    end
    local out = { face = setmetatable({}, { __index = mixed(0, cell) }), ink = setmetatable({}, { __index = mixed(1, cell) }), between = {} }
    for soft = 1, SOFT - 1 do out.between[soft] = setmetatable({}, { __index = mixed(soft / SOFT, 1) }) end
    return out
end

-- The empty sign in its colours, band by band: plastic = a row of it, letters = the same row in the colour of the letters. While somebody writes, it stays the same:
-- the last one of each size is kept.
local empty = {}
local function plastic(sign, level, bright, pause)
    local key = ('%s %s %s %.3f'):format(sign.shape, sign.colour, sign.letters, bright)
    if empty[level] and empty[level].key == key then return empty[level] end
    local steps = shadesOf(sign.shape, level, pause)
    local colours = palette(sign, bright, steps.cell)
    local function row(kind) return function(rows, band) rows[band] = steps[band]:gsub('.', colours[kind]) return rows[band] end end
    empty[level] = {
        key = key, cell = steps.cell, steps = steps, between = colours.between,
        plastic = setmetatable({}, { __index = row('face') }), letters = setmetatable({}, { __index = row('ink') }),
    }
    return empty[level]
end

-- The picture --------------------------------------------------------------------------------------------------------------------

function Paint.size(name, level)
    local shape, share = Shapes[name], Paint.SHARES[level]
    return shape.across * share // 1 | 0, shape.down * share // 1 | 0
end

local function nothing() end

-- The bytes for one of the four pictures of this sign. bright = 1 or less. gap = zeros for the end of each row, because some graphics cards want longer rows.
-- pause: is called now and then, so that a large picture can be spread over several frames of the game. Only one picture at a time.
function Paint.bytes(sign, level, bright, gap, pause)
    gap, pause = gap or '', pause or nothing
    local shape, wide, high = Shapes[sign.shape], Paint.size(sign.shape, level)
    local scale, face, found = shape.scale * wide / shape.across, plastic(sign, level, bright or 1, pause), layout(sign)

    -- Fill the letters.
    local spans, work = {}, 0                          -- [row] = { first, last } point that may be covered
    if found and #found.lines > 0 then
        for n = #field + 1, (wide + 2) * high do field[n] = 0.0 end
        local k = found.high / 1000 * scale
        for _, line in ipairs(found.lines) do
            local ox, oy = (shape.room.x + line.x) * scale, high - (shape.room.y + line.y) * scale
            for _, place in ipairs(line.places) do
                for _, contour in ipairs(place[2].contours) do fill(contour, ox + place[1] * k, oy, k, wide) end
                work = work + 1
                if work % 5 == 0 and level < 2 then pause() end
            end
            local from, to = math.max(0, (ox - 1) // 1 | 0), math.min(wide - 1, math.ceil(ox + line.wide * k) + 1)
            for y = math.max(0, (oy - line.up * k - 1) // 1 | 0), math.min(high - 1, math.ceil(oy - line.down * k)) do
                local span = spans[y]
                spans[y] = span and { math.min(span[1], from), math.max(span[2], to) } or { from, to }
            end
        end
    end

    -- Row by row: plastic, letter, and between them what is covered in part.
    local out, n, cell, between, filled = {}, 0, face.cell, face.between, 0
    for y = 0, high - 1 do
        local band, span = y // cell + 1, spans[y]
        local back = face.plastic[band]
        if not span then
            n = n + 1
            out[n] = back
        else
            local front, steps = face.letters[band], face.steps[band]
            local row, from, last, sum, cover = y * wide + 1, 0, span[2], 0.0, 0
            for x = span[1], last do
                local change = field[row + x]
                if change ~= 0 then
                    if x > from then
                        n = n + 1
                        if cover == 0 then out[n] = back:sub(from * 4 + 1, x * 4)
                        elseif cover == SOFT then out[n] = front:sub(from * 4 + 1, x * 4)
                        elseif x == from + 1 then out[n] = between[cover][steps:byte(from // cell + 1)]
                        else
                            local mixed = between[cover]
                            for q = from, x - 1 do
                                out[n] = mixed[steps:byte(q // cell + 1)]
                                n = n + 1
                            end
                            n = n - 1
                        end
                        from = x
                    end
                    field[row + x], sum = 0.0, sum + change
                    cover = ((sum < 0 and -sum or sum) * SOFT + .5) // 1 | 0
                    if cover > SOFT then cover = SOFT end
                end
            end
            n = n + 1
            out[n] = back:sub(from * 4 + 1)            -- behind the last letter everything is plastic again
            filled = filled + 1
            if filled % 40 == 0 and level < 2 then pause() end
        end
        n = n + 1
        out[n] = gap
    end
    return table.concat(out)
end
