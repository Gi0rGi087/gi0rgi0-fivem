# Roller Shutter 1.0.2 (free)

**Fixed**
- While somebody joins a server with many scripts, FiveM can lose the question with which his game asks for the shutters. Then he saw none until he joined again, and walked through those that were shut. Now his game asks again until the server has answered.
- Two of your staff at the same shutter: when one of them changed it while the other had its panel open, that panel closed and said "This shutter is gone." Now it stays open, shows what is chosen now, and says why.
- A command of two words in `config.lua`, for example `'roller shutter'`, became `/rollershutter`, and nobody told you. Now the server console says so.

**To update:** replace the folder, then put your own `config.lua` and your files in `pictures` back (and `texts.lua`, if you have changed it), and restart the server. The list of your shutters lies in the folder `db` of your server, nothing happens to it. The objects have not changed, so your players download nothing again.

![He pulls the shutter down](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/shutter/pull.jpg)

New here? Stand in front of an opening as an admin and type `/shutter`: a see-through shutter fits itself into it, then you choose colour, picture and name, who may use it, and opening hours. Players press E, reach up and pull the steel shutter down by hand. Put the folder `gi0rgi0_shutter` into `resources`, add `ensure gi0rgi0_shutter` to `server.cfg` and restart the server. It needs OneSync. Qbox, QBCore, ESX or no framework. Everything else is in the README.

Tested in the game on Qbox, QBCore and ESX with GTA V Legacy, most of it with version 1.0.0. What 1.0.2 repairs is played in our automatic tests. If you find an issue with loads of players at the same time, tell us and we'll adjust it.

**[Film](https://youtu.be/l0YpojBKHgQ)** | **[All free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem)** | **[Store](https://gi0rgi0.tebex.store)** | **[Discord](https://discord.gg/ZjPdwwHEvv)**

Licence: MIT for the code. The 3D objects, sounds and graffiti are free to use on every server, but not for resale.
Questions: [Discord](https://discord.gg/ZjPdwwHEvv) or gi0rgi087gaming@gmail.com

This product is not approved, sponsored, or endorsed by Rockstar Games.
