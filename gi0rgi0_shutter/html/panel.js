// The settings of a shutter. The page keeps what staff choose, and the game shows it on the shutter with every change (panel.lua, paint.lua).
// Everything works with the mouse and with the keyboard: Tab goes on, the arrow keys choose, Enter goes to the button, Esc closes.
// The page also draws the pictures of all shutters for the game, with or without a panel: see the end of this file.

const $ = (id) => document.getElementById(id);
const all = (what) => [...document.querySelectorAll(what)];
const COLOURS = ['', '#e6e1d3', '#8b9197', '#24282d', '#8f2a24', '#d0631d', '#dfae2a', '#1f5c43', '#6ea58c', '#3f86b8', '#22395f', '#59407c', '#c9668c', '#5f4433'];
const CROSS = '<svg viewBox="0 0 16 16"><path d="m4 4 8 8m0-8-8 8"/></svg>';

let open = false, texts = {}, state = {};                   // state: what is chosen, as the game wants it. who = 'all', 'staff' or 'jobs', the jobs stand in list
let jobs = [], times = {};                                  // jobs that the server knows, and what stands in the two fields of the opening hours
let waiting = null;                                         // the server looks at it: until it has said something, nothing changes any more
let deaf = 0;                                               // until then no key counts: the Enter that opened the panel may still be held
let sure = 0;                                               // until then a second click takes the shutter away
let mode = 'new';

// The game -------------------------------------------------------------------------------------------------------------------

async function tell(what, data = {}) {
    try {
        const answer = await fetch(`https://${window.GetParentResourceName ? GetParentResourceName() : 'gi0rgi0_shutter'}/${what}`, { method: 'POST', body: JSON.stringify(data) });
        return await answer.json();
    } catch {
        return {};
    }
}

addEventListener('message', ({ data }) => {
    if (data?.action === 'open') show(data);
    if (data?.action === 'close') hide();
    if (data?.action === 'paint') queue = queue.then(() => paint(data)).catch(() => {});
});

// What is chosen ------------------------------------------------------------------------------------------------------------------

// Minutes since midnight, out of 8, 830, 8:30 or 08.30. NaN = no time.
function minutes(text) {
    const parts = text.trim().match(/^(\d{1,2})(?:\D?(\d{2}))?$/);
    if (!parts) return NaN;
    const [hour, minute] = [Number(parts[1]), Number(parts[2] || 0)];
    return hour < 24 && minute < 60 ? hour * 60 + minute : NaN;
}
const clock = (time) => `${String(Math.floor(time / 60)).padStart(2, '0')}:${String(time % 60).padStart(2, '0')}`;

// As the server wants it
function chosen() {
    const { colour, picture, text, who, list, exit, name, on, by, share } = state;
    const known = (job) => jobs.find((one) => one.label.toLowerCase() === job.trim().toLowerCase())?.name || job.trim().toLowerCase();
    return { colour: colour || null, picture: picture || null, text: text.trim(), exit, name: name.trim(), share,
        who: who === 'jobs' ? list.filter(({ job }) => job.trim()).map(({ job, grade }) => ({ job: known(job), grade })) : who,
        hours: on ? { open: minutes(times.open) || 0, close: minutes(times.close) || 0, clock: by } : null };
}

// The shutter in the game shows what is on it. Whoever types quickly does not make it draw every letter.
let later = 0;
function changed(now) {
    note('');
    clearTimeout(later);
    later = setTimeout(() => tell('draft', chosen()), now ? 0 : 120);
}

function note(text) { $('note').textContent = text; }

function wait(for_what) {
    waiting = for_what;
    $('panel').classList.toggle('waiting', !!waiting);
}

// Asks the game for something that the server has to allow.
async function ask(what) {
    if (waiting) return;
    const mine = {};
    wait(mine);
    const answer = await tell(what, chosen());
    if (waiting !== mine) return;                           // he has closed the panel since then
    wait(null);
    if (!answer.ok) wrong(answer.why);
}

