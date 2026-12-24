-- What may stand on a sign. The player's game and the server read every text by the same rules, but only the server's answer counts.
-- A page is { lines = { three texts }, arrow = 'left' or nil }. A sign shows up to three of them in turn.

Pages = {
    MOST = 3,                                          -- pages, and lines on each of them
    LETTERS = 24,                                      -- in one line
    ARROWS = { left = true, right = true, both = true, up = true, run_left = true, run_right = true },
    COLOURS = { amber = true, white = true, red = true, green = true },
}

-- One page out of what somebody has typed or sent, whatever that is. The second value: is there anything on it?
function Pages.page(value)
    value = type(value) == 'table' and value or {}
    local typed = type(value.lines) == 'table' and value.lines or {}
    local page, something = { lines = {} }, false
    for n = 1, Pages.MOST do
        local text = typed[n]
        if type(text) == 'number' then text = tostring(text) end
        -- Never look at more than a line can need: a text without end must not keep the server busy.
        page.lines[n] = type(text) == 'string' and Picture.clean(text:sub(1, 400), Pages.LETTERS) or ''
        something = something or page.lines[n] ~= ''
    end
    if Pages.ARROWS[value.arrow] then page.arrow = value.arrow end
    return page, something or page.arrow ~= nil
end

-- All pages that have something on them, or nil and what is wrong: { why, page, line }
function Pages.read(value)
    local out = {}
    for n = 1, Pages.MOST do
        local page, something = Pages.page(type(value) == 'table' and value[n] or nil)
        if something then
            local fits, line = Picture.fits(page)
            if not fits then return nil, { why = 'too_long', page = n, line = line } end
            out[#out + 1] = page
        end
    end
    if #out == 0 then return nil, { why = 'empty' } end
    return out
end

-- Another script may write less: 'ROAD CLOSED' and { 'ROAD', 'CLOSED' } are one page, { { 'ROAD', 'CLOSED' }, { 'EXIT 4', arrow = 'right' } } are two.
function Pages.short(value)
    if type(value) ~= 'table' then return { { lines = { value } } } end
    if value.lines then return { value } end
    if type(value[1]) ~= 'table' then return { { lines = value, arrow = value.arrow } } end
    local out = {}
    for n, page in ipairs(value) do
        out[n] = type(page) == 'table' and (page.lines and page or { lines = page, arrow = page.arrow }) or { lines = { page } }
    end
    return out
end

-- All lines one after the other, for the console and for other scripts
function Pages.lines(pages)
    local out = {}
    for _, page in ipairs(pages) do
        for _, line in ipairs(page.lines) do
            if line ~= '' then out[#out + 1] = line end
        end
    end
    return out
end
