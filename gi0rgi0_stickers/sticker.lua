-- What a sticker is. The server and all games go by this. It has its place and its directions as seen from the car, so it is the same in every game. Only
-- whole numbers travel: millimetres, and for a direction a thousand means one.
--   picture = 'numbers/7'   flip = mirrored?   wide = millimetres, the height follows from the picture
--   x, y, z = its middle    nx, ny, nz = where it looks    rx, ry, rz = where the right-hand side of the picture points to

Sticker = {}

local FAR = 16000                                      -- millimetres from the middle of the car: 12 metres, and as far as he can reach from there (server.lua, REACH). How large the car is, only his game knows

-- Three numbers within reason, or nothing. NaN is not equal to itself.
local function three(data, a, b, c, most)
    local out = { data[a], data[b], data[c] }
    for n = 1, 3 do
        local v = out[n]
        if type(v) ~= 'number' or v ~= v or v > most or v < -most then return end
    end
    return out
end

-- The same direction, one long. Or nothing: a direction of no length is none.
local function unit(v)
    local long = math.sqrt(v[1] ^ 2 + v[2] ^ 2 + v[3] ^ 2)
    if long < .1 then return end
    return { v[1] / long, v[2] / long, v[3] / long }
end

local function whole(v) return math.floor(v + .5) end

-- Metres along the longer side
function Sticker.length(wide, picture) return wide * math.max(1, picture.high / picture.wide) / 1000 end

-- A sticker out of what a game, a script or the store says, or nothing and why not. pictures = { [name] = { wide, high } }, limits = { smallest, largest }.
function Sticker.read(data, pictures, limits)
    if type(data) ~= 'table' then return nil, 'failed' end
    local picture = type(data.picture) == 'string' and pictures[data.picture]
    if not picture then return nil, 'no_picture' end
    local at, looks, right = three(data, 'x', 'y', 'z', FAR), three(data, 'nx', 'ny', 'nz', 2000), three(data, 'rx', 'ry', 'rz', 2000)
    if not at or not looks or not right or type(data.wide) ~= 'number' or data.wide ~= data.wide then return nil, 'failed' end
    local n, r = unit({ looks[1] / 1000, looks[2] / 1000, looks[3] / 1000 }), { right[1] / 1000, right[2] / 1000, right[3] / 1000 }
    if not n then return nil, 'failed' end
    local off = n[1] * r[1] + n[2] * r[2] + n[3] * r[3]                       -- the two have to stand upright on each other
    r = unit({ r[1] - n[1] * off, r[2] - n[2] * off, r[3] - n[3] * off })
    if not r then return nil, 'failed' end
    local long = Sticker.length(data.wide, picture)
    if not (long >= limits.smallest - .002 and long <= limits.largest + .002) then return nil, 'size' end
    return { picture = data.picture, flip = data.flip == true, wide = whole(data.wide), x = whole(at[1]), y = whole(at[2]), z = whole(at[3]),
        nx = whole(n[1] * 1000), ny = whole(n[2] * 1000), nz = whole(n[3] * 1000), rx = whole(r[1] * 1000), ry = whole(r[2] * 1000), rz = whole(r[3] * 1000) }
end
