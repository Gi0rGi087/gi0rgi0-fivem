-- From a text to the points of light on the panel. No natives here: the server uses it to check that a text fits, the game to draw it.
-- A field is a list of 48 rows, each a text of 96 signs: '0' = dark, 'a' amber, 'w' white, 'r' red, 'g' green.

Picture = { WIDE = 96, HIGH = 48, POINT = 6 }          -- LEDs across and down; pixels of one LED

local WIDE, HIGH = Picture.WIDE, Picture.HIGH
local SIZES = { 32, 28, 24, 22, 20, 18, 16, 14, 12 }
local COLOURS = { amber = 'a', white = 'w', red = 'r', green = 'g' }
local LIGHT = { a = { 255, 150, 12 }, w = { 255, 244, 224 }, r = { 255, 38, 22 }, g = { 40, 255, 96 } }
local ARROWS = { left = true, right = true, both = true, up = true, run_left = true, run_right = true }

-- Letters ----------------------------------------------------------------------------------------------------------------------

local SIX_BITS, VALUE = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz+/', {}
for i = 1, 64 do VALUE[SIX_BITS:byte(i)] = i - 1 end

local ready = {}                                       -- letters that were needed before

-- A letter of one size: { width, height, top (0 = the upper edge of a capital, less = above it), rows }
local function letter(size, code)
    local font = Letters[size]
    ready[size] = ready[size] or {}
    local known = ready[size][code]
    if known then return known end

    local packed = font[code]
    if not packed then return nil end
    local wide, high, top = VALUE[packed:byte(1)], VALUE[packed:byte(2)], VALUE[packed:byte(3)] - 16
    local bits = {}
    for i = 4, #packed do
        local six = VALUE[packed:byte(i)]
        for b = 5, 0, -1 do bits[#bits + 1] = six >> b & 1 end
    end
    local rows = {}
    for y = 1, high do rows[y] = table.concat(bits, '', (y - 1) * wide + 1, y * wide) end
    known = { wide = wide, high = high, top = top, rows = rows }
    ready[size][code] = known
    return known
end

local function gapOf(size) return size >= 16 and 2 or 1 end
local SPACE = { [32] = 7, [28] = 6, [24] = 5, [22] = 4, [20] = 4, [18] = 4, [16] = 3, [14] = 3, [12] = 2 }

-- What is left of a text that somebody has typed: capitals that the sign has, single spaces, not more than `most` signs.
function Picture.clean(text, most)
    if type(text) ~= 'string' then return '' end
    local out, space = {}, false
    local at = 1
    while at <= #text and #out < most do
        local ok, code = pcall(utf8.codepoint, text, at)
        if ok then
            code = Letters.small[code] or code
            if Letters[SIZES[1]][code] then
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

local function measure(size, codes)
    local wide, up, down, gap = 0, 0, 0, gapOf(size)
    for i, code in ipairs(codes) do
        if code == 32 then
            wide = wide + SPACE[size]
        else
            local l = letter(size, code)
            if l then
                wide = wide + l.wide
                up = math.max(up, -l.top)
                down = math.max(down, l.top + l.high - Letters[size].capital)
            end
        end
        if i < #codes then wide = wide + gap end
    end
    return wide, up, down
end

-- The largest size in which these lines fit into a room of so many LEDs.
local function fit(lines, room)
    local worst
    for _, size in ipairs(SIZES) do
        local capital, up, down, first, last, tooLong = Letters[size].capital, 0, 0, 0, 0, nil
        for n, line in ipairs(lines) do
            local wide, u, d = measure(size, line)
            if wide > room - (size >= 16 and 4 or 0) and not tooLong then tooLong = n end      -- large letters keep off the edge
            if n == 1 then first = u end
            if n == #lines then last = d end
            if n > 1 then up = math.max(up, u) end
            if n < #lines then down = math.max(down, d) end
        end
        local between = capital >= 14 and 4 or capital > 9 and 3 or 2
        local step = capital + up + down + (up > 0 and between - 1 or between)
        local high = (#lines - 1) * step + capital
        if not tooLong and high + first + last <= HIGH - 2 then
            local top = (HIGH - high) // 2
            top = math.max(1 + first, math.min(top, HIGH - 1 - last - high))
            return { size = size, top = top, step = step }
        end
        worst = tooLong
    end
    return nil, worst
end

local function linesOf(page)
    local lines, number = {}, {}
    for n = 1, 3 do
        local text = page.lines and page.lines[n]
        if type(text) == 'string' and text:find('%S') then
            local codes = {}
            for _, code in utf8.codes(text) do codes[#codes + 1] = code end
            lines[#lines + 1], number[#number + 1] = codes, n
        end
    end
    return lines, number
end

-- Where the arrow and the text stand: { arrow = box or nil, second = box of the other arrow, left, room }
local function rooms(arrow, hasText)
    if not arrow then return { left = 0, room = WIDE } end
    if not hasText then
        local wide = arrow == 'up' and 40 or 84
        return { arrow = { (WIDE - wide) // 2, 4, wide, HIGH - 8 } }
    end
    if arrow == 'both' then
        return { arrow = { 2, 12, 17, 24 }, second = { WIDE - 19, 12, 17, 24 }, left = 22, room = WIDE - 44 }
    end
    local atRight = arrow == 'right' or arrow == 'run_right'
    local runs = arrow == 'run_left' or arrow == 'run_right'
    return { arrow = { atRight and WIDE - 28 or 1, runs and 14 or 9, 27, runs and 20 or 30 }, left = atRight and 1 or 32, room = WIDE - 33 }
end

-- true, or false and the number of the line that is too long
function Picture.fits(page)
    local lines, number = linesOf(page)
    if #lines == 0 then return true end
    local found, worst = fit(lines, rooms(ARROWS[page.arrow] and page.arrow, true).room)
    if found then return true end
    return false, number[worst or #lines]
end

-- Arrows -----------------------------------------------------------------------------------------------------------------------

-- u runs along the arrow from its end (0) to its tip (1), v across it from -1 to 1.
local function solidArrow(u, v)
    if u < .56 then return math.abs(v) <= .34 end
    return math.abs(v) <= (1 - u) / .44
end

local function twoWayArrow(u, v)
    if u < .5 then u = 1 - u end
    if u < .74 then return math.abs(v) <= .34 end
    return math.abs(v) <= (1 - u) / .26
end

local function put(grid, box, sign, inside)
    local x0, y0, wide, high = table.unpack(box)
    for y = 0, high - 1 do
        for x = 0, wide - 1 do
            if inside((x + .5) / wide, (y + .5) / high * 2 - 1) then grid[y0 + y][x0 + x] = sign end
        end
    end
end

-- Three angles, one after the other
local function angles(grid, box, sign, step, toRight)
    local x0, y0, wide, high = table.unpack(box)
    local third = wide // 3
    for n = 1, 3 do
        if n <= step then
            put(grid, { x0 + (toRight and n - 1 or 3 - n) * third, y0, third, high }, sign, function(u, v)
                if not toRight then u = 1 - u end
                local front = (1 - math.abs(v)) * .58
                return u >= front and u <= front + .40
            end)
        end
    end
end

local function drawArrow(grid, place, arrow, sign, step)
    if arrow == 'run_left' or arrow == 'run_right' then return angles(grid, place.arrow, sign, step, arrow == 'run_right') end
    local function turned(shape, how) return function(u, v) if how == 'left' then return shape(1 - u, v) end return shape(u, v) end end
    if arrow == 'up' then
        put(grid, place.arrow, sign, function(u, v) return solidArrow((1 - v) / 2, u * 2 - 1) end)
    elseif arrow == 'both' and not place.second then
        put(grid, place.arrow, sign, twoWayArrow)
    elseif arrow == 'both' then
        put(grid, place.arrow, sign, turned(solidArrow, 'left'))
        put(grid, place.second, sign, solidArrow)
    else
        put(grid, place.arrow, sign, turned(solidArrow, arrow))
    end
end

-- How many pictures the page has: four if its arrow runs, otherwise one.
function Picture.steps(page) return (page.arrow == 'run_left' or page.arrow == 'run_right') and 4 or 1 end

-- The field ----------------------------------------------------------------------------------------------------------------------

function Picture.field(page, step)
    local sign = COLOURS[page.colour] or 'a'
    local arrow = ARROWS[page.arrow] and page.arrow
    local lines = linesOf(page)
    local place = rooms(arrow, #lines > 0)
    local grid = {}
    for y = 0, HIGH - 1 do
        local row = {}
        for x = 0, WIDE - 1 do row[x] = '0' end
        grid[y] = row
    end

    if arrow then drawArrow(grid, place, arrow, sign, step or 0) end

    local found = #lines > 0 and fit(lines, place.room)
    if found then
        for n, line in ipairs(lines) do
            local x = place.left + (place.room - measure(found.size, line)) // 2
            local top = found.top + (n - 1) * found.step
            for _, code in ipairs(line) do
                local l = code ~= 32 and letter(found.size, code)
                if l then
                    for y, bits in ipairs(l.rows) do
                        local row = grid[top + l.top + y - 1]
                        if row then
                            for i = 1, l.wide do
                                if bits:byte(i) == 49 and row[x + i - 1] then row[x + i - 1] = sign end
                            end
                        end
                    end
                end
                x = x + (code == 32 and SPACE[found.size] or l and l.wide or 0) + gapOf(found.size)
            end
        end
    end

    local out = {}
    for y = 0, HIGH - 1 do out[y + 1] = table.concat(grid[y], '', 0, WIDE - 1) end
    return out
end

-- All LEDs on, for the moment when a sign is switched on
function Picture.full(colour)
    local row, out = (COLOURS[colour] or 'a'):rep(WIDE), {}
    for y = 1, HIGH do out[y] = row end
    return out
end

-- Pixels -------------------------------------------------------------------------------------------------------------------------

local function pixel(colour, share)
    local function part(v) return math.floor(math.max(0, math.min(255, v * share)) + .5) end
    return string.char(part(colour[3]), part(colour[2]), part(colour[1]), 255)      -- the game wants blue, green, red, alpha
end

-- One LED as rows of pixels. Near by: a round light with a soft edge. From afar the dark gaps would eat the letters: full squares.
local function patterns(near, bright)
    local size, out = Picture.POINT, {}
    for y = 1, size do
        local row = {}
        for sign, colour in pairs(LIGHT) do
            local line = {}
            for x = 1, size do
                local dx, dy = (x - .5) / size * 2 - 1, (y - .5) / size * 2 - 1
                local share = near and math.max(.10, math.min(1, (1.04 - math.sqrt(dx * dx + dy * dy)) / .36)) or 1
                line[x] = pixel(colour, share * bright)
            end
            row[sign] = table.concat(line)
        end
        local line = {}
        for x = 1, size do
            local dx, dy = (x - .5) / size * 2 - 1, (y - .5) / size * 2 - 1
            line[x] = pixel({ 15, 15, 16 }, (near and dx * dx + dy * dy > .8 and .35 or near and 1 or .6) * bright)
        end
        row['0'] = table.concat(line)
        out[y] = row
    end
    return out
end

local made = {}

function Picture.bytes(field, near, bright)
    local key = (near and 'n' or 'f') .. math.floor(bright * 100 + .5)
    local pattern = made[key]
    if not pattern then
        pattern = patterns(near, bright)
        made[key] = pattern
    end

    local out, same, n = {}, {}, 0
    for y = 1, HIGH do
        local row = field[y]
        local block = same[row]                        -- many rows are alike, the dark ones above all
        if not block then
            local lines = {}
            for i = 1, Picture.POINT do lines[i] = row:gsub('.', pattern[i]) end
            block = table.concat(lines)
            same[row] = block
        end
        n = n + 1
        out[n] = block
    end
    return table.concat(out)
end