// What is wrong stands at the bottom, and the field that it belongs to has the keyboard.
function wrong(why) {
    note(texts[why] || texts.failed);
    const field = { who: document.querySelector('.job > input'), hours: $('opens'), name_taken: $('name'), no_file: document.querySelector('[name=picture]:checked') }[why];
    field?.focus();
}

// The picture looks to the street, and behind it is inside. He sees on the shutter how it turns, and reads on which side he stands now.
function where(inside) { $('where').textContent = inside ? texts.here : texts.there; }

async function turn() {
    if (waiting) return;
    const { inside } = await tell('turn');
    if (open && typeof inside === 'boolean') where(inside);
}

function save() {
    if (state.on && (Number.isNaN(minutes(times.open)) || Number.isNaN(minutes(times.close)) || minutes(times.open) === minutes(times.close))) return wrong('hours');
    if (state.who === 'jobs' && !chosen().who.length) return wrong('who');
    ask('save');
}

// On the steel -----------------------------------------------------------------------------------------------------------------------

function choose(name, value) {
    for (const input of all(`[name=${name}]`)) input.checked = input.value === value;
}

function radio(name, value, label) {
    const line = document.createElement('label'), input = document.createElement('input');
    input.type = 'radio'; input.name = name; input.value = value;
    input.setAttribute('aria-label', label);
    line.title = label;
    line.append(input);
    return line;
}

function showColours() {
    $('colours').replaceChildren(...COLOURS.map((colour) => {
        const line = radio('colour', colour, colour ? `${texts.colour} ${colour}` : texts.steel), chip = document.createElement('span');
        if (colour) chip.style.setProperty('--paint', colour);
        line.append(chip);
        line.firstChild.onchange = () => { state.colour = colour; drawTiles(); changed(true); };
        return line;
    }));
}

function showPictures(names) {
    $('pictures').replaceChildren(...['', ...names].map((name) => {
        const word = name ? name.replace(/\.\w+$/, '') : texts.none, line = radio('picture', name, word), canvas = document.createElement('canvas'), under = document.createElement('i');
        under.textContent = word;
        line.append(canvas, under);
        line.firstChild.onchange = () => { state.picture = name; changed(true); };
        return line;
    }));
}

// Every tile is a small piece of shutter, with the colour that is chosen right now.
function drawTiles() {
    const colour = state.colour;
    queue = queue.then(async () => {
        for (const line of all('#pictures label')) {
            const canvas = line.querySelector('canvas'), wide = Math.round(canvas.clientWidth * devicePixelRatio) || 120;
            if (colour !== state.colour) return;            // he has gone on already
            await Paint.draw(canvas, { wide: 3.1, high: 2.3, cover: 2.3, colour: colour || null, picture: line.firstChild.value || null, id: 3 }, { wide, high: Math.round(wide / 1.35) });
        }
    }).catch(() => {});
}

// Jobs --------------------------------------------------------------------------------------------------------------------------------

const about = (job) => jobs.find((one) => one.name === job.trim().toLowerCase() || one.label.toLowerCase() === job.trim().toLowerCase());

function showJobs() {
    $('jobs').hidden = state.who !== 'jobs';
    $('exit-line').hidden = state.who === 'all';            // everybody may do everything then
    if (state.who === 'jobs' && !state.list.length) state.list.push({ job: '', grade: 0 });
    const add = document.createElement('button');
    add.type = 'button'; add.id = 'add'; add.textContent = texts.add;
    add.onclick = () => { state.list.push({ job: '', grade: 0 }); showJobs(); all('.job > input').at(-1).focus(); };
    $('jobs').replaceChildren(...state.list.map(jobLine), ...(state.list.length < 12 ? [add] : []));
}

