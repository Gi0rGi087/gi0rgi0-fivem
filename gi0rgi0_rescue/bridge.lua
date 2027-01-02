-- What Qbox, QBCore or ESX know about a player: his job, whether he is unconscious or in handcuffs, and what he carries. Without a framework nobody has a job: then a
-- permission does the same, see README.
-- You run something else? Write your own Bridge.job. It returns the name of the job and the grade as a number, or nothing.

Bridge = {}

local framework, core                                  -- core: ESX or QBCore, as it hands itself to other scripts
local there = false                                    -- has there ever been one? If it does not answer for a moment, what it has said last still counts

local function runs(name) return GetResourceState(name) == 'started' end
local function find()
    if runs('qbx_core') then                           -- before QBCore, because Qbox also answers to the name qb-core
        framework = 'qbox'
    elseif runs('es_extended') then
        framework, core = 'esx', exports['es_extended']:getSharedObject()
    elseif runs('qb-core') then
        framework, core = 'qbcore', exports['qb-core']:GetCoreObject()
    end
    there = there or framework ~= nil
end

-- The player as the framework knows him, or nothing.
local function known(player)
    if not framework then find() end
    if framework == 'qbox' then return exports.qbx_core:GetPlayer(player) end
    if framework == 'qbcore' then return core.Functions.GetPlayer(player) end
    if framework == 'esx' then return core.GetPlayerFromId(player) end
end

-- His job, or false if he has none. kind: Qbox and QBCore say 'leo' for every police and 'ems' for ambulances, ESX says nothing.
local function job(player)
    local his = known(player)
    local work = his and (his.PlayerData and his.PlayerData.job or his.job)
    if not work then return false end
    return { name = work.name, grade = tonumber(type(work.grade) == 'table' and work.grade.level or work.grade) or 0, kind = work.type }
end

-- The frameworks play an animation, and for the game he is alive and awake. Qbox and QBCore keep it with the character, ESX in the state bag isDead,
-- ars_ambulancejob in dead. Where nobody says anything, the game does.
local function down(player)
    local his, state, ped = known(player), Player(player).state, GetPlayerPed(player)
    local about = his and his.PlayerData and his.PlayerData.metadata or {}
    if about.isdead or about.inlaststand or state.isDead or state.dead then return true end
    return state.isDead == nil and state.dead == nil and GetEntityMaxHealth(ped) > 0 and GetEntityHealth(ped) <= 0
end

local function cuffed(player)
    local his = known(player)
    local about = his and his.PlayerData and his.PlayerData.metadata or {}
    if about.ishandcuffed then return true end
    if IsPedHandcuffed then return IsPedHandcuffed(GetPlayerPed(player)) end                                -- server builds from 6469 on
    return Player(player).state.isHandcuffed
end

-- Does he carry this item? Where there is no inventory that we know, everybody does: otherwise nobody could ever help.
local function carries(player, item)
    if runs('ox_inventory') then return (tonumber(exports.ox_inventory:GetItemCount(player, item)) or 0) > 0 end
    local his = known(player)
    if his and his.Functions and his.Functions.GetItemByName then return his.Functions.GetItemByName(item) ~= nil end
    if his and his.getInventoryItem then
        local entry = his.getInventoryItem(item)
        return entry ~= nil and (tonumber(entry.count) or 0) > 0
    end
    return true
end

-- What this item is called in his inventory, so that he knows what to look for. Where nobody knows it: its own name.
local function label(item)
    local about
    if runs('ox_inventory') then about = exports.ox_inventory:Items(item)
    elseif not framework then find() end
    if not about and framework == 'qbcore' then about = core.Shared.Items[item] end
    if not about and framework == 'esx' then return core.GetItemLabel(item) end
    return type(about) == 'table' and about.label or nil
end

-- If a question fails, the framework has been started again, perhaps: what it has handed us belongs to its last start. We look for it anew and ask once more.
local function ask(question, ...)
    for _ = 1, 2 do
        local ok, one, two = pcall(question, ...)
        if ok then return one, two end
        framework = nil
    end
end

local last = {}                                        -- [player] = his job as the framework has said it last
function Bridge.job(player)
    local his = ask(job, player)
    if his ~= nil and (framework or not there) then last[player] = his or nil end                           -- otherwise it is being started again
    his = last[player]
    if his then return his.name, his.grade, his.kind end
end
function Bridge.forget(player) last[player] = nil end

-- He comes with his siren on: to help, or to arrest somebody? To help if his framework says that he is an ambulance, or if his job stands in Config.Jobs and is no police. ESX does not
-- say what is police, so there the name of the job does. In doubt he counts as police.
local POLICE = { 'poli', 'sheriff', 'swat', 'leo', 'lspd', 'lssd', 'bcso', 'sasp', 'sahp', 'trooper', 'marshal', 'gendarm', 'jandarma', 'fbi', 'fib' }
function Bridge.saves(player)
    local name, _, kind = Bridge.job(player)
    if not name or kind == 'leo' then return false end
    if kind == 'ems' then return true end
    name = tostring(name):lower()
    for _, word in ipairs(POLICE) do if name:find(word, 1, true) then return false end end
    return Config.Jobs[name] ~= nil
end
function Bridge.down(player) return ask(down, player) and true or false end                                 -- dead or in last stand
function Bridge.helpless(player) return Bridge.down(player) or ask(cuffed, player) and true or false end
function Bridge.carries(player, item) return ask(carries, player, item) and true or false end
function Bridge.label(item) return tostring(ask(label, item) or item:gsub('_', ' ')) end
