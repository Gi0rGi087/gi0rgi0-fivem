// The panel. It keeps what he writes and tells the game with every letter; the game shows it on the roof and says what does not fit.
// Everything works with the mouse and with the keyboard: Tab goes on, the arrow keys choose, Enter goes to the next line and then to the button, Esc closes.

const $ = (id) => document.getElementById(id);
const all = (what) => [...document.querySelectorAll(what)];
const lines = all('.line input');
const COLOURS = ['white', 'yellow', 'orange', 'red', 'pink', 'green', 'blue', 'black'];

let open = false, texts = {}, lang = 'en', state = {};      // state: the sign, as the game wants it
let turn = 0;                                               // number of the last thing told, so that an answer that comes too late does nothing
let waiting = null;                                         // the server looks at it: until it has said something, nothing changes any more
let deaf = 0;                                               // until then no key counts either: the key that opened the panel may still be held
let last = lines[0], anew = false;                          // the line in which he wrote last, and does his next letter take the place of what stands there?

// The game -------------------------------------------------------------------------------------------------------------------

async function tell(what, data = {}) {
    try {
        const answer = await fetch(`https://${window.GetParentResourceName ? GetParentResourceName() : 'gi0rgi0_roofsign'}/${what}`, { method: 'POST', body: JSON.stringify(data) });
        return await answer.json();
    } catch {
        return {};
    }
}

addEventListener('message', ({ data }) => {
    if (data?.action === 'open') show(data);
    if (data?.action === 'close') hide();
});

// What he writes ---------------------------------------------------------------------------------------------------------------

// Tells the game, and shows what it says about it. While he types quickly, only the last answer counts.
async function changed() {
    const mine = ++turn;
    note('');
    paint();
    const answer = await tell('draft', state);
    if (mine !== turn || !answer.missing) return;
    if (answer.letters && answer.letters !== state.letters) {                // letters in the colour of the sign: the game has taken others
        state.letters = answer.letters;
        paint();
    }
    mark(answer);
    if (answer.why === 'no_roof') note(texts.no_roof);                       // this shape has no place here, another one has
}

// The lines and the swatches in the colours of the sign
function paint() {
    const tone = (name) => `var(--${name})`;
    $('panel').style.setProperty('--face', tone(state.colour));
    $('panel').style.setProperty('--ink', tone(state.letters === state.colour ? 'white' : state.letters));
    choose('shape', state.shape);
    choose('colour', state.colour);
    choose('letters', state.letters);
    for (const label of all('#letters label')) label.classList.toggle('same', label.firstElementChild.value === state.colour);
}

// Says at the line what is wrong with it. Letters that the sign does not have are simply not there, so he should know.
function mark({ why, line, missing } = {}) {
    lines.forEach((input, n) => {
        const wrong = why === 'too_long' && line === n + 1 ? texts.too_long : missing?.[n] ? texts.not_there : '';
        input.nextElementSibling.textContent = wrong;
        input.parentNode.classList.toggle('wrong', !!wrong);
        input.setAttribute('aria-invalid', !!wrong);
    });
}

// The sign has only capitals, so the line shows them too: in the way of the language, because a Turkish i becomes İ, and Greek loses its accents.
function capitals(input) {
    const upper = (text) => text.toLocaleUpperCase(/[\u0370-\u03ff]/.test(text) ? 'el' : lang);
    const place = upper(input.value.slice(0, input.selectionStart)).length, text = upper(input.value).slice(0, 24);
    if (input.value === text) return;
    input.value = text;
    input.setSelectionRange(place, place);
}

function choose(name, value) {
    const input = document.querySelector(`[name=${name}][value="${value}"]`);
    if (input) input.checked = true;
}

function fill() {
    lines.forEach((input, n) => { input.value = state.lines[n] || ''; });
    paint();
    mark();
}

// To a line, and what stands there is marked: whatever he types takes its place, as in every other form. (A click with the mouse sets the cursor as usual.)
function goTo(node) {
    node.focus();
    if (lines.includes(node)) node.select();
}

// A ready sign: shape, words and colours. The light stays as it is.
function take(sign) {
    state = { ...state, shape: sign.shape, colour: sign.colour, letters: sign.letters, lines: [sign.lines[0] || '', sign.lines[1] || ''] };
    fill();
    changed();
}

async function loadSigns() {
    const list = await tell('signs');
    if (!Array.isArray(list)) return;
    $('signs').replaceChildren(...list.map((sign) => {
        const button = document.createElement('button');
        button.type = 'button';
        button.className = sign.shape;
        button.textContent = sign.lines.join('\n');
        button.style.setProperty('--face', `var(--${sign.colour})`);
        button.style.setProperty('--ink', `var(--${sign.letters})`);
        button.onclick = (event) => {
            take(sign);
            last = lines[0];                                // he mostly wants to change a word in it
            anew = true;
            if (event.detail) goTo(last);                   // with the mouse. With the keyboard he stays where he is, until he types
        };
        return button;
    }));
    // Long words get smaller letters, so that nothing is cut off.
    for (const button of all('#signs button')) {
        button.style.fontSize = '';
        const room = button.clientWidth - 14, range = document.createRange();
        range.selectNodeContents(button);
        const wide = range.getBoundingClientRect().width;
        if (wide > room) button.style.fontSize = `${0.8125 * room / wide}rem`;
    }
    reach(0);
}

