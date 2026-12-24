// What stands on a shutter: a coat of colour, a picture, the name of the shop, and on all of that the wear of some years. The game asks for it when
// a player comes near (paint.lua). The tiles of the panel show the same drawing.
// Everything is counted in metres, from the upper edge of the layer of paint: that one is `cover` metres high, and only the lowest `high` of them hang in the opening.

const Paint = (() => {
    const SLAT = 0.10;                                      // metres: the paint wears off where a slat stands out
    const images = {};                                      // files of the folder "pictures" that have been asked for

    // Always the same drops and scratches for the same shutter.
    function dice(seed) {
        let s = (seed * 2654435761) >>> 0 || 1;
        return (low = 0, high = 1) => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return low + (high - low) * s / 4294967296; };
    }

    function light(colour) {
        const n = parseInt(colour.slice(1), 16);
        return (0.299 * (n >> 16) + 0.587 * (n >> 8 & 255) + 0.114 * (n & 255)) / 255;
    }

    // Resolves to the image, or to null when the browser does not get it.
    function load(name) {
        images[name] ||= new Promise((done) => {
            const image = new Image();
            image.onload = () => done(image.naturalWidth ? image : null);
            image.onerror = () => { delete images[name]; done(null); };
            image.src = '../pictures/' + name;              // as it is: the server lets only names pass that mean the same in an address (server.lua)
        });
        return images[name];
    }

    // Can one see through its edge? Then it is a drawing of its own and stands in the middle. Otherwise it fills the whole shutter.
    function open(image) {
        const c = document.createElement('canvas'), g = c.getContext('2d', { willReadFrequently: true });
        c.width = c.height = 32;
        g.drawImage(image, 0, 0, 32, 32);
        const { data } = g.getImageData(0, 0, 32, 32);
        let seen = 0;
        for (let i = 0; i < 32; i++) for (const p of [i, 31 * 32 + i, i * 32, i * 32 + 31]) if (data[p * 4 + 3] < 200) seen++;
        return seen > 12;
    }

    // One line or several: whatever makes the letters largest in this room.
    function setting(g, text, wide, high) {
        const words = text.toLocaleUpperCase(document.documentElement.lang || 'en').split(' ');
        let best = null;
        for (let cuts = 0; cuts < 1 << Math.min(words.length - 1, 5); cuts++) {
            const lines = [words[0]];
            words.slice(1).forEach((word, i) => { if (cuts >> i & 1) lines.push(word); else lines[lines.length - 1] += ' ' + word; });
            g.font = '100px Bungee, "Arial Black", sans-serif';
            const longest = Math.max(...lines.map((line) => g.measureText(line).width));
            const size = Math.min(wide / longest * 100, high / (lines.length * 0.98 - 0.2));
            if (!best || size > best.size * 1.12) best = { lines, size };
        }
        return best;
    }

    function letter(g, m, text, colour, box) {
        const ink = !colour ? '#16294f' : light(colour) > 0.55 ? '#1c222b' : '#f6f1e4';
        const shade = !colour ? 'rgba(236, 240, 244, 0.85)' : light(colour) > 0.55 ? 'rgba(255, 255, 255, 0.55)' : 'rgba(0, 0, 0, 0.42)';
        const { lines, size } = setting(g, text, box.wide * m, box.high * m);
        g.font = `${size}px Bungee, "Arial Black", sans-serif`;
        g.textAlign = 'center'; g.textBaseline = 'alphabetic';
        const step = size * 0.98, all = step * lines.length - size * 0.26, x = box.x * m;
        const top = box.y * m - all / 2;
        lines.forEach((line, i) => {
            const y = top + size * 0.72 + step * i;
            g.fillStyle = shade; g.fillText(line, x + size * 0.045, y + size * 0.05);
            g.fillStyle = ink; g.fillText(line, x, y);
        });
        return { ink, top, bottom: top + all, wide: Math.max(...lines.map((line) => g.measureText(line).width)), size };
    }

    // size: pixels of the drawing. They need not be square, the game stretches the drawing over the shutter: a wide shutter has fewer of them for a metre across.
    // Resolves to whether the picture is there.
    async function draw(canvas, { wide, high, cover, colour, picture, text, id = 1 }, size) {
        const m = Math.sqrt(size.wide * size.high / (wide * cover)), W = wide * m, H = cover * m, first = H - high * m;       // m: points for a metre while it is drawn
        const any = dice(id), image = picture ? await load(picture) : null;
        if (text) await document.fonts.load('100px Bungee', text.toUpperCase()).catch(() => {});
        canvas.width = size.wide; canvas.height = size.high;
        const g = canvas.getContext('2d');
        g.setTransform(size.wide / W, 0, 0, size.high / H, 0, 0);

        if (colour) {
            g.fillStyle = colour; g.fillRect(0, 0, W, H);
            for (let n = 0; n < wide * 5; n++) {            // a roller leaves lanes
                g.fillStyle = any() < 0.5 ? 'rgba(255, 255, 255, 0.035)' : 'rgba(0, 0, 0, 0.045)';
                g.fillRect(any(0, W), 0, any(0.05, 0.3) * m, H);
            }
        }
        const words = text && text.trim(), alone = !image;
        if (image) {
            const ratio = image.naturalWidth / image.naturalHeight;
            if (open(image)) {
                const room = { wide: wide * 0.94, high: high * (words ? 0.64 : 0.86) }, w = Math.min(room.wide, room.high * ratio), h = w / ratio;
                const middle = words ? cover - high * 0.35 : cover - high * 0.48;
                g.drawImage(image, (wide - w) / 2 * m, (middle - h / 2) * m, w * m, h * m);
            } else {
                const w = Math.max(wide, high * ratio), h = w / ratio;
                g.drawImage(image, (wide - w) / 2 * m, (cover - high / 2 - h / 2) * m, w * m, h * m);
            }
        }
        if (words) {
            const box = alone ? { x: wide / 2, y: cover - high * 0.54, wide: wide * 0.84, high: high * 0.44 } : { x: wide / 2, y: cover - high * 0.84, wide: wide * 0.88, high: high * 0.2 };
            const done = letter(g, m, words, colour, box);
            if (alone) {                                    // two lines, as a sign painter draws them
                const far = done.size * 0.34, thick = Math.max(2, done.size * 0.055), long = Math.min(W * 0.9, done.wide * 1.04);
                g.fillStyle = done.ink;
                for (const y of [done.top - far, done.bottom + far - thick]) { g.fillRect((W - long) / 2, y, long, thick); g.fillRect((W - long) / 2, y + (y < done.top ? -1 : 1) * thick * 1.9, long, thick * 0.4); }
            }
        }

        // Wear: scratches where the slats rub against each other, chips at the bottom, streaks from the rain, dirt over the ground.
        g.globalCompositeOperation = 'destination-out';
        g.lineCap = 'round';
        for (let y = H - SLAT * m / 2; y > first - SLAT * m; y -= SLAT * m) {
            const low = 1 - (H - y) / (high * m);           // 1 at the ground, 0 above
            for (let n = 0; n < wide * (1.6 + 2.6 * low * low); n++) {
                const x = any(0, W), long = any(0.02, 0.32) ** 1.3 * m, at = y + any(-0.02, 0.02) * m, thick = any(0.4, 0.0045 * m), bow = any(-1.5, 1.5);
                g.fillStyle = `rgba(0, 0, 0, ${any(0.12, 0.6).toFixed(2)})`;
                g.beginPath(); g.moveTo(x, at); g.quadraticCurveTo(x + long * any(0.2, 0.8), at - thick + bow, x + long, at + bow); g.quadraticCurveTo(x + long * any(0.2, 0.8), at + thick + bow, x, at); g.fill();
            }
        }
        for (let n = 0; n < wide * 34; n++) {               // a chip has corners: the paint breaks off
            const x = any(0, W), y = H - any() ** 2.4 * high * 0.55 * m, r = any(0.0015, 0.0095) * m, flat = any(1, 2.2), corners = 5 + Math.floor(any(0, 4));
            g.fillStyle = `rgba(0, 0, 0, ${any(0.4, 1).toFixed(2)})`;
            g.beginPath();
            for (let i = 0; i < corners; i++) { const a = (i + any(-0.3, 0.3)) / corners * 6.283, far = r * any(0.45, 1.25); g.lineTo(x + Math.cos(a) * far * flat, y + Math.sin(a) * far); }
            g.closePath(); g.fill();
        }
        g.globalCompositeOperation = 'source-atop';
        for (let n = 0; n < wide * 7; n++) {
            const x = any(0, W), y = first + any(0, 0.7) * high * m, long = any(0.2, 0.9) * m, streak = g.createLinearGradient(0, y, 0, y + long);
            streak.addColorStop(0, 'rgba(28, 24, 20, 0)'); streak.addColorStop(0.25, `rgba(28, 24, 20, ${any(0.03, 0.13).toFixed(2)})`); streak.addColorStop(1, 'rgba(28, 24, 20, 0)');
            g.fillStyle = streak; g.fillRect(x, y, any(0.006, 0.03) * m, long);
        }
        const dirt = g.createLinearGradient(0, H - 0.75 * m, 0, H);
        dirt.addColorStop(0, 'rgba(52, 42, 32, 0)'); dirt.addColorStop(0.6, 'rgba(52, 42, 32, 0.14)'); dirt.addColorStop(1, 'rgba(46, 37, 28, 0.46)');
        g.fillStyle = dirt; g.fillRect(0, H - 0.75 * m, W, 0.75 * m);
        g.globalCompositeOperation = 'source-over';
        return !picture || !!image;
    }

    return { draw };
})();