// One line: the name with a list of what fits, the lowest grade, and the cross.
function jobLine(entry) {
    const line = document.createElement('div'), input = document.createElement('input'), grade = document.createElement('div'), list = document.createElement('ul');
    const label = document.createElement('output'), less = document.createElement('button'), more = document.createElement('button'), drop = document.createElement('button');
    line.className = 'job'; grade.className = 'grade';
    input.type = 'text'; input.maxLength = 32; input.autocomplete = 'off'; input.spellcheck = false;
    input.placeholder = texts.job; input.setAttribute('aria-label', texts.job);
    input.value = about(entry.job)?.label || entry.job;
    less.innerHTML = '<svg viewBox="0 0 16 16"><path d="M10 3.5 5.5 8l4.5 4.5"/></svg>'; more.innerHTML = '<svg viewBox="0 0 16 16"><path d="M6 3.5 10.5 8 6 12.5"/></svg>'; drop.innerHTML = CROSS;
    for (const [button, word] of [[less, `${texts.grade} -`], [more, `${texts.grade} +`], [drop, texts.drop]]) { button.type = 'button'; button.setAttribute('aria-label', word); }
    drop.title = texts.drop;

    const grades = () => about(entry.job)?.grades || [];
    const showGrade = () => { label.textContent = `${texts.grade} ${grades().find((one) => one.grade === entry.grade)?.label || entry.grade}`; label.title = label.textContent; };
    const step = (way) => {
        const known = grades().map((one) => one.grade);
        entry.grade = known.length ? known[Math.max(0, Math.min(known.length - 1, known.indexOf(entry.grade) + way))] ?? known[0] : Math.max(0, Math.min(99, entry.grade + way));
        showGrade(); changed();
    };
    less.onclick = () => step(-1); more.onclick = () => step(1);
    drop.onclick = () => { state.list.splice(state.list.indexOf(entry), 1); if (!state.list.length) { state.who = 'all'; choose('who', 'all'); } showJobs(); changed(); };

    let at = -1;
    const close = () => { list.replaceChildren(); list.hidden = true; at = -1; input.setAttribute('aria-expanded', 'false'); };
    const pick = (one) => { entry.job = one.name; input.value = one.label; if (!one.grades.some((g) => g.grade === entry.grade)) entry.grade = one.grades[0]?.grade || 0; close(); showGrade(); changed(); };
    const suggest = () => {
        const typed = input.value.trim().toLowerCase(), used = state.list.filter((other) => other !== entry).map((other) => about(other.job)?.name);
        const fits = jobs.filter((one) => !used.includes(one.name) && (one.label.toLowerCase().includes(typed) || one.name.includes(typed))).slice(0, 6);
        if (!fits.length || document.activeElement !== input) return close();
        list.replaceChildren(...fits.map((one) => {
            const item = document.createElement('li'), small = document.createElement('small');
            item.setAttribute('role', 'option');
            small.textContent = one.name;
            item.append(one.label, small);
            item.onpointerdown = (event) => { event.preventDefault(); pick(one); };
            return item;
        }));
        list.hidden = false; at = -1;
        input.setAttribute('aria-expanded', 'true');
        line.classList.toggle('up', input.getBoundingClientRect().bottom + list.offsetHeight + 8 > $('middle').getBoundingClientRect().bottom);
    };
    input.setAttribute('role', 'combobox'); list.setAttribute('role', 'listbox');
    input.onfocus = () => { input.select(); suggest(); };
    input.onclick = () => { if (list.hidden) suggest(); };
    input.onblur = close;
    input.oninput = () => { entry.job = input.value; showGrade(); suggest(); changed(); };
    input.onkeydown = (event) => {
        const items = [...list.children];
        if ((event.key === 'ArrowDown' || event.key === 'ArrowUp') && items.length) {
            at = (at + (event.key === 'ArrowDown' ? 1 : at < 0 ? 0 : -1) + items.length) % items.length;
            items.forEach((item, n) => item.setAttribute('aria-selected', n === at));
        } else if (event.key === 'Enter' && items.length && (at >= 0 || items.length === 1)) {
            items[Math.max(0, at)].onpointerdown(event);
        } else if (event.key === 'Escape' && items.length) {
            close();                                        // first the list, with the next one the panel
        } else {
            return;
        }
        event.preventDefault(); event.stopPropagation();
    };
    close(); showGrade();
    grade.append(less, label, more); line.append(input, grade, drop, list);
    return line;
}

