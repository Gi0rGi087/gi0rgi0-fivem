# gi0rgi0_livery — livery showcase

**Works on every server, with Qbox, QBCore or ESX and without them.** It needs no framework.

![Livery Showcase cycling a Sultan RS](../media/livery/livery-cycle.gif)

Cycles a vehicle's liveries on a timer so everyone nearby sees the same one. For showrooms, car meets and screenshots. Standalone: no framework needed.

See it: [31 seconds in the game](https://youtu.be/zctzj_L7br0).

Version 1.0.1. Tested in the game on 24 December 2026 on Qbox: FXServer build 38435, GTA V Legacy. Used by hand on Qbox on 24 December 2026, with version 1.0.0. Works on ESX, QBCore, Qbox or no framework, because it uses none.

## Install
1. Download `gi0rgi0_livery-1.0.1.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page (or Code, then Download ZIP, and take the `gi0rgi0_livery` folder), and put the `gi0rgi0_livery` folder in your server's `resources` folder.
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

Set `Config.AllowEveryone = true` in `config.lua` to open it to all players. At most 20 vehicles change at the same time, for all players together (`Config.MaxCommandVehicles`).

## Permanent display vehicles
List them in `Config.DisplayVehicles` in `config.lua`. The script creates them when it starts, locks and holds them in place, cycles them, and removes them when it stops. If another script deletes one, it comes back. Needs OneSync. The file has a tested outdoor example; spots inside interiors (such as the car dealership) only work if your server loads that interior.

## Settings
Everything is in `config.lua`, with a comment on each line: command name, timing, limits, messages. If a line cannot be used, the server console says which one and what counts until then. `Config.Debug = true` prints what the script does in the F8 console and the server console, for troubleshooting.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Livery]`, or email gi0rgi087gaming@gmail.com. All about it on our website, with questions and answers: [gi0rgi0gaming.com](https://gi0rgi0gaming.com/gh/livery-showcase).

## More from Gi0rGi0
| Pro edition | What it does | Store, tax included |
|---|---|---|
| [Car Meet Pro](https://gi0rgi0gaming.com/gh/car-meet-pro) | A car show that runs by itself: players sign up with one key, everybody votes, and the winner drives onto the stage. | [USD 9.99](https://gi0rgi0.tebex.store/package/7919182) |
| [Flash Mob Pro](https://gi0rgi0gaming.com/gh/flash-mob-pro) | Two crews dance against each other, and the crowd walks over to the better one. With crowds in costume and your own songs. | [USD 9.99](https://gi0rgi0.tebex.store/package/7912597) |
| [Press Conference Pro](https://gi0rgi0gaming.com/gh/press-conference-pro) | One command puts up a stage with your logo, and it is live on every television of the city. Nine stages, and your own. | [USD 9.99](https://gi0rgi0.tebex.store/package/7912294) |
| [Street Banners Pro](https://gi0rgi0gaming.com/gh/street-banners-pro) | Up to 200 streets, banners across the road, a timetable for days and hours, and a panel in the game. | [USD 9.99](https://gi0rgi0.tebex.store/package/7906830) |
| [Item Kits Pro](https://gi0rgi0gaming.com/gh/item-kits-pro) | A claim menu with pictures: daily and weekly kits, for jobs and VIPs, with items and money. | [USD 7.99](https://gi0rgi0.tebex.store/package/7898993) |
| [Pro Bundle](https://gi0rgi0gaming.com/gh/pro-bundle) | All five Pro editions in one purchase. | [USD 29.99](https://gi0rgi0.tebex.store/package/7926811) |

[All 14 free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem), each with its source code.

## Licence
MIT: see `LICENSE`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
