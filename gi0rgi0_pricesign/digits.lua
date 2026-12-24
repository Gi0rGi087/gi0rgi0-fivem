-- From a price to the points of light in the window of a sign. No natives here: the game only puts the result on the sign.
-- One row has four places. A digit is 8 LEDs wide and 14 high, made of seven bars, as on real signs, and every place has a point of its own.
-- A row is a list of 16 lines, each a text of 48 signs: ' ' = nothing, '0' = a dark LED, 'a' amber, 'w' white, 'r' red, 'g' green.

Digits = { WIDE = 48, HIGH = 16, ROWS = 4, LOOKS = { 8, 3, 1 } }              -- LOOKS: pixels of one LED near by, farther off and far away

local PLACES, PLACE = 4, 12                            -- places in a row, and how many LEDs wide each is with its point
local BARS = { ['0'] = 'abcdef', ['1'] = 'bc', ['2'] = 'abdeg', ['3'] = 'abcdg', ['4'] = 'bcfg', ['5'] = 'acdfg', ['6'] = 'acdefg', ['7'] = 'abc', ['8'] = 'abcdefg', ['9'] = 'abcdfg', ['-'] = 'g' }
local COLOURS = { amber = 'a', white = 'w', red = 'r', green = 'g' }
local LIGHT = { a = { 255, 150, 12 }, w = { 255, 244, 224 }, r = { 255, 48, 30 }, g = { 40, 255, 96 } }

-- Which bars an LED belongs to. a is the upper one, then on clockwise, g the one in the middle.
local function bars(x, y)
    local out = ''
    if x >= 1 and x <= 6 then out = y <= 1 and 'a' or y >= 12 and 'd' or (y == 6 or y == 7) and 'g' or '' end
    if x >= 6 then out = out .. (y >= 1 and y <= 6 and 'b' or y >= 7 and y <= 12 and 'c' or '') end
    if x <= 1 then out = out .. (y >= 1 and y <= 6 and 'f' or y >= 7 and y <= 12 and 'e' or '') end
    return out
end

local ready = {}                                       -- one place as 16 lines, for each digit, point and colour that was needed before

local function place(digit, point, colour)
    local key = digit .. (point and '.' or '') .. colour
    if ready[key] then return ready[key] end
    local lines, lit = {}, BARS[digit] or ''
    for y = -1, 14 do
        local line = ' '
        for x = 0, 7 do
            local its = bars(x, y)
            line = line .. (its == '' and ' ' or lit:find('[' .. its .. ']') and colour or '0')
        end
        local dot = (y == 12 or y == 13) and (point and colour or '0') or ' '
        lines[y + 2] = line .. ' ' .. dot .. dot
    end
    ready[key] = lines
    return lines
end

-- A price as text ('1.99', '250', '----') becomes a row of LEDs, with its last digit at the right.
function Digits.row(price, colour)
    local places, sign, out = {}, COLOURS[colour] or 'r', {}
    for digit, point in price:gmatch('([%d%-])(%.?)') do places[#places + 1] = place(digit, point ~= '', sign) end
    for y = 1, Digits.HIGH do
        local line = {}
        for n = 1, PLACES do line[n] = (places[#places - PLACES + n] or place('', false, sign))[y] end
        out[y] = table.concat(line)
    end
    return out
end

-- Pixels -------------------------------------------------------------------------------------------------------------------------

local function pixel(colour, share)
    local function part(v) return math.floor(math.max(0, math.min(255, v * share)) + .5) end
    return string.char(part(colour[3]), part(colour[2]), part(colour[1]), 255)      -- the game wants blue, green, red, alpha
end

-- One LED as rows of pixels. Near by a round light with a soft edge. Farther off the dark gaps would eat the digits: full squares, and nothing of the dark ones.
local function patterns(size, bright)
    local out, near = {}, size >= 6
    local ground, dark = pixel({ 6, 6, 7 }, 1), near and { 30, 30, 32 }
    for y = 1, size do
        local row = { [' '] = ground:rep(size), ['0'] = ground:rep(size) }
        local function line(colour, least)
            local points = {}
            for x = 1, size do
                local dx, dy = (x - .5) / size * 2 - 1, (y - .5) / size * 2 - 1
                points[x] = pixel(colour, near and math.max(least, math.min(1, (1.06 - math.sqrt(dx * dx + dy * dy)) / .36)) * bright or bright)
            end
            return table.concat(points)
        end
        for sign, colour in pairs(LIGHT) do row[sign] = line(colour, .10) end
        if dark then row['0'] = line(dark, .22) end
        out[y] = row
    end
    return out
end

local made = {}                                        -- they are needed again and again, and there are only a few

-- The picture for all four rows, as a list of rows of pixels. Fewer rows: the lower part stays dark. look: 1 to 3, see LOOKS. bright: 1 = day.
function Digits.picture(rows, look, bright)
    local size = Digits.LOOKS[look]
    local key = look .. '/' .. math.floor(bright * 100 + .5)
    local pattern = made[key] or patterns(size, bright)
    made[key] = pattern
    local empty, same, out = (' '):rep(Digits.WIDE), {}, {}
    for n = 1, Digits.ROWS do
        for y = 1, Digits.HIGH do
            local line = rows[n] and rows[n][y] or empty
            local drawn = same[line]                   -- most lines come several times
            if not drawn then
                drawn = {}
                for i = 1, size do drawn[i] = line:gsub('.', pattern[i]) end
                same[line] = drawn
            end
            for i = 1, size do out[#out + 1] = drawn[i] end
        end
    end
    return out
end
