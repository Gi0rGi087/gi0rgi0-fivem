-- What the owner has written in config.lua, made usable. The server and every game read it here and come to the same. What nobody can use gets a value
-- that works, and the server console says so, one line for each. The display vehicles are read in server/main.lua.

local function wrong(name, value, what, now)
    if not IsDuplicityVersion() then return end        -- true on the server: the players need not read it
    print(('^3config.lua: Config.%s cannot be %s, it has to be %s. Until then it is %s.^7'):format(name, type(value) == 'table' and 'a list' or ('"%s"'):format(tostring(value)), what, now))
end

local function number(name, usual, what, least, most)
    local value = tonumber(Config[name])
    local now = math.max(least, math.min(most, value or usual))
    if Config[name] ~= nil and now ~= value then wrong(name, Config[name], what, now) end
    Config[name] = now
end

local function switch(name, usual)                     -- 'true' and 'false' in quotation marks are understood
    local said = ({ ['true'] = true, ['false'] = false })[tostring(Config[name]):lower()]
    if said == nil and Config[name] ~= nil then wrong(name, Config[name], 'true or false', tostring(usual)) end
    if said == nil then said = usual end
    Config[name] = said
end

-- One word, '' = no command. FiveM ends the whole script with an error when it gets false here.
local value = Config.Command
local command = (value == nil or value == true) and 'liverycycle' or not value and '' or type(value) == 'string' and value:gsub('^%s*/?', ''):gsub('%s+$', '')
if not command or command:find('%s') then
    wrong('Command', value, 'one word', '/liverycycle')
    command = 'liverycycle'
end
Config.Command = command

switch('AllowEveryone', false)
switch('StopWhenDriven', true)
switch('RestoreOnStop', true)
switch('Debug', false)
number('MinInterval', 2, 'a number of seconds, 1 or more', 1, 86400)
number('MaxInterval', 120, 'a number of seconds and not less than Config.MinInterval', Config.MinInterval, 86400)
number('DefaultInterval', 5, 'a number of seconds between Config.MinInterval and Config.MaxInterval', Config.MinInterval, Config.MaxInterval)
number('MaxCommandVehicles', 20, 'a number', 0, 1000)

-- The texts. What is missing, or what Lua cannot put the seconds into, is English.
local own = type(Config.Text) == 'table' and Config.Text or {}
Config.Text = {
    started     = 'Livery showcase started: changing every %d seconds.',
    stopped     = 'Livery showcase stopped.',
    not_in_car  = 'Sit in the vehicle you want to showcase first.',
    no_liveries = 'This vehicle has only one livery, so there is nothing to cycle.',
    too_many    = 'The server is already cycling the maximum number of vehicles.',
    is_display  = 'This is a permanent display vehicle; change it in config.lua.',
}
for name, english in pairs(Config.Text) do
    local text = own[name]
    if type(text) == 'string' and (name ~= 'started' or pcall(string.format, text, 5)) then
        Config.Text[name] = text
    elseif text ~= nil then
        wrong('Text.' .. name, text, name == 'started' and 'a text with %d for the seconds (and %% for a percent sign)' or 'a text', ('"%s"'):format(english))
    end
end
