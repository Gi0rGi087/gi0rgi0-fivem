-- Makes textures out of the picture files, and puts them on the banners. The game makes no smaller versions of such a texture, and far away a large one loses its
-- writing and flickers. So an invisible page (html/page.js) draws every picture in four sizes, and each of the four distance versions of a banner shows its own.

Pictures = { shown = {} }                              -- shown['gi0_banner_1'] = the file that the objects with these pictures show

local NAMES = { 'picture', 'picture_mid', 'picture_far', 'picture_last' }                                   -- of the four textures in the files gi0_banner_1 to _8
local WIDE, HIGH = 384, 1024                           -- pixels of the largest of the four, the others are three, nine and 27 times smaller
-- The folder of our textures. A new name for every start: FiveM keeps the old folder until the player leaves, and lets nobody put anything into it again.
local FOLDER = 'gi0_banners_' .. GetGameTimer()
local AGAIN, TRIES = 5000, 3                           -- milliseconds until the page is asked again, and how often

local folder, count = nil, 0
local files = {}                                       -- [file] = { name = of its textures, sizes = how many there are, ready, asked = when, tries }

-- One texture in a frame: a large one takes some milliseconds. A picture that has been made stays, because FiveM never gives the memory back.
local function make(file, parts)
    local his = files[file]
    his.made = #parts
    CreateThread(function()
        folder = folder or CreateRuntimeTxd(FOLDER)
        count = count + 1
        local name = 'picture' .. count .. '_'
        for n, part in ipairs(parts) do
            CreateRuntimeTextureFromImage(folder, name .. n, part)
            Wait(0)
        end
        if his.ready and his.sizes >= #parts then return end
        his.name, his.sizes, his.ready = name, #parts, true
        for object, shown in pairs(Pictures.shown) do if shown == file then Pictures.put(object, file, true) end end
        Show.wake()
    end)
end

RegisterNUICallback('drawn', function(data, answer)
    answer({})
    local his = files[data.file]
    if not his or his.made == #NAMES then return end
    if type(data.pictures) == 'table' and #data.pictures == #NAMES then
        make(data.file, data.pictures)                 -- also when it has taken so long that we have already helped ourselves (below)
    elseif not his.never then                          -- the page cannot read it. Perhaps the game can, then it has one size only.
        print(('^3pictures/%s cannot be read. Save it as PNG or JPG.^7'):format(tostring(data.file)))
        his.never = true
        if not his.made then make(data.file, { 'pictures/' .. data.file }) end
    end
end)

local function draw(file, shape) SendNUIMessage({ draw = file, wide = shape.wide or WIDE, high = shape.high or HIGH }) end

-- The page says nothing, so we help ourselves with one size. At a first join, with hundreds of scripts, it may only be late: it is asked again now and then.
local function help(file, shape)
    local his = files[file]
    make(file, { 'pictures/' .. file })
    CreateThread(function()
        for _ = 1, 10 do
            Wait(30000)
            if his.made == #NAMES or his.never then return end
            draw(file, shape)
        end
    end)
end

-- Can these pictures be shown? What is not there yet is asked for. shape: may have another size (wide, high)
function Pictures.ready(list, shape)
    local all, now = true, GetGameTimer()
    for _, file in ipairs(list) do
        local his = files[file] or { tries = 0 }
        files[file] = his
        if not his.ready then
            all = false
            if not his.made and (not his.asked or now - his.asked > AGAIN) then
                his.asked, his.tries = now, his.tries + 1
                if his.tries > TRIES then help(file, shape) else draw(file, shape) end
            end
        end
    end
    return all
end

-- The objects with these pictures show this file from now on. name: 'gi0_banner_1' and so on, it is in memory (client.lua). anew: the file has new textures
function Pictures.put(name, file, anew)
    if Pictures.shown[name] == file and not anew then return end
    local his = files[file]
    for n, part in ipairs(NAMES) do AddReplaceTexture(name, part, FOLDER, his.name .. math.min(n, his.sizes)) end
    Pictures.shown[name] = file
end

function Pictures.off(name)
    for _, part in ipairs(NAMES) do RemoveReplaceTexture(name, part) end
    Pictures.shown[name] = nil
end
