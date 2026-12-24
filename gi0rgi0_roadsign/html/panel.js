// The panel. It keeps what he writes and tells the game with every letter; the game draws it (picture.lua) and says what does not fit.
// Everything works with the mouse and with the keyboard: Tab goes on, the arrow keys choose, Enter goes to the next line and then to the button, Esc closes.

const $ = (id) => document.getElementById(id);
const all = (what) => [...document.querySelectorAll(what)];
const lines = all('.line input'), pages = all('#pages label');
const WIDE = 96, HIGH = 48, DOT = 3;                        // LEDs, and how many pixels one of them has in the small pictures
const LED = { amber: '#ffa01e', white: '#fff4e0', red: '#ff3a24', green: '#3cf56a' };

let open = false, texts = {}, lang = 'en', state = {};      // state: what is written, as the game wants it
let turn = 0;                                               // number of the last thing told, so that an answer that comes too late does nothing
let waiting = null;                                         // the server looks at the text: until it has said something, nothing changes any more
let deaf = 0;                                               // until then no key counts either: the E that opened the panel may still be held
let fields = [], from = [];                                 // the LEDs of the three pages, as one text of 0 and letters each, and which answer they came with
let last = lines[0], anew = false;                          // the line in which he wrote last, and does his next letter take the place of what stands there?

// The game -------------------------------------------------------------------------------------------------------------------

async function tell(what, data = {}) {
    try {
        const answer = await fetch(`https://${window.GetParentResourceName ? GetParentResourceName() : 'gi0rgi0_roadsign'}/${what}`, { method: 'POST', body: JSON.stringify(data) });
        return await answer.json();
    } catch {
        return {};
    }
}

addEventListener('message', ({ data }) => {
    if (data?.action === 'open') show(data);
    if (data?.action === 'close') hide();
});

// Pictures -------------------------------------------------------------------------------------------------------------------

// Every LED that is lit is a square. The gaps between them, and the points that are dark, show only where a LED has more than two pixels of the
// screen (1440p and 4K): smaller ones would turn into a pattern of their own.
function draw(canvas, field, colour) {
    canvas.width = WIDE * DOT; canvas.height = HIGH * DOT;
    const g = canvas.getContext('2d'), large = canvas.clientWidth * devicePixelRatio / WIDE > 2;
    g.fillStyle = '#08090a'; g.fillRect(0, 0, canvas.width, canvas.height);
    for (let y = 0; y < HIGH; y++) {
        for (let x = 0; x < WIDE; x++) {
            const lit = field[y * WIDE + x] > '0';
            if (lit) {
                g.fillStyle = LED[colour] || LED.amber;
                g.fillRect(x * DOT, y * DOT, large ? DOT - 0.5 : DOT, large ? DOT - 0.5 : DOT);
            } else if (large) {
                g.fillStyle = '#1b1d20';
                g.fillRect(x * DOT + 0.75, y * DOT + 0.75, 1, 1);
            }
        }
    }
}

function drawPage(n) {
    const field = fields[n] || '', page = state.pages[n];
    draw(pages[n].querySelector('canvas'), field, state.colour);
    pages[n].classList.toggle('written', page.lines.some((line) => line.trim()) || !!page.arrow);
}

// What he writes ---------------------------------------------------------------------------------------------------------------

const page = () => state.pages[state.page - 1];

// Tells the game, and shows what it says about it. While he types quickly, an answer comes when the next letter has already been told: its picture still
// counts, because the sign shows it too, but what is wrong is said only by the last one.
async function changed() {
    const mine = ++turn, n = state.page - 1;
    note('');
    const answer = await tell('draft', state);
    if (answer.field && mine > from[n]) {
        fields[n] = answer.field;
        from[n] = mine;
    }
    if (mine !== turn || !answer.lines) return;
    state.pages.forEach((_, i) => drawPage(i));
    mark(answer.problem, answer.lines);
}

// Says at the line what is wrong with it. Letters that the sign does not have are simply not there, so he should know.
function mark(problem, shown) {
    lines.forEach((input, n) => {
        const typed = input.value.replace(/\s+/g, ' ').trim();
        const wrong = problem?.page === state.page && problem.line === n + 1 ? texts.too_long : shown && typed !== shown[n] ? texts.not_there : '';
        const label = input.nextElementSibling;
        label.textContent = wrong;
        input.parentNode.classList.toggle('wrong', !!wrong);
        input.setAttribute('aria-invalid', !!wrong);
        input.parentNode.style.setProperty('--room', `${label.offsetWidth}px`);
        if (wrong && document.activeElement === input) input.scrollLeft = input.selectionEnd === input.value.length ? input.scrollWidth : input.scrollLeft;
    });
    pages.forEach((label, n) => label.classList.toggle('wrong', problem?.page === n + 1));
}

