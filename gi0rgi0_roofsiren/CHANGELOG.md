# Changelog

## 1.0.1

- **`Config.Jobs`:** a grade that was a word (`grade = 'boss'`) gave the siren to everybody with this job, and a colour with a name in front (`colour = 'red'`) turned into blue. Now such a job gets no siren until the line is right, and the server console says which one it is.
- The console also names a command of two words, a key that is none, a language that there is not, and a percent sign that a translation program has broken in `texts.lua`. A broken one in the English texts could keep the siren off the roof.
- `Config.Sound = 'false'` and `Config.Arm = 'false'`, in quotation marks, switched them on. Now that is off as well.
- Qbox, QBCore or ESX started again while the server runs: the first press of the key was refused. Now it works at once.
- If FiveM lost the first answer of the server while somebody joined, he had no keys and saw no sirens until he joined again. Now his game asks once more after ten seconds.
- A car that was taken away at the wrong moment could end the server's look for burnt-out cars until the next restart.

To update: replace the folder and put your own `config.lua` back, and `texts.lua` if you have changed it. The objects are the same, so your players download nothing again.

## 1.0.0

First release: the arm out of the window, a place on every roof, five colours, the sound of a siren on a key of its own, rights by job or permission, four kinds of flashing, nine languages, exports for other scripts.
