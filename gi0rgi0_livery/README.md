# gi0rgi0_livery — livery showcase

![Livery Showcase cycling a Sultan RS](../media/livery/livery-cycle.gif)

Cycles a vehicle's liveries on a timer so everyone nearby sees the same one. For showrooms, car meets and screenshots. Standalone: no framework needed.

See it: [31 seconds in the game](https://youtu.be/zctzj_L7br0).

Version 1.0.0. Tested in the game on 21 December 2026: FXServer build 38435, txAdmin 8.1.2, CFX Default recipe, GTA V Legacy. Works on ESX, QBCore, Qbox or no framework, because it uses none.

## Install
1. Download `gi0rgi0_livery-1.0.0.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page (or Code, then Download ZIP, and take the `gi0rgi0_livery` folder), and put the `gi0rgi0_livery` folder in your server's `resources` folder.
2. Add `ensure gi0rgi0_livery` to `server.cfg`.
3. Restart the server.

## Use
Sit in a vehicle that has more than one livery, then type in chat:

| Command | What it does |
|---|---|
| `/liverycycle` | Start with the default timing; type it again to stop |
| `/liverycycle 8` | Start, changing every 8 seconds |
| `/liverycycle stop` | Stop |

Not every vehicle has several liveries. Tested: `sultanrs` (8), `sanchez` (several), `rumpo` (2: Weazel News and plain). `mule` and `adder` have one, and the command says so.

You can get out; the vehicle keeps cycling. By default it stops when someone next takes the driver's seat, and the vehicle returns to the livery it had before.

## Who can use it
Staff only by default (FiveM's permission system). txAdmin admins normally already qualify. To allow a group:

    add_ace group.admin command.liverycycle allow

Set `Config.AllowEveryone = true` in `config.lua` to open it to all players.

## Permanent display vehicles
List them in `Config.DisplayVehicles` in `config.lua`. The script creates them when it starts, locks and holds them in place, cycles them, and removes them when it stops. Needs OneSync. The file has a tested outdoor example; spots inside interiors (such as the car dealership) only work if your server loads that interior.

## Settings
Everything is in `config.lua`, with a comment on each line: command name, timing, limits, messages. `Config.Debug = true` prints what the script does in the F8 console and the server console, for troubleshooting.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Livery]`, or email gi0rgi087gaming@gmail.com.

## Licence
MIT: see `LICENSE`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
