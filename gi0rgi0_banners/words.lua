-- Words that nobody may write: Config.BadWords. Only the server looks at them. Every script of ours that shows a name to everybody has this same file.
-- Text and word are compared in capitals, without spaces, dots and accents. Numbers, other signs and the "fancy" letters that some pages make out of a name
-- count as the letters that they look like, FUUUCK has one u too, and a sign between two letters may stand for a letter. Signs that nobody sees do not count
-- at all.

Words = {}

-- Signs that nobody sees: line breaks, blanks without width, those that turn the direction of a text, tags, and accents that are written after their letter.
-- For the comparison they are not there.
local HIDDEN = { { 0, 31 }, { 0x7F, 0x9F }, { 0xAD, 0xAD }, { 0x300, 0x36F }, { 0x483, 0x489 }, { 0x61C, 0x61C }, { 0x17B4, 0x17B5 }, { 0x180B, 0x180F }, { 0x1AB0, 0x1AFF }, { 0x1DC0, 0x1DFF },
    { 0x200B, 0x200F }, { 0x2028, 0x202E }, { 0x2060, 0x206F }, { 0x20D0, 0x20FF }, { 0xFE00, 0xFE0F }, { 0xFE20, 0xFE2F }, { 0xFEFF, 0xFEFF }, { 0xFFF0, 0xFFFB }, { 0x1D165, 0x1D182 }, { 0xE0000, 0xE0FFF } }
local function hidden(code)
    for _, row in ipairs(HIDDEN) do
        if code <= row[2] then return code >= row[1] end
    end
    return false
end

-- The same text for people to read, as it was typed, only without the signs that turn it round and those that take room and show nothing. A sign that turns
-- the direction lets everybody read forwards what is written backwards. Accents stay, and so does what joins the letters of Persian and Hindi names.
local GONE = { { 0xAD, 0xAD }, { 0x61C, 0x61C }, { 0x200B, 0x200B }, { 0x200E, 0x200F }, { 0x2028, 0x202E }, { 0x2060, 0x206F }, { 0xFEFF, 0xFEFF }, { 0xFFF0, 0xFFFB }, { 0xE0000, 0xE0FFF } }
function Words.shown(text)
    if type(text) ~= 'string' or not utf8.len(text) then return text end
    return (text:gsub(utf8.charpattern, function(sign)
        local code = utf8.codepoint(sign)
        for _, row in ipairs(GONE) do if code >= row[1] and code <= row[2] then return '' end end
    end))
end

-- Blanks of every width, and signs that look like one
local BLANK = { [32] = true, [160] = true, [0x115F] = true, [0x1160] = true, [0x1680] = true, [0x202F] = true, [0x205F] = true, [0x2800] = true, [0x3000] = true, [0x3164] = true, [0xFFA0] = true }
for code = 9, 13 do BLANK[code] = true end
for code = 0x2000, 0x200A do BLANK[code] = true end

