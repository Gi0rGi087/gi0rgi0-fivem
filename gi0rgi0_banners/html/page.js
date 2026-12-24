// Two things that Lua cannot do: draw a picture file in four sizes (pictures.lua says why), and show the list while an admin chooses (choose.lua).

const $ = (id) => document.getElementById(id);
const here = window.GetParentResourceName ? GetParentResourceName() : 'gi0rgi0_banners';
const tell = (what, data) => fetch(`https://${here}/${what}`, { method: 'POST', body: JSON.stringify(data) }).catch(() => {});

// Pictures ---------------------------------------------------------------------------------------------------------------------

const SMALLER = [1, 3, 9, 27];                              // the four sizes: seen up to 12, 40, 110 and 350 metres
const EDGE = 0.08;                                          // so much room a logo gets at both sides

function canvas(wide, high) {
    const c = Object.assign(document.createElement('canvas'), { width: Math.max(1, Math.round(wide)), height: Math.max(1, Math.round(high)) });
    const g = c.getContext('2d', { willReadFrequently: true });
    g.imageSmoothingQuality = 'high';
    return [c, g];
}

// Which points of a row of `from` does each of `to` points cover, and how much of them?
const cover = (from, to) => Array.from({ length: to }, (_, n) => {
    const start = n * from / to, end = (n + 1) * from / to, first = Math.floor(start), parts = [];
    for (let k = first; k < end - 1e-6; k++) parts.push(Math.min(k + 1, end) - Math.max(k, start));
    return [first, parts];
});

// Every point of the smaller picture is the average of all that it covers. So thin lines turn grey far away, and do not break up and flicker.
function average(from, wide, high) {
    const w = from.width, source = from.getContext('2d').getImageData(0, 0, w, from.height).data;
    const [c, g] = canvas(wide, high), out = g.createImageData(c.width, c.height), columns = cover(w, c.width);
    let at = 0;
    for (const [top, rows] of cover(from.height, c.height)) {
        for (const [left, parts] of columns) {
            let red = 0, green = 0, blue = 0, seen = 0, all = 0;
            for (let y = 0; y < rows.length; y++) {
                for (let x = 0, i = ((top + y) * w + left) * 4; x < parts.length; x++, i += 4) {
                    const share = rows[y] * parts[x], solid = share * source[i + 3];
                    red += source[i] * solid; green += source[i + 1] * solid; blue += source[i + 2] * solid; seen += solid; all += share;
                }
            }
            if (seen) { out.data[at] = red / seen; out.data[at + 1] = green / seen; out.data[at + 2] = blue / seen; out.data[at + 3] = seen / all; }
            at += 4;
        }
    }
    g.putImageData(out, 0, 0);
    return c;
}

// Any picture in another size. A much larger one is halved first, that is quick and as good.
function sized(from, wide, high) {
    let w = from.naturalWidth || from.width, h = from.naturalHeight || from.height;
    while (w / 2 >= wide && h / 2 >= high) {
        const [c, g] = canvas(w / 2, h / 2);
        g.drawImage(from, 0, 0, c.width, c.height);
        [from, w, h] = [c, c.width, c.height];
    }
    const [c, g] = canvas(w < wide || h < high ? wide : w, w < wide || h < high ? high : h);
    g.drawImage(from, 0, 0, c.width, c.height);
    return w < wide || h < high ? c : average(c, wide, high);
}

// The middle of some points, and how much they differ from it (0 = all the same). Points that one can see through do not count.
function middle(points) {
    const sum = [0, 0, 0];
    let count = 0, off = 0;
    for (let i = 0; i < points.length; i += 4) if (points[i + 3] > 200) { count++; for (let k = 0; k < 3; k++) sum[k] += points[i + k]; }
    if (!count) return { count, colour: [0, 0, 0], off: 0 };
    const colour = sum.map((value) => Math.round(value / count));
    for (let i = 0; i < points.length; i += 4) if (points[i + 3] > 200) for (let k = 0; k < 3; k++) off += Math.abs(points[i + k] - colour[k]);
    return { count, colour, off: off / count / 3 };
}
const rgb = (colour) => `rgb(${colour.join(',')})`;

