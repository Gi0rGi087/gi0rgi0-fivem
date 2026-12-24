-- The pictures that the owner has put into the folder "pictures", and ours. Every folder in it is a set of its own. The server looks once, when the script starts,
-- and says in the console what is wrong with a file.

Pictures = {}                                          -- Pictures.all[name] = { wide, high }, Pictures.list = { { name, wide, high } } in order. A name is 'numbers/7'

local MOST = 4096                                      -- pixels along a side: more than that no game should load
local HEAVY = 30                                       -- megabytes in all: every player loads them when he joins

-- The names in a folder, or nothing. Servers since December 2024 have io.readdir, older ones run the command of the system.
local function names(path)
    local windows = path:find('^%a:') ~= nil
    local ways = {
        function() return io.readdir(path) end,
        function() return io.popen((windows and 'dir "%s" /b' or 'ls "%s"'):format(windows and path:gsub('/', '\\') or path)) end,
    }
    for _, way in ipairs(ways) do
        local ok, found = pcall(way)
        if ok and found then
            local out = {}
            for name in found:lines() do
                name = name:gsub('[\r\n]+$', '')
                if name ~= '' and name ~= '.' and name ~= '..' and not name:find('[/\\]') then out[#out + 1] = name end      -- asked about a file, "ls" says its path
            end
            pcall(function() found:close() end)
            return out
        end
    end
end

-- 1, 2, 10 and not 1, 10, 2
local function order(a, b)
    local function key(name) return (name:lower():gsub('%d+', function(digits) return ('0'):rep(12 - #digits) .. digits end)) end
    local one, two = key(a), key(b)
    if one == two then return a < b end
    return one < two
end

-- FiveM looks for the file that stands in the address of a picture as it is written there, and a page writes a space as %20. So only signs that stay as they are can be in a
-- name. The same rule for files and folders: what is wrong with this name, or nothing. ending = '.png' or nothing
local STRANGE = '[^%w_%-%.%(%)]+'
local function odd(name, ending)
    return name:find(STRANGE) and ('has a space, an accent or such a sign in its name, and the game cannot load that. Call it %s%s.'):format(name:gsub(STRANGE, '_'), ending or '') or nil
end

-- So many pictures lie in this folder and in those inside it. A file is a folder with nothing in it.
local function below(path, deep)
    local count = 0
    for _, name in ipairs(names(path) or {}) do
        if name:find('%.png$') then count = count + 1 elseif deep > 0 and not name:find('^%.') then count = count + below(path .. '/' .. name, deep - 1) end
    end
    return count
end

-- Width, height and size of a PNG out of its first bytes, or nothing and what is wrong.
local function measure(path)
    local file = io.open(path, 'rb')
    if not file then return nil, 'cannot be read.' end
    local head = file:read(24) or ''
    local bytes = file:seek('end') or 0
    file:close()
    if #head < 24 or head:sub(1, 8) ~= '\137PNG\r\n\26\n' then return nil, 'is no PNG picture. Save it as PNG, a new name alone does not change it.' end
    local wide, high = string.unpack('>I4I4', head, 17)
    if wide < 1 or high < 1 then return nil, 'is empty.' end
    if wide > MOST or high > MOST then return nil, ('has %d x %d pixels. More than %d are too many, 512 are enough.'):format(wide, high, MOST) end
    return { wide = wide, high = high, bytes = bytes }
end

-- All pictures of the folder. complain(text) is called for everything that is left out.
function Pictures.read(root, complain)
    local all, list, bytes, sets = {}, {}, 0, 0
    local function folder(path, set)
        local found, before, inside = names(path), #list, {}
        if not found then
            if set == '' then complain(('The folder "%s" cannot be read.'):format(path)) end
            return
        end
        table.sort(found, order)
        for _, name in ipairs(found) do
            local plain, ending = name:match('^(.+)%.(%w+)$')
            local where = set .. name
            if ending == 'png' then
                local picture, wrong = nil, odd(plain, '.png')
                if not wrong then picture, wrong = measure(path .. '/' .. name) end
                if picture then
                    all[set .. plain], list[#list + 1] = picture, { set .. plain, picture.wide, picture.high }
                    bytes = bytes + picture.bytes
                else
                    complain(('pictures/%s %s It is left out.'):format(where, wrong))
                end
            elseif ending and (ending:lower() == 'png' or ending:lower():find('^jpe?g$') or ending:lower() == 'webp' or ending:lower() == 'gif') then
                complain(('pictures/%s is left out: only files that end in .png, in small letters, are stickers.'):format(where))
            elseif not name:find('^%.') then
                inside[#inside + 1] = name
            end
        end
        if #list > before then sets = sets + 1 end
        for _, name in ipairs(inside) do               -- folders, and files that have nothing to do with us. Every player loads what lies in them, so the owner hears of what is left out
            local wrong, count = odd(name), 0
            if wrong or set ~= '' then count = below(path .. '/' .. name, 5) end
            if set ~= '' then
                if count > 0 then complain(('pictures/%s%s is a folder in a folder, so its pictures are no set (%d). Move it into "pictures". They are left out.'):format(set, name, count)) end
            elseif wrong then
                if count > 0 then complain(('pictures/%s %s Its pictures (%d) are left out.'):format(name, wrong, count)) end
            else
                folder(path .. '/' .. name, name .. '/')
            end
        end
    end
    folder(root .. '/pictures', '')
    Pictures.all, Pictures.list, Pictures.sets, Pictures.megabytes = all, list, sets, bytes / 1000000
    if Pictures.megabytes > HEAVY then complain(('The pictures are %.0f MB together, and every player has to load them. Smaller files would be better: 512 pixels are enough.'):format(Pictures.megabytes)) end
end
