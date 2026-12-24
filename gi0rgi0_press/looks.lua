-- Which name, colour and logo belong to a job (Config.Looks). The server picks the look when a press conference goes up, the games draw it.

Looks = {}

local PLAIN = { colour = '#262a33' }                   -- if the config says nothing that can be used. The page puts stars on it
local byName = {}                                      -- [name in small letters] = what the config says
for name, look in pairs(type(Config.Looks) == 'table' and Config.Looks or {}) do
    local small = type(name) == 'string' and name:lower()
    if small and (small ~= name or byName[small] == nil) then byName[small] = look end       -- "Police" is the owner's own, "police" came with the script
end

-- The look with this name, or the one it points to. Nothing if there is none.
function Looks.find(name)
    for _ = 1, 5 do
        if type(name) ~= 'string' then return nil end
        name = name:lower()
        if type(byName[name]) == 'table' then return name end
        name = byName[name]                            -- sheriff = 'police'
    end
end

-- The name of the look for this job. Whoever has none of his own gets that of "other".
function Looks.of(job) return Looks.find(job) or Looks.find('other') or 'other' end

local function word(value) return (type(value) == 'string' or type(value) == 'number') and value ~= '' and tostring(value) or nil end
local function file(value) return type(value) == 'string' and word(value:gsub('\\', '/'):gsub('^/?pictures/', '')) or nil end

-- '#1a2b3c', '1A2B3C' or '#abc' as six digits, or nothing.
function Looks.colour(value)
    local digits = type(value) == 'string' and value:match('^#?(%x+)$')
    if digits and #digits == 3 then digits = digits:gsub('.', '%0%0') end
    return digits and #digits == 6 and '#' .. digits:lower() or nil
end

-- White or black letters, whichever can be read better on this colour.
local function letters(colour)
    local red, green, blue = tonumber(colour:sub(2, 3), 16), tonumber(colour:sub(4, 5), 16), tonumber(colour:sub(6, 7), 16)
    return red * .299 + green * .587 + blue * .114 > 150 and '#16181d' or '#ffffff'
end

-- What the page needs to draw a look: every part is there or nil, and nothing else.
local function clean(look)
    look = type(look) == 'table' and look or PLAIN
    local colour = Looks.colour(look.colour or look.color) or PLAIN.colour
    return { name = word(look.name), colour = colour, letters = Looks.colour(look.letters) or letters(colour), logo = file(look.logo),
        wall = file(look.wall), lectern = file(look.lectern), flag = file(look.flag) }
end

-- The flag on the left: a look of its own, the name of one, or only a picture.
local function flag()
    local value = Config.Flag
    if type(value) ~= 'string' then return value end
    return byName[Looks.find(value)] or { logo = value }
end

function Looks.get(name) return clean(byName[name]) end
function Looks.flag() return clean(flag()) end

-- What cannot work, as lines for the server console -----------------------------------------------------------------------------------

-- FiveM looks for a file under the name that stands in the address, and there a browser writes a space as %20. So only signs that stay as they are work.
local STRANGE = "[^%w%-_%.%+&,=@!~%$;%(%)']+"
local ENDINGS = { png = true, jpg = true, jpeg = true, svg = true, webp = true, gif = true }
local PARTS = { name = true, colour = true, color = true, letters = true, logo = true, wall = true, lectern = true, flag = true }

-- there(name) says whether the picture exists.
function Looks.mistakes(there)
    local out = {}
    local function wrong(where, text, ...) out[#out + 1] = ('config.lua, %s: %s'):format(where, text:format(...)) end

    local function picture(where, value)
        local name, ending = file(value), type(value) == 'string' and value:match('%.(%w+)$') or ''
        if not name then
            wrong(where, 'a picture has to be the name of a file in quotation marks, like \'mylogo.png\'.')
        elseif name:find('^%a+://') then
            wrong(where, '"%s" is an address on the web, and that does not work. Put the picture into the folder "pictures" and write its name.', name)
        elseif not there(name) then
            wrong(where, 'there is no "%s" in the folder "pictures". Capitals count, too.', name)
        elseif name:find(STRANGE) then
            wrong(where, 'the game cannot load a name with a space, an accent or such a sign. Call the file %s, here and in the folder "pictures".', (name:gsub(STRANGE, '_')))
        elseif not ENDINGS[ending:lower()] then
            wrong(where, '"%s" is no picture that the game can show. Save it as PNG, SVG, JPG or WebP.', name)
        elseif ending:lower() == 'svg' and ending ~= 'svg' then
            wrong(where, 'the game shows an SVG only if its ending has small letters. Call the file %s, here and in the folder "pictures".', (name:gsub('%w+$', 'svg')))
        end
    end

    local function check(where, look)
        local parts = {}
        for part in pairs(look) do parts[#parts + 1] = tostring(part) end
        table.sort(parts)
        for _, part in ipairs(parts) do
            local value = look[part]
            if not PARTS[part] then
                wrong(where, 'there is no "%s". A look has name, colour, letters, logo, wall, lectern and flag.', part)
            elseif part == 'name' then
                if value ~= '' and not word(value) then wrong(where, 'the name has to be a text in quotation marks.') end
            elseif part == 'colour' or part == 'color' or part == 'letters' then
                if not Looks.colour(value) then wrong(where, 'the colour "%s" is none. Write it like \'#14294b\'.', tostring(value)) end
            elseif value ~= '' then
                picture(where, value)
            end
        end
    end

    if type(Config.Looks) ~= 'table' then wrong('Config.Looks', 'there is no list of looks. Until then every wall has stars.') end
    local names = {}
    for name in pairs(byName) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do
        local look, where = byName[name], 'Config.Looks.' .. name
        if type(look) == 'table' then check(where, look) elseif not Looks.find(look) then wrong(where, 'there is no look "%s".', tostring(look)) end
    end
    if type(flag()) == 'table' then check('Config.Flag', flag()) elseif flag() ~= nil then wrong('Config.Flag', 'it has to be a look, like { colour = \'#e9e4d6\', logo = \'city.svg\' }.') end
    return out
end
