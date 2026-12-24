// The strip shows what place.lua says, and nothing more: it has no buttons, and it never has the mouse.
// It also turns pictures round for the game: that one cannot show a picture mirrored, so it gets a second one.

const $ = (id) => document.getElementById(id);
const all = (what) => [...document.querySelectorAll(what)];
const SIDE = 4;                                             // so many pictures to the left and to the right of the one in his hand

let texts = {}, sets = [];

function tell(what, data = {}) {
    return fetch(`https://${window.GetParentResourceName ? GetParentResourceName() : 'gi0rgi0_stickers'}/${what}`, { method: 'POST', body: JSON.stringify(data) }).catch(() => {});
}

// The page lies in html/, the pictures beside it. pictures.lua lets only those names pass that stay as they are in an address.
const address = (file) => '../' + file.split('/').map(encodeURIComponent).join('/');

// The reel. A short set shows each picture once, a long one goes round.
function roll(pictures, held) {
    const left = Math.min(SIDE, Math.floor((pictures.length - 1) / 2)), right = Math.min(SIDE, Math.floor(pictures.length / 2)), items = [];
    for (let step = -left; step <= right; step++) {
        const picture = pictures[(held + step + pictures.length) % pictures.length];
        const item = document.createElement('li'), img = document.createElement('img');
        img.src = address(picture.file);
        img.alt = picture.name;
        if (step === 0) item.setAttribute('aria-current', 'true');
        item.append(img);
        items.push(item);
    }
    $('reel').replaceChildren(...items);
}

let last = '';
function show(data) {
    const set = sets[data.set - 1];
    if (!set) return;
    const now = `${data.set}/${data.picture}`;
    if (now !== last) {                                     // while he turns or scrolls, the pictures stay where they are
        last = now;
        $('title').textContent = set.title;
        roll(set.pictures, data.picture - 1);
    }
    const img = document.querySelector('#reel [aria-current] img');
    img.style.transform = `rotate(${data.turn}deg)${data.flip ? ' scaleX(-1)' : ''}`;
    $('size').textContent = `${data.wide} × ${data.high} cm`;
    $('count').textContent = `${data.count} / ${data.most}`;
    $('count').classList.toggle('full', data.count >= data.most);
    $('why').textContent = data.why;
    $('other').querySelector('b').textContent = [texts.other_off, texts.other_same, texts.other_mirror][data.other];
    $('mirror').querySelector('span').style.color = data.flip ? 'var(--amber)' : '';
    $('put').classList.toggle('off', !!data.why);
    $('take').classList.toggle('off', !data.take);
}

function open(data) {
    ({ texts, sets } = data);
    last = '';
    for (const node of all('[data-text]')) node.textContent = texts[node.dataset.text] || '';
    for (const node of all('[data-key]')) node.textContent = data.keys[node.dataset.key];
    $('why').textContent = '';
    $('strip').hidden = false;
}

// The same picture, seen in a mirror, as large as the game wants it.
async function mirror({ name, file, wide, high }) {
    const img = new Image(), canvas = document.createElement('canvas'), g = canvas.getContext('2d');
    img.src = address(file);
    try { await img.decode(); } catch { return; }           // the game asks again, and then it says what is missing
    [canvas.width, canvas.height] = [wide, high];
    g.translate(canvas.width, 0);
    g.scale(-1, 1);
    g.drawImage(img, 0, 0, canvas.width, canvas.height);
    tell('mirrored', { name, picture: canvas.toDataURL('image/png') });
}

addEventListener('message', ({ data }) => {
    if (data?.action === 'open') open(data);
    if (data?.action === 'show') show(data);
    if (data?.action === 'close') $('strip').hidden = true;
    if (data?.action === 'mirror') mirror(data);
});
tell('ready');
