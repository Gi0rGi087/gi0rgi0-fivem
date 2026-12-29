# LED Road Sign 1.0.2 (free)

**Fixed**
- Typing in the panel: after a click on a ready message the keyboard did nothing, and on the next line the new text was added to the old one. Now what stands there is marked, and what you type takes its place.
- Forbidden words: a sign in the place of a letter hides nothing any more (`F€CK`), and words of hate are on the list. SHIITAKE, YAMASHITA and MERDEKA are no longer refused.
- `Config.Jobs`: a grade that was a word (`police = 'boss'`) gave the right to everybody with this job. Now nobody gets it until the line is right, and the server console says which one it is.
- `Config.Command = 'roadsignstaff'` made every player staff. This name is not taken any more.
- `Config.BadWords` as one text (`'fuck, shit'`) forbade nothing. Now it is read as a list.
- The console names every other setting that cannot be used, for example `'30 minutes'`, or `2,5` in the place of `2.5`, a ready message that is too long, and a percent sign that a translation program has broken in `texts.lua`.
- After Qbox, QBCore or ESX had been started again, the first use was refused.
- If FiveM lost the first answer of the server while somebody joined, he saw no signs until he joined again. Whoever walked up to a sign while the server was busy could wait ten seconds for his keys.

**To update:** replace the folder, then put your own `config.lua` back, and `texts.lua` if you have changed it. Copy the list `Config.BadWords` out of the new `config.lua` into yours, or the old one stays. Then restart the server. The objects have not changed, so your players download nothing again.

![The sign at night](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/roadsign/night.jpg)

New here? Put an LED sign on the road, type your own text, and every player reads it. For police, ambulance and road workers. Works with Qbox, QBCore, ESX or no framework. Put the folder `gi0rgi0_roadsign` into `resources`, add `ensure gi0rgi0_roadsign` to `server.cfg` and restart the server. It needs OneSync. Then type `/roadsign` as an admin or with one of the jobs. Everything else is in the README. The cars and people in the pictures are from the game.

Tested in the game on Qbox, QBCore and ESX with GTA V Legacy.

**[Film](https://youtu.be/dTyVPz8qn2I)** | **[Website](https://gi0rgi0gaming.com/gh/led-road-sign)** | **[All free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem)** | **[Store](https://gi0rgi0.tebex.store)** | **[Discord](https://discord.gg/ZjPdwwHEvv)**

Support: [Discord](https://discord.gg/ZjPdwwHEvv), an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) with `[Road sign]` in its title, or gi0rgi087gaming@gmail.com
Licence: MIT for the code. The 3D objects are free on every server, but not for resale. The letters on the signs come from Terminus Font (SIL Open Font License).

This product is not approved, sponsored, or endorsed by Rockstar Games.
