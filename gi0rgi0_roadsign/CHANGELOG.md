# Changelog

## 1.0.2

- **Typing in the panel:** after a click on a ready message the keyboard did nothing, and on the next line the new text was added to the old one ("TO GOEXPRESS"). Now what stands there is marked, and what you type takes its place.
- **Forbidden words:** a sign in the place of a letter hides nothing any more (`F€CK`, `F↑CK`), and words of hate are on the list. SHIITAKE, YAMASHITA and MERDEKA are no longer refused. The list stands in `config.lua`: see "To update".
- **`Config.Jobs`:** a grade that was a word (`police = 'boss'`) gave the right to everybody with this job. Now nobody gets it until the line is right, and the server console says which one it is.
- **`Config.Command = 'roadsignstaff'`** made every player staff. This name is not taken any more.
- **`Config.BadWords`** as one text (`'fuck, shit'`) forbade nothing. Now it is read as a list.
- The console names every other setting that cannot be used, for example `'30 minutes'`, or `2,5` in the place of `2.5`, a ready message that is too long, and a percent sign that a translation program has broken in `texts.lua`.
- Qbox, QBCore or ESX started again while the server runs: the first use was refused. Now it works at once.
- If FiveM lost the first answer of the server while somebody joined, he saw no signs until he joined again. Now his game asks once more after ten seconds. Whoever walks up to a sign while the server is busy waits one second for his keys, and no longer ten.
- ox_target or qb-target started while somebody stands at a sign: the hint with the keys goes, both are in the list.

To update: replace the folder and put your own `config.lua` back, and `texts.lua` if you have changed it. Then copy the list `Config.BadWords` out of the new `config.lua` into yours, or the old one stays. The objects are the same, so your players download nothing again.

## 1.0.1

- A sign keeps its text. When the script had been started again and a player then went far away, it could be dark for him when he came back.
- A forbidden word is found, too, when the next word begins with the letter with which it ends.

To update: replace the folder and put your own `config.lua` back, and `texts.lua` if you have changed it. The objects are the same, so your players download nothing again.

## 1.0.0

First release: trailer and tripod, three lines, three pages, arrows, four colours, flashing, ready messages in nine languages, rights by job or permission, forbidden words, tampering as a setting, exports for other scripts.
