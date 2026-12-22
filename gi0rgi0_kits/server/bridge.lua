-- One small layer between the kit logic and the framework or inventory the server runs.
-- Supported: Qbox (qbx_core) or ESX Legacy (es_extended); ox_inventory, or ESX's own inventory.
-- This file is left open (not encrypted) so you can adapt it to another inventory.

Bridge = {}

local framework, inventory
local ESX, fetchedAt

local function started(name)
    return GetResourceState(name) == 'started'
end

-- ESX hands other resources a copy of itself: its functions stay live, its item list does not.
local function fetchESX()
    ESX, fetchedAt = exports['es_extended']:getSharedObject(), GetGameTimer()
end

function Bridge.detect()
    if started('qbx_core') then
        framework = 'qbox'
    elseif started('es_extended') then
        framework = 'esx'
        fetchESX()
    end

    if started('ox_inventory') then
        inventory = 'ox'
    elseif framework == 'esx' then
        inventory = 'esx'
    end

    return framework, inventory
end

-- False while ESX is still reading its items from the database, just after a server start.
function Bridge.itemsReady()
    if inventory ~= 'esx' or next(ESX.Items) then return true end
    fetchESX()
    return next(ESX.Items) ~= nil
end

-- The owner a claim is recorded against: the character, or the Rockstar licence.
function Bridge.owner(src, per)
    if per == 'account' then
        -- Without its "license:" prefix: ESX 1.7 to 1.10 cut columns named "owner" to 46 characters.
        local licence = GetPlayerIdentifierByType(src, 'license')
        return licence and (licence:gsub('^license:', ''))
    end

    if framework == 'qbox' then
        local player = exports.qbx_core:GetPlayer(src)
        return player and player.PlayerData.citizenid
    elseif framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(src)
        return xPlayer and xPlayer.identifier
    end
end

function Bridge.isLoaded(src)
    if framework == 'qbox' then
        return exports.qbx_core:GetPlayer(src) ~= nil
    elseif framework == 'esx' then
        return ESX.GetPlayerFromId(src) ~= nil
    end
    return false
end

-- Job name and grade number, or nil.
function Bridge.job(src)
    if framework == 'qbox' then
        local player = exports.qbx_core:GetPlayer(src)
        local job = player and player.PlayerData.job
        return job and job.name, job and job.grade and job.grade.level or 0
    elseif framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(src)
        local job = xPlayer and xPlayer.job
        return job and job.name, job and tonumber(job.grade) or 0
    end
end

local function itemData(name)
    if inventory == 'ox' then
        return exports.ox_inventory:Items(name)
    elseif inventory == 'esx' then
        -- Not in our copy: staff may have added the item since. Look again, at most every 5 seconds.
        if not ESX.Items[name] and GetGameTimer() - fetchedAt > 5000 then fetchESX() end
        return ESX.Items[name]
    end
end

function Bridge.itemExists(name)
    return itemData(name) ~= nil
end

function Bridge.itemLabel(name)
    local data = itemData(name)
    return data and data.label or name
end

-- True only if every item of the kit fits at once. On false, the second value says why.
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
        local xPlayer = ESX.GetPlayerFromId(src)
        fits = xPlayer ~= nil and xPlayer.getWeight() + total <= xPlayer.getMaxWeight()
    end

    if not fits then return false, 'no_room' end
    return true
end

-- Both adders return true, or false and a reason key when they know it.
local function addOne(src, name, count)
    if inventory == 'ox' then
        local added, why = exports.ox_inventory:AddItem(src, name, count)
        return added == true, why == 'inventory_full' and 'no_room' or nil
    elseif inventory == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then return false end
        -- ESX before 1.15 does not say whether it added the item, so count what the player holds.
        local function held()
            local item = xPlayer.getInventoryItem(name)
            return item and item.count or 0
        end
        local before = held()
        xPlayer.addInventoryItem(name, count)
        local gained = held() - before
        if gained >= count then return true end
        if gained > 0 then xPlayer.removeInventoryItem(name, gained) end
    end
    return false
end

local function removeOne(src, name, count)
    if inventory == 'ox' then
        exports.ox_inventory:RemoveItem(src, name, count)
    elseif inventory == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then xPlayer.removeInventoryItem(name, count) end
    end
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
    elseif framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(src)
        local name = esxAccount[account]
        if not xPlayer or not name or not xPlayer.getAccount(name) then return false end
        -- Old ESX versions return nothing here; ESX 1.16 returns false when it refuses.
        return xPlayer.addAccountMoney(name, amount, 'gi0rgi0_kits') ~= false
    end
    return false
end

function Bridge.removeMoney(src, account, amount)
    if framework == 'qbox' then
        exports.qbx_core:RemoveMoney(src, account, amount, 'gi0rgi0_kits')
    elseif framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(src)
        local name = esxAccount[account]
        if xPlayer and name then xPlayer.removeAccountMoney(name, amount, 'gi0rgi0_kits') end
    end
end

-- Gives every item (and money, if any) or none: on any failure, what was already given is taken back.
-- Returns true, or false and a reason key.
function Bridge.giveAll(src, items, money)
    local given, paid = {}, {}

    -- pcall: an error inside the framework counts as a failure, so the undo still runs.
    local function try(add, ...)
        local ok, added, why = pcall(add, src, ...)
        if not ok then
            print(('[gi0rgi0_kits] ^1%s^7'):format(added))
            return false
        end
        return added, why
    end

    local function undo(why)
        for _, back in ipairs(given) do removeOne(src, back.name, back.count) end
        for _, back in ipairs(paid) do Bridge.removeMoney(src, back.account, back.amount) end
        return false, why or 'failed'
    end

    for _, item in ipairs(items or {}) do
        local added, why = try(addOne, item.name, item.count)
        if not added then return undo(why) end
        given[#given + 1] = item
    end

    for _, account in ipairs({ 'cash', 'bank' }) do
        local amount = money and money[account]
        if amount then
            local added, why = try(Bridge.addMoney, account, amount)
            if not added then return undo(why) end
            paid[#paid + 1] = { account = account, amount = amount }
        end
    end

    return true
end

function Bridge.notify(src, text, kind)
    if src == 0 then
        print(text)
    elseif framework == 'qbox' then
        exports.qbx_core:Notify(src, text, kind)
    elseif framework == 'esx' then
        TriggerClientEvent('esx:showNotification', src, text, kind)
    end
end
