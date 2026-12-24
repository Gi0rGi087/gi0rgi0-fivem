-- Which season is it? No natives here, so the tests can ask about every day of two hundred years.

Calendar = {}

local USUAL = {                                        -- if the owner has thrown the whole setting away
    valentine = { '7 February', '15 February' }, easter = { 'easter - 10', 'easter + 1' }, summer = { '21 June', '31 August' },
    halloween = { '17 October', '1 November' }, christmas = { '1 December', '2 January' },
}
local MONTHS = { 'january', 'february', 'march', 'april', 'may', 'june', 'july', 'august', 'september', 'october', 'november', 'december' }
local LONG = { 31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
local FILLING = { st = true, nd = true, rd = true, th = true, of = true, the = true }                        -- 7th of February
local TAKEN = { own = true, auto = true, on = true, off = true, set = true }                                -- words of the command

-- Days, counted from the same day long ago, so that two dates can be compared
function Calendar.count(year, month, day)
    if month <= 2 then year, month = year - 1, month + 12 end
    return 365 * year + year // 4 - year // 100 + year // 400 + (153 * (month - 3) + 2) // 5 + day
end

-- And back
function Calendar.date(days)
    local year = (10000 * days + 14780) // 3652425
    local rest = days - (365 * year + year // 4 - year // 100 + year // 400)
    if rest < 1 then
        year = year - 1
        rest = days - (365 * year + year // 4 - year // 100 + year // 400)
    end
    local month = (5 * rest - 3) // 153
    local day = rest - (153 * month + 2) // 5
    return month < 10 and year or year + 1, month < 10 and month + 3 or month - 9, day
end

-- Easter Sunday: month and day. By the rule of most churches, or by that of the eastern ones, in our calendar.
function Calendar.easter(year, orthodox)
    local a, b, c = year % 19, year // 100, year % 100
    if orthodox then
        local d = (19 * a + 15) % 30
        local e = (2 * (year % 4) + 4 * (year % 7) - d + 34) % 7
        local _, month, day = Calendar.date(Calendar.count(year, (d + e + 114) // 31, (d + e + 114) % 31 + 1) + b - b // 4 - 2)
        return month, day
    end
    local h = (19 * a + b - b // 4 - (b - (b + 8) // 25 + 1) // 3 + 15) % 30
    local l = (32 + 2 * (b % 4) + 2 * (c // 4) - h - c % 4) % 7
    local m = h + l - 7 * ((a + 11 * h + 22 * l) // 451) + 114
    return m // 31, m % 31 + 1
end

-- '7 February', 'Feb 7', '7.2.' or 'easter - 10': what is needed to find that day in any year. Or nothing.
function Calendar.day(text)
    if type(text) ~= 'string' then return nil end
    text = text:lower():match('^%s*(.-)%s*$')
    local whose, sign, days = text:match('^(%a*)%s*easter%s*([+-]?)%s*(%d*)$')
    if whose then
        if whose ~= '' and whose ~= 'orthodox' or (sign == '') ~= (days == '') or (tonumber(days) or 0) > 200 then return nil end
        return { orthodox = whose ~= '', easter = tonumber(sign .. days) or 0 }
    end
    local day, month = text:match('^(%d%d?)%.(%d%d?)%.?$')
    if not day then
        for word in text:gmatch('%a+') do
            for n, name in ipairs(MONTHS) do
                if #word >= 3 and name:sub(1, #word) == word then month, word = month and 0 or n, 'of' end         -- 0: two months are none
            end
            if not FILLING[word] then return nil end
        end
        day = text:gsub('%a+', ''):match('^%s*(%d%d?)[%s.,]*$')
    end
    day, month = tonumber(day), tonumber(month)
    if not day or not LONG[month] or day < 1 or day > LONG[month] then return nil end
    return { month = month, day = day }
end

local function inYear(when, year)
    if not when.easter then
        local days = Calendar.count(year, when.month, when.day)
        return when.month == 2 and days == Calendar.count(year, 3, 1) and days - 1 or days                  -- 29 February in a year that has none: the 28th
    end
    local month, day = Calendar.easter(year, when.orthodox)
    return Calendar.count(year, month, day) + when.easter
end

-- The setting as we can use it, and a list of what is wrong with it. What is wrong is left out.
function Calendar.read(setting)
    local out, wrong = {}, {}
    if setting == nil then setting = USUAL end
    if type(setting) ~= 'table' then
        if setting then wrong[1] = "Config.Seasons has to be a list, for example { christmas = { '1 December', '2 January' } }. So there are no seasons." end
        return out, wrong
    end
    for name, days in pairs(setting) do
        local short = tostring(name):lower()
        if type(name) ~= 'string' or TAKEN[short] then
            wrong[#wrong + 1] = ('Config.Seasons: a season cannot be called "%s". It is left out.'):format(tostring(name))
        elseif days == true then                       -- a set without a date: only when somebody asks for it
            out[#out + 1] = { name = short }
        elseif days then
            if type(days) ~= 'table' then days = { days } end
            local first = days.from or days[1]
            local last = days.to or days[2] or first
            local from, to = Calendar.day(first), Calendar.day(last)
            if from and to then
                out[#out + 1] = { name = short, from = from, to = to }
            else
                wrong[#wrong + 1] = ("Config.Seasons, %s: \"%s\" is no date. Write it like '7 February' or 'easter - 10'. The season is left out."):format(short, tostring((from and last or first) or ''))
            end
        end
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    table.sort(wrong)
    return out, wrong
end

-- The season of a day, and the last day of it: name, year, month, day. Nothing: none is on. If two are on, the one that has begun last counts, and if
-- both began on the same day the shorter one.
function Calendar.on(seasons, year, month, day)
    local today, name, began, ends = Calendar.count(year, month, day), nil, nil, nil
    for _, season in ipairs(seasons) do
        local last = season.from and year + 1 or 0     -- a set without a date is never on by itself
        for y = year - 1, last do                      -- one that began last year may still be on
            local from, to = inYear(season.from, y), inYear(season.to, y)
            if to < from then to = inYear(season.to, y + 1) end
            if from <= today and today <= to and (not name or from > began or from == began and to < ends) then
                name, began, ends = season.name, from, to
            end
        end
    end
    if name then return name, Calendar.date(ends) end
end
