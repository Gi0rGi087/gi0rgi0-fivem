-- Words that nobody may write (Config.BadWords), and words that only some jobs may write (Config.OnlyFor). Only the server looks at them.
-- Text and word are compared without spaces, dots and accents. Numbers and other signs count as the letters that they look like, FUUUCK has one u too,
-- and a sign between two letters may stand for a letter: F*CK, P♥LICE.

Words = {}

-- What each sign looks like, and what else it could be.
local PLAIN = {
    ['0'] = 'O', ['1'] = 'I', ['2'] = 'Z', ['3'] = 'E', ['4'] = 'A', ['5'] = 'S', ['6'] = 'G', ['7'] = 'T', ['8'] = 'B', ['9'] = 'G', ['¹'] = 'I', ['²'] = 'Z', ['³'] = 'E', ['ª'] = 'A', ['º'] = 'O',
    ['$'] = 'S', ['§'] = 'S', ['@'] = 'A', ['€'] = 'E', ['£'] = 'L', ['¥'] = 'Y', ['¢'] = 'C', ['©'] = 'C', ['ß'] = 'SS', ['Æ'] = 'AE', ['Œ'] = 'OE',
}
local ALSO = { ['1'] = 'L', ['¹'] = 'L', ['€'] = 'C', ['£'] = 'E' }
for plain, others in pairs({                            -- accents, and letters of the Greek and Cyrillic alphabets that look the same
    A = 'ÀÁÂÃÄÅĀĂĄΑΆАΛ', B = 'ΒВ', C = 'ÇĆĈĊČС', D = 'ÐĎĐ', E = 'ÈÉÊËĒĔĖĘĚΕΈЀЁЕΣ', G = 'ĜĞĠĢ', H = 'ĤĦΗΉН', I = 'ÌÍÎÏĨĪĬĮİΙΊΪІЇ', J = 'ĴЈ', K = 'ĶΚКЌ', L = 'ĹĻĽĿŁ',
    M = 'ΜМ', N = 'ÑŃŅŇΝ', O = 'ÒÓÔÕÖØŌŎŐΟΌО', P = 'ΡР', R = 'ŔŖŘ', S = 'ŚŜŞŠȘЅ', T = 'ŢŤŦȚΤТ', U = 'ÙÚÛÜŨŪŬŮŰŲ', W = 'Ŵ', X = 'ΧХ', Y = 'ÝŶŸΥΎΫУЎ', Z = 'ŹŻŽΖ',
}) do
    for _, code in utf8.codes(others) do PLAIN[utf8.char(code)] = plain end
end

-- Harmless words in which a forbidden one stands. Two words are written as one: MAINE COON.
local HARMLESS = {}
for word in ([[ SHIITAKE SHIITAKES SHITAKE SHITAKES SHIITE SHIITES SHITARA SHITAN SHITANJING SHITUO SHITAMACHI SHITENNOJI BITCHE KURWAI SNIGGER SNIGGERS SNIGGERED SNIGGERING NIGGARD
    NIGGARDLY MAINECOON MAINECOONS COONCAT COONCATS COONRAPIDS SPICAND SPICN SPICSPAN ]]):gmatch('%S+') do HARMLESS[word] = true end

-- 'letter', 'number' (also a sign that looks like a letter: $), 'sign', or nothing for a blank
local function kind(sign)
    if not sign or sign == ' ' then return nil end
    if sign:find('^%a$') then return 'letter' end
    local code = utf8.codepoint(sign)
    if code >= 0xC0 and code < 0x2000 and code ~= 0xD7 and code ~= 0xF7 and code ~= 0x387 then return 'letter' end                             -- without × ÷ ·
    return PLAIN[sign] and 'number' or 'sign'
end

