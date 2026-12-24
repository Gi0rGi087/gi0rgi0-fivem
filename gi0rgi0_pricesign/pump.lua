-- One line in the manifest of your petrol script, and its pumps charge what the sign says. README, "Your petrol script":
--     shared_script '@gi0rgi0_pricesign/pump.lua'
-- This file runs inside that script, in the game of every player. It changes nothing in its files: whenever the script looks up its own price, it gets the one
-- of the station where the player stands, for the vehicle that he has driven, also if its sign has been packed up. Its own price counts where no station of ours is
-- near, and while gi0rgi0_pricesign does not run.

local SIGN = 'gi0rgi0_pricesign'

if IsDuplicityVersion() then
    if GetResourceState(SIGN) ~= 'started' then
        print(('^3%s has to start before %s, or its pumps cannot ask the signs. In server.cfg "ensure %s" has to stand above it.^7'):format(SIGN, GetCurrentResourceName(), SIGN))
    end
    return
end

-- kind: for scripts that sell electricity at chargers of their own. There it is 'electric', and at their pumps false: anything but that.
local function price(kind)
    local ok, now = pcall(function() return exports[SIGN]:Price(false, kind) end)
    return ok and type(now) == 'number' and now or nil
end

-- From now on settings[key] is worked out anew every time: from(price of the sign), or the old number.
local function live(settings, key, from, kind)
    local old, meta = settings[key], getmetatable(settings)
    if type(old) ~= 'number' then return false end
    settings[key] = nil
    local before = meta and meta.__index
    local new = {}
    for name, value in pairs(meta or {}) do new[name] = value end
    function new.__index(it, name)
        if name == key then
            local now = price(kind)
            return now and from(now) or old
        end
        if type(before) == 'function' then return before(it, name) end
        return before and before[name]
    end
    setmetatable(settings, new)
    return true
end

-- Which script is it? What stands in its settings says so, the same as in petrol.lua.
CreateThread(function()                                -- when all its files have run
    local settings = Config
    if type(settings) ~= 'table' and type(require) == 'function' then
        local ok, found = pcall(require, 'config')
        settings = ok and found
    end
    if type(settings) ~= 'table' then return end
    local tax = type(settings.GlobalTax) == 'number' and 1 + settings.GlobalTax / 100
    if type(settings.refillValue) == 'number' and settings.exploitdrop == nil and settings.PlayerOwnedGasStationsEnabled ~= true then
        if live(settings, 'priceTick', function(now) return now * settings.refillValue end) then       -- ox_fuel: so much for every tick
            local send = TriggerServerEvent            -- it adds up the ticks, and money has no cents there
            function TriggerServerEvent(event, sum, ...)
                if event == 'ox_fuel:pay' and type(sum) == 'number' then sum = math.floor(sum + .5) end
                return send(event, sum, ...)
            end
        end
    elseif settings.PlayerOwnedGasStationsEnabled ~= true and type(settings.CostMultiplier) == 'number' then
        local function own(now) return tax and now / tax or now * 1.5 end                               -- ps-fuel and cdn-fuel add a tax, LegacyFuel divides by 1.5
        local at_a_pump                                -- nothing = whatever his vehicle takes
        if settings.ElectricVehicleCharging == true and live(settings, 'ElectricChargingPrice', own, 'electric') then at_a_pump = false end      -- cdn-fuel has chargers
        live(settings, 'CostMultiplier', own, at_a_pump)
    else
        live(settings, 'FuelPrice', function(now) return now end)                                       -- qb-fuel. Its server has to ask as well
    end
end)
