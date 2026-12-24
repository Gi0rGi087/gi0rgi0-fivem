-- What is printed on a sign: the names of the kinds of petrol, and the name on the head. Letters are drawn from their outlines (letters.lua), as large as
-- the room allows. No natives here, and no browser: a name takes a few milliseconds, once, when the first sign comes near.
-- A canvas is a list of rows; each row knows its paper and, for every pixel, how much ink is on it (0 to 1).

Print = { WIDE = 192, HIGH = 128, HEAD_WIDE = 512, HEAD_HIGH = 256, SMALL = 4 }         -- the name of one row, the head, and how much smaller both are far away

local SIX_BITS, VALUE = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz+/', {}
for i = 1, 64 do VALUE[SIX_BITS:byte(i)] = i - 1 end
local CAPITAL, FINE = 1000, 4                          -- units from the foot of a capital to its head; lines that we look at in every row of pixels
local INK, DARK, GREY = { 255, 255, 255 }, { 23, 24, 26 }, { 58, 61, 67 }

-- Letters ----------------------------------------------------------------------------------------------------------------------

local ready = {}

-- A letter as { wide, left, right, low, high, outlines = { { x, y, x, y, ... } } }, or nothing if we do not have it.
local function letter(code)
    if ready[code] ~= nil then return ready[code] or nil end
    local packed, at = Letters[code], 1
    if type(packed) ~= 'string' then
        ready[code] = false
        return nil
    end
    local function number()
        at = at + 2
        return VALUE[packed:byte(at - 2)] * 64 + VALUE[packed:byte(at - 1)]
    end
    local it = { wide = number(), left = math.huge, right = -math.huge, low = math.huge, high = -math.huge, outlines = {} }
    while at < #packed do
        local outline = {}
        for n = 1, number() do
            local x, y = number() - CAPITAL, number() - CAPITAL
            outline[2 * n - 1], outline[2 * n] = x, y
            it.left, it.right, it.low, it.high = math.min(it.left, x), math.max(it.right, x), math.min(it.low, y), math.max(it.high, y)
        end
        it.outlines[#it.outlines + 1] = outline
    end
    ready[code] = it
    return it
end

-- What is left of a text that an owner has written: capitals that we have, single spaces. With `small`, small letters stay what they are: kWh.
function Print.clean(text, small)
    if type(text) == 'number' then text = tostring(text) end
    if type(text) ~= 'string' then return '' end
    local out, space, at = {}, false, 1
    while at <= #text and #out < 60 do
        local ok, code = pcall(utf8.codepoint, text, at)
        if ok then
            if not (small and letter(code)) then code = Letters.small[code] or code end
            if letter(code) then
                if space and #out > 0 then out[#out + 1] = ' ' end
                space, out[#out + 1] = false, utf8.char(code)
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

-- How much room a text takes, in units: from its first to its last ink, below and above the line.
local function measure(text)
    local pen, left, right, low, high = 0, nil, 0, 0, CAPITAL
    for _, code in utf8.codes(text) do
        local it = letter(code)
        if it then
            left = left or it.left
            right, low, high = pen + it.right, math.min(low, it.low), math.max(high, it.high)
        end
        pen = pen + (it and it.wide or Letters.space)
    end
    return { left = left or 0, wide = right - (left or 0), low = low, high = high }
end

-- Drawing ----------------------------------------------------------------------------------------------------------------------

-- 'A5121B' or '#a5121b' as three numbers. Anything else is grey.
local function colour(text)
    local red, green, blue = tostring(text):match('^#?(%x%x)(%x%x)(%x%x)$')
    if not red then return GREY end
    return { tonumber(red, 16), tonumber(green, 16), tonumber(blue, 16) }
end

local function mix(a, b, share) return { a[1] + (b[1] - a[1]) * share, a[2] + (b[2] - a[2]) * share, a[3] + (b[3] - a[3]) * share } end

function Print.canvas(wide, high, paper, ink)
    local canvas = { wide = wide, high = high, ink = type(ink) == 'table' and ink or colour(ink), paper = {} }
    for y = 1, high do
        local row = {}
        for x = 1, wide do row[x] = 0.0 end
        canvas[y], canvas.paper[y] = row, colour(paper)
    end
    return canvas
end

-- Ink from a to b in one of the lines of a row of pixels, also on a part of a pixel.
local function fill(row, wide, a, b)
    a, b = math.max(a, 0), math.min(b, wide)
    if b <= a then return end
    local first, last, share = math.floor(a), math.floor(b), 1 / FINE
    if first == last then
        row[first + 1] = row[first + 1] + (b - a) * share
        return
    end
    row[first + 1] = row[first + 1] + (first + 1 - a) * share
    for x = first + 2, last do row[x] = row[x] + share end
    if last < wide then row[last + 1] = row[last + 1] + (b - last) * share end
end

-- x: where the first letter begins, base: the line on which the letters stand, high: of a capital. All in pixels.
function Print.text(canvas, text, x, base, high)
    local k = high / CAPITAL
    for _, code in utf8.codes(text) do
        local it, cuts = letter(code), {}
        for _, outline in ipairs(it and it.outlines or {}) do
            local n = #outline
            local x1, y1 = x + outline[n - 1] * k, (base - outline[n] * k) * FINE
            for i = 1, n, 2 do
                local x2, y2 = x + outline[i] * k, (base - outline[i + 1] * k) * FINE
                if y1 ~= y2 then                       -- where does this edge cut the lines?
                    local top, bottom = math.min(y1, y2), math.max(y1, y2)
                    local slope = (x2 - x1) / (y2 - y1)
                    for line = math.max(0, math.ceil(top - .5)), math.min(canvas.high * FINE, math.ceil(bottom - .5)) - 1 do
                        local cut = cuts[line]
                        if not cut then
                            cut = {}
                            cuts[line] = cut
                        end
                        cut[#cut + 1] = x1 + (line + .5 - y1) * slope
                    end
                end
                x1, y1 = x2, y2
            end
        end
        for line, cut in pairs(cuts) do
            table.sort(cut)
            for i = 1, #cut - 1, 2 do fill(canvas[line // FINE + 1], canvas.wide, cut[i], cut[i + 1]) end
        end
        x = x + (it and it.wide or Letters.space) * k
    end
end

-- The canvas as rows of pixels (blue, green, red, alpha). shrink: so many pixels each way become one. bright: 1 or nothing = as it is, less = darker.
function Print.rows(canvas, shrink, bright)
    local out, SHADES = {}, 15
    bright = bright or 1
    for y = 1, canvas.high, shrink do
        local paper, shades, line = canvas.paper[y + shrink // 2] or canvas.paper[y], {}, {}
        for n = 0, SHADES do
            local c = mix(paper, canvas.ink, n / SHADES)
            shades[n] = string.char(math.floor(c[3] * bright + .5), math.floor(c[2] * bright + .5), math.floor(c[1] * bright + .5), 255)
        end
        for x = 1, canvas.wide, shrink do
            local share = canvas[y][x]
            if shrink > 1 then
                share = 0
                for j = y, y + shrink - 1 do
                    local row = canvas[j]
                    for i = x, x + shrink - 1 do share = share + row[i] end
                end
                share = share / shrink ^ 2
            end
            line[#line + 1] = shades[math.floor(math.min(1, share) * SHADES + .5)]
        end
        out[#out + 1] = table.concat(line)
    end
    return out
end

-- Layout -----------------------------------------------------------------------------------------------------------------------

local GAP = 260                                        -- units between two lines

-- The largest size in which these lines fit into a room, and not larger than `most`.
local function size(lines, wide, high, most)
    local tall, widest = GAP * (#lines - 1), 1
    for _, line in ipairs(lines) do tall, widest = tall + line.high - line.low, math.max(widest, line.wide) end
    return math.min(most, wide * CAPITAL / widest, high * CAPITAL / tall), tall
end

-- Writes a text into the middle of a room, in one line, or in two where that makes it clearly larger.
local function write(canvas, text, left, top, wide, high, most)
    local lines = { measure(text) }
    lines[1].text = text
    local best, tall = size(lines, wide, high, most)
    for at in text:gmatch('() ') do
        local two = { measure(text:sub(1, at - 1)), measure(text:sub(at + 1)) }
        two[1].text, two[2].text = text:sub(1, at - 1), text:sub(at + 1)
        local s, t = size(two, wide, high, most)
        if s > best * 1.15 or #lines == 2 and s > best then lines, best, tall = two, s, t end
    end
    local k = best / CAPITAL
    local y = top + (high - tall * k) / 2
    for _, line in ipairs(lines) do
        Print.text(canvas, line.text, left + (wide - line.wide * k) / 2 - line.left * k, y + line.high * k, best)
        y = y + (line.high - line.low + GAP) * k
    end
end

-- White letters, or dark ones if the paper is light.
local function inkFor(paper)
    local c = colour(paper)
    return .3 * c[1] + .59 * c[2] + .11 * c[3] > 165 and DARK or INK
end

-- The name of one row, with the unit in small letters below it.
function Print.label(name, unit, paper)
    local canvas = Print.canvas(Print.WIDE, Print.HIGH, paper, inkFor(paper))
    local below = Print.clean(unit, true)
    write(canvas, Print.clean(name), 10, 10, Print.WIDE - 20, Print.HIGH - (below ~= '' and 52 or 20), 58)
    if below ~= '' then write(canvas, below, 14, Print.HIGH - 31, Print.WIDE - 28, 22, 17) end
    return canvas
end

-- The head with a name in the place of our picture: the same dusk, and the three stripes of the road below it.
function Print.head(name, paper)
    local wide, high, dusk = Print.HEAD_WIDE, Print.HEAD_HIGH, colour(paper)
    local canvas = Print.canvas(wide, high, paper, inkFor(paper))
    for y = 1, high do canvas.paper[y] = mix(mix(dusk, { 0, 0, 0 }, .45), dusk, y / high) end
    for n, stripe in ipairs({ { 255, 178, 26 }, { 255, 106, 31 }, { 232, 49, 122 } }) do
        for y = 160 + n * 22, 173 + n * 22 do canvas.paper[y] = stripe end
    end
    write(canvas, Print.clean(name), 28, 16, wide - 56, 152, 118)
    return canvas
end
