// One message of the server says how much time is left; from there this page counts by itself.
// Forms of the sign: card (a few seconds, minutes only), clock (the quiet one), last (the last minute), final (the last ten seconds), cancelled.

const $ = (id) => document.getElementById(id);
const sign = $('sign'), led = $('led'), night = $('night');
const CARD = 8000, GOOD_NEWS = 6000, MINUTE = 60000, DARK = 3000, DARK_AFTER = 6000;
const LED = { card: 216, clock: 360, last: 120, final: 120 };            // so many LEDs would fit one above the other on the screen: 5, 3 and 9 pixels each at 1080 rows

let at = null, from = 0, texts = {}, volume = 0, fade = true;            // at: when the server restarts, in the time of performance.now()
let cardUntil = 0, movedUntil = 0, hintUntil = 0, goodNewsUntil = 0;
let shown = {}, timer, silent = false, ticked;

addEventListener('message', ({ data }) => {
    if (!data || typeof data !== 'object') return;
    const now = performance.now();
    if (data.texts) ({ texts, volume, fade } = data);
    if (data.top !== undefined) sign.style.top = `min(84vh, max(${data.top}vh, ${data.below || 0}px))`;
    if (data.cancelled || data.gone) {
        at = null; cardUntil = movedUntil = 0;
        goodNewsUntil = data.cancelled ? now + GOOD_NEWS : 0;
        if (data.cancelled) tone(587, 0, 1), tone(784, .16, 1);
    } else if (typeof data.left === 'number') {
        at = now + data.left; from = data.from; goodNewsUntil = 0; silent = !!data.late;
        if (data.card) cardUntil = now + CARD;
        if (data.moved) movedUntil = now + CARD;
    }
    draw();
});

function draw() {
    clearTimeout(timer);
    const now = performance.now(), left = at === null ? Infinity : at - now, seconds = Math.max(0, Math.ceil(left / 1000));
    let form = '', next = Infinity;

    if (now < goodNewsUntil) form = 'cancelled', next = goodNewsUntil - now;
    else if (left <= from) form = left > MINUTE ? 'clock' : left > 10000 ? 'last' : 'final', next = left > 0 ? left % 1000 || 1000 : left > -DARK_AFTER ? left + DARK_AFTER : Infinity;
    else {
        if (now < cardUntil) form = 'card', next = cardUntil - now;
        if (from && at !== null) next = Math.min(next, left - from);
    }

    if (form !== shown.form && !silent) {
        if (form === 'clock') tone(660, 0, 1);
        if (form === 'last') tone(784, 0, 1), tone(587, .22, 1);
    }
    if (form === 'clock' && shown.form !== 'clock') hintUntil = now + CARD;
    if (form === 'final' && seconds > 0 && ticked !== seconds && !silent) tone(1175, 0, .5, .06);
    ticked = seconds;
    silent = false;

    const sentence = form === 'card' && texts.sentence;
    let line = { card: !sentence && texts.hint_card, clock: now < hintUntil && texts.hint_clock, last: texts.hint_last, final: seconds > 0 && texts.hint_last }[form];
    if (form && now < movedUntil && !sentence) line = texts.moved;
    for (const end of [movedUntil, hintUntil]) if (form && end > now) next = Math.min(next, end - now);
    show({
        form,
        sentence: !!sentence,
        words: { card: sentence || texts.card, clock: texts.restart, last: texts.restart, final: seconds > 0 ? texts.restart : texts.now, cancelled: texts.cancelled }[form] || '',
        led: form === 'card' && !sentence ? String(Math.ceil((left - 500) / MINUTE)) : seconds > 0 && LED[form] && form !== 'card' ? Math.floor(seconds / 60) + ':' + String(seconds % 60).padStart(2, '0') : '',
        unit: form === 'card' && !sentence ? texts.minutes : '',
        plaque: line || '',
        dark: fade && left <= DARK && left > -DARK_AFTER,
    });
    if (next < Infinity) timer = setTimeout(draw, Math.max(1, Math.ceil(next)));
}

