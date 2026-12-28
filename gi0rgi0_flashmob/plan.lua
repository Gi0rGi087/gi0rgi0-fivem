-- Where and when: the places behind the leader, the beats, and which move belongs to which bar. The server and every game work it out for themselves from the same
-- few numbers. So all players see the same at the same moment, also one who comes in the middle.

Plan = { MOST = 120 }                                  -- so many places at most

-- Places --------------------------------------------------------------------------------------------------------------------------
-- Loose rows behind the leader. He is the tip, and every row is a little wider than the one before. In every row the middle is filled first.

local FIRST, DEEP, WIDE = 2.2, 1.7, 1.5                -- metres from him to the first row, from row to row, from one to the next
local NARROW, BROAD = 4, 11                            -- people in the first row, and at most

local places = {}
do
    local function loose(n, prime, most) return ((n * prime) % 17 / 16 - .5) * 2 * most end      -- nobody stands as with a ruler, and for everybody it is the same
    local row = 0
    while #places < Plan.MOST do
        local count = math.min(BROAD, NARROW + row)
        if count == BROAD and row % 2 == 1 then count = BROAD - 1 end                            -- so that one always looks between two others
        for k = 0, count - 1 do
            local side = k % 2 == 0 and k // 2 or -(k // 2 + 1)                                  -- 0, -1, 1, -2, 2, ...
            if count % 2 == 0 then side = side + .5 end
            local n = #places + 1
            places[n] = { right = side * WIDE + loose(n, 7, .16), behind = FIRST + row * DEEP + loose(n, 11, .18), turn = loose(n, 5, 7.0) }
            if n == Plan.MOST then break end
        end
        row = row + 1
    end
end

-- Where in the world is the n-th place, and where does he look there? mob: x, y, heading. Also for any other point: metres to the right of the leader and behind him.
function Plan.point(mob, right, behind)
    local s, c = math.sin(math.rad(mob.heading)), math.cos(math.rad(mob.heading))
    return mob.x + right * c + behind * s, mob.y + right * s - behind * c
end
function Plan.place(mob, n)
    local place = places[n]
    local x, y = Plan.point(mob, place.right, place.behind)
    return x, y, (mob.heading + place.turn) % 360
end
function Plan.away(n) return math.sqrt(places[n].right ^ 2 + places[n].behind ^ 2) end

-- Time ----------------------------------------------------------------------------------------------------------------------------
-- mob.zero is the first beat on the clock of the server, in milliseconds. Everything else is counted from there.

-- A song with a steady beat has bpm. One that musicians have played by hand has a list instead: steps[n] = milliseconds from its first beat to the n-th, and one more
-- for the moment at which it begins again. Then bpm is what comes out on average.

function Plan.beat(track) return 60000 / track.bpm end
function Plan.bar(track) return Plan.beat(track) * track.beats end

-- How many milliseconds after the first beat is this beat? 2.5 = in the middle between two.
function Plan.time(track, beats)
    local steps = track.steps
    if not steps then return beats * Plan.beat(track) end
    if beats < 0 then return beats * steps[2] end
    local all = #steps - 1
    local round, rest = beats // all, beats % all
    local n = math.min(all - 1, math.floor(rest))
    return round * steps[all + 1] + steps[n + 1] + (rest - n) * (steps[n + 2] - steps[n + 1])
end
-- And the other way round: which beat is it, so many milliseconds after the first one?
function Plan.count(track, ms)
    local steps = track.steps
    if not steps then return ms / Plan.beat(track) end
    if ms < 0 then return ms / steps[2] end
    local all = #steps - 1
    local round, rest, low, high = ms // steps[all + 1], ms % steps[all + 1], 1, all + 1
    while high - low > 1 do
        local middle = (low + high) // 2
        if steps[middle] <= rest then low = middle else high = middle end
    end
    return round * all + low - 1 + (rest - steps[low]) / (steps[high] - steps[low])
end

function Plan.beats(mob, now) return Plan.count(mob.track, now - mob.zero) end
function Plan.at(mob, bar) return mob.zero + Plan.time(mob.track, bar * mob.track.beats) end          -- when does this bar begin?

-- The bar that begins next, but not before this moment.
function Plan.next(mob, moment) return math.max(0, math.ceil(Plan.beats(mob, moment) / mob.track.beats - .001)) end

