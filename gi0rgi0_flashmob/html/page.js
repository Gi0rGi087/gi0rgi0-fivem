// The menu, and what goes back and forth between the game and the player of the music (music.js). While the menu is closed and no music plays nothing runs here.

const $ = (id) => document.getElementById(id);
const me = window.GetParentResourceName ? GetParentResourceName() : 'gi0rgi0_flashmob';

const ask = (what, data = {}) => fetch(`https://${me}/${what}`, { method: 'POST', body: JSON.stringify(data) }).then((answer) => answer.json()).catch(() => null);
const tell = (what, data = {}) => { ask(what, data); };

// The menu ---------------------------------------------------------------------------------------------------------------------

const TASTE = 0.55, COLUMNS = 5;                        // how loud a sample is, beside the music on the street; the small columns
let open = null;                                        // what the game has said when it opened the menu
let busy = false, waits = 0;

const chosen = () => open?.songs.find((song) => String(song.n) === $('songs').querySelector('input:checked')?.value);

const made = (tag, more = {}) => Object.assign(document.createElement(tag), more);

function row(song) {
    const label = made('label'), input = made('input', { type: 'radio', name: 'song', value: song.n }), what = made('span'), columns = made('span', { className: 'columns' });
    for (let n = 0; n < COLUMNS; n++) columns.append(made('u'));
    what.append(made('b', { textContent: song.name }));
    if (song.artist) what.append(made('small', { textContent: song.artist }));
    label.append(input, made('i'), what, columns);
    input.addEventListener('change', taste);
    label.addEventListener('dblclick', () => go());
    return label;
}

// One part for each style, in its colour: the name of the style, and below it its songs. They come in this order from the game.
function parts(songs) {
    const out = [];
    let part, before;
    for (const song of songs) {
        if (song.style !== before) {
            part = made('section');
            part.style.setProperty('--colour', song.colour.join(', '));
            part.setAttribute('role', 'group'); part.setAttribute('aria-label', song.style);
            part.append(made('h2', { textContent: song.style }));
            out.push(part); before = song.style;
        }
        part.append(row(song));
    }
    return out;
}

// Whose song is it? Stands below the list for the one that is chosen, while he hears it: CC BY and others ask for the artist, the licence, the source and the changes. CC0 asks for nothing, so
// there the artist is enough: some addresses are three lines long.
function whose(song) {
    const [name, artist, rights] = $('whose').children, unknown = !!song && !song.licence, free = /^CC0\b/i.test(song?.licence || '');
    name.textContent = song?.name || ''; artist.textContent = song?.artist || '';
    rights.textContent = [unknown ? open.texts.unknown : song?.licence, !free && song?.link?.replace(/^https?:\/\/(www\.)?/, ''), song?.changes].filter(Boolean).join(' · ');
    rights.classList.toggle('wrong', unknown);
    $('whose').style.setProperty('--colour', song ? song.colour.join(', ') : '0, 0, 0');
}

function note(text, wrong) { $('note').textContent = text || ''; $('note').classList.toggle('wrong', !!wrong); }

function percent() {
    const value = Number($('volume').value);
    $('percent').textContent = value ? `${value} %` : open.texts.off;
    $('volume').style.setProperty('--part', value + '%');
    return value / 100;
}

// A second of quiet, then a sample from the best place of the song. Whoever runs through the list hears nothing until he stops.
function taste() {
    clearTimeout(waits);
    Music.hush();
    const song = chosen();
    whose(song);
    if (!song || !open) return;
    waits = setTimeout(() => { if (open && !busy) Music.taste({ track: song, at: song.best, loud: TASTE * percent() * open.loud }); }, 220);
}

// This song is chosen. The first one of a style also brings the name of its style into sight.
function choose(input) {
    const label = input.parentElement, heading = label.previousElementSibling;
    input.checked = true; input.focus({ preventScroll: true });
    if (heading?.tagName === 'H2') heading.scrollIntoView({ block: 'nearest' });
    label.scrollIntoView({ block: 'nearest' });
}