// Open and close -----------------------------------------------------------------------------------------------------------------------

function show(data) {
    ({ texts, mode } = data);
    jobs = Array.isArray(data.jobs) ? data.jobs : [];
    const { draft } = data, hours = draft.hours, list = Array.isArray(draft.who) ? draft.who.map(({ job, grade }) => ({ job, grade })) : [];
    state = { colour: draft.colour || '', picture: draft.picture || '', text: draft.text || '', who: list.length ? 'jobs' : draft.who === 'staff' ? 'staff' : 'all', list, exit: draft.exit !== false,
        name: draft.name || '', on: !!hours, by: hours?.clock || 'game', share: 0.3 };
    times = { open: clock(hours?.open ?? 480), close: clock(hours?.close ?? 1320) };
    document.documentElement.lang = data.lang;
    for (const node of all('[data-text]')) node.textContent = texts[node.dataset.text] || '';
    $('size').textContent = `${data.wide.toFixed(2)} x ${data.high.toFixed(2)} m`;
    $('save').textContent = mode === 'new' ? texts.put : texts.save;
    $('close').setAttribute('aria-label', texts.close);
    $('colours').setAttribute('aria-label', texts.colour); $('pictures').setAttribute('aria-label', texts.picture); $('clock').setAttribute('aria-label', texts.clock);
    $('text').placeholder = texts.example; $('name').placeholder = texts.optional;
    $('remove').hidden = mode === 'new';
    calm();

    showColours();
    const names = Array.isArray(data.pictures) ? data.pictures : [];
    showPictures(state.picture && !names.includes(state.picture) ? [...names, state.picture] : names);
    choose('colour', COLOURS.includes(state.colour) ? state.colour : null); choose('picture', state.picture); choose('who', state.who); choose('clock', state.by);
    $('text').value = state.text; $('name').value = state.name; $('exit').checked = state.exit; $('hours').checked = state.on; $('opens').value = times.open; $('closes').value = times.close;
    $('times').hidden = !state.on;
    showJobs();
    where(data.inside === true);
    note(''); wait(null);

    open = true;
    deaf = performance.now() + 400;
    $('panel').hidden = false;
    $('middle').scrollTop = 0;
    state.share = $('panel').getBoundingClientRect().right / innerWidth;      // the camera leaves so much room for the panel
    drawTiles();
    (document.querySelector('[name=colour]:checked') || document.querySelector('[name=colour]')).focus();
    changed(true);
    if (data.note) note(texts[data.note] || '');            // why the panel shows something else now
}

function hide() {
    open = false;
    clearTimeout(later);
    wait(null);
    $('panel').hidden = true;
}

function calm() {
    sure = 0;
    $('remove').textContent = texts.remove;
    $('remove').classList.remove('sure');
}

// Mouse and keyboard ----------------------------------------------------------------------------------------------------------------------

