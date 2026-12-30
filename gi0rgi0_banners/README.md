# gi0rgi0_banners: Street Banners, your own pictures on the lamp posts of a street

**Works on Qbox, QBCore and ESX, and without a framework.** The script finds out by itself which one your server runs.

An admin stands in a street and types `/banners`. The script finds the lamp posts and hangs a banner on each side of them, at first for him only. He tries out what he likes with the arrow keys and presses Enter: now they hang for everybody, also after a restart.

![A lamp in Vinewood Boulevard with two banners: YOUR CITY and YOUR LOGO](../media/banners/own.jpg)

- **Your own pictures, up to eight.** They take turns from lamp to lamp. Put PNG or JPG files into a folder and write their names into the config. A square logo works as well.
- **Five seasons that come and go by themselves:** Valentine's Day, Easter, summer, Halloween and Christmas, with three pictures each. The script knows when Easter is. On all other days your own pictures hang.
- **No coordinates and no map editor.** The script follows the street for up to 300 metres and knows 39 kinds of street lamps and telegraph poles of the game. Where a wall, a tree or a sign is in the way, that side of the post stays free.
- **Seen from up to 350 metres,** by day and at night.
- **The lamps of the game stay as they are.** When a truck knocks one over, its banners fall.
- **All players see the same,** also those who join later.
- **No framework needed, no database.** On Qbox, QBCore and ESX you can let a job hang banners.
- **Easy on your server.** While no banners hang, nothing runs. With 33 of them in sight our test PC ran at 125.6 FPS, without them at 126.4 (four times each, in turn). One of the 33 hung across the road, which this edition cannot do.

It speaks the language of your txAdmin: English, French, German, Spanish, Portuguese, Italian, Dutch, Polish and Turkish.

Version 1.0.1. Tested in the game with version 1.0.0, on Qbox (GTA V Legacy): fifteen streets from Vinewood to Paleto Bay, every choice in the list, day, dusk and night up to 300 metres, other pictures while the banners hang, `/banners off` and `on`, a truck against a lamp, a restart of the script, 1 kilometre away and back. On QBCore and ESX: a street with 32 banners, another set of pictures, handcuffs, and everything away again. More than 1,000 automatic tests check the rest and what 1.0.1 repairs: the rules of the server on Qbox, QBCore and ESX, every day of two hundred years, several players who do anything at any moment, and players who join later. If you find an issue with loads of players at the same time, tell us and we'll adjust it.

