# Livery Showcase 1.0.1 (free)

**Fixed**
- `Config.AllowEveryone = 'false'`, with quotation marks, opened the command to every player. Now it is understood, and if the line says neither true nor false, the command stays closed.
- One vehicle could stop all others: a display vehicle with a mistake in its line, or a vehicle that was deleted at the wrong moment, ended the timer until you started the script again.
- `Config.Command = false` stopped the script with an error, so the display vehicles never came. Now it means: no command.
- When a player came while the vehicle was changing and then drove it away, it kept some livery from the middle. Now it gets back the one it had before.
- A display vehicle that was deleted and could not be made again at once was gone until the next start. Now the script tries again every minute.
- The server console names every line in `config.lua` that cannot be used, and says what counts until then.

**To update:** replace the folder, then put your own `config.lua` back, and restart the server or type `refresh` and `ensure gi0rgi0_livery` in the console.

![Livery Showcase cycling a Sultan RS](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/livery/livery-cycle.gif)

New here? One command, and the vehicle you sit in shows all its liveries, one after the other, and everybody near it sees the same one. Or let display vehicles stand there from the start of the server. No framework needed. Put the folder `gi0rgi0_livery` into `resources`, add `ensure gi0rgi0_livery` to `server.cfg` and restart the server. To try it, sit in a `sultanrs` and type `/liverycycle`. Everything else is in the README.

Tested in the game on Qbox with GTA V Legacy.

**[Film](https://youtu.be/zctzj_L7br0)** | **[Website](https://gi0rgi0gaming.com/gh/livery-showcase)** | **[All free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem)** | **[Store](https://gi0rgi0.tebex.store)** | **[Discord](https://discord.gg/ZjPdwwHEvv)**

Support: [Discord](https://discord.gg/ZjPdwwHEvv), an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) with `[Livery]` in its title, or gi0rgi087gaming@gmail.com
Licence: MIT

This product is not approved, sponsored, or endorsed by Rockstar Games.
