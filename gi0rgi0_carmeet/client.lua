-- Puts your own pictures on tents, flags, signs and the LED wall.
-- Every PNG in the folder "pictures" that has the name of one of ours takes its place. No picture, no change.

local OURS = 'gi0_carmeet_prints'   -- the file with our pictures
-- Made while the game runs, with a new name at every start: FiveM keeps the old ones until the player leaves, and lets nobody put anything into them again.
local YOURS = 'gi0_carmeet_own_' .. GetGameTimer()
local PAGE = 'gi0_carmeet_page_' .. GetGameTimer()

local resource = GetCurrentResourceName()
-- The address of the web page. People also write it without https://, and then the browser would look for a file.
local address = type(Config.ScreenPage) == 'string' and Config.ScreenPage:match('^%s*(.-)%s*$') or ''
if address ~= '' and not address:find('^%w+://') then address = 'https://' .. address end
local replaced, page = {}, nil

-- FiveM exchanges two pictures only if both are in memory at that moment, and the exchange is lost when ours leaves the memory.
-- So ours is loaded first, and it stays. The game is asked for it even if it is there already: then it came with an object, and it would go with it.
local function replace(name, folder)
    RequestStreamedTextureDict(OURS, false)
    while not HasStreamedTextureDictLoaded(OURS) do
        Wait(250)
        RequestStreamedTextureDict(OURS, false)
    end
    AddReplaceTexture(OURS, name, folder, name)
    replaced[name] = true
end

CreateThread(function()
    local folder = CreateRuntimeTxd(YOURS)
    for _, short in ipairs(Pictures) do
        local name, file = 'gi0_' .. short, ('pictures/gi0_%s.png'):format(short)
        if LoadResourceFile(resource, file) and not (short == 'screen' and address ~= '') then
            CreateRuntimeTextureFromImage(folder, name, file)
            replace(name, YOURS)
        end
    end
end)

-- The web page on the LED wall: it runs only while a wall is near, because it costs every player time, and its sound would be
-- heard on the whole map. The browser itself stays: every new one would keep graphics memory until the player leaves the server.
if address ~= '' then
    CreateThread(function()
        local wall, on = joaat('gi0_led_wall'), false
        while true do
            local at = GetEntityCoords(PlayerPedId())
            local reach = on and 100.0 or 80.0          -- not on and off all the time for a player at the edge
            local near = GetClosestObjectOfType(at.x, at.y, at.z, reach, wall, false, false, false) ~= 0
            if near ~= on then
                on = near
                if page then
                    SetDuiUrl(page, on and address or 'about:blank')
                else
                    page = CreateDui(address, 1280, 720)
                    while not IsDuiAvailable(page) do Wait(100) end
                    CreateRuntimeTextureFromDuiHandle(CreateRuntimeTxd(PAGE), 'gi0_screen', GetDuiHandle(page))
                    replace('gi0_screen', PAGE)
                end
            end
            Wait(2000)
        end
    end)
end

AddEventHandler('onResourceStop', function(stopped)
    if stopped ~= resource then return end
    for name in pairs(replaced) do RemoveReplaceTexture(OURS, name) end
    if page then DestroyDui(page) end
    if next(replaced) then SetStreamedTextureDictAsNoLongerNeeded(OURS) end
end)
