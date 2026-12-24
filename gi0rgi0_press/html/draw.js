// Draws the pictures of a look: one tile of the pattern on the wall, the plate on the lectern, the flags. One logo and one name are enough.
// The game shows a picture that is made while it runs only in one size, and small letters would flicker from afar. So each one comes in smaller sizes
// too, for the simpler shapes that the game takes farther away.

const FONT = 'Barlow Condensed';
const SIZES = { wall: [[1024, 768], [256, 192], [128, 96]], lectern: [[512, 512], [128, 128]], flag: [[512, 768], [128, 192]] };

const canvas = (wide, high) => Object.assign(document.createElement('canvas'), { width: wide, height: high });

// A picture from the folder "pictures", or null if there is none that can be read.
function load(file) {
    if (!file) return Promise.resolve(null);
    return new Promise((done) => {
        const image = new Image();
        image.onload = () => done(image);
        image.onerror = () => done(null);
        image.src = '../pictures/' + encodeURI(file);   // FiveM wants the name as it is. Those that would change here the server names at its start
    });
}

// Lighter (above 0) or darker (below 0).
function shade(colour, much) {
    const part = (n) => {
        const value = parseInt(colour.slice(n, n + 2), 16);
        return Math.round(much > 0 ? value + (255 - value) * much : value * (1 + much));
    };
    return `rgb(${part(1)}, ${part(3)}, ${part(5)})`;
}

// Puts an image into a box, as large as it fits, in the middle.
function place(g, image, x, y, wide, high) {
    const w = image.naturalWidth || 300, h = image.naturalHeight || 300, scale = Math.min(wide / w, high / h);
    g.drawImage(image, x + (wide - w * scale) / 2, y + (high - h * scale) / 2, w * scale, h * scale);
}

// Every way to break the words into at most so many lines.
function breaks(words, most) {
    if (words.length === 1 || most === 1) return [[words.join(' ')]];
    const out = [];
    for (let n = 1; n <= words.length; n++) {
        const first = words.slice(0, n).join(' ');
        if (n === words.length) out.push([first]);
        else for (const rest of breaks(words.slice(n), most - 1)) out.push([first, ...rest]);
    }
    return out;
}

// Writes the name into a box, in capitals, in as many lines as make it largest.
function write(g, text, x, y, wide, high, colour, most = 3) {
    const words = text.toUpperCase().trim().split(/\s+/).slice(0, 8);
    let best = { size: 0 };
    for (const lines of breaks(words, most)) {
        g.font = `700 100px "${FONT}", Arial, sans-serif`;
        const broad = Math.max(...lines.map((line) => g.measureText(line).width));
        const size = Math.min(100 * wide / broad, high / (lines.length * 0.86));
        if (size > best.size) best = { size, lines };
    }
    const size = Math.min(best.size, high * 0.62), step = size * 0.86;
    g.font = `700 ${size}px "${FONT}", Arial, sans-serif`;
    g.fillStyle = colour; g.textAlign = 'center'; g.textBaseline = 'alphabetic';
    const top = y + high / 2 - (best.lines.length - 1) * step / 2 + size * 0.35;
    best.lines.forEach((line, n) => g.fillText(line, x + wide / 2, top + n * step));
}

// For a look that has neither a name nor a logo: a star instead of an empty wall.
function star(g, x, y, size, colour) {
    g.fillStyle = colour; g.beginPath();
    for (let n = 0; n < 10; n++) {
        const far = n % 2 ? size * 0.4 : size, turn = Math.PI * n / 5;
        g.lineTo(x + Math.sin(turn) * far, y - Math.cos(turn) * far);
    }
    g.fill();
}

function wall(look, logo) {
    const [wide, high] = SIZES.wall[0], c = canvas(wide, high), g = c.getContext('2d'), w = wide / 2, h = high / 2;
    g.fillStyle = look.colour; g.fillRect(0, 0, wide, high);
    for (const [column, row] of [[0, 0], [1, 1], [1, 0], [0, 1]]) {
        const x = column * w, y = row * h, even = column === row;
        if (logo && even) place(g, logo, x + w * 0.2, y + h * 0.12, w * 0.6, h * 0.76);
        else if (look.name && (even || logo)) write(g, look.name, x + w * 0.14, y + h * 0.2, w * 0.72, h * 0.6, look.letters);
        else if (!look.name && !logo) star(g, x + w / 2, y + h / 2, even ? 92 : 40, look.letters);
    }
    return c;
}

function lectern(look, logo) {
    const [wide, high] = SIZES.lectern[0], c = canvas(wide, high), g = c.getContext('2d');
    g.fillStyle = look.colour; g.fillRect(0, 0, wide, high);
    g.strokeStyle = look.letters; g.globalAlpha = 0.85; g.lineWidth = 5; g.strokeRect(20, 20, wide - 40, high - 40); g.globalAlpha = 1;
    if (logo && look.name) {
        place(g, logo, 96, 52, 320, 280);
        write(g, look.name, 48, 348, 416, 124, look.letters, 2);
    } else if (logo) place(g, logo, 66, 66, 380, 380);
    else if (look.name) write(g, look.name, 52, 60, 408, 392, look.letters);
    else star(g, wide / 2, high / 2, 130, look.letters);
    return c;
}

function flag(look, logo) {
    const [wide, high] = SIZES.flag[0], c = canvas(wide, high), g = c.getContext('2d');
    g.fillStyle = look.colour; g.fillRect(0, 0, wide, high);
    g.fillStyle = shade(look.colour, -0.28); g.fillRect(0, 0, wide, 64); g.fillRect(0, high - 64, wide, 64);
    if (logo) place(g, logo, 46, look.name ? 130 : 174, 420, 420);
    if (look.name) write(g, look.name, 52, logo ? 570 : 200, 408, logo ? 110 : 300, look.letters, logo ? 2 : 3);
    if (!logo && !look.name) star(g, wide / 2, high / 2, 130, look.letters);
    return c;
}

// The same picture smaller, step by step: so no point of it gets lost.
function smaller(from, wide, high) {
    let now = from;
    while (now.width / 2 >= wide) {
        const next = canvas(now.width / 2, now.height / 2), g = next.getContext('2d');
        g.imageSmoothingQuality = 'high';
        g.drawImage(now, 0, 0, next.width, next.height);
        now = next;
    }
    if (now.width === wide && now.height === high) return now;
    const last = canvas(wide, high);
    last.getContext('2d').drawImage(now, 0, 0, wide, high);
    return last;
}

const PAINT = { wall, lectern, flag };

// All sizes of one picture, the largest first. own = a finished picture of the owner that takes its place.
async function draw(what, look) {
    const [own, logo] = await Promise.all([load(look[what]), load(look.logo)]);
    await Promise.all([document.fonts.load(`700 40px "${FONT}"`, look.name || 'A')]).catch(() => {});
    const [wide, high] = SIZES[what][0];
    let first;
    if (own) {
        first = canvas(wide, high);
        const g = first.getContext('2d');
        g.fillStyle = look.colour; g.fillRect(0, 0, wide, high);
        g.imageSmoothingQuality = 'high';
        g.drawImage(own, 0, 0, wide, high);
    } else first = PAINT[what](look, logo);
    return SIZES[what].map(([w, h], n) => (n ? smaller(first, w, h) : first));
}
