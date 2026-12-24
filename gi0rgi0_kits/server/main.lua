-- Core of Item Kits: giving a kit, one-time claims, the staff and starter commands.
-- The paid edition adds server/paid.lua on top of this file.

Kits = { edition = 'free', hooks = {} }

local busy, last = {}, {}

function Kits.debug(text, ...)
    if Config.Debug then
        print(('[gi0rgi0_kits] ' .. text):format(...))
    end
end

-- The language a player reads: their own choice (paid edition), else the server's default.
function Kits.lang(src)
    if src and src > 0 and Config.PlayerLanguage then
        local lang = Player(src).state.kitsLang
        if LanguageExists(lang) then return lang end
    end
    return Config.Locale
end

function Kits.say(src, kind, key, ...)
    local text = T(Kits.lang(src), key, ...)
    Bridge.notify(src, text, kind)
    return text
end

function Kits.label(src, kitId)
    local kit = Config.Kits[kitId]
    return kit and KitText(Kits.lang(src), kit.label, kitId) or tostring(kitId)
end

-- Runs one claim at a time per player, and at most two a second, so quick requests can neither overlap nor pile up.
function Kits.locked(src, fn)
    local now = GetGameTimer()
    if busy[src] or (last[src] and now - last[src] < 500) then return false, 'busy' end
    busy[src], last[src] = true, now
    local ok, a, b, c = pcall(fn)
    busy[src] = nil
    if not ok then
        print(('[gi0rgi0_kits] ^1error: %s^7'):format(a))
        return false, 'failed'
    end
    return a, b, c
end

AddEventHandler('playerDropped', function()
    busy[source], last[source] = nil, nil
end)

-- True if the kit is set up correctly and all its items fit; else false and a reason key.
function Kits.fits(src, kit)
    if kit.broken then return false, 'bad_item' end
    return Bridge.canCarry(src, kit.items or {})
end

-- Gives the whole kit to a player, or nothing. Returns true, or false and a reason key.
function Kits.give(target, kitId, givenBy)
    local kit = Config.Kits[kitId]
    local fits, why = Kits.fits(target, kit)
    if not fits then
        return false, why
    end

    local given, reason = Bridge.giveAll(target, kit.items, Kits.edition == 'paid' and kit.money or nil)
    if not given then
        return false, reason
    end

    for _, hook in ipairs(Kits.hooks) do
        hook(target, kitId, givenBy)
    end
    return true
end

-- One-time claim: refused if this owner already has the kit.
function Kits.claimOnce(src, kitId)
    if Config.Kits[kitId].staffOnly then return false, 'staff_only' end          -- a mistake in config.lua: in doubt nobody gets it by himself
    local owner = Bridge.owner(src, Config.ClaimPer)
    if not owner then return false, 'not_loaded' end

    -- Checked before space, so a player who already claimed hears that, not "not enough room".
    if MySQL.scalar.await('SELECT 1 FROM gi0rgi0_kit_claims WHERE owner = ? AND kit = ?', { owner, kitId }) then
        return false, 'already_claimed'
    end

    local fits, why = Kits.fits(src, Config.Kits[kitId])
    if not fits then return false, why end

    -- The primary key stops a second claim even if two servers or sessions race.
    local inserted = MySQL.update.await('INSERT IGNORE INTO gi0rgi0_kit_claims (owner, kit) VALUES (?, ?)', { owner, kitId })
    if inserted == 0 then return false, 'already_claimed' end

    local ok, reason = Kits.give(src, kitId, nil)
    if not ok then
        MySQL.update.await('DELETE FROM gi0rgi0_kit_claims WHERE owner = ? AND kit = ?', { owner, kitId })
        return false, reason
    end
    return true
end