// The sign has only capitals, so the line shows them too: in the way of the language, because a Turkish i becomes İ.
function capitals(input) {
    const upper = (text) => text.toLocaleUpperCase(lang);
    const place = upper(input.value.slice(0, input.selectionStart)).length, text = upper(input.value).slice(0, 24);
    if (input.value === text) return;
    input.value = text;
    input.setSelectionRange(place, place);
}

function choose(name, value) {
    const input = document.querySelector(`[name=${name}][value="${value}"]`);
    if (input) input.checked = true;
}

// The fields show the page that is chosen.
function fill() {
    choose('page', state.page);
    choose('arrow', page().arrow || '');
    choose('colour', state.colour);
    lines.forEach((input, n) => { input.value = page().lines[n] || ''; });
    mark();
}

function turnTo(number) {
    state.page = Math.max(1, Math.min(3, number));
    fill();
    changed();
}

// To a line, and what stands there is marked: whatever he types takes its place, as in every other form. (A click with the mouse sets the cursor as usual.)
function goTo(node) {
    node.focus();
    if (lines.includes(node)) node.select();
}

// A ready message, or nothing at all: the page is empty then.
function take(message) {
    page().lines = [0, 1, 2].map((n) => message.lines?.[n] || '');
    page().arrow = message.arrow || '';
    if (message.colour) state.colour = message.colour;
    fill();
    changed();
}

async function loadMessages() {
    const list = await tell('messages');
    if (!Array.isArray(list)) return;
    $('messages').replaceChildren(...list.map((message) => {
        const button = document.createElement('button'), canvas = document.createElement('canvas');
        button.type = 'button';
        button.setAttribute('aria-label', [...message.lines.filter(Boolean), message.arrow && texts[message.arrow]].filter(Boolean).join(' '));
        button.append(canvas);
        button.onclick = (event) => {
            take(message);
            last = lines[0];                                // he mostly wants to change a word in it
            anew = true;
            if (event.detail) goTo(last);                   // with the mouse. With the keyboard he stays where he is, until he types
        };
        return button;
    }));
    all('#messages canvas').forEach((canvas, n) => draw(canvas, list[n].field, list[n].colour));
    reach(0);
}

// The ready messages are one stop for the Tab key, inside them the arrow keys go on.
function reach(n) {
    const buttons = all('#messages button');
    if (buttons[n]) buttons.forEach((button, i) => { button.tabIndex = i === n ? 0 : -1; });
    return buttons[n];
}

// What is wrong with the whole. It stands in the place of the keys.
function note(text) { $('note').textContent = text; }

function wait(for_what) {
    waiting = for_what;
    $('panel').classList.toggle('waiting', !!waiting);
}

async function place() {
    if (waiting) return;
    const mine = {};
    wait(mine);
    const answer = await tell('place', state);
    if (waiting !== mine) return;                           // he has closed the panel since then
    wait(null);
    if (answer.ok) return;
    if (answer.page && answer.page !== state.page) turnTo(answer.page);
    if (answer.line) {
        mark(answer);
        lines[answer.line - 1].focus();
    } else {
        note(texts[answer.why] || texts.failed);
    }
}

// Open and close -----------------------------------------------------------------------------------------------------------------

