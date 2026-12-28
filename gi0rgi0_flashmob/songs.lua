-- The songs that come with the script: each line of music.lua, with its file in the folder of its style. The games hear from the server which songs there are.

Songs = { news = {} }                                  -- what the console says when all of it is known, besides the mistakes

local me = GetCurrentResourceName()
local ROOT = GetResourcePath(me) .. '/music/'
local wrong = Settings.wrong

local function there(path)
    local ok, file = pcall(io.open, ROOT .. path, 'rb')
    if ok and file then file:close() end
    return ok and file ~= nil
end
local function names(folder)                           -- nothing if this server cannot say it: FiveM has io.readdir since December 2024
    local ok, out = pcall(function()
        local found = {}
        for name in io.readdir(ROOT .. folder):lines() do found[#found + 1] = name end
        table.sort(found)
        return found
    end)
    return ok and out or {}
end

local lists, ours = {}, {}                             -- { [style] = its songs }; [path] = it belongs to the script
for _, style in ipairs(Settings.styles) do lists[style] = {} end
for _, one in ipairs(Music) do
    local path, style
    for _, folder in ipairs(Settings.styles) do if not path and there(folder .. '/' .. one.file) then path, style = folder .. '/' .. one.file, folder end end
    if not path and one.style and there(one.file) then path, style = one.file, one.style end
    if path and one.bpm then
        ours[path] = true
        local track = { file = path, style = style, beats = 4, name = one.name, artist = one.artist, licence = one.licence, link = one.link, changes = one.changes, bpm = one.bpm,
            raw = { first = one.first, bars = one.bars, breaks = one.breaks or {}, drops = one.drops or {}, freeze = one.freeze } }
        track.breaks, track.drops, track.freeze = track.raw.breaks, track.raw.drops, track.raw.freeze
        Plan.cut(track)
        table.insert(lists[style], track)
    else wrong('music.lua: the file "%s" is not in the folder "music". Put the files of the download into it once more.', one.file) end
end
for _, style in ipairs(Settings.styles) do
    for _, track in ipairs(lists[style]) do
        track.n = #Tracks + 1
        Tracks[track.n] = track
    end
end
if #Tracks == 0 then wrong('There is no song in the folder "music", so nobody can start a flash mob.') end

do                                                     -- somebody has put a file of his own into it: one line, once at every start
    local more = 0
    for _, folder in ipairs(Settings.styles) do
        for _, name in ipairs(names(folder)) do if (name:lower():find('%.mp3$') or name:lower():find('%.ogg$')) and not ours[folder .. '/' .. name] then more = more + 1 end end
    end
    if more > 0 then Songs.news[1] = ('%d file%s in "music" do%s not belong to this script and will not be played. Your own songs: Flash Mob Pro.'):format(more, more == 1 and '' or 's', more == 1 and 'es' or '') end
end

-- What a game has to know about a song.
function Songs.tell(track)
    local out = {}
    for _, key in ipairs({ 'n', 'file', 'name', 'style', 'beats', 'bpm', 'bars', 'breaks', 'drops', 'freeze', 'artist', 'licence', 'link', 'changes' }) do out[key] = track[key] end
    out.first, out.cut = track.first or 0, false
    return out
end
