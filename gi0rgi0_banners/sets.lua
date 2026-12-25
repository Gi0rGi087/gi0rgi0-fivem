-- Which pictures are there? The owner's own (Config.Pictures), and for every season the files that begin with its name. The server looks at each file once,
-- when the script starts, and says what is wrong with it.

Sets = {}                                              -- Sets.list = { own = { 'own_1.png', ... }, christmas = { ... } }

local MOST = 8                                         -- pictures of one set: so many different ones can hang near a player at the same time
Sets.ENDINGS = { 'png', 'jpg', 'jpeg', 'webp', 'gif' }
local HEAVY, SMALL = 4 * 1024 * 1024, 150              -- bytes; pixels

-- Width and height, if the file says them where we can find them. true = a picture all the same. Nothing = no picture.
local function size(data)
    if data:sub(1, 8) == '\137PNG\r\n\26\n' and #data >= 24 then return string.unpack('>I4I4', data, 17) end
    if data:sub(1, 2) == '\255\216' then
        local at = 3
        while at + 8 <= #data and data:byte(at) == 255 do                                                   -- one part after the other, until the one with the size
            local kind, long = data:byte(at + 1), string.unpack('>I2', data, at + 2)
            if kind >= 0xC0 and kind <= 0xCF and kind ~= 0xC4 and kind ~= 0xC8 and kind ~= 0xCC then
                local high, wide = string.unpack('>I2I2', data, at + 5)
                return wide, high
            end
            at = at + 2 + long
        end
        return true
    end
    return data:sub(1, 4) == 'GIF8' or data:sub(1, 4) == 'RIFF' and data:sub(9, 12) == 'WEBP' or nil
end

local looked = {}                                      -- [file] = true or false: we have looked at it

-- FiveM looks for the file that stands in an address as it is written there, and a browser writes a space as %20. So a name may only have signs that stay as
-- they are. Returns a name that would work, or nothing if this one does.
local STRANGE = "[^%w%-_%.%+&,=@!~%$;%(%)'/]+"
function Sets.better(name) return name:find(STRANGE) and (name:gsub(STRANGE, '_')) or nil end

-- Is there a picture with this name? What could be better about it is said once.
function Sets.good(file, quiet)
    if looked[file] ~= nil then return looked[file] end
    local data = LoadResourceFile(GetCurrentResourceName(), 'pictures/' .. file)
    if not data then
        if not quiet then print(('^3There is no file pictures/%s. Capitals count, too.^7'):format(file)) end
        return false
    end
    if Sets.better(file) then
        print(('^3pictures/%s: the game cannot load a name with a space, an accent or such a sign. Call the file %s, here and in the settings.^7'):format(file, Sets.better(file)))
        looked[file] = false
        return false
    end
    local wide, high = size(data)
    looked[file] = wide ~= nil
    if not wide then
        print(('^3pictures/%s is no picture that the game can read. Save it as PNG or JPG.^7'):format(file))
    elseif #data > HEAVY then
        print(('^3pictures/%s has %.1f MB, and every player downloads it. 576 x 1536 pixels are enough.^7'):format(file, #data / 1024 / 1024))
    elseif high and (wide < SMALL or high < SMALL) then
        print(('^3pictures/%s has only %d x %d pixels and will look blurred. 576 x 1536 would be right.^7'):format(file, wide, high))
    end
    return looked[file]
end

local function strange(value)
    print(("^3Config.Pictures: %s is no name of a file. Write only the names, in quotation marks: { 'logo.png', 'crew.png' }.^7"):format(type(value) == 'table' and 'a list in the list' or ('"%s"'):format(tostring(value))))
end

-- 'logo.png', 'pictures/logo.png' or only 'logo': the file that is meant, or nothing
local function find(name)
    if type(name) ~= 'string' then return strange(name) end
    if name:find('^%s*%a+://') then
        print(('^3%s: an address on the web does not work. Put the picture into the folder "pictures" and write its name.^7'):format(name))
        return nil
    end
    name = name:gsub('\\', '/'):match('^%s*/?(.-)%s*$'):gsub('^pictures/', '')
    if name:find('%.%a+$') then return Sets.good(name) and name or nil end
    for _, ending in ipairs(Sets.ENDINGS) do
        if Sets.good(name .. '.' .. ending, true) then return name .. '.' .. ending end
    end
    Sets.good(name .. '.png')                               -- says that it is not there
end

-- Every file that belongs to a season: birthday_1.png, birthday_2.jpg ... One may be missing in between.
function Sets.family(name)
    local out = {}
    for n = 1, MOST do
        for _, ending in ipairs(Sets.ENDINGS) do
            local file = ('%s_%d.%s'):format(name, n, ending)
            if Sets.good(file, true) then
                out[#out + 1] = file
                break
            end
        end
    end
    return out
end

-- Looks at everything. seasons = what Calendar.read has made of the setting. A season without a picture goes out of it.
function Sets.read(seasons)
    local own, setting = {}, Config.Pictures
    if type(setting) ~= 'table' then setting = { setting or nil } end
    for key in pairs(setting) do if type(key) ~= 'number' then strange(key) end end
    for n, name in ipairs(setting) do
        if n > MOST then
            print(('^3Config.Pictures: only the first eight of your %d pictures hang.^7'):format(#setting))
            break
        end
        own[#own + 1] = find(name)
    end
    if #own == 0 then own = Sets.family('own') end          -- ours, until he has his own
    if #own == 0 then print('^1There is no picture of your own in the folder "pictures", so nothing hangs outside of the seasons. Look at Config.Pictures.^7') end
    Sets.list = { own = own }
    for n = #seasons, 1, -1 do
        local name = seasons[n].name
        local files = Words.bad(name) and {} or Sets.family(name)
        if #files > 0 then
            Sets.list[name] = files
        elseif Words.bad(name) then
            print('^3Config.Seasons: the name of a season has one of Config.BadWords in it. The season is left out.^7')
            table.remove(seasons, n)
        elseif Sets.better(name) then
            print(('^3Config.Seasons: "%s" cannot be the name of a season, because its pictures would have a space, an accent or such a sign in their names. Write %s.^7'):format(name, Sets.better(name)))
            table.remove(seasons, n)
        else
            print(('^3Config.Seasons: %s has no pictures. Put %s_1.png into the folder "pictures".^7'):format(name, name))
            table.remove(seasons, n)
        end
    end
end

-- The names, for the command: own first, then the seasons
function Sets.names()
    local out = {}
    for name in pairs(Sets.list) do if name ~= 'own' then out[#out + 1] = name end end
    table.sort(out)
    table.insert(out, 1, 'own')
    return out
end