-- "Fancy" letters, as some pages on the internet make them out of a name. First whole alphabets that stand in a row: from, to, the sign that the first one is, and after how many it begins again.
local ROWS = {
    { 0x2074, 0x2079, '4', 6 }, { 0x2080, 0x2089, '0', 10 }, { 0x2460, 0x2468, '1', 9 }, { 0x2474, 0x247C, '1', 9 }, { 0x2488, 0x2490, '1', 9 }, { 0x249C, 0x24B5, 'A', 26 }, { 0x24B6, 0x24E9, 'A', 26 },
    { 0x24F5, 0x24FD, '1', 9 }, { 0x2776, 0x277E, '1', 9 }, { 0x2780, 0x2788, '1', 9 }, { 0x278A, 0x2792, '1', 9 }, { 0x1D400, 0x1D6A3, 'A', 26 }, { 0x1D7CE, 0x1D7FF, '0', 10 },
    { 0x1F110, 0x1F129, 'A', 26 }, { 0x1F130, 0x1F149, 'A', 26 }, { 0x1F150, 0x1F169, 'A', 26 }, { 0x1F170, 0x1F189, 'A', 26 }, { 0x1F1E6, 0x1F1FF, 'A', 26 },
}
-- Then single ones: small capitals, raised and lowered letters, letters with strokes, hooks and rare accents, turned ones, and signs of other alphabets and currencies that these pages take for a letter.
local FANCY = {}
for plain, others in pairs({
    A = 'ǍǎǞǟǠǡǺǻȀȁȂȃȦȧȺɐɑɒᎪᗩᴀᴬᵃḀḁẠạẢảẤấẦầẨẩẪẫẬậẮắẰằẲẳẴẵẶặₐ₳Åⱥ', B = 'ƀƁƂƃɃɓʙ฿ᏴᗷᴮᵇḂḃḄḅḆḇℬ', C = 'ƆƇƈȻȼɔɕϲϹᏟᑕᴄᶜḈḉ₵ℂℭⅭⅽↃↄꟲ🄫', D = 'ƉƊƋƌȡɖɗԀԁᎠᗪᴅᴰᵈḊḋḌḍḎḏḐḑḒḓⅅⅆⅮⅾ∂',
    E = 'ƎƏƐǝȄȅȆȇȨȩɆɇɘəɛɜЄєᎬᕮᗴᴇᴱᵉḔḕḖḗḘḙḚḛḜḝẸẹẺẻẼẽẾếỀềỂểỄễỆệₑℯℰⅇ∃', F = 'ƑƒɟϜϝҒғᖴᵮᶠḞḟ₣ℱꜰꟳ', G = 'ƓǤǥǦǧǴǵɠɡɢʛᏀᴳᵍḠḡ₲ℊ', H = 'ȞȟɥɦʜʰҢңҺһᎻᕼᴴḢḣḤḥḦḧḨḩḪḫẖₕℋℌℍℎⱧⱨ', I = 'ƖƗǏǐȈȉȊȋɨɩɪᏆᴵᵢᵻḬḭḮḯỈỉỊịⁱℐℑℹⅈⅠⅰ',
    J = 'ǰȷɈɉʝʲϳᎫᒍᴊᴶⅉⱼנ', K = 'ƘƙǨǩʞҚқᏦᴋᴷᵏḰḱḲḳḴḵₖ₭KⱩⱪꝀꝁ', L = 'ƚȽɫɬɭʟˡᏞᒪᴸḶḷḸḹḺḻḼḽₗℒℓⅬⅼⱠⱡ', M = 'ɯɱᎷᗰᴍᴹᵐḾḿṀṁṂṃₘ₥ℳⅯⅿⱮ', N = 'ŊŋƝƞǸǹȠɲɳɴᑎᴺṄṅṆṇṈṉṊṋⁿₙ₦ℕ',
    O = 'ƟƠơǑǒǪǫǬǭȌȍȎȏȪȫȬȭȮȯȰȱɵᴏᴼᵒṌṍṎṏṐṑṒṓỌọỎỏỐốỒồỔổỖỗỘộỚớỜờỞởỠỡỢợₒℴⱺᎾ', P = 'ƤƥᏢᑭᴘᴾᵖᵽṔṕṖṗₚ₱ℙⱣ', Q = 'Ɋɋʠԛᑫℚꟴ𐞥', R = 'ȐȑȒȓɌɍɹɻɽɾʀʳᎡᖇᴿᵣṘṙṚṛṜṝṞṟ₹ℛℜℝⱤ🄬', S = 'ƧƨȿʂˢᏚᔕṠṡṢṣṤṥṦṧṨṩẛₛ₴ꜱ',
    T = 'ƫƬƭƮȾʇʈᎢᴛᵀᵗṪṫṬṭṮṯṰṱẗₜ₮ⱦ', U = 'ƯưǓǔǕǖǗǘǙǚǛǜȔȕȖȗɄʉʊᑌᴜᵁᵘᵤᵾṲṳṴṵṶṷṸṹṺṻỤụỦủỨứỪừỬửỮữỰự', V = 'ƲɅʋʌѴѵᏙᐯᴠᵛᵥṼṽṾṿⅤⅴⱽ', W = 'ʍʷԜԝᎳᗯᴡᵂẀẁẂẃẄẅẆẇẈẉẘ₩Ⱳⱳ', X = 'ˣҲҳӾӿ᙭ẊẋẌẍₓⅩⅹ',
    Y = 'ƳƴȲȳɎɏʎʏʸҮүҰұᎩẎẏẙỲỳỴỵỶỷỸỹყ', Z = 'ƵƶȤȥɀʐʑᏃᘔᴢᶻẐẑẒẓẔẕℤℨⱫⱬ', ['0'] = '⁰⓪⓿', DZ = 'ǄǅǆǱǲǳ', FF = 'ﬀ', FI = 'ﬁ', FL = 'ﬂ', LJ = 'Ǉǈǉ', NJ = 'Ǌǋǌ', ST = 'ﬅﬆ', FFI = 'ﬃ', FFL = 'ﬄ',
}) do
    for _, code in utf8.codes(others) do FANCY[code] = plain end
end

-- The plain letters of a fancy one, or nothing: it is none.
local function fancy(code)
    if FANCY[code] or code < 0x2074 then return FANCY[code] end
    if code >= 0x1D6A8 and code <= 0x1D7C9 then                              -- Greek ones: 25 capitals, a sign, 25 small ones, seven signs
        local n = (code - 0x1D6A8) % 58
        return n <= 50 and n ~= 25 and utf8.char(n == 43 and 0x3A3 or 0x391 + n % 26) or nil
    end
    for _, row in ipairs(ROWS) do
        if code >= row[1] and code <= row[2] then return string.char(row[3]:byte() + (code - row[1]) % row[4]) end
    end
