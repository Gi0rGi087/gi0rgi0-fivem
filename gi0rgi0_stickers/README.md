# gi0rgi0_stickers: Car Stickers, your own PNG files on the body of cars, with one click

**Works on Qbox, QBCore and ESX, and without a framework.** The script finds out by itself which one your server runs.

Put PNG files into a folder. Your players walk around a car, look at it, and a see-through sticker lies on the metal where they look. One click, and it is on: over the edge of the door, around the wing, across the bonnet. Everybody sees it, and it is still there tomorrow.

![Three cars with stickers: a van with a shark mouth, a black car with flames, a blue one with the number 27](../media/stickers/side.jpg)

- **Works on 644 of the 650 cars of the game, with nothing to set up.** We tried a sticker of 60 cm on every one of them. The other six are two go-karts, two remote-controlled toys, a lawn mower and a tunnel drill. No livery, no template, no file of the car. It follows the shape of the body, and a dent in the metal bends it. If an add-on car makes trouble, tell us and we'll adjust it.
- **Your own pictures, without OpenIV.** A PNG in the folder `pictures`, that is all. A folder in it is a set of its own.
- **38 stickers of ours to begin with:** race numbers, stripes, flames, shapes and words.
- **Both sides with one click:** the same picture on the other side, or mirrored, so that a flame points to the front on both.
- **Kept with the number plate.** After a restart, and when the car comes out of the garage. After a repair or a new bonnet the script puts them back by itself.
- **You say who may:** mechanics on every car and everybody on his own one, or only the workshop, or only your staff.
- **No framework needed, no database of its own.** On Qbox, QBCore and ESX the job decides, and the garage says whose car it is.

