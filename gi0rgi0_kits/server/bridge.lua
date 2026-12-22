-- One small layer between the kit logic and the framework or inventory the server runs.
-- Supported: Qbox (qbx_core), QBCore (qb-core) or ESX Legacy (es_extended);
-- ox_inventory, QBCore's own inventory (qb-inventory), or ESX's own inventory.
-- This file is left open (not encrypted) so you can adapt it to another inventory.

Bridge = {}

local framework, inventory
local core, fetchedAt   -- ESX or QBCore, as it hands itself to other scripts

local function started(name)
    return GetResourceState(name) == 'started'
end

-- Both hand out a copy of themselves: its functions stay live, its item list does not.
local function fetchCore()
    if framework == 'esx' then
        core = exports['es_extended']:getSharedObject()
    elseif framework == 'qbcore' then
        core = exports['qb-core']:GetCoreObject()
    end
    fetchedAt = GetGameTimer()
end

function Bridge.detect()
    -- Qbox before QBCore: Qbox also answers to the name qb-core.
    if started('qbx_core') then
        framework = 'qbox'
    elseif started('es_extended') then
        framework = 'esx'
    elseif started('qb-core') then
        framework = 'qbcore'
    end
    fetchCore()

    if started('ox_inventory') then
        inventory = 'ox'
    elseif framework == 'esx' then
        inventory = 'esx'
    elseif framework == 'qbcore' then
        inventory = 'qb'
    end

    return framework, inventory
end

-- False while ESX is still reading its items from the database, just after a server start.
function Bridge.itemsReady()
    if inventory ~= 'esx' or next(core.Items) then return true end
    fetchCore()
    return next(core.Items) ~= nil
end

local function getPlayer(src)
    if framework == 'qbox' then
        return exports.qbx_core:GetPlayer(src)
    elseif framework == 'qbcore' then
        return core.Functions.GetPlayer(src)
    elseif framework == 'esx' then
        return core.GetPlayerFromId(src)
    end
end

-- The owner a claim is recorded against: the character, or the Rockstar licence.
function Bridge.owner(src, per)
    if per == 'account' then
        -- Without its "license:" prefix: ESX 1.7 to 1.10 cut columns named "owner" to 46 characters.
        local licence = GetPlayerIdentifierByType(src, 'license')
        return licence and (licence:gsub('^license:', ''))
    end

    local player = getPlayer(src)
    if not player then return nil end
    if framework == 'esx' then return player.identifier end
    return player.PlayerData.citizenid
end

function Bridge.isLoaded(src)
    return getPlayer(src) ~= nil
end

-- Job name and grade number, or nil.
function Bridge.job(src)
    local player = getPlayer(src)
    if not player then return nil end
    if framework == 'esx' then
        return player.job and player.job.name, player.job and tonumber(player.job.grade) or 0
    end
    local job = player.PlayerData.job
    return job and job.name, job and job.grade and job.grade.level or 0
end

local function itemData(name)
    if inventory == 'ox' then return exports.ox_inventory:Items(name) end

    local function find()
        if inventory == 'esx' then return core.Items[name] end
        return core.Shared.Items[tostring(name):lower()]
    end
    -- Not in our copy: staff may have added the item since. Look again, at most every 5 seconds.
    if not find() and GetGameTimer() - fetchedAt > 5000 then fetchCore() end
    return find()
end

function Bridge.itemExists(name)
    return itemData(name) ~= nil
end

function Bridge.itemLabel(name)
    local data = itemData(name)
    return data and data.label or name
end

-- QBCore: the slots in which a player holds an item, as { [slot] = how many }.
-- qb-inventory puts these functions on the player, and so do most inventories made for QBCore.
local function slotsWith(player, name)
    local slots = {}
    for _, item in pairs(player.Functions.GetItemsByName(name) or {}) do
        slots[item.slot] = item.amount or item.count or 1
    end
    return slots
end

-- QBCore: free weight and free slots, or nil where the inventory cannot say (qb-inventory before July 2024, others).
local function qbRoom(src)
    local known, weight, slots = pcall(function()
        local _, free = exports['qb-inventory']:GetSlots(src)
        return exports['qb-inventory']:GetFreeWeight(src), free
    end)
    if known and weight and slots then return weight, slots end