// The ready signs are one stop for the Tab key, inside them the arrow keys go on.
function reach(n) {
    const buttons = all('#signs button');
    if (buttons[n]) buttons.forEach((button, i) => { button.tabIndex = i === n ? 0 : -1; });
    return buttons[n];
}

// What is wrong with the whole. It stands in the place of the keys.
function note(text) { $('note').textContent = text; }

function wait(for_what) {
    waiting = for_what;
    $('panel').classList.toggle('waiting', !!waiting);
}

async function send(what) {
    if (waiting) return;
    const mine = {};
    wait(mine);
    const answer = await tell(what, state);
    if (waiting !== mine) return;                           // he has closed the panel since then
    wait(null);
    if (answer.ok) return;
    if (answer.why === 'too_long' && answer.line) {
        mark(answer);
        lines[answer.line - 1].focus();
    } else {
        note(texts[answer.why] || texts.failed);
    }
}

// Open and close -----------------------------------------------------------------------------------------------------------------

for (const kind of ['colour', 'letters']) {
    $(kind).replaceChildren(...COLOURS.map((name) => {
        const label = document.createElement('label'), input = document.createElement('input'), box = document.createElement('span');
        Object.assign(input, { type: 'radio', name: kind, value: name });
        box.style.setProperty('--tone', `var(--${name})`);
        label.append(input, box);
        return label;
    }));
}

function show(data) {
    ({ texts, lang } = data);
    state = { ...data.draft, lines: [data.draft.lines[0] || '', data.draft.lines[1] || ''] };
    document.documentElement.lang = lang;
    for (const node of all('[data-text]')) node.textContent = texts[node.dataset.text] || '';
    $('put').textContent = data.has ? texts.change : texts.put;
    $('off').hidden = !data.has;
    $('close').setAttribute('aria-label', texts.close);
    $('shapes').setAttribute('aria-label', texts.shape);
    lines.forEach((input, n) => { input.placeholder = texts.line.replace('%d', n + 1); input.setAttribute('aria-label', input.placeholder); });
    for (const input of all('.swatches input')) input.setAttribute('aria-label', texts[input.value]);
    $('light').checked = !!state.light;

    open = true;
    deaf = performance.now() + 400;
    $('panel').hidden = false;
    state.share = $('panel').getBoundingClientRect().right / innerWidth;     // the camera leaves so much room for the panel
    fill();
    goTo(lines[0]);
    changed();
    loadSigns();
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
        state.lines[n] = input.value;
        changed();
    };
    input.addEventListener('input', (event) => { if (!event.isComposing) typed(); });
    input.addEventListener('compositionend', typed);        // an accent that is made of two keys
    input.addEventListener('focus', () => { last = input; anew = false; });
});

for (const input of all('[name=shape], [name=colour], [name=letters]')) input.onchange = () => { state[input.name] = input.value; changed(); };
$('light').onchange = () => { state.light = $('light').checked; changed(); };
$('put').onclick = () => send('put');
$('off').onclick = () => send('off');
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
    } else if (line >= 0 && (key === 'Enter' || key === 'ArrowDown')) {
        if (line < 1 || key === 'Enter') goTo(lines[line + 1] || $('put'));
    } else if (line > 0 && key === 'ArrowUp') {
        goTo(lines[line - 1]);
    } else if (key === 'Enter' && at.type === 'checkbox') {
        at.click();
    } else if (at.closest?.('#signs') && key.startsWith('Arrow')) {
        const step = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -3, ArrowDown: 3 }[key];
        reach(all('#signs button').indexOf(at) + step)?.focus();
    } else if (key === 'Tab') {
        // From the last one to the first and back: the keyboard must not leave the panel.
        const stops = all('#panel button, #panel input').filter((node) => node.offsetParent && !node.disabled && node.tabIndex === 0 && (node.type !== 'radio' || node.checked));
        goTo(stops[stops.indexOf(at) + (event.shiftKey ? -1 : 1)] || stops[event.shiftKey ? stops.length - 1 : 0]);
    } else {
        // A click on a shape or a colour has taken the keyboard away from the text. The letter goes on where he wrote last: the browser puts it there.
        if (line < 0 && plain && key.length === 1 && key !== ' ') anew ? goTo(last) : last.focus();
        return;
    }
    event.preventDefault();
});
