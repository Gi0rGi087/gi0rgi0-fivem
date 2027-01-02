// Plays our own sounds (html/sounds/*.ogg). sound.lua says which one, how loud (0 to 1), from which side (-1 to 1), and whether a wall is in between.
(() => {
    'use strict';
    const FOLDER = new URL('sounds/', document.currentScript.src).href, SLEEP = 5000;
    const files = {}, playing = new Map();
    let audio = null, idle = null;

    function awake() {
        audio = audio || new AudioContext();
        clearTimeout(idle);
        return audio.state === 'suspended' ? audio.resume() : null;
    }
    // Nothing to play: the sound part of the browser rests, so that it costs nothing.
    function rest() {
        clearTimeout(idle);
        idle = setTimeout(() => { if (!playing.size && audio) audio.suspend(); }, SLEEP);
    }

    function load(name) {
        if (!files[name]) {
            audio = audio || new AudioContext();
            files[name] = fetch(`${FOLDER}${name}.ogg`).then(r => r.ok ? r.arrayBuffer() : Promise.reject(r.status)).then(b => audio.decodeAudioData(b))
                .catch(why => { delete files[name]; console.log(`sound ${name}: ${why}`); return null; });
        }
        return files[name];
    }

    function set(one, data, at) {
        one.gain.gain.setTargetAtTime(Math.max(0, Math.min(1, +data.loud || 0)), at, .03);
        one.pan.pan.setTargetAtTime(Math.max(-1, Math.min(1, +data.side || 0)) * .8, at, .03);
        one.wall.frequency.setTargetAtTime(data.dull ? 900 : 20000, at, .03);
    }

    function over(number, how) {
        const one = playing.get(number);
        if (!one) return;
        playing.delete(number);
        if (one.source) { one.source.onended = null; try { one.source.stop(); } catch { /* it never began */ } one.pan.disconnect(); }
        rest();
        fetch(`https://${GetParentResourceName()}/sounded`, { method: 'POST', body: JSON.stringify({ number, name: one.name, how, state: audio.state,
            played: one.source ? Math.round((audio.currentTime - one.began) * 1000) : 0, long: one.long || 0, loud: one.loud }) }).catch(() => {});
    }

    async function play(data) {
        const one = { name: data.name, loud: data.loud }, number = data.number;
        playing.set(number, one);
        await awake();
        const wave = await load(data.name);
        if (!playing.has(number)) return;                       // stopped before it could begin
        if (!wave) return over(number, 'missing');
        const now = audio.currentTime;
        one.source = audio.createBufferSource(); one.gain = audio.createGain(); one.pan = audio.createStereoPanner(); one.wall = audio.createBiquadFilter();
        one.wall.type = 'lowpass'; one.wall.frequency.value = data.dull ? 900 : 20000; one.gain.gain.value = Math.max(0, Math.min(1, +data.loud || 0));
        one.pan.pan.value = Math.max(-1, Math.min(1, +data.side || 0)) * .8;
        one.source.buffer = wave; one.source.loop = !!data.endless;
        if (!data.endless && !data.exact) one.source.playbackRate.value = .97 + Math.random() * .06;      // no two strokes of a pen sound alike
        one.source.connect(one.wall).connect(one.gain).connect(one.pan).connect(audio.destination);
        one.source.onended = () => over(number, 'over');
        one.began = now; one.long = Math.round(wave.duration * 1000);
        one.source.start(now);
    }

    addEventListener('message', ({ data }) => {
        if (!data || !data.sound) return;
        if (data.sound === 'load') { for (const name of data.names || []) load(name); rest(); }
        else if (data.sound === 'play') play(data);
        else if (data.sound === 'move') { const one = playing.get(data.number); if (one && one.source) set(one, data, audio.currentTime); }
        else if (data.sound === 'stop') over(data.number, 'stopped');
    });
})();