end

-- QBCore: how many free slots a kit takes.
local function qbSlotsNeeded(src, items)
    local player, needed, counted = getPlayer(src), 0, {}
    for _, item in ipairs(items) do
        if itemData(item.name).unique then
            needed = needed + item.count
        elseif not counted[item.name] and not next(slotsWith(player, item.name)) then
            needed = needed + 1
        end
        counted[item.name] = true
    end
    return needed
end

-- True if every item of the kit fits at once. On false, the second value says why.
-- Also true where a QBCore inventory cannot say: Bridge.giveAll then finds out, and gives nothing.
function Bridge.canCarry(src, items)
    local total = 0

    for _, item in ipairs(items) do
        local data = itemData(item.name)
        if not data then return false, 'bad_item' end
        total = total + (data.weight or 0) * item.count

        if inventory == 'ox' and not exports.ox_inventory:CanCarryItem(src, item.name, item.count) then
            return false, 'no_room'
        end
    end

    local fits = false
    if inventory == 'ox' then
        fits = exports.ox_inventory:CanCarryWeight(src, total) == true
    elseif inventory == 'esx' then
        local xPlayer = getPlayer(src)
        fits = xPlayer ~= nil and xPlayer.getWeight() + total <= xPlayer.getMaxWeight()
    elseif inventory == 'qb' then
        local weight, slots = qbRoom(src)
        fits = not weight or (total <= weight and qbSlotsNeeded(src, items) <= slots)
    end

    if not fits then return false, 'no_room' end
    return true
end

-- Takes items back from the slots they went to. Things that do not stack have their own serial number or data:
-- without the slot, the inventory could take the player's own one.
local function removeOne(src, name, count, slots)
    if inventory == 'ox' then
        if not next(slots) then exports.ox_inventory:RemoveItem(src, name, count) end
        for slot, amount in pairs(slots) do
            exports.ox_inventory:RemoveItem(src, name, amount, nil, slot)
        end
    elseif inventory == 'esx' then
        local xPlayer = getPlayer(src)
        if xPlayer then xPlayer.removeInventoryItem(name, count) end
    elseif inventory == 'qb' then
        local player = getPlayer(src)
        for slot, amount in pairs(slots) do
            player.Functions.RemoveItem(name, amount, slot, 'gi0rgi0_kits')
        end
    end
end

-- Returns true and the slots used, as { [slot] = how many }; or false and a reason key when it is known.
local function addOne(src, name, count)
    local slots = {}

    if inventory == 'ox' then
        local added, where = exports.ox_inventory:AddItem(src, name, count)
        if added ~= true then return false, where == 'inventory_full' and 'no_room' or nil end
        if type(where) == 'table' then
            -- One stack, or a list of slots with one each.
            if where.slot then slots[where.slot] = count end
            for _, entry in ipairs(where) do slots[entry.slot] = entry.count end
        end
        return true, slots
    end

    if inventory == 'esx' then
        local xPlayer = getPlayer(src)
        if not xPlayer then return false end
        -- ESX before 1.15 does not say whether it added the item, so count what the player holds.
        local function held()
            local item = xPlayer.getInventoryItem(name)
            return item and item.count or 0
        end
        local before = held()
        xPlayer.addInventoryItem(name, count)
        local gained = held() - before
        if gained >= count then return true, slots end
        if gained > 0 then removeOne(src, name, gained, slots) end
        return false
    end

    if inventory == 'qb' then
        local player = getPlayer(src)
        if not player then return false end
        local before = slotsWith(player, name)
        -- Things that do not stack go in one at a time: each gets its own slot, and a weapon its own serial number.
        local single = itemData(name).unique
        for _ = 1, single and count or 1 do
            if not player.Functions.AddItem(name, single and 1 or count, nil, nil, 'gi0rgi0_kits') then break end
        end

        local gained = 0
        for slot, amount in pairs(slotsWith(player, name)) do
            local more = amount - (before[slot] or 0)
            if more > 0 then slots[slot], gained = more, gained + more end
        end
        if gained >= count then return true, slots end
        removeOne(src, name, gained, slots)
        -- It only answers "no". Where the room was not known before, that is the likely reason.
        return false, not qbRoom(src) and 'no_room' or nil
    end

    return false