## Install
1. Download `gi0rgi0_banners-1.0.1.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page and put the `gi0rgi0_banners` folder in your server's `resources` folder. Keep the name of the folder.
2. Add `ensure gi0rgi0_banners` to `server.cfg`.
3. Restart the server. It needs OneSync. With txAdmin that is on, unless you have switched it off.

Then go to a street with lamp posts and type `/banners`.

## What to press
While the list is on the screen you can walk and drive, to see the banners from all sides. If you have only just arrived in the street, the game may still be loading it. So the script goes on looking for 15 seconds while you choose, and the number of posts below the list can grow. Enter hangs what it has found by then.

![The list on the left, and the banners that it changes on the lamp posts](../media/banners/list.jpg)

| Key | What happens |
|---|---|
| up and down | go from line to line |
| left and right, or the mouse wheel | change it: every lamp post, every second or every third one; both sides of the post or only one; straight or with a swallowtail; higher or lower; which pictures |
| Enter | they hang for everybody |
| Backspace or Esc | nothing has happened |

`/banners` in the same street changes it later. In another street the banners move there: this edition has one street at a time.

| Command | What happens |
|---|---|
| `/banners off` | the banners come down for everybody. `/banners on` hangs them up again |
| `/banners set christmas` | these pictures at once, whatever the date says. The others are `own`, `valentine`, `easter`, `summer`, `halloween` and the names of your own sets |
| `/banners set auto` | by the date again |

In the server console the same commands work without the slash. `banners` alone says there what hangs where.

## Your own pictures
1. Put them into the folder `pictures`, as PNG or JPG. The best size is 576 x 1536 pixels. Keep words and faces inside the frame of `pictures/template.png`: the cloth goes around a rod at the top and at the bottom, and the swallowtail has a notch. Any other shape works too: a square logo comes into the middle, on a ground in its own colour.
2. Write their names into `config.lua`. Use only letters, digits, `-` and `_` in a name: the game cannot load a file with a space or an accent in its name.

```lua
Config.Pictures = { 'logo.png', 'crew.png', 'city.jpg' }
```

3. Type `ensure gi0rgi0_banners` into the server console.

On the street a banner is 75 centimetres wide and 2 metres high. A few words in large letters can be read from a car, small ones cannot.

## The seasons

![The same lamp in five seasons: Valentine's Day, Easter, summer, Halloween and Christmas](../media/banners/seasons.jpg)

| Set | Days | Files in `pictures` |
|---|---|---|
| `valentine` | 7 to 15 February | `valentine_1.png` to `valentine_3.png` |
| `easter` | ten days before Easter Sunday to Easter Monday | `easter_1.png` to `easter_3.png` |
| `summer` | 21 June to 31 August | `summer_1.png` to `summer_3.png` |
| `halloween` | 17 October to 1 November | `halloween_1.png` to `halloween_3.png` |
| `christmas` | 1 December to 2 January | `christmas_1.png` to `christmas_3.png` |

Other dates, or a season less: `Config.Seasons` in `config.lua`. Other pictures: put yours in the place of ours, with the same names. A set can have one to eight.

![Halloween at 23 h: from 20 to 6 h the banners are lit](../media/banners/halloween.jpg)

**A set of your own** needs one line and pictures with its name, here `birthday_1.png` and `racenight_1.png`. With `true` instead of dates it hangs only when somebody types `/banners set racenight`, or when another script asks for it:

```lua
Config.Seasons.birthday = { '3 May', '5 May' }
Config.Seasons.racenight = true
```

## Who may use it
Without a change: your admins, that is everybody who may use all commands.

| You want | Do this |
|---|---|
| other staff | `add_ace group.mod banners.use allow` in `server.cfg`. On QBCore the rank "admin" needs a line of its own: `add_ace qbcore.admin banners.use allow` |
| players with a job, from a certain grade on | `Config.Jobs = { mayor = 0 }` in `config.lua` |

If the group is new, it needs its people too, one line for each in `server.cfg`: `add_principal identifier.fivem:1234567 group.mod`.

Nobody can do it while he is dead, in last stand or handcuffed. The server console names whoever hangs banners, takes them down or changes the pictures.

## Settings
All in `config.lua`, each with a line that explains it: command, language, who may use it, your pictures, the seasons, the time zone of your players, how long the street is (300 metres), from how far away the banners are seen (350 metres), lamp posts of your own map, forbidden words in names.

**A map with lamps of its own:** write the names of their models into `Config.Posts`. If the banners stand beside the post or stick in it, add three numbers in metres: how high the middle of a banner hangs, how high it may go, and how thick the post is from its middle to its surface.

```lua
Config.Posts = { my_map_lamp_01 = { 4.0, 6.0, 0.12 } }
```

**Other words or another language:** `texts.lua`. Copy a block, change the two letters to those of txAdmin and translate it. Leave `%s` and `%d` as they are, a name or a number comes there. You are welcome to send it to us.

## For your other scripts
On the server:

```lua
exports.gi0rgi0_banners:Set('racenight')       -- these pictures at once. 'auto' = by the date again
exports.gi0rgi0_banners:Show(false)            -- the banners come down for everybody. true = up again
local now = exports.gi0rgi0_banners:Get()      -- { set = 'racenight', shows = 'racenight', hangs = false, street = 'Vinewood Blvd', posts = 16, banners = 32 }
```

**Set** and **Show** return `true`, or `false` and the reason: `'no_set'` (there are no pictures with this name) or `'nothing'` (no street has banners).

An event tells you about every change:

```lua
AddEventHandler('gi0rgi0_banners:changed', function(what, street, set, player)
    print(what, street, set, player)     -- what: 'hung', 'up', 'down', 'pictures' or 'gone'. set: the pictures that belong there now. player: 0 = the date, the console or a script
end)
```

Use `AddEventHandler` as shown and not `RegisterNetEvent`, or players could send it too.

**Your own framework?** `bridge.lua` asks for the job of a player. It is short, and you can change it.

## Good to know
- Where there are no lamp posts nothing can hang. Some small streets in the Vinewood Hills have none.
- Traffic lights carry no banners, and neither do lamps that are too low for one.
- Nobody bumps into a banner: cars and players go through it.
- The banners hang in every routing bucket, so players in other "dimensions" see them too.
- The clock of the machine on which your server runs says which day it is. `Config.ClockShift` adds a fixed number of hours. Where your players have summer time and the machine has not, change it with the clocks.
- When you put another picture in the place of an old one, type `ensure gi0rgi0_banners` once more. Players who are in the game get it then.
- Rockstar's rules for FiveM forbid advertising for real companies in the game. That is true for banners as well.
- More than one street, banners across the road, a timetable and a panel in the game: that is [Street Banners Pro](https://gi0rgi0.tebex.store/package/7906830).

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Street Banners]`, or email gi0rgi087gaming@gmail.com. All about it on our website, with questions and answers: [gi0rgi0gaming.com](https://gi0rgi0gaming.com/gh/street-banners).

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
The code is MIT. The banners (the 3D objects in `stream`) and our pictures are free on every server and in your own maps, but not for resale. Both stand in `LICENSE`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