// Touches the page only where something has changed.
function show(now) {
    const put = (id, text) => { if ($(id).textContent !== text) $(id).textContent = text; };
    if (now.form !== shown.form) {
        sign.dataset.form = now.form;
        $('plate').style.animation = 'none'; void sign.offsetWidth; $('plate').style.animation = '';      // comes in again as the new sign
    }
    sign.classList.toggle('sentence', now.sentence);
    put('words', now.words); put('unit', now.unit); put('plaque', now.plaque);
    led.hidden = !now.led;
    sign.classList.toggle('words-only', !now.led);
    if (now.led && (now.led !== shown.led || now.form !== shown.form)) lights(now.led, LED[now.form]);
    if (now.dark) put('bye', texts.bye);
    night.classList.toggle('on', now.dark);
    shown = now;
}

// The numbers, dot by dot, 5 x 7 as on real signs. The unlit dots stay visible.
const DOTS = {
    0: '01110 10001 10001 10001 10001 10001 01110', 1: '00100 01100 00100 00100 00100 00100 01110', 2: '01110 10001 00001 00010 00100 01000 11111', 3: '11111 00010 00100 00010 00001 10001 01110',
    4: '00010 00110 01010 10010 11111 00010 00010', 5: '11111 10000 11110 00001 00001 10001 01110', 6: '00110 01000 10000 11110 10001 10001 01110', 7: '11111 00001 00010 00100 01000 01000 01000',
    8: '01110 10001 10001 01110 10001 10001 01110', 9: '01110 10001 10001 01111 00001 00010 01100', ':': '0 0 1 0 1 0 0',
};
function lights(text, rows) {
    const pitch = Math.max(2, Math.round(innerHeight / rows)), size = pitch < 5 ? .5 : .42, glyphs = [...text].map((c) => DOTS[c].split(' '));
    const columns = glyphs.reduce((sum, g) => sum + g[0].length + 1, 1);
    led.width = columns * pitch; led.height = 9 * pitch;
    led.dataset.text = text; led.dataset.pitch = pitch;
    const g = led.getContext('2d');
    g.fillStyle = '#0c0b09'; g.fillRect(0, 0, led.width, led.height);
    const dot = (column, row, colour, radius) => { g.fillStyle = colour; g.beginPath(); g.arc((column + .5) * pitch, (row + .5) * pitch, radius * pitch, 0, 7); g.fill(); };
    for (let c = 0; c < columns; c++) for (let r = 0; r < 9; r++) dot(c, r, '#2c2009', .34);
    let x = 1;
    for (const glyph of glyphs) {
        glyph.forEach((line, row) => [...line].forEach((on, i) => {
            if (on === '1') dot(x + i, row + 1, '#ffb52e26', .85), dot(x + i, row + 1, '#ffb52e', size);
        }));
        x += glyph[0].length + 1;
    }
}

// A soft bell. hz, seconds from now, loudness against Config.Volume, seconds it lasts.
let sound;
function tone(hz, wait, loud, length = .9) {
    if (!volume) return;
    try {
        sound = sound || new AudioContext();
        if (sound.state === 'suspended') sound.resume();
        const start = sound.currentTime + wait, bell = sound.createOscillator(), gain = sound.createGain();
        bell.frequency.setValueAtTime(hz, start);
        gain.gain.setValueAtTime(0, start);
        gain.gain.linearRampToValueAtTime(volume * loud, start + .012);
        gain.gain.exponentialRampToValueAtTime(.0001, start + length);
        bell.connect(gain); gain.connect(sound.destination);
        bell.start(start); bell.stop(start + length + .05);
    } catch (e) { /* no sound device */ }
}

// The page is there. The game may need a moment until it listens.
(async () => {
    const address = `https://${window.GetParentResourceName ? GetParentResourceName() : 'gi0rgi0_restart'}/ready`;
    for (let tries = 0; tries < 30; tries++) {
        try { if ((await fetch(address, { method: 'POST', body: '{}' })).ok) return; } catch (e) { /* again */ }
        await new Promise((again) => setTimeout(again, 1000));
    }
})();
