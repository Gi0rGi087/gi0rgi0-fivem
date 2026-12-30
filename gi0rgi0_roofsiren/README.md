# gi0rgi0_roofsiren — Roof Siren: an arm out of the window puts a flashing siren on the roof of any car

**Works on Qbox, QBCore and ESX, and without a framework.** The script finds out by itself which one your server runs.

![His hand has just let go, and the siren on the roof is burning](../media/roofsiren/arm.jpg)

One key at the wheel. The window goes down, the driver reaches out, and a flashing siren sits on the roof, as detectives do it in films. Another key, and it wails. He takes it off in the same way.

- **You see him do it.** The siren is in his hand, he puts it on the roof, and it starts to flash. No light that is suddenly there.
- **With sound, if he wants it:** the sirens of the game's own police cars, from the car on which it sits, so everybody near hears where it comes from. Blue and red have it, the other colours do not. You choose which colours have one, and the sound, also one from a pack of your own.
- **On any car, with nothing to set up.** The script measures the roof itself, so there is no list of cars to keep. We tried all 650 cars of the game: it found a place on 631. Nearly all the others are open: buggies, golf carts, tractors, roadsters.
- **Five colours:** blue, red, amber, green and white. The police have blue and red, medics red and blue, mechanics and tow trucks amber.
- **You see it by day,** at 80 metres in the sun, and at night it does not blind you.
- **All players see the same flash:** single, double, triple, or a rhythm of your own.
- **No framework needed, no database, no item.** On Qbox, QBCore and ESX the job decides who may use it.
- **Easy on your server.** While no car has a siren, nothing runs. With eight of them in sight that flash and sound at the same time, our test PC ran at 114 FPS, and at 119 with the same eight cars without them.

| | | |
|---|---|---|
| ![A car with a blue siren right behind another one](../media/roofsiren/chase.jpg) | ![Twelve cars, from the taxi to the bus, each with a siren on its roof](../media/roofsiren/roofs.jpg) | ![The five colours](../media/roofsiren/colours.jpg) |

