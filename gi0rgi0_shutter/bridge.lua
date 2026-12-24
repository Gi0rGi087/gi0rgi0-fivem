-- What Qbox, QBCore or ESX know about a player: his job, his gang, and whether he lies on the ground or is handcuffed. Without a framework nobody has a
-- job: then a permission does the same, see README.
-- You run something else? Write your own Bridge.groups. It returns all groups that the player belongs to, with his grade: { police = 2, ballas = 0 }

Bridge = {}

local framework, core                                  -- core: ESX or QBCore, as it hands itself to other scripts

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

local function groups(player)
    local his, out = known(player), {}
    local data = his and (his.PlayerData or his) or {}
    for _, group in ipairs({ data.job or false, data.gang or false }) do
        if group and group.name then out[group.name] = tonumber(type(group.grade) == 'table' and group.grade.level or group.grade) or 0 end
    end
    return out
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

-- All jobs and gangs that there are: { name, label, grades = { { grade, label } } }. The panel offers them, so that nobody has to know how they are written.
local function jobs()
    if not framework then find() end
    local lists, out = {}, {}
    if framework == 'qbox' then
        lists = { exports.qbx_core:GetJobs(), exports.qbx_core:GetGangs() }
    elseif framework == 'qbcore' then
        lists = { core.Shared.Jobs, core.Shared.Gangs }
    elseif framework == 'esx' then
        lists = { core.GetJobs and core.GetJobs() or core.Jobs }
    end
    for _, list in pairs(lists) do
        for name, about in pairs(list) do
            local job = { name = tostring(name), label = tostring(about.label or name), grades = {} }
            for grade, rank in pairs(about.grades or {}) do job.grades[#job.grades + 1] = { grade = tonumber(grade) or 0, label = tostring(rank.label or rank.name or grade) } end
            table.sort(job.grades, function(a, b) return a.grade < b.grade end)
            out[#out + 1] = job
        end
    end
    table.sort(out, function(a, b) return a.label < b.label end)
    return out
end

-- If a question fails, the framework is just being restarted, perhaps. We look for it again the next time.
local function ask(question, player)
    local ok, answer = pcall(question, player)
    if ok then return answer end
    framework = nil
end

function Bridge.groups(player) return ask(groups, player) or {} end
function Bridge.jobs() return ask(jobs) or {} end

-- Dead, in last stand or handcuffed: he cannot move a shutter.
function Bridge.helpless(player) return ask(helpless, player) and true or false end
