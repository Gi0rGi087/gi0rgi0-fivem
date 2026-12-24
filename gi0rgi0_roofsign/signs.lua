-- The three shapes, the colours, and what may stand on a sign. Server and game share this file.
-- The numbers of the shapes come from the 3D objects (assets/roofsign/objects.py). They only change together with those.

-- across, down: points of the full picture. scale: points for each metre of plastic. ends: how suddenly it gets darker towards the ends.
-- room: where letters may stand, in metres from the lower left corner of the picture: its middle, its size, and the highest capital.
-- feet: how far the magnets are from the middle, across the car and along it. bottom: places of the bottom (across, along) and how high it is there.
Shapes = {
    classic = {
        across = 672, down = 192, scale = 896, ends = 4.0, room = { x = .375, y = .0847, wide = .535, high = .138, most = .118 }, feet = { .205, .048 },
        bottom = { { 0.0, 0.0, .0125 }, { -.10, 0.0, .0125 }, { .10, 0.0, .0125 }, { -.31, 0.0, .018 }, { .31, 0.0, .018 }, { 0.0, .09, .018 }, { 0.0, -.09, .018 } },
    },
    wedge = {
        across = 704, down = 288, scale = 800, ends = 5.0, room = { x = .440, y = .1717, wide = .655, high = .245, most = .180 }, feet = { .300, .092 },
        bottom = { { 0.0, 0.0, .018 }, { -.15, 0.0, .018 }, { .15, 0.0, .018 }, { -.37, 0.0, .018 }, { .37, 0.0, .018 }, { 0.0, .13, .018 }, { 0.0, -.13, .018 } },
    },
    wide = {
        across = 896, down = 160, scale = 800, ends = 6.0, room = { x = .560, y = .1000, wide = 1.045, high = .152, most = .138 }, feet = { .300, .040 },
        bottom = { { 0.0, 0.0, .042 }, { -.25, 0.0, .018 }, { .25, 0.0, .018 }, { -.52, 0.0, .042 }, { .52, 0.0, .042 } },
    },
}

-- face: the plastic. ink: letters in this colour, a little brighter. Red, green, blue.
Colours = {
    white = { face = { 244, 241, 230 }, ink = { 250, 248, 240 } },
    yellow = { face = { 247, 194, 22 }, ink = { 255, 210, 30 } },
    orange = { face = { 240, 112, 16 }, ink = { 250, 120, 20 } },
    red = { face = { 200, 26, 22 }, ink = { 204, 24, 20 } },
    pink = { face = { 236, 92, 150 }, ink = { 236, 80, 144 } },
    green = { face = { 24, 142, 66 }, ink = { 20, 140, 60 } },
    blue = { face = { 26, 84, 190 }, ink = { 24, 80, 190 } },
    black = { face = { 22, 22, 24 }, ink = { 17, 16, 15 } },
}

-- What may stand on a sign. The player's game and the server read every sign by the same rules, but only the server's answer counts.
-- A sign is { shape = 'classic', lines = { 'TAXI' }, colour = 'yellow', letters = 'black' }.

Signs = {
    LETTERS = 24,                                      -- in one line
    SHAPES = { 'classic', 'wedge', 'wide' },
    COLOURS = { 'white', 'yellow', 'orange', 'red', 'pink', 'green', 'blue', 'black' },
}

-- Letters that one can read on each colour. They are taken when somebody wants letters in the colour of the sign itself.
local READABLE = { white = 'black', yellow = 'black', orange = 'black', red = 'white', pink = 'white', green = 'white', blue = 'white', black = 'yellow' }

-- The ready signs in the order of the panel. Their words are in texts.lua, in each language.
local READY = {
    { name = 'taxi', shape = 'classic', colour = 'yellow', letters = 'black' },
    { name = 'pizza', shape = 'wedge', colour = 'red', letters = 'white' },
    { name = 'school', shape = 'wide', colour = 'white', letters = 'black' },
    { name = 'delivery', shape = 'classic', colour = 'blue', letters = 'white' },
    { name = 'security', shape = 'wide', colour = 'black', letters = 'yellow' },
    { name = 'married', shape = 'wedge', colour = 'pink', letters = 'white' },
}

-- One line, whatever somebody has typed or sent, with at most so many letters. Never look at more than a line can need: a text without end must not keep the
-- server busy.
function Signs.clean(text, most)
    if type(text) == 'number' then text = tostring(text) end
    return type(text) == 'string' and Paint.clean(text:sub(1, 400), most or Signs.LETTERS) or ''
end

-- Shape and colours alone, without the words. before: a sign whose shape and colours count where nothing else is said.
function Signs.look(data, before)
    data, before = type(data) == 'table' and data or {}, before or {}
    local function one(value, list, other) return type(value) == 'string' and list[value:lower()] and value:lower() or other end
    local sign = { shape = one(data.shape, Shapes, before.shape or 'classic'), colour = one(data.colour or data.color, Colours, before.colour or 'yellow'), lines = {} }
    sign.letters = one(data.letters, Colours, before.letters)
    if not sign.letters or sign.letters == sign.colour then sign.letters = READABLE[sign.colour] end
    return sign
end

