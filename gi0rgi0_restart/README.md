# gi0rgi0_restart — Restart Clock: players see the restart coming, second by second

![The clock in the last minute](../media/restart/last-minute.jpg)

txAdmin tells your players about a restart in a box that is gone after a few seconds. This is the clock that stays: small and quiet from five minutes on, large in the last minute. And when an admin cancels the restart, it says so.

See and hear it: [37 seconds in the game](https://www.youtube.com/watch?v=WKN-jyePv4k).

| | |
|---|---|
| ![15 minutes before: a sign](../media/restart/fifteen-minutes.jpg) | ![From five minutes on: a small clock](../media/restart/five-minutes.jpg) |
| ![The last ten seconds in red](../media/restart/last-seconds.jpg) | ![Cancelled: a green sign](../media/restart/cancelled.jpg) |

| When | What players see |
|---|---|
| 30 and 15 minutes before | a sign for 8 seconds: "Restart in 30 min" |
| from 5 minutes on | a small clock at the top of the screen |
| the last minute | a large sign with the seconds: "Go somewhere safe and log out" |
| the last 3 seconds | the screen goes black, instead of a scene that is cut in the middle |
| cancelled | a green sign for 6 seconds: "Restart cancelled" |
| moved | "Restart moved" and the new time, with txAdmin's next warning |

- **It does not count on when nothing comes.** When a restart is moved further away, txAdmin stays silent until its next warning is due. The clock notices the missing one and is gone 75 seconds later at the latest.
- **Whoever joins late sees it too,** at the right second.
- **No framework, no database, nothing to set up.** It speaks the language of your txAdmin: English, French, German, Spanish, Portuguese, Italian, Dutch, Polish and Turkish. In all others the sign at 30 and 15 minutes shows txAdmin's own sentence, and the few words after that are English until you translate them.

  ![The sign in nine languages](../media/restart/languages.jpg)
- **Nothing runs** while no restart is near (with times of your own in `Config.Times` the server looks at its clock once a minute). The clock itself costs nothing that we could measure: 119 FPS with it and without it.
- It changes no weather, kicks nobody and restarts nothing.

Version 1.0.2. Tested in the game on 23 December 2026, with version 1.0.0 and a real restart in txAdmin that was planned, moved, cancelled and at last carried out: Qbox server, txAdmin 8.1.2, FXServer build 38435, GTA V Legacy, game build 3258. Version 1.0.2 was tested on the same server on 24 December 2026, without a real restart. We also ran it against the scheduler of txAdmin 8.1.3, 7.3.2 and 6.0.2 for 180 simulated days of six hours each. Made for GTA V Legacy. If you find an issue with loads of players at the same time, tell us and we'll adjust it. It uses nothing of ESX, QBCore or Qbox.

## Install
1. Download `gi0rgi0_restart-1.0.2.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page and put the `gi0rgi0_restart` folder in your server's `resources` folder.
2. Add `ensure gi0rgi0_restart` to `server.cfg`.
3. Restart the server, or type `refresh` and `ensure gi0rgi0_restart` in the console.

To try it, type `restartclock 2` in the server console. Nothing restarts, but every player sees the whole countdown, with the black screen at the end. `restartclock stop` takes it back.

**txAdmin's own box:** it still appears, [above the clock](../media/restart/with-txadmin.jpg). To switch it off: txAdmin, Settings, Game, Notifications, "Hide Scheduled Restart Warnings". Restart the server after that. The clock then moves up to the edge of the screen.

**Restart by hand:** in txAdmin use "Schedule Restart" and "+5", not "Restart Server". With "Restart Server" txAdmin removes all players in the same moment, so there is nothing left to show. After "+5" the clock can jump once by up to a minute: txAdmin counts in whole minutes. From its next warning on the clock is right to the second.

**Another time in the last minute:** press Cancel first, then plan the new one. txAdmin does not say that a restart has been moved, and in the last minute no other warning is due that the clock could miss.

## Settings
All in `config.lua`: at which minutes the sign comes, from when the clock stays, language, loudness of the tones, black screen on or off, position. If a line cannot be used, the server console says which one.

**Other words or another language:** `texts.lua`. Copy a block, change the two letters to those of txAdmin and translate ten short lines. You are welcome to send them to us.

**Something other than txAdmin restarts your server?** Write the times into `config.lua`: `Config.Times = { '06:00', '18:00' }`, in the server's own time. On many rented servers that is UTC; the console says what time it is there. Or say it by hand: `/restartclock 10`. Only admins can use the command. If your admins do not have every command already, add `add_ace group.admin command.restartclock allow` to `server.cfg`. On QBCore the rank "admin" needs a line of its own: `add_ace qbcore.admin command.restartclock allow`.

## For your other scripts
On the server and on the client:

```lua
exports.gi0rgi0_restart:IsSoon(15)        -- true when the server restarts within 15 minutes
exports.gi0rgi0_restart:SecondsLeft()     -- nil when no restart is known
```

For example, no bank robbery shortly before a restart:

```lua
if GetResourceState('gi0rgi0_restart') == 'started' and exports.gi0rgi0_restart:IsSoon(15) then return end
```

It knows what txAdmin says, and txAdmin speaks up 30, 15, 10, 5, 4, 3, 2 and 1 minutes before. So ask for 30 minutes at most. A restart that an admin plans for in 12 minutes is known 10 minutes before.

## Good to know
- **ox_inventory and a restart that is cancelled in the last minute:** ox_inventory locks all inventories at txAdmin's last warning, and does not hear of the cancellation. The console command `saveinv` opens them again. This is so with and without this script.
- ox_lib can show txAdmin's warnings in a box of its own. If you have switched that on, you see both.
- The black screen covers the game. Windows of other scripts that were opened later can still stand on it.
- Made with txAdmin 8. The warnings of txAdmin 6 and 7 are the same.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Restart]`, or email gi0rgi087gaming@gmail.com. All about it on our website, with questions and answers: [gi0rgi0gaming.com](https://gi0rgi0gaming.com/gh/restart-clock).

## More from Gi0rGi0
| Pro edition | What it does | Store, tax included |
|---|---|---|
| [Car Meet Pro](https://gi0rgi0gaming.com/gh/car-meet-pro) | A car show that runs by itself: players sign up with one key, everybody votes, and the winner drives onto the stage. | [USD 9.99](https://gi0rgi0.tebex.store/package/7919182) |
| [Flash Mob Pro](https://gi0rgi0gaming.com/gh/flash-mob-pro) | Two crews dance against each other, and the crowd walks over to the better one. With crowds in costume and your own songs. | [USD 9.99](https://gi0rgi0.tebex.store/package/7912597) |
| [Press Conference Pro](https://gi0rgi0gaming.com/gh/press-conference-pro) | One command puts up a stage with your logo, and it is live on every television of the city. Nine stages, and your own. | [USD 9.99](https://gi0rgi0.tebex.store/package/7912294) |
| [Street Banners Pro](https://gi0rgi0gaming.com/gh/street-banners-pro) | Up to 200 streets, banners across the road, a timetable for days and hours, and a panel in the game. | [USD 9.99](https://gi0rgi0.tebex.store/package/7906830) |
| [Item Kits Pro](https://gi0rgi0gaming.com/gh/item-kits-pro) | A claim menu with pictures: daily and weekly kits, for jobs and VIPs, with items and money. | [USD 7.99](https://gi0rgi0.tebex.store/package/7898993) |
| [Pro Bundle](https://gi0rgi0gaming.com/gh/pro-bundle) | All five Pro editions in one purchase. | [USD 29.99](https://gi0rgi0.tebex.store/package/7926811) |

[All 13 free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem), each with its source code.

## Licence
MIT, see `LICENSE`. The typeface Overpass is under the SIL Open Font License, see `html/Overpass-LICENSE.txt`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
