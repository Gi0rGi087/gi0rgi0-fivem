# Car Meet 1.0.3 (free)

**Fixed**
- Your own logo: a picture whose name was only nearly right (`gi0_flag.PNG`, `flag.png`, `gi0_flag.png.png`) was ignored without a word. Now the server console says how to call it (FXServer 12078 and newer).
- An object that another script has deleted comes back by itself.
- `Config.Place` may be written in any way: `vector3`, `{ x = ..., y = ..., z = ... }` or only the numbers. Before, no meet stood and nobody told you why.
- `Config.Command = '/carmeet'` works, and so does `Config.ScreenPage` without `https://`.
- The console names a command of two words, a distance that is no number, and a turn in `layout.lua` that is a word.
- `/carmeet` typed twice in a row could bring the game's own parked cars back into the meet.

**To update:** replace the folder, then put your own `config.lua`, `layout.lua` and the PNGs in `pictures` back, and restart the server. The objects have not changed, so your players download nothing again.

![Car Meet at night](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/carmeet/meet-night.jpg)

New here? Stand on a car park, type `/carmeet`, and a complete car meet is there. The same command takes it away. 34 own objects, 53 with all colours, no framework needed. Cars, people and music are not part of it. Put the folder `gi0rgi0_carmeet` into `resources`, add `ensure gi0rgi0_carmeet` to `server.cfg` and restart the server. It needs OneSync. Everything else is in the README.

Tested in the game on Qbox with GTA V Legacy, not on Enhanced. The versions before it were also tested on ESX.

**[Film](https://youtu.be/eKtbVgjPoV8)** | **[All free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem)** | **[Store](https://gi0rgi0.tebex.store)** | **[Discord](https://discord.gg/ZjPdwwHEvv)**

Support: [Discord](https://discord.gg/ZjPdwwHEvv), an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) with `[Car meet]` in its title, or gi0rgi087gaming@gmail.com
Licence: free on every server, also one with a store. The objects are not for resale. The Lua files are MIT.

This product is not approved, sponsored, or endorsed by Rockstar Games.