function show(data) {
    ({ texts, lang } = data);
    fields = [...data.fields];
    from = fields.map(() => turn);                          // no answer from the last time counts any more
    state = { ...data.draft, pages: data.draft.pages.map((p) => ({ lines: [...p.lines], arrow: p.arrow || '' })) };
    document.documentElement.lang = lang;
    for (const node of all('[data-text]')) node.textContent = texts[node.dataset.text] || '';
    $('title').textContent = { new: texts.title, change: texts.change, tamper: texts.tamper }[data.mode];
    $('place').textContent = data.mode === 'new' ? texts.place : texts.show;
    $('close').setAttribute('aria-label', texts.close);
    lines.forEach((input, n) => { input.placeholder = texts.line.replace('%d', n + 1); input.setAttribute('aria-label', input.placeholder); });
    all('[name=page]').forEach((input, n) => input.setAttribute('aria-label', texts.page.replace('%d', n + 1)));
    for (const input of all('[name=arrow], [name=colour]')) input.setAttribute('aria-label', texts[input.value || 'none']);
    $('arrows').setAttribute('aria-label', texts.arrow);
    $('colours').setAttribute('aria-label', texts.colour);

    $('kinds').hidden = data.mode !== 'new';
    $('slow').parentNode.hidden = !data.slows || data.mode === 'tamper';
    $('keep').parentNode.hidden = !data.staff;
    $('options').hidden = all('#options label').every((label) => label.hidden);
    for (const name of ['flash', 'slow', 'keep']) $(name).checked = !!state[name];
    choose('kind', state.kind);

    open = true;
    deaf = performance.now() + 400;
    $('panel').hidden = false;
    const box = $('panel').getBoundingClientRect();
    state.share = box.right / innerWidth;                   // the camera leaves so much room for the panel
    fill();
    goTo(lines[0]);
    changed();
    loadMessages();
}

function hide() {
    open = false;
    turn++;
    wait(null);
    $('panel').hidden = true;
}

// Mouse and keyboard ----------------------------------------------------------------------------------------------------------------

lines.forEach((input, n) => {
    const typed = () => {
        capitals(input);
        page().lines[n] = input.value;
        changed();
    };
    input.addEventListener('input', (event) => { if (!event.isComposing) typed(); });
    input.addEventListener('compositionend', typed);        // an accent that is made of two keys
    input.addEventListener('focus', () => { last = input; anew = false; });
});

for (const input of all('[name=page]')) input.onchange = () => turnTo(Number(input.value));
for (const label of pages) label.onclick = (event) => { if (event.target.tagName !== 'INPUT') setTimeout(() => goTo(lines[0])); };      // with the mouse, once the page is turned
for (const input of all('[name=arrow]')) input.onchange = () => { page().arrow = input.value; changed(); };
for (const input of all('[name=colour], [name=kind]')) input.onchange = () => { state[input.name] = input.value; changed(); };
for (const name of ['flash', 'slow', 'keep']) $(name).onchange = () => { state[name] = $(name).checked; changed(); };
$('clear').onclick = () => { take({}); lines[0].focus(); };
$('place').onclick = place;
$('close').onclick = () => tell('close');

const quiet = () => waiting || performance.now() < deaf;
addEventListener('beforeinput', (event) => { if (quiet()) event.preventDefault(); });

addEventListener('keydown', (event) => {
    if (!open || event.isComposing) return;
    const at = event.target, line = lines.indexOf(at), { key } = event;
    const plain = !event.ctrlKey && !event.altKey && !event.metaKey || event.getModifierState('AltGraph');
    if (key === 'Escape') {
        tell('close');
    } else if (quiet()) {
        // nothing happens
    } else if (key === 'PageDown' || key === 'PageUp') {
        turnTo(state.page + (key === 'PageDown' ? 1 : -1));
        if (line >= 0) goTo(at);
    } else if (line >= 0 && (key === 'Enter' || key === 'ArrowDown')) {
        if (line < 2 || key === 'Enter') goTo(lines[line + 1] || $('place'));
    } else if (line > 0 && key === 'ArrowUp') {
        goTo(lines[line - 1]);
    } else if (key === 'Enter' && at.type === 'checkbox') {
        at.click();
    } else if (at.closest?.('#messages') && key.startsWith('Arrow')) {
        const step = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -4, ArrowDown: 4 }[key];
        reach(all('#messages button').indexOf(at) + step)?.focus();
    } else if (key === 'Tab') {
        // From the last one to the first and back: the keyboard must not leave the panel.
        const stops = all('#panel button, #panel input').filter((node) => node.offsetParent && !node.disabled && node.tabIndex === 0 && (node.type !== 'radio' || node.checked));
        goTo(stops[stops.indexOf(at) + (event.shiftKey ? -1 : 1)] || stops[event.shiftKey ? stops.length - 1 : 0]);
    } else {
        // A click on an arrow or a colour has taken the keyboard away from the text. The letter goes on where he wrote last: the browser puts it there.
        const writes = key === 'Backspace' || key === 'Delete' || plain && key.length === 1 && key !== ' ';
        if (line < 0 && writes) anew ? goTo(last) : last.focus();
        return;
    }
    event.preventDefault();
});
