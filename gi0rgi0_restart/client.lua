-- Hands what the server says to the page. The page draws the sign and counts by itself, so nothing runs here in between.

local ends      -- when the server restarts, in the time of GetGameTimer
local heard     -- the server has said something

RegisterNetEvent('gi0rgi0_restart:clock', function(message)
    ends, heard = message.left and GetGameTimer() + message.left or nil, true
    SendNUIMessage(message)
end)

-- The page is there: is a restart near? FiveM throws events away when very many come at once, so it asks until there is an answer.
RegisterNUICallback('ready', function(_, done)
    done('ok')
    CreateThread(function()
        repeat
            TriggerServerEvent('gi0rgi0_restart:ask')
            Wait(10000)
        until heard
    end)
end)

local function secondsLeft()
    return ends and math.max(0, math.floor((ends - GetGameTimer()) / 1000 + 0.5))
end
exports('SecondsLeft', secondsLeft)
exports('IsSoon', function(minutes)
    local left = secondsLeft()
    return left ~= nil and left <= (tonumber(minutes) or 30) * 60
end)
