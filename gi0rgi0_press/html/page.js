// One page for three things: it draws the pictures of a look (draw.js), shows what stands in the picture of the television camera, and has the small panel
// in which he writes his own words for it. Nothing runs here while nobody looks through a camera.

const $ = (id) => document.getElementById(id);
const me = window.GetParentResourceName ? GetParentResourceName() : 'gi0rgi0_press';
let shown = null;                                       // the words that stand there

const tell = (what, data = {}) => fetch(`https://${me}/${what}`, { method: 'POST', body: JSON.stringify(data) }).catch(() => {});

// The picture ------------------------------------------------------------------------------------------------------------------

function fill(words) {
    $('name').textContent = words?.name || '';
    $('line').textContent = words?.line || '';
}

// Other words: the old ones go to the left first, then the new ones come.
function say(words) {
    const key = words ? JSON.stringify(words) : null;
    if (key === shown) return;
    const before = shown, third = $('third');
    shown = key;
    if (!words) return third.classList.add('away');
    if (!before) { fill(words); void third.offsetWidth; return third.classList.remove('away'); }
    third.classList.add('away');
    setTimeout(() => { if (shown === key) { fill(words); third.classList.remove('away'); } }, 280);
}

function air({ on, words, look, clock }) {
    $('air').hidden = !on;
    if (!on) { shown = null; $('third').classList.add('away'); return; }
    $('clock').textContent = clock || '';               // the hour of the game, the script says it anew with every minute
    if (look) {
        document.documentElement.style.setProperty('--colour', look.colour);
        document.documentElement.style.setProperty('--letters', look.letters);
        const image = $('logo').firstElementChild, address = look.logo ? '../pictures/' + encodeURI(look.logo) : '';
        $('third').classList.toggle('bare', !address || image.dataset.missing === address);
        image.onerror = () => { image.dataset.missing = address; $('third').classList.add('bare'); };    // the browser says it only once for the same file
        if (address && image.getAttribute('src') !== address) image.src = address;
    }
    say(words || null);
}

// His own words ----------------------------------------------------------------------------------------------------------------

function open({ texts, name, line, long }) {
    $('title').textContent = texts.title; $('label-name').textContent = texts.name; $('label-line').textContent = texts.line;
    $('empty').textContent = texts.empty; $('show').textContent = texts.show;
    $('own-name').maxLength = long.name; $('own-line').maxLength = long.line;
    $('own-name').value = name; $('own-line').value = line;
    $('panel').hidden = false;
    // The G that has opened the panel may still be held: it must not write into the field.
    setTimeout(() => { fields[0].focus(); fields[0].select(); }, 60);
}

// Whoever comes into a field, with Tab or with the mouse, writes over what stands there. A second click puts the cursor between two letters.
const fields = [$('own-name'), $('own-line')];
for (const field of fields) {
    let comes = false;
    field.addEventListener('focus', () => field.select());
    field.addEventListener('mousedown', () => { comes = document.activeElement !== field; });
    field.addEventListener('click', () => { if (comes && field.selectionStart === field.selectionEnd) field.select(); comes = false; });
}
// The keyboard always has a field: a click anywhere else leaves it where it is, and Tab goes round within the panel.
addEventListener('mousedown', (event) => { if (!$('panel').hidden && !event.target.closest('input, label')) event.preventDefault(); });
addEventListener('keydown', (event) => {
    if (event.key !== 'Tab' || $('panel').hidden) return;
    const round = [...fields, $('show')], next = round.indexOf(document.activeElement) + (event.shiftKey ? -1 : 1);
    event.preventDefault();
    round[(next + round.length) % round.length].focus();
});

$('panel').addEventListener('submit', (event) => {
    event.preventDefault();
    if ($('panel').hidden) return;
    $('panel').hidden = true;
    tell('words', { name: $('own-name').value, line: $('own-line').value });
});
addEventListener('keydown', (event) => {
    if (event.key !== 'Escape' || $('panel').hidden) return;
    $('panel').hidden = true;
    tell('shut');
});

// The game ---------------------------------------------------------------------------------------------------------------------

addEventListener('message', async ({ data }) => {
    if (!data?.action) return;
    if (data.action === 'air') air(data);
    if (data.action === 'write') open(data);
    if (data.action === 'shut') { $('panel').hidden = true; document.activeElement?.blur(); }
    if (data.action === 'draw') {
        let pictures = [];
        try { pictures = (await draw(data.what, data.look)).map((one) => one.toDataURL('image/png')); } catch { /* then ours stay */ }
        tell('picture', { key: data.key, pictures });
    }
});
tell('ready');