end

-- With ox_inventory, cash is normally an item and takes a slot (its inventory:accounts setting).
local function cashIsItem()
    if inventory ~= 'ox' then return false end
    for _, name in ipairs(json.decode(GetConvar('inventory:accounts', '["money"]')) or {}) do
        if name == 'money' then return true end
    end
    return false
end

-- account: 'cash' or 'bank'
local esxAccount = { cash = 'money', bank = 'bank' }

function Bridge.addMoney(src, account, amount)
    -- The framework does not say when the cash found no free slot, so look before adding it.
    if account == 'cash' and cashIsItem() and not exports.ox_inventory:CanCarryItem(src, 'money', amount) then
        return false, 'no_room'
    end

    if framework == 'qbox' then
        return exports.qbx_core:AddMoney(src, account, amount, 'gi0rgi0_kits') == true
    end

    local player = getPlayer(src)
    if not player then return false end
    if framework == 'qbcore' then
        return player.Functions.AddMoney(account, amount, 'gi0rgi0_kits') == true
    elseif framework == 'esx' then
        local name = esxAccount[account]
        if not name or not player.getAccount(name) then return false end
        -- Old ESX versions return nothing here; ESX 1.16 returns false when it refuses.
        return player.addAccountMoney(name, amount, 'gi0rgi0_kits') ~= false
    end
    return false
end

function Bridge.removeMoney(src, account, amount)
    if framework == 'qbox' then
        exports.qbx_core:RemoveMoney(src, account, amount, 'gi0rgi0_kits')
        return
    end

    local player = getPlayer(src)
    if not player then return end
    if framework == 'qbcore' then
        player.Functions.RemoveMoney(account, amount, 'gi0rgi0_kits')
    elseif framework == 'esx' and esxAccount[account] then
        player.removeAccountMoney(esxAccount[account], amount, 'gi0rgi0_kits')
    end
end

-- On QBCore the script that gives an item also shows its picture; ESX and ox_inventory do that themselves.
local function showItems(src, items)
    if inventory ~= 'qb' then return end
    for _, item in ipairs(items) do
        local data = itemData(item.name)
        TriggerClientEvent('qb-inventory:client:ItemBox', src, data, 'add', item.count)   -- qb-inventory 2 (May 2024) and newer
        TriggerClientEvent('inventory:client:ItemBox', src, data, 'add', item.count)      -- older ones and its forks
    end
end

-- Gives every item (and money, if any) or none: on any failure, what was already given is taken back.
-- Returns true, or false and a reason key.
function Bridge.giveAll(src, items, money)
    local given, paid = {}, {}

    -- pcall: an error inside the framework counts as a failure, so the undo still runs.
    local function try(add, ...)
        local ok, added, info = pcall(add, src, ...)
        if not ok then
            print(('[gi0rgi0_kits] ^1%s^7'):format(added))
            return false
        end
        return added, info
    end

    local function undo(why)
        for _, back in ipairs(given) do removeOne(src, back.name, back.count, back.slots) end
        for _, back in ipairs(paid) do Bridge.removeMoney(src, back.account, back.amount) end
        return false, why or 'failed'
    end

    for _, item in ipairs(items or {}) do
        local added, info = try(addOne, item.name, item.count)
        if not added then return undo(info) end
        given[#given + 1] = { name = item.name, count = item.count, slots = info }
    end

    for _, account in ipairs({ 'cash', 'bank' }) do
        local amount = money and money[account]
        if amount then
            local added, why = try(Bridge.addMoney, account, amount)
            if not added then return undo(why) end
            paid[#paid + 1] = { account = account, amount = amount }
        end
    end

    showItems(src, items or {})
    return true
end

function Bridge.notify(src, text, kind)
    if src == 0 then
        print(text)
    elseif framework == 'qbox' then
        exports.qbx_core:Notify(src, text, kind)
    elseif framework == 'qbcore' then
        TriggerClientEvent('QBCore:Notify', src, text, kind)
    elseif framework == 'esx' then
        TriggerClientEvent('esx:showNotification', src, text, kind)
    end
end