// A picture of any shape on a banner. One of about the right shape fills it. A logo on a plain ground, or without one, comes into the middle, and its ground
// goes on above and below. A photograph comes into the middle, too, before a large blurred copy of itself.
function fit(image, wide, high) {
    const w = image.naturalWidth, h = image.naturalHeight, [c, g] = canvas(wide, high);
    const small = sized(image, Math.min(w, 128), Math.min(h, 128)), [sw, sh] = [small.width, small.height];
    const points = (...place) => middle(small.getContext('2d').getImageData(...place).data);
    const all = points(0, 0, sw, sh), glass = all.count < sw * sh * 0.98;
    if (glass) {                                            // see-through: a dark ground for a light picture and a light one for a dark picture
        g.fillStyle = 0.3 * all.colour[0] + 0.59 * all.colour[1] + 0.11 * all.colour[2] > 140 ? '#15181d' : '#f3f1ec';
        g.fillRect(0, 0, wide, high);
    }
    const shape = (w / h) / (wide / high), flat = shape > 1;  // flat: there is room above and below, otherwise at the sides
    if (shape > 0.88 && shape < 1.14) {
        g.drawImage(sized(image, wide, high), 0, 0);
        return c;
    }
    const one = points(0, 0, flat ? sw : 1, flat ? 1 : sh), two = points(flat ? 0 : sw - 1, flat ? sh - 1 : 0, flat ? sw : 1, flat ? 1 : sh);
    const plain = !glass && one.off < 10 && two.off < 10;     // both edges have one colour
    const same = glass || (plain && one.colour.every((value, k) => Math.abs(value - two.colour[k]) < 12));
    if (plain) {
        g.fillStyle = rgb(one.colour);
        g.fillRect(0, 0, wide, high);
        g.fillStyle = rgb(two.colour);
        g.fillRect(flat ? 0 : wide / 2, flat ? high / 2 : 0, wide, high);
    } else if (!glass) {
        const k = Math.max(wide / w, high / h) * 1.15;
        g.filter = 'blur(26px) brightness(0.75)';
        g.drawImage(image, (wide - w * k) / 2, (high - h * k) / 2, w * k, h * k);
        g.filter = 'none';
    }
    const k = Math.min(wide / w, high / h) * (same ? 1 - 2 * EDGE : 1);         // a margin only where nobody sees the edge of the picture
    g.drawImage(sized(image, w * k, h * k), Math.round((wide - w * k) / 2), Math.round((high - h * k) / 2));
    return c;
}

let queue = Promise.resolve();                              // one after the other: each takes about a tenth of a second
async function draw({ draw: file, wide, high }) {
    try {
        const image = new Image();
        image.src = `../pictures/${file}`;                    // as it is: FiveM does not decode addresses, and the server has looked at the name
        await image.decode();
        const full = fit(image, wide, high);
        const pictures = SMALLER.map((k) => (k > 1 ? average(full, wide / k, high / k) : full).toDataURL(k > 1 ? 'image/png' : 'image/jpeg', 0.92));
        await tell('drawn', { file, pictures });
    } catch (problem) {
        await tell('drawn', { file, problem: String(problem) });
    }
}

// The list ---------------------------------------------------------------------------------------------------------------------

function show(list) {
    $('list').hidden = !list;
    if (!list) return;
    for (const part of ['title', 'street', 'count', 'instead', 'note']) $(part).textContent = list[part];
    for (const [key, text] of Object.entries(list.keys)) $(`key-${key}`).textContent = text;
    $('rows').replaceChildren(...list.rows.map((row, n) => {
        const li = document.createElement('li');
        li.className = n + 1 === list.chosen ? 'chosen' : '';
        for (const [kind, text] of [['b', row.name], ['i', '\u2039'], ['span', row.value], ['i', '\u203a']]) li.append(Object.assign(document.createElement(kind), { textContent: text }));
        return li;
    }));
    $('pictures').className = list.wide ? 'wide' : '';
    const files = Object.values(list.pictures || {}), before = [...$('pictures').children].map((img) => img.title);
    if (files.join('\n') !== before.join('\n')) {
        $('pictures').replaceChildren(...files.map((file) => Object.assign(document.createElement('img'), { title: file, alt: '', src: `../pictures/${file}` })));
    }
}

addEventListener('message', ({ data }) => {
    if (data?.draw) queue = queue.then(() => draw(data));
    if (data && 'list' in data) show(data.list);
});
