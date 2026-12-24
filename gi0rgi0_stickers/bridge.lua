-- What Qbox, QBCore or ESX know about a player: his job, whether he lies on the ground or is handcuffed, and which cars are his. Without a framework nobody
-- has a job, and his car is the one that he was the last to drive.
-- You run something else? Write your own Bridge.job and Bridge.owner.

Bridge = {}

local framework, core                                  -- core: ESX or QBCore, as it hands itself to other scripts
local GARAGE = { qbox = { 'player_vehicles', 'citizenid' }, qbcore = { 'player_vehicles', 'citizenid' }, esx = { 'owned_vehicles', 'owner' } }        -- the table with the cars, and who owns them

local function find()
    local function runs(name) return GetResourceState(name) == 'started' end
    if runs('qbx_core') then                           -- before QBCore, because Qbox also answers to the name qb-core
        framework = 'qbox'
    elseif runs('es_extended') then
        framework, core = 'esx', exports['es_extended']:getSharedObject()
    elseif runs('qb-core') then
        framework, core = 'qbcore', exports['qb-core']:GetCoreObject()
    end
end

-- The player as the framework knows him, or nothing.
local function known(player)
    if not framework then find() end
    if framework == 'qbox' then return exports.qbx_core:GetPlayer(player) end
    if framework == 'qbcore' then return core.Functions.GetPlayer(player) end
    if framework == 'esx' then return core.GetPlayerFromId(player) end
end

local function job(player)
    local his = known(player)
    local work = his and (his.PlayerData and his.PlayerData.job or his.job)
    if not work then return nil end
    return work.name, tonumber(type(work.grade) == 'table' and work.grade.level or work.grade)
end

-- The frameworks play an animation, and for the game he is alive and free. Qbox and QBCore keep it with the character, ESX in the state bag isDead,
-- ars_ambulancejob in dead. Where nobody says anything, the game does.
local function helpless(player)
    local his, state, ped = known(player), Player(player).state, GetPlayerPed(player)
    local about = his and his.PlayerData and his.PlayerData.metadata or {}
    if about.isdead or about.inlaststand or about.ishandcuffed or state.isDead or state.dead then return true end
    if state.isDead == nil and state.dead == nil and GetEntityMaxHealth(ped) > 0 and GetEntityHealth(ped) <= 0 then return true end
    if IsPedHandcuffed then return IsPedHandcuffed(ped) end                  -- server builds from 6469 on
    return state.isHandcuffed
end

-- Whose car has this number plate? The mark of the character, or false: it belongs to nobody. Nothing: there is no framework that could know it.
-- plate = without the spaces around it, raw = as the game says it.
local function owner(plate, raw)
    if not framework then find() end
    local where = GARAGE[framework]
    if not where or GetResourceState('oxmysql') ~= 'started' then return nil end
    return exports.oxmysql:scalar_async(('SELECT `%s` FROM `%s` WHERE `plate` = ? OR `plate` = ? LIMIT 1'):format(where[2], where[1]), { plate, raw }) or false
end

local function mark(player)
    local his = known(player)
    return his and (his.PlayerData and his.PlayerData.citizenid or his.identifier)
end

-- If a question fails, the framework has been started again, perhaps: what it has handed us belongs to its last start. We look for it anew and ask once more.
local function ask(question, ...)
    for _ = 1, 2 do
        local ok, one, two = pcall(question, ...)
        if ok then return one, two end
        framework = nil
    end
end

function Bridge.job(player)
    local name, grade = ask(job, player)
    return name, grade or 0
end

-- Dead, in last stand or handcuffed: he can do nothing with a sticker.
function Bridge.helpless(player) return ask(helpless, player) and true or false end

function Bridge.owner(plate, raw) return ask(owner, plate, raw) end

-- Is this car his own?
function Bridge.owns(player, car, plate, raw)
    local whose = Bridge.owner(plate, raw)
    if whose then return whose == ask(mark, player) end
    if not framework then ask(find) end                -- the question may have failed, and then we have forgotten which one it is
    if whose == false or framework then return false end
    return GetLastPedInVehicleSeat(car, -1) == GetPlayerPed(player)
end

-- What happens when somebody uses this item. Returns whether there is a framework that has items.
function Bridge.item(name, use)
    return ask(function()
        find()
        local function used(player) use(player) end
        if framework == 'qbox' then exports.qbx_core:CreateUseableItem(name, used)
        elseif framework == 'qbcore' then core.Functions.CreateUseableItem(name, used)
        elseif framework == 'esx' then core.RegisterUsableItem(name, used) end
        return framework ~= nil
    end)
end