end

local GREEK = { [0x390] = 0x3AA, [0x3AC] = 0x386, [0x3AD] = 0x388, [0x3AE] = 0x389, [0x3AF] = 0x38A, [0x3B0] = 0x3AB, [0x3C2] = 0x3A3, [0x3CA] = 0x3AA, [0x3CB] = 0x3AB,
    [0x3CC] = 0x38C, [0x3CD] = 0x38E, [0x3CE] = 0x38F }

-- The capital of a letter: Latin with its accents, Greek, Cyrillic. Anything else stays as it is.
local function capital(code)
    if code >= 0xFF01 and code <= 0xFF5E then code = code - 0xFEE0 end                                       -- the wide letters of Japanese keyboards
    if code >= 97 and code <= 122 then return code - 32 end
    if code < 0xE0 then return code end
    if code <= 0xFE then return code == 0xF7 and code or code - 32 end
    if code == 0xFF then return 0x178 end
    if code == 0x131 then return 73 end                                                                      -- the Turkish i without a dot
    if code >= 0x100 and code <= 0x137 or code >= 0x14A and code <= 0x177 or code >= 0x218 and code <= 0x21B or code >= 0x460 and code <= 0x4BF then return code - code % 2 end
    if code >= 0x139 and code <= 0x148 or code >= 0x179 and code <= 0x17E then return code % 2 == 0 and code - 1 or code end
    if GREEK[code] then return GREEK[code] end
    if code >= 0x3B1 and code <= 0x3C9 or code >= 0x430 and code <= 0x44F then return code - 32 end
    if code >= 0x450 and code <= 0x45F then return code - 80 end
    if code == 0x1E9E then return 0xDF end
    return code
end

