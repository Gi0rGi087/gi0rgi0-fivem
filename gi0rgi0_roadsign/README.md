# gi0rgi0_roadsign — LED road sign: type your own text, and every player reads it

**Works on Qbox, QBCore and ESX, and without a framework.** The script finds out by itself which one your server runs.

![The sign at night, with a text that somebody has typed](../media/roadsign/night.jpg)

A police officer, a medic or a road worker puts an LED sign on the street and writes on it what he likes: ACCIDENT AHEAD, KEEP LEFT, FREE DONUTS. Everybody who drives by reads it.

- **You see what you write.** A see-through sign stands in front of you and shows every letter while you type. If a line is too long, that line says so at once.
- **Two signs:** a trailer with a panel of 2.4 x 1.2 metres, and a tripod with half of that.
- **Three lines, and up to three pages that take turns.** Arrows to the left, right, both ways and straight on, also running ones. Four colours, and flashing if you like. The letters get as large as the text allows.
- **Twelve ready messages** in the language of your server, and your own.
- **All players see the same page at the same moment,** also those who join later.
- **The game's own cars slow down** near a sign.
- **No framework needed, no database.** On Qbox, QBCore and ESX the job decides who may use it. ox_target and qb-target are used if they are there.
- **Easy on your server.** While no sign stands, nothing runs. With eight signs and running arrows in sight, our test PC ran at 125 FPS, and at 123 without them, so there was no difference that we could measure.

| | |
|---|---|
| ![Typing: the panel, and the sign that shows every letter](../media/roadsign/panel.jpg) | ![The officer carries the sign to its place](../media/roadsign/carry.jpg) |
| ![An accident in the evening, and the traffic slows down](../media/roadsign/accident.jpg) | ![Road works with both signs](../media/roadsign/tripod.jpg) |

