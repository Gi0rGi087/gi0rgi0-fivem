-- Text lookup. Each file in locales/ fills Locales['<code>'].
Locales = Locales or {}

-- T(lang, key, ...) returns the text in that language, falling back to the default language, then English.
function T(lang, key, ...)
    local list = Locales[lang] or Locales[Config.Locale] or Locales.en or {}
    local text = list[key] or (Locales[Config.Locale] or {})[key] or (Locales.en or {})[key] or key
    if select('#', ...) > 0 then
        return text:format(...)
    end
    return text
end

-- A kit's label or description: plain text, or a table with one text per language.
function KitText(lang, value, fallback)
    if type(value) == 'table' then
        return value[lang] or value[Config.Locale] or value.en or fallback
    end
    return value or fallback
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
