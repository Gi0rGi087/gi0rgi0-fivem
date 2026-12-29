# Restart Clock 1.0.2 (free)

**Fixed**
- The server console now names every line in `config.lua` that cannot be used, and says what counts until then. `Config.Volume = 25` was as loud as it can be, `0,5` with a comma was silent, and a card at 60 or 20 minutes never came.
- `Config.Clock = false`, `Config.Volume = false` and `Config.Fade = 'false'` did nothing. Now they switch the clock, the tones and the black screen off.
- `Config.Command = '/restartclock'` works. `restart` and `stop` are names that FiveM uses itself: the console says so.
- `Config.Language = 'pt-BR'` gave English. Now it is Portuguese.
- If FiveM lost the question of a player's game while he joined, he saw no clock until the next warning of txAdmin, and after `/restartclock` none at all.
- Long texts of your own go on in a second line, before they ran out of the screen.

**To update:** replace the folder, then put your own `config.lua` and `texts.lua` back, and restart the server or type `ensure gi0rgi0_restart` in the console.

![The clock in the last minute](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/restart/last-minute.jpg)

New here? txAdmin tells your players about a restart in a box that is gone after a few seconds. This is the clock that stays, and when an admin cancels the restart, it says so. No framework needed. Put the folder `gi0rgi0_restart` into `resources`, add `ensure gi0rgi0_restart` to `server.cfg` and restart the server. To try it, type `restartclock 2` in the server console: nothing restarts. Everything else is in the README.

Tested in the game on Qbox with GTA V Legacy. The real restart by txAdmin 8.1.2 was tested with version 1.0.0.

**[Film](https://youtu.be/WKN-jyePv4k)** | **[Website](https://gi0rgi0gaming.com/gh/restart-clock)** | **[All free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem)** | **[Store](https://gi0rgi0.tebex.store)** | **[Discord](https://discord.gg/ZjPdwwHEvv)**

Support: [Discord](https://discord.gg/ZjPdwwHEvv), an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) with `[Restart]` in its title, or gi0rgi087gaming@gmail.com
Licence: MIT. The typeface Overpass is under the SIL Open Font License.

This product is not approved, sponsored, or endorsed by Rockstar Games.