See it move: [54 seconds in the game](https://www.youtube.com/watch?v=dTyVPz8qn2I). The cars, people and cones in the pictures are from the game.

It speaks the language of your txAdmin: English, French, German, Spanish, Portuguese, Italian, Dutch, Polish and Turkish.

Version 1.0.2. Used by hand on Qbox on 24 December 2026, with a real keyboard and mouse. Tested in the game on Qbox, QBCore and ESX, most of it with the versions before this one, with ox_target, with qb-target and without either (GTA V Legacy, FXServer 38435): day and night, all letters, putting up, changing and packing up, twelve signs at once, the traffic (on a motorway 27 km/h near the sign, 85 farther away), handcuffed and in last stand, a restart of the script and of the whole server. More than 800 automatic tests check the rest: the rules of the server on Qbox, QBCore and ESX, several players at once, and the panel in a browser at six screen sizes. Made for GTA V Legacy. If you find an issue with loads of players at the same time, tell us and we'll adjust it.

## Install
1. Download `gi0rgi0_roadsign-1.0.2.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page and put the `gi0rgi0_roadsign` folder in your server's `resources` folder. Keep the name of the folder.
2. Add `ensure gi0rgi0_roadsign` to `server.cfg`.
3. Restart the server. It needs OneSync. With txAdmin that is on, unless you have switched it off.

Then type `/roadsign` in the game, as an admin or with one of the jobs below.

## Who may use it
Without a change: players with the job police, sheriff, bcso, sasp, ambulance, mechanic or tow, and your admins.

| You want | Do this |
|---|---|
| other jobs, or a job only from a certain grade on | `Config.Jobs` in `config.lua` |
| people without such a job, or you have no framework | `add_ace group.roadworks roadsign.use allow` in `server.cfg` |
| everybody | `Config.Everyone = true` |
| staff who are not admins with all commands | `add_ace group.mod roadsign.staff allow` in `server.cfg`. On QBCore the rank "admin" needs a line of its own: `add_ace qbcore.admin roadsign.staff allow` |

If the group is new, it needs its people too, one line for each in `server.cfg`: `add_principal identifier.fivem:1234567 group.roadworks`.

Only the job counts, not whether he is on duty. Whoever has one of the jobs, or the permission, can also change and pack up the signs of the others. With `Config.Everyone` all other players can do that only with their own. Nobody can use it while he is dead, in last stand, handcuffed or in a vehicle.

## What to press

| Where | Keys |
|---|---|
| anywhere | `/roadsign` opens the panel. You can also give it a key: `Config.Key` |
| in the panel | the mouse, or only the keyboard: Enter goes to the next line and then to the button, Tab and the arrow keys reach everything else, Page up and Page down change the page, Esc closes. What stands in a line is marked when you come to it, so what you type takes its place |
| while you carry the sign | look where it should stand, turn it with the mouse wheel or the left and right arrow keys, Enter puts it up, Backspace goes back to the text, Esc stops. It is red where it cannot stand, for example when a car or a person is in the way |
| at a sign | E changes the text, hold G to pack it up. With a target script both are in its list |

## For your staff
- `/roadsign clear` takes all signs away, `/roadsign clear 50` those within 50 metres. In the server console: `roadsign clear`.
- **Keep after a restart:** a switch in the panel that only staff see. Such a sign can be changed and packed up by staff only. All others are gone after a restart, and 30 minutes after their owner has left the server.
- **The server console names the writer of every text:** `Morgan (3) put up sign 5: ACCIDENT / AHEAD`.
- **Words that nobody may write:** `Config.BadWords`. It also finds `F.U C K`, `FUCK1NG`, `F*CK` and `F€CK`. The list that comes with it has the worst words in English, words of hate, and a few in other languages. No list finds everything: add what your server does not want to read, and take out what troubles it.

## Settings
All in `config.lua`, each with a line that explains it: who may use it, how many signs a player may have (4) and how many may stand on the server (60), when they go away, how much the traffic slows down, how long a page stays, how bright the letters are at night, language, key.

**Your own ready messages** stand before ours:

```lua
Config.Messages = {
    { 'LSPD', 'CHECKPOINT', arrow = 'left', colour = 'white' },
    { 'CAR MEET', 'TONIGHT' },
}
```

**Other words or another language:** `texts.lua`. Copy a block, change the two letters to those of txAdmin and translate it. Leave `%s` and `%d` as they are, a key or a number comes there. You are welcome to send it to us.

**"ZOMBIES AHEAD":** with `Config.Tamper = 20` every player can change the text of a sign after 20 seconds of work on it. It is off until you switch it on. The forbidden words count here too, and the console says who it was.

## For your other scripts
On the server:

```lua
local sign, why = exports.gi0rgi0_roadsign:Put('trailer', vector3(215.3, -810.2, 30.7), 160.0, { 'CAR MEET', 'TONIGHT' }, { colour = 'green' })
exports.gi0rgi0_roadsign:Write(sign, { { 'CAR MEET', 'IS FULL' }, { 'USE EXIT 4', arrow = 'right' } })
exports.gi0rgi0_roadsign:Remove(sign)
```

- **Put** wants `'trailer'` or `'tripod'`, a place on the ground, and the heading of a driver who should read it. One page is a list of up to three lines, several pages are a list of such lists. The last part can be left out: `colour` (`'amber'`, `'white'`, `'red'`, `'green'`), `flash` (`true`) and `slow` (`false` = the traffic does not slow down). It returns the number of the sign, or `false` and the reason: `'too_long'`, `'bad_word'`, `'empty'`, `'too_steep'` or `'failed'`.
- **Write** returns `true`, or `false` and the reason. `'gone'`: there is no such sign.
- **List** returns all signs with their place, text and the name of the last writer.
- Rights and limits do not count here. Players leave these signs alone, only staff can change them. The server console names your script when it puts up a sign, but not each time it writes on it.
- They go when your script stops, and also when gi0rgi0_roadsign does. After that their numbers are no longer valid, and **Write** says `'gone'`. So put them up again when either of the two starts.

An event tells you about every change, for a log of your own:

```lua
AddEventHandler('gi0rgi0_roadsign:changed', function(sign, what, player, lines)
    print(sign, what, player, table.concat(lines, ' / '))     -- what: 'put', 'write', 'tamper' or 'remove'. player: 0 = a script or the server
end)
```

Use `AddEventHandler` as shown and not `RegisterNetEvent`, or players could write into your log.

**Your own framework?** `bridge.lua` asks for the job of a player. It is short, and you can change it.

## Good to know
- The eight signs nearest to a player show their text, up to 150 metres away. Others stand there dark until he comes nearer.
- The signs have capital letters only: Latin with the accents of European languages, Greek and Cyrillic, numbers and the usual marks. If a letter is missing, the panel says so.
- A sign stands in every routing bucket, so players in other "dimensions" see it too.
- It is solid: a car that drives into it stops there, and the sign stays where it is.
- A line has at most 24 letters. Two signs stand at least 1.5 metres apart.
- Rockstar's rules for FiveM forbid advertising for real companies in the game. That is true for road signs as well.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Road sign]`, or email gi0rgi087gaming@gmail.com. All about it on our website, with questions and answers: [gi0rgi0gaming.com](https://gi0rgi0gaming.com/gh/led-road-sign).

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
The code is MIT. The two signs (the 3D objects in `stream`) are free on every server and in your own maps, but not for resale. Both stand in `LICENSE`. The letters on the signs come from Terminus Font and are under the SIL Open Font License, see `LETTERS-LICENSE.txt`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
