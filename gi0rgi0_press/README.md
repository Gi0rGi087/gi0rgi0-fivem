# gi0rgi0_press — Press Conference: one command, a whole room with your logo, and a lectern where your voice carries

**Works on Qbox, QBCore and ESX, and without a framework.** The script finds out by itself which one your server runs.

![The chief at the lectern, the rows, the photographers and the television cameras](../media/press/cover.jpg)

The chief of police types `/press`, and there it stands: a wall with the logo of the department, a lectern with microphones, flags, rows of chairs, lights and television cameras. He walks to the lectern, presses E, and speaks to the whole room.

- **One command puts it all up.** You see where everything will stand before it does. It works on every flat place outside and in rooms that are high enough. A lamp post in the way? Then only that one chair is missing.
- **At the lectern your voice carries further.** While you stand there the script sets the range of pma-voice to 30 metres. Up to 20 metres you are as loud for the last row as for the first, then quieter with the distance. Those who have set their own voice to "whisper" hear you too, and you sound a little as from loudspeakers. When you leave the lectern, your voice is as before. If you find an issue with the voice on your server, tell us and we'll adjust it.
- **Your logo on the wall, the lectern and the flag.** One picture and one name in the config are enough, the script draws the pattern out of them. Police, medics, city hall and news have a look of their own from the start.
- **Everybody can sit down.** Every chair is a real place, nobody sits on somebody's lap, and all of them look at the lectern.
- **Television cameras that you can look through.** Turn, zoom, LIVE and the hour of the game at the top, and at the bottom stands who is speaking: the name of the character and his job, or your own words.
- **Two sizes:** a small one of 4 x 2.4 metres with wall, lectern and flags, and a large one of 8.9 x 9.3 metres with a stage, 18 chairs, lights, loudspeakers and two cameras. You can have up to 40 chairs, then it is 11.2 metres deep.
- **No framework needed, no database.** On Qbox, QBCore and ESX the job decides who may use it. ox_target and qb-target are used if they are there.
- **Easy on your server.** While none stands, nothing runs. With the large one and its 18 chairs in sight our test PC showed 140 pictures a second, without it 143.

| | |
|---|---|
| ![At the lectern](../media/press/lectern.jpg) | ![Through the television camera, with the name of the speaker](../media/press/camera.jpg) |
| ![Police, medics, city hall and news have a look of their own](../media/press/looks.jpg) | ![At night with its own light](../media/press/night.jpg) |
| ![The small one in a police station](../media/press/room.jpg) | ![What the speaker sees](../media/press/rows.jpg) |

The people in the pictures are not part of it. Your players bring them.

It speaks the language of your txAdmin: English, French, German, Spanish, Portuguese, Italian, Dutch, Polish and Turkish.

Version 1.0.2. Tested in the game on Qbox, QBCore and ESX with version 1.0.0 (GTA V Legacy, FXServer 38435): who may use it and the look of each job, the large one with the command, the lectern with the name and the job of whoever speaks, handcuffed at the lectern, the television camera, looking for a second place and leaving it again, and `/press off`. On Qbox, with ox_target and pma-voice, also the small one, in front of the city hall and in the lobby of a police station, the chairs, the panel, four looks by day, in the evening and at night, a restart of the script while somebody stands at the lectern, and more than a kilometre away and back. Putting it up, the lectern and the camera with its panel were also used by hand, with real keys and clicks. More than 900 automatic tests check the rest and the repairs since then: the rules of the server on Qbox, QBCore and ESX, several players who do anything at any moment, who hears whom, and the page in a browser at six screen sizes. Made for GTA V Legacy. If you find an issue with loads of players at the same time, tell us and we'll adjust it.