-- A player claims a kit: by command, or from the menu of the paid edition. /givekit does not come through here.
function Kits.tryClaim(src, kitId)
    return Kits.locked(src, function()
        -- An owner's own bridge.lua from before 1.3.0 cannot answer these two.
        if not Config.ClaimWhileDead and Bridge.isDown and Bridge.isDown(src) then return false, 'dead' end
        if not Config.ClaimWhileHandcuffed and Bridge.isHandcuffed and Bridge.isHandcuffed(src) then return false, 'handcuffed' end
        -- The paid edition checks every rule (jobs, permission, cooldown) through Kits.claim.
        return (Kits.claim or Kits.claimOnce)(src, kitId)
    end)
end

function Kits.isWhole(number)
    return type(number) == 'number' and number >= 1 and number % 1 == 0
end

-- The items of a kit as { name = ..., count = ... }. Also understood: 'water', { 'water' }, { water = 3 }, { { 'water', 3 } }, { name = 'water', count = 3 }.
local function itemsOf(kit)
    local written = type(kit.items) == 'table' and kit.items or { kit.items or nil }
    if written.name or written.item then written = { written } end
    local list, named = {}, {}
    for _, item in ipairs(written) do list[#list + 1] = type(item) == 'table' and item or { name = item } end
    for name, count in pairs(written) do
        if type(name) == 'string' then named[#named + 1] = { name = name, count = count } end
    end
    table.sort(named, function(a, b) return a.name < b.name end)
    for _, item in ipairs(named) do list[#list + 1] = item end
    for _, item in ipairs(list) do
        item.name = item.name or item.item or item[1]
        item.count = item.count or item.amount or item[2]
        item.count = tonumber(item.count) or item.count
    end
    return list
end

-- What a kit can have, and in which edition. Any other word does nothing. If it looks like a limit ("job" for "jobs"), the kit would be for everybody.
local MEANS = { label = 'free', description = 'free', items = 'free', once = 'free', money = 'paid', cooldown = 'paid', jobs = 'paid', ace = 'paid', aceLabel = 'paid' }
local LIMITS = { 'job', 'gang', 'grade', 'group', 'rank', 'role', 'perm', 'licen', 'identifier', 'citizen', 'allow', 'only', 'staff', 'admin', 'vip', '^ace' }
local function checkWords(kit, warn)
    local closed = false
    for word in pairs(kit) do
        if MEANS[word] ~= 'free' and MEANS[word] ~= Kits.edition then
            local limit = false
            for _, part in ipairs(LIMITS) do limit = limit or word ~= 'aceLabel' and tostring(word):lower():find(part) ~= nil end
            closed = closed or limit
            if MEANS[word] then
                warn('"%s" is for the paid edition only, %s', word, limit and 'so here only staff can give this kit' or 'here it does nothing')
            else
                warn('"%s" means nothing here, look at the list above the kits in config.lua%s', word, limit and '. It looks like a limit, so until then only staff can give this kit' or '')
            end
        end
    end
    return closed
end

-- Names every mistake in Config.Kits in the console, and marks a kit that cannot be given as broken.
local function checkKits()
    for id, kit in pairs(Config.Kits) do
        local function warn(text, ...)
            print(('[gi0rgi0_kits] ^3kit "%s": %s^7'):format(id, text:format(...)))
        end

        if type(kit) ~= 'table' then
            warn('it needs brackets of its own, { label = ..., items = ... }. Until then there is no such kit')
            Config.Kits[id] = nil
        else
            kit.staffOnly = checkWords(kit, warn)
            kit.items = itemsOf(kit)
            for _, item in ipairs(kit.items) do
                if type(item.name) ~= 'string' then
                    kit.broken = true
                    warn("an item has no name. Write it as { name = 'water', count = 3 }")
                else
                    for word in pairs(item.count == nil and item or {}) do
                        if word ~= 'name' and word ~= 'item' and word ~= 1 then
                            warn('"%s" means nothing for "%s", how many is written as count = 3. Until then it is 1', word, item.name)
                        end
                    end
                    if item.count == nil then item.count = 1 end
                    if not Kits.isWhole(item.count) then
                        kit.broken = true
                        warn('the count of "%s" must be a whole number, 1 or more', item.name)
                    end
                    if not Bridge.itemExists(item.name) then
                        warn('item "%s" does not exist in your inventory; this kit will fail', item.name)
                    end
                end
            end
            local money = Kits.edition == 'paid' and kit.money
            if #kit.items == 0 and (not money or type(money) == 'table' and not next(money)) then
                kit.broken = true
                warn("there is nothing in it. Write its items as { { name = 'water', count = 3 } }")
            end
            if Kits.checkRules then Kits.checkRules(kit, warn, id) end
        end
    end

    if Config.StarterCommand and not Config.Kits[Config.StarterKit] then
        print(('[gi0rgi0_kits] ^3Config.StarterKit is "%s", which is not in Config.Kits^7'):format(Config.StarterKit))
    end
end

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS gi0rgi0_kit_claims (
            owner VARCHAR(80) NOT NULL,
            kit VARCHAR(50) NOT NULL,
            claimed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (owner, kit)
        )
    ]])
    if Kits.onReady then Kits.onReady() end

    -- Waits up to a minute for a framework that starts after this resource, then for its items.
    local framework, inventory = Bridge.detect()
    local waited = 0
    while waited < 60 and not (framework and inventory and Bridge.itemsReady()) do
        Wait(1000)
        waited = waited + 1
        framework, inventory = Bridge.detect()
    end
    if not framework or not inventory then
        print('[gi0rgi0_kits] ^1No supported framework or inventory found. This script needs Qbox, QBCore or ESX Legacy.^7')
        return
    end
    print(('[gi0rgi0_kits] ready: %s with %s inventory (%s edition)'):format(framework, inventory, Kits.edition))
    checkKits()
