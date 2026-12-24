-- Words that nobody may write: Config.BadWords. Only the server looks at them.
-- Text and word are compared without spaces, dots and accents. Numbers count as the letters that they look like, * and # between two letters as any
-- letter, and FUUUCK has one u too.

Words = {}

local PLAIN = { ['0'] = 'O', ['1'] = 'I', ['2'] = 'Z', ['3'] = 'E', ['4'] = 'A', ['5'] = 'S', ['6'] = 'G', ['7'] = 'T', ['8'] = 'B', ['9'] = 'G', ['$'] = 'S', ['@'] = 'A', ['ß'] = 'SS', ['Æ'] = 'AE', ['Œ'] = 'OE' }
for plain, others in pairs({                            -- accents, and letters of the Greek and Cyrillic alphabets that look the same
    A = 'ÀÁÂÃÄÅĀĂĄΑΆА', B = 'ΒВ', C = 'ÇĆĈĊČС', D = 'ÐĎĐ', E = 'ÈÉÊËĒĔĖĘĚΕΈЀЁЕ', G = 'ĜĞĠĢ', H = 'ĤĦΗΉН', I = 'ÌÍÎÏĨĪĬĮİΙΊΪІЇ', J = 'ĴЈ', K = 'ĶΚКЌ', L = 'ĹĻĽĿŁ',
    M = 'ΜМ', N = 'ÑŃŅŇΝ', O = 'ÒÓÔÕÖØŌŎŐΟΌО', P = 'ΡР', R = 'ŔŖŘ', S = 'ŚŜŞŠȘЅ', T = 'ŢŤŦȚΤТ', U = 'ÙÚÛÜŨŪŬŮŰŲ', W = 'Ŵ', X = 'ΧХ', Y = 'ÝŶŸΥΎΫУЎ', Z = 'ŹŻŽΖ',
}) do
    for _, code in utf8.codes(others) do PLAIN[utf8.char(code)] = plain end
end

local MARKS = {}                                                             -- they stand for any letter: F*CK, SH|T, FU(K
for _, code in utf8.codes('*#|(<@¢©') do MARKS[utf8.char(code)] = true end

local function isLetter(sign)
    if not sign then return false end
    local code = utf8.codepoint(sign)
    return PLAIN[sign] ~= nil or sign:find('^%w$') ~= nil or code >= 0xC0 and code < 0x2000 and code ~= 0xD7 and code ~= 0xF7      -- without × and ÷
end

-- The letters of a text without everything between them: { letter, also = it could be this one too, any = it could be any, first or last of its word?,
-- digit = it was a number }. And: does a mark stand for a letter here? They do so only with `marks`, and with a letter on both sides (F**K).
local function letters(text, marks)
    local signs, is, any, out = {}, {}, {}, {}
    for _, code in utf8.codes(text) do signs[#signs + 1] = utf8.char(code) end
    for n, sign in ipairs(signs) do
        if sign == '!' and isLetter(signs[n - 1]) and isLetter(signs[n + 1]) then signs[n] = '1' end        -- SH!T
        is[n] = isLetter(signs[n])
    end
    local from = nil                                                         -- the first mark after a letter
    for n, sign in ipairs(marks and signs or {}) do
        if MARKS[sign] then
            from = from or is[n - 1] and n
        else
            for between = from and is[n] and from or n, n - 1 do any[between] = true end
            from = nil
        end
    end
    for n, sign in ipairs(signs) do
        local before, after = is[n - 1] or any[n - 1], is[n + 1] or any[n + 1]
        if any[n] then
            out[#out + 1] = { sign, any = true, digit = true }
        elseif is[n] then
            local start = #out + 1
            for letter in (PLAIN[sign] or sign):gmatch(utf8.charpattern) do
                out[#out + 1] = { letter, also = sign == '1' and 'L' or nil, digit = sign:find('%d') ~= nil }
            end
            out[start].first, out[#out].last = not before, not after
        end
    end
    return out, next(any) ~= nil
end

local function same(here, letter) return here[1] == letter or here.also == letter end

-- Does the word stand here, from letter number `from` on? It may be pulled apart (F U C K, FU CKING). Then it has to begin where a word begins, and
-- to end where one ends, unless only bits of one or two letters stand before: PASS HIT and BIT CHANGE are harmless.
-- word.alone: only the word itself, or letter by letter.
local function stands(text, from, word)
    local i, bit, longest, split, real = from, 0, 0, false, word.digits
    for n, letter in ipairs(word) do
        repeat
            local here = text[i]
            if not here or not here.any and not same(here, letter) then return false end
            if i > from and text[i - 1].last then longest, bit, split = math.max(longest, bit), 0, true end
            bit, real, i = bit + 1, real or not here.digit, i + 1
            local after = text[i]                                            -- the same letter once more? But the K of KEVIN is not one of FUCK KEVIN's first word
        until not after or here.any or word[n + 1] and same(after, word[n + 1]) or not same(after, letter) or n == #word and text[i - 1].last
    end
    local first, last = text[from].first, text[i - 1].last
    if not real or text[i - 1].any then return false end                     -- 455 is a number, and SHOP***OPEN is no PORN
    if word.alone then return first and last and (not split or math.max(longest, bit) == 1) end
    return not split or first and (last or longest <= 2)
end

local list = {}                                                              -- [first letter] = { words }
for _, entry in ipairs(type(Config.BadWords) == 'table' and Config.BadWords or {}) do
    local text = (type(entry) == 'string' or type(entry) == 'number') and tostring(entry) or ''
    local word = { alone = text:find('^%s.*%s$') ~= nil, digits = not text:find('[^%d%s]') }
    for n, letter in ipairs(letters(Picture.clean(text, 100))) do word[n] = letter[1] end
    if #word > 1 then
        list[word[1]] = list[word[1]] or {}
        table.insert(list[word[1]], word)
    else
        print(('Config.BadWords: "%s" is left out, a single letter would forbid almost every text.'):format(text))
    end
end

local function bad(text)
    for from, letter in ipairs(text) do
        for _, first in ipairs({ letter[1], letter.also }) do
            for _, word in ipairs(list[first] or {}) do
                if stands(text, from, word) then return true end
            end
        end
    end
    return false
end

-- true if a word that is not allowed stands on one of the pages. The lines of a page count as one text.
function Words.bad(pages)
    for _, page in ipairs(pages) do
        local text = table.concat(page.lines, ' ')
        if bad((letters(text))) then return true end
        local other, used = letters(text, true)
        if used and bad(other) then return true end
    end
    return false
end