-- A sign out of whatever a game, another script, the settings or the store says, or nil and what is wrong with it: 'empty', or 'too_long' and the line.
-- lines: two texts, or one text that the sign cuts in two where that makes the letters larger. A | begins the second line. Nothing is left out without a word.
function Signs.read(data, before)
    local sign, typed = Signs.look(data, before), type(data) == 'table' and data.lines or nil
    if type(typed) == 'string' then
        local first, second = typed:sub(1, 400):match('^([^|]*)|(.*)$')
        if first then typed = { first, second } end
    end
    local number = {}                                  -- which of the two texts a line of the sign was: an empty one is left out
    if type(typed) == 'table' then
        for n = 1, 3 do
            local line = Signs.clean(typed[n], Signs.LETTERS + 1)
            if line ~= '' then
                if n == 3 or utf8.len(line) > Signs.LETTERS then return nil, 'too_long', math.min(n, 2) end
                sign.lines[#sign.lines + 1], number[#number + 1] = line, n
            end
        end
    else
        local text = Signs.clean(typed, 2 * Signs.LETTERS + 2)
        if text ~= '' then
            sign.lines = Paint.split(sign, text, Signs.LETTERS)
            if not sign.lines then return nil, 'too_long', 1 end
        end
    end
    if #sign.lines == 0 then return nil, 'empty' end
    local fits, line = Paint.fits(sign)
    if not fits then return nil, 'too_long', number[line] or 1 end
    return sign
end

-- Do they look the same?
function Signs.same(a, b)
    return a.shape == b.shape and a.colour == b.colour and a.letters == b.letters and #a.lines == #b.lines and a.lines[1] == b.lines[1] and a.lines[2] == b.lines[2]
end

-- The letters of a text, or of a list of texts, that the sign does not have, one after the other: PHỞ 24 loses its Ở. Not the ones that nobody sees:
-- the second half of an emoji, for example.
function Signs.missing(value)
    local out, seen = {}, {}
    local function look(text)
        text = type(text) == 'number' and tostring(text) or type(text) == 'string' and text or ''
        for _, code in utf8.codes(utf8.len(text) and text or '') do
            local hidden = code <= 32 or code == 160 or code >= 0x200B and code <= 0x200F or code >= 0xFE00 and code <= 0xFE0F
            if not hidden and not seen[code] and Paint.clean(utf8.char(code), 1) == '' then
                seen[code], out[#out + 1] = true, utf8.char(code)
            end
        end
    end
    if type(value) == 'table' then
        for _, text in ipairs(type(value.lines) == 'table' and value.lines or value.lines and { value.lines } or value) do look(text) end
    else
        look(value)
    end
    return table.concat(out, ', ')
end

-- The names in Config.Signs, in order. burger = false takes one away.
function Signs.names()
    local out = {}
    for name, value in pairs(type(Config.Signs) == 'table' and Config.Signs or {}) do if value then out[#out + 1] = name end end
    table.sort(out, function(a, b) return tostring(a) < tostring(b) end)
    return out
end

-- One of them: a text, or { 'one line', 'or two', shape = 'wedge', colour = 'red', letters = 'white' }. Or nil and why it cannot be used.
-- Without a name of its own, { { 'HOT DOGS' } }, its first line is the name.
function Signs.own(name, value)
    local data = type(value) == 'table' and { shape = value.shape, colour = value.colour or value.color, letters = value.letters, lines = value.lines or #value > 1 and value or value[1] } or { lines = value }
    local sign, why = Signs.read(data)
    if sign then sign.name = type(name) == 'string' and name:lower() or sign.lines[1]:lower() end
    return sign, why
end

-- All ready signs in this language: those of the owner first, by name, then ours. Each one has its name and can be asked for by it.
-- wrong(name, why, language) is called for each of our words that cannot be used in this language: the English ones stand there instead.
function Signs.ready(language, wrong)
    local own, out = type(Config.Signs) == 'table' and Config.Signs or {}, {}
    for _, name in ipairs(Signs.names()) do
        local sign = Signs.own(name, own[name])
        if sign then out[#out + 1] = sign end
    end
    language = Texts[language] and language or 'en'
    local words = type(Texts[language].ready) == 'table' and Texts[language].ready or {}
    for _, look in ipairs(READY) do
        if own[look.name] == nil then                  -- taxi = false: the owner does not want it, taxi = { ... }: he has his own
            local function read(lines)
                -- A longer word gets the longest sign, and if that is too short as well, two lines.
                local one, why = type(lines) == 'table' and #lines == 1 and lines[1] or nil, nil
                for _, try in ipairs({ { look.shape, lines }, { 'wide', lines }, { look.shape, one }, { 'wide', one } }) do
                    local sign, no = Signs.read({ shape = try[1], colour = look.colour, letters = look.letters, lines = try[2] })
                    if sign then return sign end
                    why = why or no
                end
                return nil, why
            end
            local sign, why = read(words[look.name])
            if not sign and words[look.name] ~= nil and wrong then wrong(look.name, why, language) end
            sign = sign or read(Texts.en.ready[look.name])
            if sign then
                sign.name = look.name
                out[#out + 1] = sign
            end
        end
    end
    return out
end