// To the first song of the next style, or of the one before.
function style(step) {
    const all = [...$('songs').children], now = all.findIndex((part) => part.querySelector('input:checked'));
    if (all.length) { choose(all[(now + step + all.length) % all.length].querySelector('input')); taste(); }
}

let drawing = false;
function draw() {
    if (!open) { drawing = false; return; }
    drawing = true;
    const now = Music.columns(COLUMNS), here = $('songs').querySelector('input:checked')?.parentElement;
    if (here) here.querySelectorAll('u').forEach((column, n) => { column.style.transform = `scaleY(${Math.max(0.12, now ? now[n] : 0)})`; });
    requestAnimationFrame(draw);
}

function show(data) {
    open = data; busy = false;
    const { texts } = data;
    document.documentElement.lang = data.language;
    $('title').textContent = texts.title; $('ears-name').textContent = texts.volume; $('go-name').textContent = texts.start; $('close-name').textContent = texts.close; $('style-name').textContent = texts.style;
    note(data.why || texts.choose, data.why);
    $('songs').replaceChildren(...parts(data.songs));
    $('next').hidden = $('songs').children.length < 2;
    $('volume').value = Math.round(data.volume * 20) * 5;
    percent();
    $('go').disabled = !!data.why || !data.songs.length;
    $('menu').hidden = false;
    const first = $('songs').querySelector(`input[value="${data.last}"]`) || $('songs').querySelector('input');
    if (first) choose(first); else $('close').focus();
    taste();
    if (!drawing) draw();
}

function shut() {
    clearTimeout(waits);
    Music.hush();
    open = null; busy = false;
    $('menu').hidden = true;
    document.activeElement?.blur();
}

// He has chosen. The game looks whether there is room, and closes the menu when it has begun. If not, it says why.
async function go() {
    const song = chosen();
    if (!open || busy || $('go').disabled || !song) return;
    busy = true;
    $('go').disabled = true;
    clearTimeout(waits);
    Music.hush();
    note(open.texts.wait);
    const mine = open, answer = await ask('choose', { n: song.n });
    if (open !== mine) return;
    busy = false;
    $('go').disabled = !!open.why;
    if (answer?.why) note(answer.why, true); else if (!answer?.ok) note(open.texts.failed, true);
}

$('go').addEventListener('click', go);
$('next').addEventListener('click', () => style(1));
$('close').addEventListener('click', () => tell('close'));
$('volume').addEventListener('input', () => { const value = percent(); Music.louder(TASTE * value * open.loud); tell('volume', { value }); });
addEventListener('keydown', (event) => {
    if (!open) return;
    if (event.key === 'Escape' || event.key === 'Backspace') { event.preventDefault(); tell('close'); }
    if (event.key === 'Enter' && document.activeElement !== $('close')) { event.preventDefault(); if (!event.repeat) go(); }
    // The list has the arrows up and down, wherever the cursor stands. Left and right are for the volume.
    const volume = $('volume'), rows = [...$('songs').querySelectorAll('input')], step = { ArrowUp: -1, ArrowDown: 1 }[event.key], turn = { ArrowLeft: -5, ArrowRight: 5 }[event.key];
    if (step && rows.length) {
        event.preventDefault();
        choose(rows[(rows.findIndex((one) => one.checked) + step + rows.length) % rows.length]); taste();
    }
    if (event.key === 'Tab') { event.preventDefault(); style(event.shiftKey ? -1 : 1); }
    if (turn) { event.preventDefault(); volume.value = Number(volume.value) + turn; volume.dispatchEvent(new Event('input')); }
});
// The keyboard always has a place: a click beside the list leaves it where it is.
addEventListener('mousedown', (event) => { if (open && !event.target.closest('label, button, input')) event.preventDefault(); });

// The game ---------------------------------------------------------------------------------------------------------------------

const does = {
    menu: show, shut,
    play: Music.play, hear: Music.hear, end: Music.end, stop: ({ id }) => Music.stop(id), load: ({ file }) => { Music.load(file).catch(() => {}); },
};
addEventListener('message', ({ data }) => { if (data?.action && does[data.action]) does[data.action](data); });
