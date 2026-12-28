// Plays the music of a flash mob so that every beat is heard at the moment that the clock of the server says, for every player and also for one who comes in the
// middle. The file is unpacked as a whole and played out of the memory: then the PC gets the exact moment for every sample, and the end goes into the beginning
// without a gap. Nothing runs here while nothing plays.

const Music = (() => {
    const AHEAD = 160, EARLY = 500;                     // milliseconds: so early the PC is told of a start at least, and at most
    const LOOK = 2000, CLOCK = 20000;                   // milliseconds between two looks whether it is still in step, and between two looks at the clock
    const NEAR = 6, FAR = 60, MOST = 0.004;             // milliseconds beside the clock: up to NEAR it stays as it is, up to FAR its speed puts it right (at most 0.4 %, nobody hears that), beyond that it jumps
    const YOUNG = 6000, LOOKS = [650, 1300, 2300, 3300], CLOSE = 15, SOON = 0.008;       // in the first six seconds a busy PC may have begun wrongly: it is looked at more often, jumps already when it is 15 milliseconds beside the clock, and may be 0.8 % quicker or slower
    const SOFT = 0.03, STOP = 0.8, REST = 15000;        // seconds of a cut from one place to another; of the record that is stopped by hand at the end; milliseconds until the sound of the page is switched off
    const OPEN = 20000, WALL = 650;                     // hertz: what is higher than this is not heard, outside and through a wall
    const KEEP = 2;                                     // so many files stay in the memory
    const PICKUP = 2;                                   // seconds: what comes before the first beat is played as well, a word that is sung early or a roll of the drums. If it is longer than this it is left out
    const SPARE = 5, SEAM = 0.012, LEAD = 0.05;         // seconds: a file with so much more than its part gives that back to the memory; so long the end of a part goes over into its beginning; so much before the part stays

    let ctx = null, playing = null, sample = null, resting = 0, offset = null, link = null;
    const files = new Map();                            // name of the file -> promise of its sound

    const wait = (ms) => new Promise((done) => setTimeout(done, ms));
    const round = (value, all) => ((value % all) + all) % all;

    // The sound of the page. It is made with the first music and goes when nothing has played for a while.
    async function sound() {
        clearTimeout(resting);
        if (!ctx) { ctx = new AudioContext({ latencyHint: 'interactive' }); link = null; }
        if (ctx.state !== 'running') await Promise.race([ctx.resume(), wait(1500)]);
        return ctx;
    }
    function rest() {
        clearTimeout(resting);
        resting = setTimeout(() => { if (ctx && !playing && !sample) { ctx.close(); ctx = null; files.clear(); } }, REST);
    }

    // Files ----------------------------------------------------------------------------------------------------------------------------
    function load(file) {
        let found = files.get(file);
        if (found) files.delete(file);                  // the one that was wanted last stands at the end
        else {
            found = (async () => {
                const answer = await fetch('../music/' + file.split('/').map(encodeURIComponent).join('/'));
                if (!answer.ok) throw new Error('there is no such file');
                const raw = await answer.arrayBuffer(), here = await sound();
                try { return await here.decodeAudioData(raw); } catch { throw new Error('the game cannot play this kind of file'); }
            })();
            found.catch(() => files.delete(file));
        }
        files.set(file, found);
        while (files.size > KEEP) files.delete(files.keys().next().value);
        return found;
    }

    // The clock ------------------------------------------------------------------------------------------------------------------------
    // The game has the clock of the server. We ask it several times, the quickest answer counts. clock of the server = performance.now() + offset
    async function clock(times) {
        let best = null;
        for (let n = 0; n < times; n++) {
            const a = performance.now(), told = await ask('clock'), b = performance.now();
            if (typeof told?.time === 'number' && (!best || b - a < best.trip)) best = { trip: b - a, offset: told.time - (a + b) / 2 };
            await wait(6);
        }
        return best;
    }

    // Which moment of the sound leaves the PC at which moment of the page? The PC says so, but one answer alone can be ten milliseconds wrong. So we ask several times and
    // take the middle. link = the clock of the page minus that of the sound, in milliseconds. Some PCs do not say anything, then we take what the browser guesses.
    async function listen(times) {
        const here = ctx, all = [];
        for (let n = 0; n < times && ctx === here; n++) {
            const stamp = here.getOutputTimestamp ? here.getOutputTimestamp() : null;
            if (stamp && stamp.contextTime > 0) all.push(stamp.performanceTime - stamp.contextTime * 1000);
            await wait(9);
        }
        if (ctx === here) link = all.length ? all.sort((a, b) => a - b)[all.length >> 1] : null;
    }
    function output() {
        const page = performance.now();
        return { at: link === null ? ctx.currentTime - (ctx.outputLatency || ctx.baseLatency || 0) : (page - link) / 1000, page };
    }

    // One piece of music ---------------------------------------------------------------------------------------------------------------
    // track: file, first = milliseconds until its first beat, bar = milliseconds of a bar, bars = so many whole bars go round and round. long = the milliseconds of all of
    // them together, for a song whose beats stand in a list.
    function rounds(track, buffer) {
        const there = buffer.duration * 1000 - track.first;
        if (there < 500 || track.long > there + 30) throw new Error('the song is shorter than music.lua says');
        if (track.long) return { from: track.first / 1000, long: Math.min(track.long, there) / 1000 };
        const room = Math.floor(there / track.bar + 0.02);
        const bars = Math.max(1, Math.min(track.bars || room, room));
        return { from: track.first / 1000, long: Math.min(bars * track.bar, there) / 1000 };
    }

    // Does something belong to it that comes before the first beat? Not if the part is out of the middle of a song: there anything comes before it.
    const early = (track, loop) => !track.cut && loop.from <= PICKUP;

    // Only the part that is played, out of a file that is longer: a song of four minutes takes 90 MB when it is unpacked. And the last moment of the part goes over into
    // what comes before its first beat, so that nobody hears a click where it begins again.
    function part(buffer, loop, all) {
        const hertz = buffer.sampleRate, start = Math.round(loop.from * hertz), end = Math.min(buffer.length, Math.round((loop.from + loop.long) * hertz));
        const cut = all ? 0 : Math.max(0, start - Math.round(LEAD * hertz)), seam = Math.min(Math.round(SEAM * hertz), start - cut, end - start);
        const out = ctx.createBuffer(buffer.numberOfChannels, end - cut + 2, hertz);
        for (let c = 0; c < buffer.numberOfChannels; c++) {
            const from = buffer.getChannelData(c), to = out.getChannelData(c);
            to.set(from.subarray(cut, Math.min(buffer.length, end + 2)));
            for (let i = 0; i < seam; i++) {
                const over = (i + 1) / seam;
                to[end - cut - seam + i] = to[end - cut - seam + i] * (1 - over) + from[start - seam + i] * over;
            }
        }
        return { buffer: out, loop: { from: loop.from - cut / hertz, long: loop.long } };
    }

    // The sound of a song and where it goes round: { buffer, loop }.
    async function song(track) {
        const key = JSON.stringify([track.file, track.first, track.bar, track.bars, track.long]);
        const known = files.get(key);
        if (known) { files.delete(key); files.set(key, known); return known; }
        const whole = await load(track.file), loop = rounds(track, whole);
        if (whole.duration - loop.long < SPARE) return { buffer: whole, loop };
        const mine = part(whole, loop, early(track, loop));
        files.delete(track.file); files.set(key, mine);
        return mine;
    }

    // A source that begins at this moment of the page, so many seconds after the first beat. A minus: in the pickup, that is what the file has before its first beat.
    function begin(p, page, seconds) {
        const now = output(), source = ctx.createBufferSource(), fade = ctx.createGain();
        source.buffer = p.buffer; source.loop = true;
        source.loopStart = p.loop.from; source.loopEnd = p.loop.from + p.loop.long;
        source.connect(fade); fade.connect(p.dull);
        const when = Math.max(ctx.currentTime + 0.02, now.at + (page - now.page) / 1000);
        const late = when - (now.at + (page - now.page) / 1000);                     // it could not be so early any more: then it begins a little later in the music
        fade.gain.setValueAtTime(p.source ? 0 : 1, when);
        if (p.source) {
            fade.gain.linearRampToValueAtTime(1, when + SOFT);
            p.fade.gain.setValueAtTime(1, when); p.fade.gain.linearRampToValueAtTime(0, when + SOFT);
            p.source.stop(when + SOFT + 0.01);
        }
        const place = seconds + late;
        source.start(when, p.loop.from + (place < 0 && place >= -p.pickup ? place : round(place, p.loop.long)));
        Object.assign(p, { source, fade, mark: { at: when, seconds: seconds + late, rate: 1 } });
    }

    // How many milliseconds is it before the clock? A minus: it hangs behind.
    function beside(p) {
        const now = output(), is = p.mark.seconds + (now.at - p.mark.at) * p.mark.rate;
        return is * 1000 - (now.page + offset - p.zero);
    }
    function speed(p, rate) {
        const at = ctx.currentTime;
        p.mark = { at, seconds: p.mark.seconds + (at - p.mark.at) * p.mark.rate, rate };
        p.source.playbackRate.setValueAtTime(rate, at);
    }
    async function look(p) {
        if (playing !== p || p.over || !p.source || ctx.currentTime < p.mark.at) return;
        const young = performance.now() - p.since < YOUNG;
        await listen(young ? 15 : 9);
        if (playing !== p || p.over || ctx.currentTime < p.mark.at) return;
        const off = beside(p);
        p.off = off;
        if (Math.abs(off) > (young ? CLOSE : FAR)) {
            const page = performance.now() + AHEAD;
            begin(p, page, (page + offset - p.zero) / 1000);
        } else if (Math.abs(off) > NEAR || p.mark.rate !== 1) {
            const most = young ? SOON : MOST;
            speed(p, Math.abs(off) < 2 ? 1 : 1 - Math.max(-most, Math.min(most, off / LOOK / (young ? 1 : 2))));
        }
    }

    // id: which flash mob. zero = when its first beat is, on the clock of the server. loud 0 to 1, side -1 (left) to 1 (right), dull = through a wall or a window.
    async function play({ id, track, zero, loud, side, dull }) {
        if (playing?.id === id) return hear({ id, loud, side, dull });
        stop();
        const p = playing = { id, zero, track };
        try {
            const [mine, time] = await Promise.all([song(track), clock(12)]);
            if (time) offset = time.offset;
            if (playing !== p) return;
            await sound();
            // A PC has to play for a moment before it says exactly when a sample leaves it. And the start is prepared only shortly before: then nothing has changed until then.
            for (let n = 0; n < 40 && playing === p && ctx.getOutputTimestamp && ctx.getOutputTimestamp().contextTime <= 0; n++) await wait(20);
            p.buffer = mine.buffer; p.loop = mine.loop; p.pickup = early(track, p.loop) ? p.loop.from : 0;
            const starts = () => zero - p.pickup * 1000 - offset;
            while (playing === p && starts() - performance.now() > EARLY) await wait(Math.min(200, starts() - performance.now() - EARLY + 1));
            if (playing === p) await listen(15);
            if (playing !== p) return;
            const now = { loud, side, dull, ...p.wanted };   // it may have changed while the file was being loaded
            p.dull = ctx.createBiquadFilter(); p.gain = ctx.createGain(); p.side = ctx.createStereoPanner();
            p.dull.type = 'lowpass'; p.dull.frequency.value = now.dull ? WALL : OPEN; p.gain.gain.value = 0;
            p.dull.connect(p.gain); p.gain.connect(p.side); p.side.connect(ctx.destination);
            const here = performance.now() + AHEAD, page = Math.max(here, starts());
            begin(p, page, (page + offset - zero) / 1000);
            p.since = page;
            hear({ id, ...now });
            for (const soon of LOOKS) setTimeout(() => look(p), page - performance.now() + soon);
            p.timer = setInterval(() => look(p), LOOK);
            p.asks = setInterval(async () => {           // the two clocks go apart by a few milliseconds a minute
                const again = await clock(5);
                if (again && playing === p) offset += Math.abs(again.offset - offset) > 200 ? again.offset - offset : (again.offset - offset) * 0.5;
            }, CLOCK);
            if (p.ends) end(p.ends);
            tell('music', { id, plays: true });
        } catch (problem) {
            if (playing === p) stop();
            tell('music', { id, n: track.n, problem: String(problem.message || problem) });
        }
    }

    function hear({ id, loud, side, dull }) {
        const p = playing;
        if (!p || p.id !== id) return;
        p.wanted = { loud, side, dull };                 // while it is still being loaded
        if (!p.gain) return;
        const at = ctx.currentTime;
        p.gain.gain.setTargetAtTime(Math.max(0, Math.min(1, loud || 0)), at, 0.08);
        p.side.pan.setTargetAtTime(Math.max(-1, Math.min(1, side || 0)), at, 0.08);
        p.dull.frequency.setTargetAtTime(dull ? WALL : OPEN, at, 0.12);
    }

    // The end: somebody puts his hand on the record. at = that moment on the clock of the server. claps = the file with the applause, or nothing.
    async function end(how) {
        const p = playing;
        if (!p || p.id !== how.id) return;
        p.ends = how;
        if (how.at <= p.zero) return stop(p.id);         // before the first beat: then nothing has been, and nobody claps
        if (!p.source || p.over) return;
        p.over = true;
        const now = output(), at = Math.max(ctx.currentTime + 0.02, now.at + (how.at - offset - now.page) / 1000);
        p.source.playbackRate.setValueAtTime(p.mark.rate, at);
        p.source.playbackRate.linearRampToValueAtTime(0.03, at + STOP);
        p.fade.gain.setValueAtTime(1, at + STOP * 0.6);
        p.fade.gain.linearRampToValueAtTime(0, at + STOP);
        p.source.stop(at + STOP + 0.05);
        clearInterval(p.timer); clearInterval(p.asks);
        if (how.claps) {
            try {
                const claps = await load(how.claps);
                if (playing !== p) return;
                p.claps = ctx.createBufferSource(); p.claps.buffer = claps; p.claps.connect(p.dull);
                p.claps.start(Math.max(ctx.currentTime, at + STOP * 0.4));
            } catch { /* then nobody claps */ }
        }
    }

    function stop(id) {
        const p = playing;
        if (!p || id !== undefined && p.id !== id) return;
        playing = null;
        clearInterval(p.timer); clearInterval(p.asks);
        if (p.gain) {
            p.gain.gain.cancelScheduledValues(ctx.currentTime);
            p.gain.gain.setTargetAtTime(0, ctx.currentTime, 0.05);
            for (const one of [p.source, p.claps]) try { one?.stop(ctx.currentTime + 0.3); } catch { /* it has not begun, or it is over */ }
            const { side } = p, here = ctx;
            setTimeout(() => { if (here.state !== 'closed') side.disconnect(); }, 400);
        }
        rest();
    }

    // What does it sound like? In the menu, only for him, from a good place on.
    async function taste({ track, at: best, loud }) {
        hush();
        const mine = sample = { };
        try {
            const { buffer, loop } = await song(track);
            await sound();
            if (sample !== mine) return;
            const source = mine.source = ctx.createBufferSource(), gain = mine.gain = ctx.createGain(), eye = mine.eye = ctx.createAnalyser(), at = ctx.currentTime + 0.03;
            source.buffer = buffer; source.loop = true; source.loopStart = loop.from; source.loopEnd = loop.from + loop.long;
            eye.fftSize = 512; eye.smoothingTimeConstant = 0.6;
            gain.gain.setValueAtTime(0, at); gain.gain.linearRampToValueAtTime(loud, at + 0.25);
            source.connect(eye); eye.connect(gain); gain.connect(ctx.destination);
            source.start(at, loop.from + round((best || 0) / 1000, loop.long));
            if (playing?.gain) playing.side.disconnect();                              // only one music at a time
        } catch (problem) {
            if (sample === mine) sample = null;
            tell('music', { n: track.n, problem: String(problem.message || problem) });
        }
    }
    function hush() {
        const s = sample;
        sample = null;
        if (playing?.gain) playing.side.connect(ctx.destination);
        if (!s?.gain) return;
        s.gain.gain.cancelScheduledValues(ctx.currentTime);
        s.gain.gain.setTargetAtTime(0, ctx.currentTime, 0.05);
        s.source.stop(ctx.currentTime + 0.3);
        rest();
    }
    const louder = (loud) => { if (sample?.gain) sample.gain.gain.setTargetAtTime(loud, ctx.currentTime, 0.05); };

    // How loud are its low, middle and high notes right now? For the small columns in the menu.
    function columns(count) {
        if (!sample?.eye) return null;
        const all = new Uint8Array(sample.eye.frequencyBinCount), out = [];
        sample.eye.getByteFrequencyData(all);
        for (let n = 0; n < count; n++) {
            const from = Math.round(2 ** (n * 6 / count) * 1.5), to = Math.max(from + 1, Math.round(2 ** ((n + 1) * 6 / count) * 1.5));
            out.push(Math.max(...all.slice(from, to)) / 255);
        }
        return out;
    }

    return { play, hear, end, stop, taste, hush, louder, columns, load, state: () => ({ playing, sample, ctx, offset, files }) };
})();