## Install
1. Download `gi0rgi0_press-1.0.2.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page and put the `gi0rgi0_press` folder in your server's `resources` folder. Keep the name of the folder.
2. Add `ensure gi0rgi0_press` to `server.cfg`, after your framework and pma-voice.
3. Restart the server. It needs OneSync. With txAdmin that is on, unless you have switched it off.

Then type `/press` in the game.

## What to press

| Where | Keys |
|---|---|
| anywhere | `/press` shows you where it will stand. `/press small` and `/press large` begin with that size. When yours stands, `/press` takes it away again. With a size you look for a place for the next one, and yours goes when that one stands |
| beside one, up to 10 metres | `/press off` takes it away: yours, or that of a colleague with the same job |
| while you look for the place | look where it should stand, turn it with the mouse wheel, G changes the size, Enter puts it up, Backspace leaves it. Red lines on the ground: something is in the way there |
| at the lectern | E, and it is yours: hold the key for your voice as always. E again, and you leave. If somebody else speaks at your press conference, E sends him away |
| at a chair | E sits down, E gets up. If there is a wall between him and the chair, the lectern or the camera, he stays where he is and reads "Something is in the way" |
| at a television camera | E looks through it. The mouse turns, the wheel zooms, G opens a small panel for your own name and line, E leaves |

With ox_target or qb-target the three places are in its list instead. Whoever is dead, handcuffed or in a vehicle can do none of this, and if it happens to him at his place, he leaves it.

![The panel for your own name and line, seen through the television camera](../media/press/panel.jpg)

## Who may use it
Without a change: players with the job police, sheriff, bcso, sasp, ambulance, government, mayor, judge or reporter, and your admins. The chairs, the cameras and the lectern are for everybody.

| You want | Do this |
|---|---|
| other jobs, or a job only from a certain grade on | `Config.Jobs` in `config.lua` |
| people without such a job, or you have no framework | `add_ace group.press press.use allow` in `server.cfg` |
| everybody | `Config.Everyone = true` |
| only those who may put one up shall speak | `Config.Speakers = 'jobs'` |
| staff who are not admins with all commands | `add_ace group.mod press.staff allow` in `server.cfg`. On QBCore the rank "admin" needs a line of its own: `add_ace qbcore.admin press.staff allow` |

If the group is new, it needs its people too, one line for each in `server.cfg`: `add_principal identifier.fivem:1234567 group.press`.

Everybody can have one at a time. `/press` never takes away that of somebody else. A colleague with the same job can do it with `/press off` when he stands beside it, but not while somebody speaks there. Staff can do it with every one that a player has put up, and `/press clear` takes away all of them. In the server console: `press clear`.

Whoever speaks at the lectern can be sent away by the player who has put it up, and by staff. For a minute he cannot come back.

If you leave the server, yours stays for five more minutes. After a lost connection it is still yours.

## Your logo
In `config.lua`, for every job:

```lua
Config.Looks.police = { name = 'Los Santos Police', colour = '#14294b', logo = 'mylogo.png' }
```

Put `mylogo.png` into the folder `pictures`. PNG with a transparent background is best, SVG, JPG and WebP work too. Use letters, digits, `-` and `_` for its name: the game cannot load one with a space or an accent. Then type `refresh` and `ensure gi0rgi0_press` in the server console, or restart the server.

- **The colour** of the background: `#` and six digits. The letters are white or black, whichever is easier to read, or as you say: `letters = '#ffd200'`.
- **A finished picture** takes the place of the drawn one: `wall = 'mywall.png'` (one tile of the pattern, 1024 x 768, it repeats three times), `lectern = 'mylectern.png'` (512 x 512), `flag = 'myflag.png'` (512 x 768).
- **The same look for another job:** `sheriff = 'police'`. For everybody without a job of his own in the list: `other = 'police'`.
- **Neither a name nor a logo?** Then the wall has a pattern of stars.
- **The flag on the left** is that of your server and the same everywhere: `Config.Flag`.

All walls that a player can see show the look of the one that is nearest to him.