local EVERY = 16                                       -- bars: so often the big move comes in a song in which nothing gets quiet and nothing bursts out
local songs = setmetatable({}, { __mode = 'k' })       -- the parts of every song (further down), worked out once

-- Which part of the file is played? track.raw = what is known about it, where all bars are counted from the first beat of the file. Here the
-- part gets its own first beat, its own number of bars, and its breaks and drops counted from there. It always begins and ends with a bar: the one that is nearest to what
-- the owner wrote.
function Plan.cut(track)
    local raw, list = track.raw, track.raw.beats
    local function near(ms)
        if not list then return math.max(0, math.floor((ms - raw.first) / Plan.bar(track) + .5)) end
        local best = 0
        for n = 0, (#list - 1) // track.beats do
            if math.abs(list[n * track.beats + 1] - ms) < math.abs(list[best * track.beats + 1] - ms) then best = n end
        end
        return best
    end
    local ends = list and (#list - 1) // track.beats or raw.total                               -- so many bars there are, if anybody knows
    local skip = raw.from and near(raw.from) or 0
    if ends then skip = math.min(skip, ends - 1) end
    if raw.to then ends = math.min(ends or math.huge, near(raw.to)) end
    local bars = ends and math.max(1, ends - skip) or raw.bars
    if bars and raw.bars then bars = math.min(bars, raw.bars) end
    track.bars = bars and math.floor(bars) or nil
    if list then
        local from = skip * track.beats + 1
        track.first, track.steps = list[from], {}
        for n = 0, track.bars * track.beats do track.steps[n + 1] = list[from + n] - list[from] end
        track.bpm = 60000 * track.bars * track.beats / track.steps[#track.steps]
    else
        track.first = skip > 0 and raw.first + skip * Plan.bar(track) or raw.first
    end
    for _, name in ipairs({ 'breaks', 'drops', 'freeze' }) do
        local all = raw[name]
        if all then
            track[name] = {}
            for _, bar in ipairs(all) do
                if bar >= skip and (not track.bars or bar - skip < track.bars) then table.insert(track[name], bar - skip) end
            end
        end
    end
    if raw.plain then
        track.drops, track.freeze = {}, {}
        for bar = EVERY, (track.bars or 400) - 1, EVERY do table.insert(track.drops, bar) end
    end
    songs[track] = nil
end

-- How many bars does it last? As near to this time as possible, but it ends where the song comes to an end by itself: before a quiet part that follows a big one, or
-- where the song begins again. If that is too far from what the owner wants it ends after whole phrases of eight bars.
function Plan.length(track, minutes)
    local wants, ends, best = minutes * 60000 / Plan.bar(track), {}, math.huge
    if track.bars then
        for _, bar in ipairs(track.breaks or {}) do if bar > (track.drops and track.drops[1] or math.huge) and bar < track.bars then ends[#ends + 1] = bar end end
        ends[#ends + 1] = track.bars
        for round = 0, wants // track.bars do
            for _, bar in ipairs(ends) do
                if math.abs(round * track.bars + bar - wants) < math.abs(best - wants) then best = round * track.bars + bar end
            end
        end
    end
    if math.abs(best - wants) <= math.max(wants / 4, #ends > 1 and 30000 / Plan.bar(track) or 0) then return math.floor(best) end
    return math.max(1, math.floor(wants / 8 + .5)) * 8
end

-- Moves ---------------------------------------------------------------------------------------------------------------------------
-- Without the leader the dance follows the song: something else every four bars, calm where the music is quiet, the big move where it bursts out again.

local PHRASE = 4                                       -- bars: so long they do the same, also the big move
local QUIET, HOLD = 8, 8                               -- bars: so long a quiet part lasts at most; so long a move of the leader stays before the song takes over again
local BREATH = 2000                                    -- milliseconds: before a drop they stand still for four beats if those are not longer than this, otherwise for two

-- The parts of a song: a new one begins at every break and every drop, and after that every four bars. A single bar that is left over belongs to the part before.
local function parts(track)
    local song = songs[track]
    if song and song.bars == track.bars then return song end
    local kinds, marks = { [0] = 'steady' }, {}
    for _, bar in ipairs(track.breaks or {}) do kinds[bar] = 'quiet' end
    for _, bar in ipairs(track.drops or {}) do kinds[bar] = 'big' end
    for bar in pairs(kinds) do if not track.bars or bar < track.bars then marks[#marks + 1] = bar end end
    table.sort(marks)
    song = { bars = track.bars, count = { steady = 0, quiet = 0, big = 0 }, still = Plan.beat(track) * 4 <= BREATH and 4 or 2, freeze = track.freeze or {} }
    local function add(from, kind)
        song.count[kind] = song.count[kind] + 1
        song[#song + 1] = { from = from, kind = kind, n = song.count[kind] }
    end
    for n, from in ipairs(marks) do
        local kind, ends = kinds[from], marks[n + 1] or track.bars
        while from and (not ends or from < ends) do
            if not track.freeze and kind == 'big' and song[#song] and song[#song].kind == 'quiet' then song.freeze[#song.freeze + 1] = from end
            add(from, kind)
            local long = kind == 'quiet' and QUIET or PHRASE
            if not ends and kind == 'steady' then from = nil                                     -- nobody knows where it ends: from here on every four bars
            elseif ends and ends - from - long < 2 then from = ends
            else from, kind = from + long, 'steady' end
        end
    end
    songs[track] = song
    return song
end

-- In which part is this bar? Returns the bar where it began, its kind, and the how manieth of its kind it is since the first beat.
local function part(track, bar)
    local song, round = parts(track), 0
    if track.bars then round, bar = bar // track.bars, bar % track.bars end
    for n = #song, 1, -1 do
        local one = song[n]
        if one.from <= bar then
            local more = not track.bars and n == #song and (bar - one.from) // PHRASE or 0
            return round * (track.bars or 0) + one.from + more * PHRASE, one.kind, round * song.count[one.kind] + one.n + more
        end
    end
end

-- The music holds its breath before a drop, and so do they: everybody stands still in the same pose, and with the drop all of them burst out. Returns with which beat
-- they stopped and with which one they go on, or nothing if they dance. soon = the same moment a little later: the next move begins shortly before its beat.
function Plan.still(track, beats, soon)
    if beats < 0 then return nil end
    local song, all = parts(track), track.bars and track.bars * track.beats
    local round = all and beats // all * all or 0.0
    for _, bar in ipairs(song.freeze) do
        local ends = round + bar * track.beats
        if beats >= ends - song.still and soon < ends then return ends - song.still, ends end
    end
end

-- Which moves are steady, calm and big for this song? A slow one gets none in which somebody jumps: played slowly they would hang in the air.
function Plan.style(track)
    local style = Styles[track.style]
    return style.slow and track.bpm and track.bpm < style.slow.below and style.slow or style
end

function Plan.song(track, bar)
    local style, _, kind, n = Plan.style(track), part(track, bar)
    if kind == 'quiet' then return style.calm end
    local moves = kind == 'big' and style.big or style.steady
    return moves[(n - 1) % #moves + 1]
end

-- Which move belongs to this bar? mob.moves: what the leader has chosen, { bar, move }, the last one at the end.
function Plan.move(mob, bar)
    for n = #mob.moves, 1, -1 do
        local from, move = mob.moves[n][1], mob.moves[n][2]
        if from <= bar then
            if bar < from + HOLD or part(mob.track, bar) < from + HOLD then return move end      -- then the song takes over, with a new part
            break
        end
    end
    return Plan.song(mob.track, bar)
end

-- Where in a dance is everybody, so many beats after the first one? 0 = its beginning, 1 = its end. dance: see dances.lua. A dance that is only a piece of a longer
-- one begins anew with every round, and round says which one is meant: shortly before a new one begins somebody can be a little before its first beat.
function Plan.round(dance, beats) return dance.from and math.floor(beats / dance.beats) or 0 end
function Plan.phase(dance, beats, round)
    if not dance.from then return (dance.first + beats / dance.beats) % 1.0 end
    return math.max(0.0, math.min(1.0, dance.from + (beats / dance.beats - (round or Plan.round(dance, beats))) * (dance.to - dance.from)))
end
-- And how fast does it have to be, so that its steps fall on the beats of this song? 1.0 = as it was recorded. beats: where in the song, for one that is not steady.
function Plan.speed(dance, track, beats)
    local beat = Plan.beat(track)
    if track.steps and beats then
        beats = math.max(0, beats)
        beat = (Plan.time(track, beats + dance.beats) - Plan.time(track, beats)) / dance.beats
    end
    return dance.long * (dance.from and dance.to - dance.from or 1.0) * 1000 / (dance.beats * beat)
end