-- A copy of a text as it is compared: capitals, single blanks, nothing that nobody sees, not more than `most` signs. Broken letters go.
local function clean(text, most)
    if type(text) ~= 'string' then return '' end
    local out, space, at = {}, false, 1
    text, most = text:sub(1, 400), most or 100
    while at <= #text and #out < most do
        local ok, code = pcall(utf8.codepoint, text, at)
        local size = ok and code and #utf8.char(code)
        if size then
            if BLANK[code] then
                space = true
            elseif not hidden(code) then
                if space and #out > 0 then out[#out + 1] = ' ' end
                space = false
                out[#out + 1] = fancy(code) or utf8.char(capital(code))
            end
            at = at + size
        else
            at = at + 1
        end
    end
    return table.concat(out)
end

-- What each sign looks like, and what else it could be.
local PLAIN = {
    ['0'] = 'O', ['1'] = 'I', ['2'] = 'Z', ['3'] = 'E', ['4'] = 'A', ['5'] = 'S', ['6'] = 'G', ['7'] = 'T', ['8'] = 'B', ['9'] = 'G', ['¹'] = 'I', ['²'] = 'Z', ['³'] = 'E', ['ª'] = 'A', ['º'] = 'O',
    ['$'] = 'S', ['§'] = 'S', ['@'] = 'A', ['€'] = 'E', ['£'] = 'L', ['¥'] = 'Y', ['¢'] = 'C', ['©'] = 'C', ['ß'] = 'SS', ['Æ'] = 'AE', ['Œ'] = 'OE',
}
local ALSO = { ['1'] = 'L', ['¹'] = 'L', ['€'] = 'C', ['£'] = 'E',
    ['Η'] = 'N', ['Ν'] = 'V', ['Υ'] = 'U', ['Σ'] = 'O', ['Ω'] = 'W', ['И'] = 'N', ['Й'] = 'N', ['Я'] = 'R', ['Ł'] = 'I' }     -- η ν υ σ ω, and ł in the letters made of money signs
for plain, others in pairs({                            -- accents, and letters of the Greek and Cyrillic alphabets that look the same
    A = 'ÀÁÂÃÄÅĀĂĄΑΆАΛ', B = 'ΒВ', C = 'ÇĆĈĊČС', D = 'ÐĎĐ', E = 'ÈÉÊËĒĔĖĘĚΕΈЀЁЕΣ', G = 'ĜĞĠĢ', H = 'ĤĦΗΉН', I = 'ÌÍÎÏĨĪĬĮİΙΊΪІЇ', J = 'ĴЈ', K = 'ĶΚКЌ', L = 'ĹĻĽĿŁ',
    M = 'ΜМ', N = 'ÑŃŅŇΝ', O = 'ÒÓÔÕÖØŌŎŐΟΌО', P = 'ΡР', R = 'ŔŖŘ', S = 'ŚŜŞŠȘЅ', T = 'ŢŤŦȚΤТ', U = 'ÙÚÛÜŨŪŬŮŰŲ', W = 'Ŵ', X = 'ΧХ', Y = 'ÝŶŸΥΎΫУЎ', Z = 'ŹŻŽΖ', ['Ω'] = 'Ώ',
}) do
    for _, code in utf8.codes(others) do PLAIN[utf8.char(code)] = plain end
end

-- Harmless words in which a forbidden one stands: first things and places, two words written as one (MAINE COON), then names of people, who want to see theirs.
local HARMLESS = {}
for word in ([[ SHIITAKE SHIITAKES SHITAKE SHITAKES SHIITE SHIITES SHITARA SHITAN SHITANJING SHITUO SHITAMACHI SHITENNOJI BITCHE KURWAI SNIGGER SNIGGERS SNIGGERED SNIGGERING NIGGARD
    NIGGARDLY MAINECOON MAINECOONS COONCAT COONCATS COONRAPIDS SPICAND SPICN SPICSPAN SHITTERTON SHITANI
    YAMASHITA KINOSHITA MATSUSHITA TAKESHITA MORISHITA MIYASHITA HIGASHITANI ISHITANI NISHITANI ISHITA NISHITA NISHITH NISHIT AKSHITA AKSHIT AKSHITH RAKSHITA RAKSHIT RAKSHITH LAKSHITA LAKSHIT
    LAKSHITH DAKSHITA HARSHITA HARSHIT HARSHITH VARSHITA VARSHITH DARSHIT DARSHITA ASHITA ASHITOSH ASHITHA PRASHITA SHITA SHITAL SHITALI SHITOLE SHITTU SHITTA SHITRIT MOSHIT RASHITA KASHIT
    AMPORN AMPHORN APAPORN BENJAPORN BUPPAPORN CHALERMPORN CHANAPORN CHIRAPORN CHUTIPORN DUANGPORN JARUPORN JARUPHORN JINTAPORN JIRAPORN JITTIPORN KANYAPORN KANOKPORN KORNPORN MALAIPORN NAPAPORN
    NAPHAPORN NATTAPORN NATTHAPORN NITIPORN PATCHARAPORN PHATCHARAPORN PIMPORN PORNCHAI PORNPAN PORNPHAN PORNPIMOL PORNSAK PORNSAWAN PORNSIRI PORNTHEP PORNTHIP PORNTIP PORNTIPPA RATTANAPORN
    SASIPORN SIRAPORN SIRIPORN SOMPORN SUDAPORN SUMAPORN SUPAPORN SUPHAPORN SUREEPORN THITIPORN TIPAPORN URAIPORN VARAPORN VIPAPORN WANNAPORN WANPORN WARAPORN WILAIPORN WILAPORN WIPAPORN WIRAPORN
    YUPAPORN CAZZOLA CAZZOLI CAZZOLINO SCAZZOLA ]]):gmatch('%S+') do HARMLESS[word] = true end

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
            local left, right, star, tail = n, n, ('*#@%$!(|<'):find(sign, 1, true) ~= nil, sign == '*' or sign == '#'                     -- F@#K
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

-- The words of the owner, also in one text with commas, in a list within the list, or as names (fuck = true). In all these cases nothing at all was forbidden.
local entries = {}
local function add(value)
    if type(value) == 'table' then
        for name, one in pairs(value) do add(type(name) == 'string' and one == true and name or one) end
    elseif type(value) == 'string' and value:find(',') then
        for one in value:gmatch('[^,]+') do entries[#entries + 1] = one:match('^%s*(.-)%s*$') end
    elseif value then
        entries[#entries + 1] = value
    end
end
add(Config.BadWords)

local list = {}                                        -- [first letter] = { words }
for _, entry in ipairs(entries) do
    local text = (type(entry) == 'string' or type(entry) == 'number') and tostring(entry) or ''
    local word = { begins = text:find('^%s') ~= nil, ends = text:find('%s$') ~= nil, numbers = not text:find('[^%d%s]'), one = true }
    word.alone = word.begins and word.ends
    for n, letter in ipairs(letters(clean(text))) do word[n], word.one = letter[1], word.one and letter[1] == (word[1] or letter[1]) end
    if #word > 1 then
        list[word[1]] = list[word[1]] or {}
        table.insert(list[word[1]], word)
    else
        print(('^3Config.BadWords: "%s" is left out, a single letter would forbid almost every name.^7'):format(text))
    end
end

local function bad(signs, test)
    for from, letter in ipairs(signs) do
        for _, first in ipairs({ letter[1], letter.also }) do
            for _, word in ipairs(list[first] or {}) do
                local to = test(signs, from, word)
                if to and not harmless(signs, from, to) then return true end
            end
        end
    end
    return false
end

-- true if a word that is not allowed stands in this text
function Words.bad(text)
    text = clean(text)
    return text ~= '' and (bad(letters(text), stands) or bad(censored(text) or {}, hides))
end