See and hear it: [39 seconds in the game](https://www.youtube.com/watch?v=IigK9kmfl7Y). The cars and people in the pictures are from the game.

It speaks the language of your txAdmin: English, French, German, Spanish, Portuguese, Italian, Dutch, Polish and Turkish.

Version 1.0.1. Used by hand on Qbox on 24 December 2026. Tested in the game on Qbox, QBCore and ESX, most of it with version 1.0.0 (GTA V Legacy, FXServer 38435): who may use it and in which colour, the place on all 650 cars, the arm from both front seats in small, low, tall and ordinary cars, all colours by day and at night, 180 km/h and jumps, a convertible that opens its roof, a car that blows up, one that is deleted, the sound with both keys (Qbox and ESX), and the exports. More than 400 automatic tests check the rest: the rules of the server on Qbox, QBCore and ESX, several players who do anything at any moment, and players who join later. Made for GTA V Legacy. In a car with the wheel on the right he reaches out on the right. If you find an issue with an add-on car, a sound pack, or with loads of players at the same time, tell us and we'll adjust it.

## Install
1. Download `gi0rgi0_roofsiren-1.0.1.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page and put the `gi0rgi0_roofsiren` folder in your server's `resources` folder. Keep the name of the folder.
2. Add `ensure gi0rgi0_roofsiren` to `server.cfg`.
3. Restart the server. It needs OneSync. With txAdmin that is on, unless you have switched it off.

Then get into a car as an admin, or with one of the jobs below, and press J.

## What to press

| Key | What happens |
|---|---|
| tap J | the siren goes on the roof and flashes |
| tap J again | the flashing stops, the siren stays where it is. Once more, and it flashes again |
| tap U | the sound: on, and off again. It never sounds without flashing |
| hold J | he takes it off |

It works at the wheel and beside the driver, each on his own side. Players can change the keys: GTA settings, Key Bindings, FiveM.

`/roofsiren` does the same. `/roofsiren red` takes another colour, `/roofsiren sound` is the sound, `/roofsiren off` takes it off.

## Who may use it
Without a change: players with the job police, sheriff, bcso, sasp, ambulance, mechanic or tow, and your admins.

| You want | Do this |
|---|---|
| other jobs, other colours, or a job only from a certain grade on | `Config.Jobs` in `config.lua` |
| people without such a job, or you have no framework | `add_ace group.undercover roofsiren.use allow` in `server.cfg` |
| everybody | `Config.Everyone = { 'amber' }`, with the colours you like |

If the group is new, it needs its people too, one line for each in `server.cfg`: `add_principal identifier.fivem:1234567 group.undercover`.

Only the job counts, not whether he is on duty. Whoever has one of the jobs, or the permission, can also use and take off the siren of somebody else when he sits in that car. Nobody can use it while he is dead, in last stand or handcuffed.

## Settings
All in `config.lua`, each with a line that explains it: keys, command, language, who may use it and in which colours, which colours have a sound, how it flashes, and whether you want to see the arm.

**A rhythm of your own**, in milliseconds, on and off in turn:

```lua
Config.Flash = { 50, 50, 50, 50, 50, 350 }
```

**The sound** goes by the colour. `'wail'`, `'yelp'` and `'warning'` are in the game already:

```lua
Config.Sound = { blue = 'wail', red = 'yelp' }
```

Any other sound of the game works by its name. For a siren pack of your own write the name of the sound and of its set, as the pack tells you: `blue = { 'SIREN_ALPHA', 'DLC_WMSERVERSIRENS_SOUNDSET' }`. `Config.Sound = false` means no sound at all.

**Other words or another language:** `texts.lua`. Copy a block, change the two letters to those of txAdmin and translate it. Leave `%s` as it is, the colours or a key come there. You are welcome to send it to us.

## For your other scripts
On the server, with the car as an entity:

```lua
exports.gi0rgi0_roofsiren:Put(car, 'blue')             -- on the roof and flashing, over the driver. With a third word, 'right', over the seat beside him
exports.gi0rgi0_roofsiren:Sound(car, true)             -- the sound, false = quiet
exports.gi0rgi0_roofsiren:Flash(car, false)            -- the flashing stops, and the sound with it. The siren stays
local siren = exports.gi0rgi0_roofsiren:Get(car)       -- { colour = 'blue', flashing = false, side = 'left', sound = false }, or nothing
exports.gi0rgi0_roofsiren:Remove(car)
```

**Put** returns `true`, or `false` and the reason: `'no_car'`, `'no_roof'` (a motorbike, a boat) or `'no_colour'`. **Sound**, **Flash** and **Remove** return `false` if the car has no siren, and **Sound** also if its colour has no sound. Rights do not count here, and nobody reaches out of the window: the siren is just there.

An event tells you about every change:

```lua
AddEventHandler('gi0rgi0_roofsiren:changed', function(net, what, player)
    print(net, what, player)     -- net: the network number of the car. what: 'put', 'off', 'on', 'sound', 'silent', 'colour', 'remove' or 'gone'. player: 0 = a script or the server
end)
```

When the flashing stops, or in a colour without a sound, the sound ends as well: then you hear only `'off'` or `'colour'`. Use `AddEventHandler` as shown and not `RegisterNetEvent`, or players could send it too.

**Your own framework?** `bridge.lua` asks for the job of a player. It is short, and you can change it.

## Good to know
- The game's own traffic does not move aside for it. That is something only the police cars of the game can do.
- The siren belongs to the car. It is gone when the car is put into a garage, deleted or burnt out. A convertible loses it from sight while its roof is open, and then it is silent, too.
- On a bus or a high truck no arm reaches the roof. The siren is there all the same.
- In a very low sports car the top of his head comes through the roof for half a second. If you do not like that: `Config.Arm = false`, then the siren just appears, in all cars.
- ESX: esx_accessories also uses the key J. Set another one in `Config.Key`, and do it before you open, because players who have joined before keep the first key they got. On Qbox and QBCore the key J is free. The key U is free on all three, but some scripts that lock cars use it.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Roof Siren]`, or email gi0rgi087gaming@gmail.com. All about it on our website, with questions and answers: [gi0rgi0gaming.com](https://gi0rgi0gaming.com/gh/roof-siren).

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
The code is MIT. The sirens (the 3D objects in `stream`) are free on every server and in your own maps, but not for resale. Both stand in `LICENSE`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
