-- What Qbox, QBCore or ESX know about a player: his job, his name, and whether he lies on the ground or is handcuffed. Without a framework nobody has a job:
-- then permissions and Config.Everyone decide.
-- You run something else? Write your own Bridge.job. It returns the name of the job and the grade as a number, or nothing.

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

-- The name of his character, and what he does: "Chief, Police". Whoever has no job is only a name.
local function person(player)
    local his = known(player)
    local data = his and his.PlayerData
    if data then
        local about, work = data.charinfo or {}, data.job or {}
        local name = about.firstname and ('%s %s'):format(about.firstname, about.lastname or '')
        return name, work.name ~= 'unemployed' and { type(work.grade) == 'table' and work.grade.name, work.label } or nil
    elseif his then
        local work = his.job or {}
        return type(his.name) == 'string' and his.name or nil, work.name ~= 'unemployed' and { work.grade_label, work.label } or nil
    end
end

-- If a question fails, the framework has been started again, perhaps: what it has handed us belongs to its last start. We look for it anew and ask once more.
local function ask(question, player)
    for _ = 1, 2 do
        local ok, one, two = pcall(question, player)
        if ok then return one, two end
        framework = nil
    end
end

function Bridge.job(player)
    local name, grade = ask(job, player)
    return name, grade or 0
end

-- Dead, in last stand or handcuffed: he can do nothing at a press conference.
function Bridge.helpless(player) return ask(helpless, player) and true or false end

-- Two texts: his name, and his work or nothing. Without a framework nothing at all.
function Bridge.person(player)
    local name, work = ask(person, player)
    local parts = {}
    for n = 1, 2 do
        local part = type(work) == 'table' and work[n]
        if type(part) == 'string' and part ~= '' and part ~= parts[1] then parts[#parts + 1] = part end
    end
    return name, #parts > 0 and table.concat(parts, ', ') or nil
end
