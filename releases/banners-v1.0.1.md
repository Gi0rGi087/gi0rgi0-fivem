# Street Banners 1.0.1 (free)

**Fixed**
- A player could see no banners until he joined again. While he joins a server with many scripts, FiveM throws away what his game says when it is very much at once, and our script asked for the banners only once. Now it asks every ten seconds until it has them.
- `Config.Command = 'bannersstaff'` made every player staff. This name is not taken any more.
- The server console names what it had swallowed: a command of two words, jobs in one text (`'police, mayor'`), a number with a comma (`5,5` counted as 5), and whatever is no name of a file in `Config.Pictures`.
- `Config.BadWords` as one text (`'fuck, shit'`) or as names forbade nothing. Now it is read as a list.
- After QBCore or ESX had been started again, the first `/banners` of somebody with one of your jobs was refused.
- If the server hung for more than five seconds when you pressed Enter, the list said "That did not work" and stayed, although the banners hung.
- `texts.lua` with the English block turned into another language stopped the script with an error.

**To update:** replace the folder, then put your own `config.lua` and your pictures back (and `texts.lua`, if you have changed it), and restart the server. If you have written something of your own into `bridge.lua`, copy it into the new one. Your street stays. The objects have not changed, so your players download nothing again.

![A lamp in Vinewood Boulevard with two banners](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/banners/own.jpg)

New here? Stand in a street as an admin and type `/banners`: the script finds the lamp posts by itself and hangs your own pictures on them, up to eight that take turns. You see them while you choose, and Enter hangs them for everybody. Five seasons come and go by themselves, with pictures. Put the folder `gi0rgi0_banners` into `resources`, add `ensure gi0rgi0_banners` to `server.cfg` and restart the server. It needs OneSync. Qbox, QBCore, ESX or no framework. Everything else is in the README.

Tested in the game on Qbox, QBCore and ESX with version 1.0.0 and GTA V Legacy.

More in **[Street Banners Pro](https://gi0rgi0.tebex.store/package/7906830)** (USD 9.99): up to 200 streets, banners across the road, a timetable for days and hours, and a panel in the game.

**[Film](https://youtu.be/GOpoF6AF8q8)** | **[Website](https://gi0rgi0gaming.com/gh/street-banners)** | **[All free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem)** | **[Store](https://gi0rgi0.tebex.store)** | **[Discord](https://discord.gg/ZjPdwwHEvv)**

Licence: MIT for the code. The 3D objects and pictures are free to use on every server, but not for resale.
Questions: [Discord](https://discord.gg/ZjPdwwHEvv) or gi0rgi087gaming@gmail.com

This product is not approved, sponsored, or endorsed by Rockstar Games.