## The voice
- **pma-voice:** the script uses its own way to change a range, and gives it back afterwards. It works with native audio and without. Radio and telephone go on as before, and players you have muted stay muted.
- **No pma-voice:** the script does the same with the voice of the game (Mumble).
- **Another voice script,** or you want no change at all: `Config.Reach = 0`.
- `Config.Reach` is the distance in metres (the last third of it gets quieter and quieter), `Config.Volume` the loudness in the room, `Config.Loudspeakers = false` leaves out the sound of loudspeakers.

## Settings
All in `config.lua`, each with a line that explains it: command, language, who may use it, voice, size, rows (0 to 5) and chairs in a row (2 to 8), how many may stand on the server (4), and after how many hours one goes away by itself (3). If a setting cannot be used, the server console says so in one line when the script starts, with its name and what counts until then.

**What stands where:** `layout.lua`. Every line is an object with its place in metres. Move the flags, take out a camera, add a plant of the game.

**Other words or another language:** `texts.lua`. Copy a block, change the two letters to those of txAdmin and translate it. Leave `%s` and `%d` as they are, a name or a number comes there. You are welcome to send it to us.

## For your other scripts
On the server:

```lua
local id, why = exports.gi0rgi0_press:Put(vector4(-538.0, -217.0, 36.65, 30.0), 'large', 'government')
local stand = exports.gi0rgi0_press:Get(id)            -- { id =, size =, x =, y =, z =, heading =, look = }, or nothing
local player = exports.gi0rgi0_press:Speaker(id)       -- who stands at the lectern, or false
exports.gi0rgi0_press:Remove(id)
```

- **Put** wants the place of the lectern, on the ground or as a player stands there, and the direction in which the audience looks, then `'small'` or `'large'` and the name of a look out of `Config.Looks`. The last two can be left out. It returns a number, or `false` and the reason: `'failed'` or `'no_look'`.
- **List** returns all of them.
- Rights, limits and hours do not count here, and the script does not look whether there is room. Players cannot take these away, staff only with `/press clear`. They go when your script stops, and also when gi0rgi0_press does, so put them up again when either of the two starts.

An event tells you about every change, for a log or a siren of your own:

```lua
AddEventHandler('gi0rgi0_press:changed', function(id, what, player)
    print(id, what, player)     -- what: 'put', 'away', 'late', 'left', 'speaks' or 'silent'. player: 0 = a script or the server
end)
```

`'late'`: its hours are over (`Config.Hours`). `'left'`: whoever put it up has not come back for five minutes. Use `AddEventHandler` as shown and not `RegisterNetEvent`, or players could send it too.

In the game of a player: `exports.gi0rgi0_press:AtLectern()` says whether he stands at a lectern right now, and the event `gi0rgi0_press:filming` (`true` or `false`) tells you that he looks through a television camera, so that you can take your own display off his screen.

**Your own framework?** `bridge.lua` asks for the job and the name of a player. It is short, and you can change it.

## Good to know
- Live on the televisions of your city, seven more stages and your own: [Press Conference Pro](https://gi0rgi0.tebex.store/package/7912294).
- After a restart of the server or of the script all of them are gone. For one that always stands there, use **Put** in a script of your own.
- It stands in every routing bucket, so players in other "dimensions" see it too.
- Wall, lectern and stage are solid, and so are the chairs as long as nobody sits on them.
- Only the player at the camera sees the name at the bottom of the picture. As long as he looks through it, he does not see the lines above the map, also those of other scripts: they would stand where the name is.
- Rockstar's rules for FiveM forbid advertising for real companies in the game. That is true for a press wall as well.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Press]`, or email gi0rgi087gaming@gmail.com.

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
The code is MIT. The 3D objects in `stream` and the emblems in `pictures` are free on every server and in your own maps, but not for resale. Both stand in `LICENSE`. The letters are Barlow Condensed, under the SIL Open Font License, see `html/FONT-LICENSE.txt`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
