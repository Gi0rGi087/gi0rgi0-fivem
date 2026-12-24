-- Text lookup. Each file in locales/ fills Locales['<code>'].
Locales = Locales or {}

-- Texts that are newer than 1.2.0, for servers that keep their own locales/en.lua from before.
local added = {
    dead = 'You cannot claim the %s while you are dead or down.',
    handcuffed = 'You cannot claim the %s while you are handcuffed.',
    menu_only_for = 'Only for: %s',
    menu_or_higher = '%s (%s or higher)',
    menu_grade = 'grade %s',
}

-- T(lang, key, ...) returns the text in that language, falling back to the default language, then English.
function T(lang, key, ...)
    local list = Locales[lang] or Locales[Config.Locale] or Locales.en or {}
    local text = list[key] or (Locales[Config.Locale] or {})[key] or (Locales.en or {})[key] or added[key] or key
    if select('#', ...) == 0 then return text end
    -- A mistake in the percent sign of a translation ("% s" for "%s") must not stop anything: the English text takes its place.
    for _, try in ipairs({ text, (Locales.en or {})[key] or added[key] }) do
        local ok, done = pcall(string.format, try, ...)
        if ok then return done end
    end
    return text
end

-- A kit's label or description: plain text, or a table with one text per language.
function KitText(lang, value, fallback)
    if type(value) == 'table' then value = value[lang] or value[Config.Locale] or value.en end
    return value and tostring(value) or fallback
end

function LanguageExists(lang)
    return type(lang) == 'string' and Locales[lang] ~= nil
end

-- 93784 seconds -> "1d 2h" (the two largest units), in the reader's language.
function FormatDuration(lang, seconds)
    seconds = math.max(0, math.floor(seconds or 0))
    local parts = {}
    for _, unit in ipairs({ { 'time_d', 86400 }, { 'time_h', 3600 }, { 'time_m', 60 }, { 'time_s', 1 } }) do
        local n = math.floor(seconds / unit[2])
        if n > 0 then
            parts[#parts + 1] = T(lang, unit[1], n)
            seconds = seconds - n * unit[2]
        end
        if #parts == 2 then break end
    end
    if #parts == 0 then parts[1] = T(lang, 'time_s', 0) end
    return table.concat(parts, ' ')
end