end)

if Config.StaffCommand then RegisterCommand(Config.StaffCommand, function(src, args)
    -- /givekit [server id] [kit], or /givekit [kit] to give it to yourself.
    local target, kitId = tonumber(args[1]), args[2]
    if not target and args[1] and not args[2] and src ~= 0 then
        target, kitId = src, args[1]
    end
    local kit = kitId and Config.Kits[kitId]

    if not kit then
        return Kits.say(src, 'error', 'unknown_kit', kitId or '')
    end
    if not target or not GetPlayerName(target) or not Bridge.isLoaded(target) then
        return Kits.say(src, 'error', 'unknown_player', args[1] or '')
    end

    local ok, reason = Kits.give(target, kitId, src)
    Kits.debug('staff %s gave %s to %s: %s', src, kitId, target, ok and 'ok' or reason)

    if ok then
        Kits.say(target, 'success', 'claimed', Kits.label(target, kitId))
        if src ~= target then
            Kits.say(src, 'success', 'gave_staff', Kits.label(src, kitId), GetPlayerName(target))
        end
    else
        Kits.say(src, 'error', reason, Kits.label(src, kitId))
    end
end, true) end

if Config.StarterCommand then
    RegisterCommand(Config.StarterCommand, function(src)
        if src == 0 then return end
        local kitId = Config.StarterKit
        if not Config.Kits[kitId] then
            return Kits.say(src, 'error', 'unknown_kit', kitId)
        end

        local ok, reason, remaining = Kits.tryClaim(src, kitId)
        Kits.debug('%s claim of %s: %s', src, kitId, ok and 'ok' or reason)
        if reason == 'busy' then return end

        if ok then
            Kits.say(src, 'success', 'claimed', Kits.label(src, kitId))
        elseif reason == 'cooldown' then
            Kits.say(src, 'error', 'cooldown', Kits.label(src, kitId), FormatDuration(Kits.lang(src), remaining))
        else
            Kits.say(src, 'error', reason, Kits.label(src, kitId))
        end
    end, false)
end