$('text').oninput = () => { state.text = $('text').value; changed(); };
$('name').oninput = () => { state.name = $('name').value; note(''); };
$('turn').onclick = turn;
$('exit').onchange = () => { state.exit = $('exit').checked; };
$('hours').onchange = () => { state.on = $('hours').checked; $('times').hidden = !state.on; note(''); if (state.on) $('opens').focus(); };
for (const input of all('[name=who]')) input.onchange = () => { state.who = input.value; showJobs(); note(''); if (state.who === 'jobs' && !state.list[0].job) document.querySelector('.job > input').focus(); };
for (const input of all('[name=clock]')) input.onchange = () => { state.by = input.value; };
for (const [id, name] of [['opens', 'open'], ['closes', 'close']]) {
    const input = $(id);
    const set = (value) => { times[name] = value; input.classList.toggle('wrong', Number.isNaN(minutes(value))); };
    input.onfocus = () => input.select();
    input.oninput = () => { set(input.value); note(''); };
    input.onblur = () => { const time = minutes(input.value); if (!Number.isNaN(time)) { input.value = clock(time); set(input.value); } };
    input.onkeydown = (event) => {                          // a quarter of an hour more or less
        const time = minutes(input.value);
        if (event.key !== 'ArrowUp' && event.key !== 'ArrowDown' || Number.isNaN(time)) return;
        event.preventDefault();
        input.value = clock((time + (event.key === 'ArrowUp' ? 15 : 1425)) % 1440);
        set(input.value);
    };
}
$('save').onclick = save;
$('place').onclick = () => { if (!waiting) tell('place', chosen()); };
$('remove').onclick = () => {                               // the first click only asks
    if (performance.now() < sure) return ask('remove');
    sure = performance.now() + 4000;
    $('remove').textContent = texts.sure;
    $('remove').classList.add('sure');
    setTimeout(() => { if (performance.now() >= sure - 50) calm(); }, 4000);
};
$('close').onclick = () => tell('close');

const quiet = () => waiting || performance.now() < deaf;
addEventListener('beforeinput', (event) => { if (quiet()) event.preventDefault(); });

addEventListener('keydown', (event) => {
    if (!open || event.isComposing) return;
    const at = event.target, { key } = event;
    if (key === 'Escape') {
        tell('close');
    } else if (quiet()) {
        // nothing happens
    } else if (key === 'Enter' && at.type === 'checkbox') {
        at.click();
    } else if (key === 'Enter' && at.tagName === 'INPUT') {
        $('save').focus();
    } else if (key === 'Tab') {
        // From the last one to the first and back: the keyboard must not leave the panel.
        const stops = all('#panel button, #panel input').filter((node) => node.offsetParent && !node.disabled && node.tabIndex === 0 && (node.type !== 'radio' || node.checked || !document.querySelector(`[name=${node.name}]:checked`)));
        const next = stops[stops.indexOf(at) + (event.shiftKey ? -1 : 1)] || stops[event.shiftKey ? stops.length - 1 : 0];
        next.focus();
        next.scrollIntoView({ block: 'nearest' });
    } else {
        return;
    }
    event.preventDefault();
});

// The pictures of the shutters --------------------------------------------------------------------------------------------------------------

let queue = Promise.resolve();                              // one after the other

// The same drawing smaller. By halves, so that thin lines do not get lost.
function smaller(from, wide, high) {
    let last = from;
    while (last.width > wide * 2 || last.height > high * 2) last = copy(last, Math.max(wide, last.width >> 1), Math.max(high, last.height >> 1));
    return copy(last, wide, high);
}
function copy(from, wide, high) {
    const canvas = document.createElement('canvas');
    canvas.width = wide; canvas.height = high;
    const g = canvas.getContext('2d');
    g.imageSmoothingQuality = 'high';
    g.drawImage(from, 0, 0, wide, high);
    return canvas;
}

// The game asks for the drawing of a shutter, in one size or in several (paint.lua). It gets them as text.
async function paint({ ticket, sizes, what }) {
    const large = sizes.reduce((a, b) => (b.wide * b.high > a.wide * a.high ? b : a)), canvas = document.createElement('canvas');
    const found = await Paint.draw(canvas, what, large);
    const urls = sizes.map(({ wide, high }) => (wide === large.wide && high === large.high ? canvas : smaller(canvas, wide, high)).toDataURL('image/png'));
    await tell('painted', { ticket, urls, found });
}