-- The signs of a text and their kinds, without the apostrophes in the middle of a word: IT'S. With `marks` one may stand for a letter too (F'CK), but not
-- in NAZ'S KEBAB.
local function cut(text, marks)
    local all, signs, kinds = {}, {}, {}
    for _, code in utf8.codes(text) do all[#all + 1] = utf8.char(code) end
    for n, sign in ipairs(all) do
        local inside = (sign == "'" or sign == '’' or sign == '‘') and kind(all[n - 1]) == 'letter' and kind(all[n + 1]) == 'letter'
        if not inside or marks and (all[n + 1] ~= 'S' or kind(all[n + 2]) == 'letter') then
            signs[#signs + 1] = sign
            kinds[#signs] = kind(sign)
        end
    end
    return signs, kinds
end

-- The letters of a text without everything between them: { letter, also = it could be this one too, number = it was one, first or last of its piece?,
-- begins, ends = and is it really the whole word? In S H O P only the S begins one, run = how often it stands here one after the other,
-- bare = no real letter in its piece }
local function letters(text)
    local signs, kinds = cut(text)
    local function real(n) return kinds[n] == 'letter' or kinds[n] == 'number' end
    for n, sign in ipairs(signs) do
        if (sign == '!' or sign == '¡') and kinds[n - 1] == 'letter' and kinds[n + 1] == 'letter' then signs[n], kinds[n] = '1', 'number' end          -- SH!T
    end
    local out, piece = {}, 1
    for n, sign in ipairs(signs) do
        if real(n) then
            local start = #out + 1
            for letter in (PLAIN[sign] or sign):gmatch(utf8.charpattern) do out[#out + 1] = { letter, also = ALSO[sign], number = kinds[n] == 'number', digit = sign:find('%d') ~= nil } end
            if not real(n - 1) then out[start].first, piece = true, start end
            if not real(n + 1) then
                out[#out].last = true
                local bare = true
                for at = piece, #out do bare = bare and out[at].number end
                for at = piece, #out do out[at].bare = bare end
            end
        end
    end
    local from = 1
    for n, letter in ipairs(out) do
        local before, after = out[n - 1], out[n + 1]
        local alone = letter.first and letter.last
        letter.begins = letter.first and not (alone and before and before.first and before.last and before.number == letter.number)
        letter.ends = letter.last and not (alone and after and after.first and after.last and after.number == letter.number)
        if not after or after[1] ~= letter[1] then
            for same = from, n do out[same].run = n - from + 1 end
            from = n + 1
        end
    end
    return out
end

local function same(here, letter) return here[1] == letter or here.also == letter end

-- Does a word begin or end here? A number beside it does not belong to it: LSPD1 is LSPD.
local function begins(text, n) return text[n].begins or not text[n].number and not text[n].first and text[n - 1].number end
local function ends(text, n) return text[n].ends or not text[n].number and not text[n].last and text[n + 1].number end

-- Does the word stand here, from letter number `from` on? Then where it ends. It may be pulled apart (F U C K, FU CKING). Then it has to begin where a word
-- begins, and to end where one ends, unless only bits of one or two letters stand before: PASS HIT and BIT CHANGE are harmless.
local function stands(text, from, word)
    local i, bit, longest, split, real, bare = from, 0, 0, false, 0, false
    for n, letter in ipairs(word) do
        repeat
            local here = text[i]
            if not here or not same(here, letter) then return false end
            if i > from and text[i - 1].last then longest, bit, split = math.max(longest, bit), 0, true end
            bit, real, bare, i = bit + 1, real + (here.digit and 0 or 1), bare or here.bare, i + 1
            local after = text[i]                                            -- the same letter once more? Not the first one of the next word: FUCK KEVIN
        until not after or word[n + 1] and same(after, word[n + 1]) or not same(after, letter) or n == #word and text[i - 1].last
            or word.one or word.alone and n < #word and after.run < 3        -- KKKK is a laugh, PUUTA is wood
    end
    longest = math.max(longest, bit)
    local first, last = text[from], text[i - 1]
    if word.numbers then
        local before, after = text[from - 1], text[i]                        -- 14 88, but no part of a longer number
        return first.first and last.last and (not split or not (before and before.number) and not (after and after.number)) and i - 1
    end
    if real == 0 or real == 1 and not (first.digit and last.digit) then return false end                         -- 455 is a number, A55 and 600K are too, but not A$$
    if word.begins and not begins(text, from) or word.ends and not ends(text, i - 1) then return false end
    if split and longest > 1 and (word.alone or bare or not first.first or not last.last and longest > 2) then return false end                  -- TOP 5 HITS
    return i - 1
end

-- The letters of a text with signs in the middle of words, or nothing if there are none. Each of these signs may be any letter: { letter, any = it may be,
-- star = people swear with it, tail = it ends the word: SHI*, torn = what it parts cannot be two words: F and CK, joined = no blank stands before it }
local function censored(text)
    local signs, kinds = cut(text, true)
    local parts, out, found, at = {}, {}, false, 1                           -- parts: [sign] = the piece of a word that it belongs to. A number alone is none
    while at <= #signs do
        local from, part = at, {}
        while kinds[at] == 'letter' or kinds[at] == 'number' and (signs[at]:find('%d') or not kinds[at - 1] and kinds[at + 1] == 'letter') do       -- $H*T
            local vowel = kinds[at] == 'letter' and (PLAIN[signs[at]] or signs[at]):find('[AEIOUY]') ~= nil
            part.letter, part.vowel, part.opens = part.letter or kinds[at] == 'letter', part.vowel or vowel, part.opens or at == from and vowel
            at = at + 1
        end
        part.size = at - from
        for n = from, part.letter and at - 1 or 0 do parts[n] = part end
        if at == from then at = at + 1 end
    end
    for n, sign in ipairs(signs) do
        if parts[n] then
            local start = #out + 1
            for letter in (PLAIN[sign] or sign):gmatch(utf8.charpattern) do out[#out + 1] = { letter, also = ALSO[sign], number = kinds[n] == 'number', digit = sign:find('%d') ~= nil, joined = true } end
            out[start].first, out[#out].last, out[start].joined = not parts[n - 1], not parts[n + 1], kinds[n - 1] ~= nil
            out[start].begins, out[#out].ends = out[start].first, out[#out].last
        elseif kinds[n] then
            local left, right, star, tail = n, n, ('*#@%$!'):find(sign, 1, true) ~= nil, sign == '*' or sign == '#'                     -- F@#K
            while kinds[left] and not parts[left] do left = left - 1 end
            while kinds[right] and not parts[right] do right = right + 1 end
            left, right = parts[left], parts[right]
            if left and right or tail and parts[n - 1] then
                local torn = right and (not right.vowel or not left.vowel and (left.size > 1 or not right.opens))
                out[#out + 1], found = { sign, any = true, star = star, tail = not right, torn = torn, joined = true }, true
            end
        end
    end
    return found and out or nil
end

-- Does the word stand here with signs in the place of letters? It has to begin where a word begins, and to end where one ends, unless what the signs part
-- cannot be words: F★CKYOU, but KUNG FU★KARATE is harmless. And three of its letters have to be there, so that S♥♥T is two people in love. With the
-- signs that people swear with it may be two: F**K, F@#K.
local function hides(text, from, word)
    if word.numbers or #word < 4 or text[from].any or not begins(text, from) then return false end
    local real, numbers, stars, torn, any = 0, 0, true, false, false
    for n, letter in ipairs(word) do
        local here = text[from + n - 1]
        if not here or n > 1 and not here.joined or not here.any and not same(here, letter) then return false end
        if here.any then
            any, stars, torn = true, stars and here.star, torn or here.torn
        elseif here.digit then
            numbers = numbers + 1
        else
            real = real + 1
        end
    end
    local to = from + #word - 1
    local last, after = text[to], text[to + 1]
    if not any or last.any and (word.alone or not last.tail) or real < (stars and numbers == 0 and not last.any and 2 or 3) then return false end
    local whole = last.any or ends(text, to)
    return (whole or not word.ends and (torn or after.last and after[1] == 'S')) and to
end

-- Is what was found only a part of a harmless word?
local function harmless(text, from, to)
    local function whole(a, b)
        while a > 1 and not begins(text, a) do a = a - 1 end
        while b < #text and not ends(text, b) do b = b + 1 end
        local out = {}
        for n = a, b do out[#out + 1] = text[n][1] end
        return HARMLESS[table.concat(out)]
    end
    return whole(from, to) or from > 1 and whole(from - 1, to) or to < #text and whole(from, to + 1)
end

-- A list of words, sorted by their first letters. name = the setting they come from, more = what belongs to each of them.
local function sorted(list, words, name, more)
    for _, entry in ipairs(words or {}) do
        local text = tostring(entry)
        local word = { begins = text:find('^%s') ~= nil, ends = text:find('%s$') ~= nil, numbers = not text:find('[^%d%s]'), one = true, more = more }
        word.alone = word.begins and word.ends
        for n, letter in ipairs(letters(Paint.clean(text, 100))) do word[n], word.one = letter[1], word.one and letter[1] == (word[1] or letter[1]) end
        if #word > 1 then
            list[word[1]] = list[word[1]] or {}
            table.insert(list[word[1]], word)
        else
            print(('^3config.lua: Config.%s: "%s" is left out, a single letter would forbid almost every text.^7'):format(name, text))
        end
    end
    return list
end

local forbidden, reserved = sorted({}, Config.BadWords, 'BadWords'), {}
for _, entry in ipairs(Config.OnlyFor or {}) do sorted(reserved, entry, 'OnlyFor', entry.jobs) end

-- Calls found(word) for each word of the list that stands in the text, until it returns true. The two lines of a sign count as one text.
local function look(list, lines, found)
    local text = table.concat(lines, ' ')
    local function through(signs, test)
        for from, letter in ipairs(signs) do
            for _, first in ipairs({ letter[1], letter.also }) do
                for _, word in ipairs(list[first] or {}) do
                    local to = test(signs, from, word)
                    if to and not harmless(signs, from, to) and found(word) then return true end
                end
            end
        end
        return false
    end
    return through(letters(text), stands) or through(censored(text) or {}, hides)
end

-- true if a word that is not allowed stands on the sign
function Words.bad(lines) return look(forbidden, lines, function() return true end) end

-- true if a word stands on it that is reserved for other jobs. has(jobs) = does he have one of them?
function Words.reserved(lines, has) return look(reserved, lines, function(word) return not has(word.more) end) end