| | |
|---|---|
| ![A player looks at a car, and see-through flames lie on the door and the wing](../media/stickers/ghost.jpg) | ![A picture of the owner's own, a cat, on the door of a white car](../media/stickers/own.jpg) |
| ![The same car from both sides, with flames that point to the front on both](../media/stickers/both.jpg) | ![At night: the van with the shark mouth, and a white car with an 8 on a stage](../media/stickers/night.jpg) |

![Two on a van, while a player still looks for the place: a shark mouth on the nose, and a chequered band three metres long](../media/stickers/van.jpg)

![The 38 stickers that come with it](../media/stickers/sheet.jpg)

It speaks the language of your txAdmin: English, French, German, Spanish, Portuguese, Italian, Dutch, Polish and Turkish.

Version 1.0.0. **Tested in the game: Qbox, QBCore, ESX** (GTA V Legacy, 24 December 2026). On all three with the real keys, in automatic runs: jobs, his own car, putting on and taking off, handcuffs, a restart of the script. On Qbox also by hand with mouse and keyboard, into its real garage and out again, after a repair, with open doors, and on cars, a van, a truck, a motorbike, a quad, a bicycle and a boat. Our automatic tests cover a server without a framework and several players at once. Made for GTA V Legacy. If you find an issue with an add-on car, or with loads of players at the same time, tell us and we'll adjust it.

## Install
1. Download `gi0rgi0_stickers-1.0.0.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page and put the `gi0rgi0_stickers` folder in your server's `resources` folder. Keep the name of the folder.
2. Add `ensure gi0rgi0_stickers` to `server.cfg`, after your framework.
3. Restart the server. It needs OneSync. With txAdmin that is on, unless you have switched it off.

Then stand beside a car, look at it and type `/stickers`. Without a change to the settings, admins and mechanics may work on every car.

## What to press

| Key | What happens |
|---|---|
| left mouse button | puts it on |
| mouse wheel | larger, smaller |
| Q and E | turn it. Close to straight it snaps to straight |
| left and right arrow | another picture |
| up and down arrow | another set |
| Space | the other side of the car as well: the same, mirrored, or not |
| F | mirrors the picture |
| G | takes off the sticker he looks at. He has it in his hand then and can put it somewhere else |
| right mouse button, Backspace or Esc | done |

`/stickers clear` takes all stickers off the car. You want a key or an item instead of the command? `Config.Key` and `Config.Item`.

## Your own pictures
1. Save them as PNG, with a see-through background if you like. 512 pixels along the longer side are enough.
2. Put them into `pictures`. Files that lie there directly stand under "This server". A folder, for example `pictures/my_crew`, is a set of its own, and players read "my crew".
3. In the server console: `refresh`, then `ensure gi0rgi0_stickers`.

Use only the letters a to z, numbers, `-` and `_` in the names of files and folders: the game cannot load a file with a space or an accent in its name. The console says how many pictures there are, and what is wrong with a file or a folder. A folder in a folder is no set. You may delete ours.

Pictures come only from this folder, never from a link that a player types. So nobody brings something that you do not want to see. Please use no real brands and no advertising for others: Rockstar's rules for FiveM forbid both.

## Who may use it
Without a change: players with the job mechanic on every car, every player on his own car, and your admins.

| You want | Do this |
|---|---|
| other jobs, or a job only from a certain grade on | `Config.Jobs` in `config.lua` |
| people without such a job | `add_ace group.tuners stickers.use allow` in `server.cfg` |
| nobody on his own car, only the workshop | `Config.OwnCar = false` |
| only your staff | `Config.Jobs = {}` and `Config.OwnCar = false` |
| everybody on every car | `Config.Everyone = true` |

If the group is new, it needs its people too, one line for each in `server.cfg`: `add_principal identifier.fivem:1234567 group.tuners`.

**His own car** is one that stands in his garage: the script looks into the table `player_vehicles` (Qbox, QBCore) or `owned_vehicles` (ESX). Without a framework it is the car that he was the last to drive. Nobody can do anything while he is dead, in last stand or handcuffed.

The server console says who has put what on which car.

## How they are kept
The server writes them down with the number plate, in the small store that every resource of FiveM has (KVP). There is no table to make. After a restart of the server they are on the car again as soon as it is out of its garage.

| Your server | Which cars keep their stickers |
|---|---|
| Qbox or QBCore | those of players: they stand in the table `player_vehicles` |
| ESX | those of players: they stand in the table `owned_vehicles` |
| a framework, but the garage has another table, or there is no oxmysql | all cars, by their number plate. Nobody can say then whose car it is, so "his own car" does not work. Jobs, permissions and staff do |
| no framework | all cars, by their number plate |

All others lose their stickers when they are gone, and when the script starts again: for example the cars of the game's own traffic, or one that an admin has made for himself. Your garage has another table? `bridge.lua` has one line for it. `Config.Keep = false` keeps nothing, and a car that nobody has taken out for 90 days is forgotten (`Config.Forget`).

The stickers belong to the plate and the model: another car with the same number plate does not get them, and it takes nothing away from the first one.

## Settings
All in `config.lua`, each with a line that explains it: command, key, item, language, who may, how many stickers a car can have (8), how small and how large they can be, whether they are kept and for how long, and from how far away they are seen.

The console names every setting that cannot be right, for example a word where a number belongs. Until you have changed it, the careful value counts.

**Other words or another language:** `texts.lua`. Copy a block, change the two letters to those of txAdmin and translate it. Leave `%d` as it is, a number comes there. You are welcome to send it to us.

## For your other scripts
On the server, with the car as an entity:

```lua
exports.gi0rgi0_stickers:Open(player, car)                 -- lets this player work on this car, also when he may not do it otherwise: after he has paid, for example. It ends when he is done,
                                                           -- goes 20 metres away, or puts nothing on and takes nothing off for 15 minutes
local list = exports.gi0rgi0_stickers:Get(car)             -- all stickers of a car
exports.gi0rgi0_stickers:Set(other, list)                  -- the same on another car of this model, in the place of what is there
exports.gi0rgi0_stickers:Clear(other)                      -- all of them off
exports.gi0rgi0_stickers:NewPlate('ABC123', 'BOSS')        -- the car gets another number plate for good, and its stickers go along
```

**Open** and **Set** return `true`, or `false` and the reason: `'no_car'`, `'too_far'`, `'moving'`, `'in_car'`, `'not_now'`, `'broken'` (there are no pictures), or for a list `'full'`, `'no_picture'`, `'size'`, `'failed'`. **Clear** and **NewPlate** return `false` if there was nothing.

An event tells you about every change:

```lua
AddEventHandler('gi0rgi0_stickers:changed', function(net, what, player, count)
    print(net, what, player, count)     -- net: the network number of the car. what: 'put', 'take', 'clear', 'back' (out of the garage) or 'gone'. player: 0 = a script or the server. count: how many it has now
end)
```

Use `AddEventHandler` as shown and not `RegisterNetEvent`, or players could send it too.

In the server console `stickers` says how many cars have some, and `stickers clear ABC123` takes everything off a car, also when it stands in its garage.

**Your own framework?** `bridge.lua` asks for the job of a player and for the owner of a car. It is short, and you can change it.

## Good to know
- **Glass and wheels:** no sticker holds there. The see-through one turns red on a window, and it leaves the wheels free.
- **After a repair** a car is bare for a moment, a quarter of a second at most: the game takes the stickers off with the dents, and the script puts them on again. While a car simply drives they stay on it.
- **Open doors, bonnet and boot:** the stickers move along with them. After a repair, and for a player who comes just now, one that belongs on an open piece comes when that is shut. All others are there at once.
- **Two on the same place:** the one that was put on last lies on top. So a number goes on after the circle behind it.
- **Your own body:** in the usual view it would hide the place where you look. As long as it is in the way it is see-through, only for yourself.
- **Not only cars:** motorbikes, quads, trucks and boats take stickers, too. A bicycle has hardly any room for one. Helicopters and planes may work, we don't promise it.
- **How many:** the game has 49 numbers for such pictures. So 49 different ones can be seen near a player at the same time, each on as many cars as you like. If there are more, the nearest cars come first.
- **Performance:** while no car has a sticker, nothing runs in a player's game. The server has one short look every two seconds, whether a car whose stickers it keeps has come out of its garage. With 53 stickers on ten cars in sight our PC ran at 168 FPS, and at 173 without them. Whoever is looking for a place needs more, only he and only so long: with a see-through one of 186 x 73 cm it was 200 FPS instead of 202 on an empty runway on our Qbox server, 167 instead of 188 at the same place on QBCore, and 127 to 138 instead of 168 in the city.
- **Another script with pictures on walls or cars** may use the same numbers, then one shows the pictures of the other. `Config.LeaveFree` in our settings keeps ours away from them.
- **The number plate** can be covered with a sticker, as in real life. The console says who it was.
- **Every player loads all pictures** when he joins. Ours are 1.6 MB together, and the console says how many yours are. What he sees on a car also takes 1 to 2 MB of his graphics card for each picture, until he leaves. Larger ones are made smaller for that, so more than about 700 x 700 pixels are of no use.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Car Stickers]`, or email gi0rgi087gaming@gmail.com. All about it on our website, with questions and answers: [gi0rgi0gaming.com](https://gi0rgi0gaming.com/gh/car-stickers).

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
The code is MIT. Our pictures are free on every server, but not for resale. Both stand in `LICENSE`. What you put into the folder is yours.

This product is not approved, sponsored, or endorsed by Rockstar Games.
