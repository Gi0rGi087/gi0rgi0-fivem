# gi0rgi0_carmeet — a complete car meet with one command, and 34 objects for your own

**Works on every server, with Qbox, QBCore or ESX and without them.** It needs no framework.

![The car meet at night, seen through the entrance arch](../media/carmeet/meet-night.jpg)

Stand on a car park, type `/carmeet`, and a whole car meet is there: entrance arch, four places for show cars and one for car care, a stage with an LED wall, a DJ desk, a tent with trophies and a photo corner. The same command takes it away. Or use the 34 objects (53 with all colours) on a map of your own. No framework needed.

- **Up in a second, gone in a second.** The command looks at the place first. An object that would stand in a lamp post or a tree is left out, and you are told which.
- **Real light.** The arch, stage, light towers, tents, tubes, photo wall, LED wall and DJ desk light up what is around them from 9 in the evening to 7 in the morning.
- **Your own logo without 3D software.** Put a PNG into a folder and it is on the tents, flags, signs or the LED wall.
- **Easy on your server.** While no meet stands, no script is running (only a web page on the LED wall asks every two seconds whether a wall is near). While one stands, one small check per second. 22 MB in total, at most 7,644 triangles per object, three distance versions each.
- **Solid.** Players and cars are stopped where they should be, and a car can drive onto the stage and over the cable ramp.
- With sign-up, votes and a winner on the stage: [Car Meet Pro](https://gi0rgi0.tebex.store/package/7919182).

| | |
|---|---|
| ![Show places with light tubes](../media/carmeet/show-places.jpg) | ![The stage with the LED wall](../media/carmeet/stage.jpg) |
| ![A place for car care](../media/carmeet/car-care.jpg) | ![The photo corner](../media/carmeet/photo-corner.jpg) |

See it move: [40 seconds in the game](https://www.youtube.com/watch?v=eKtbVgjPoV8).

Version 1.0.4. Tested in the game on 26 December 2026 on Qbox with this version, and on 23 and 24 December 2026 on Qbox and ESX with the versions before it: FXServer build 38435, GTA V Legacy, game build 3258. Made for GTA V Legacy. If you find an issue with loads of players at the same time, tell us and we'll adjust it.

## Install
1. Download `gi0rgi0_carmeet-1.0.4.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page and put the `gi0rgi0_carmeet` folder in your server's `resources` folder.
2. Add `ensure gi0rgi0_carmeet` to `server.cfg`.
3. Restart the server. It needs OneSync. With txAdmin that is on, unless you have switched it off.

First try: `carmeet 235 -770 29.76 160` in the server console puts the meet up on the car park at Legion Square. Our night pictures were taken at `673 -1474 8.73 15`, beside the bridge over the Los Santos River. Many servers have a garage at Legion Square, so take another place for a meet that always stands.

![The same meet by day on the car park at Legion Square](../media/carmeet/legion-day.jpg)

## The ready-made meet
Stand where the entrance should be and look to where the stage should be. It needs flat ground, about 30 metres wide and 40 metres deep.

| Command | What it does |
|---|---|
| `/carmeet` | puts the meet up where you stand, or takes it away |
| `/carmeet force` | puts everything up without looking at the place, also when a meet already stands |
| `carmeet x y z heading` | at this place, also in the server console |

- **Who may use it:** admins. If your admins do not have every command already, add `add_ace group.admin command.carmeet allow` to `server.cfg`. On QBCore the rank "admin" needs a line of its own: `add_ace qbcore.admin command.carmeet allow`. If you change the name of the command in `config.lua`, change it here too.
- **From the start of the server:** the server console prints a line whenever you put the meet up. Copy it into `config.lua`, over the line `Config.Place = nil`.
- **What it looks at:** flat ground, and that the entrance, the way in and the stage are free. Lamp posts and trees elsewhere only cost the object that would stand there, as long as no more than a quarter is missing. It does not see kerbs and flower beds lower than half a metre.
- **Cars:** those that the game has parked go away by themselves, and no new ones come while the meet stands. Cars of players have to be driven away first, also your own.
- **Change it:** `layout.lua` lists what stands where, in metres to the right and ahead. Take lines out, add others, also objects of the game.
- **From other scripts:** `exports.gi0rgi0_carmeet:open(vector4(x, y, z, heading))` and `exports.gi0rgi0_carmeet:close()`, on the server. These do not look at the place.
- Cars, people and music are not part of it. Your players bring them.

## The objects on your own map
- **On a map:** in CodeWalker, or with any script that places objects in the game. Use the names in the list below.
- **In a client script:**

```lua
local model = joaat('gi0_podium_white')
RequestModel(model)
while not HasModelLoaded(model) do Wait(0) end
local stage = CreateObjectNoOffset(model, x, y, z, false, false, false)
FreezeEntityPosition(stage, true)
SetModelAsNoLongerNeeded(model)
```

Every object stands on the ground at its own height 0, and its front is the side of -Y. Rope and belt come in pieces of 2 metres: put them in a row, every 2 metres, and end with a single post. You only want the objects? Set `Config.Command = ''`.

**Restart the server, not the resource,** once the objects stand on your map. FiveM removes the objects' files when a resource stops, and the game of every player who is near one can crash. This is the same with every pack of own objects.

## Your own logo
1. Take the template from the folder `templates`, for example `gi0_flag.png`.
2. Draw your logo on it. Keep the name and the shape. More pixels in the same shape are fine too.
3. Put it into the folder `pictures` and restart the server. The game asks for exactly this name, in small letters. If yours is a little different, the server console says how to call it (FXServer 12078 and newer).

Show your own server or crew, not sponsors: Rockstar's rules for FiveM forbid advertising for other companies in the game.

![An example: the meet with the logo of an invented crew](../media/carmeet/own-logo.jpg)

| Picture | Where it is |
|---|---|
| `gi0_tent`, `gi0_tent_white`, `gi0_tent_red` | edge of the tents |
| `gi0_flag`, `gi0_flag_white`, `gi0_flag_red` | flags |
| `gi0_arch` | entrance arch |
| `gi0_wall` | photo wall |
| `gi0_screen` | LED wall |
| `gi0_dj` | front of the DJ desk |
| `gi0_barrier` | barriers |
| `gi0_table` | front of the tables |
| `gi0_rollup`, `gi0_rules` | roll-up banners |
| `gi0_sign_right`, `gi0_sign_left` | folding sign, front and back |
| `gi0_reserved` | parking sign |
| `gi0_spec` | info board beside a car |

The LED wall can also show a web page, for example your website or the list of the show cars: set `Config.ScreenPage` in `config.lua`. The page runs in the game of every player within 80 metres of a wall, for each on his own, and costs one small check every two seconds.

## All objects

![Every object with its name](../media/carmeet/objects.jpg)

### Show area
| Name | What it is | Size (m) | Triangles | KB |
|---|---|---|---|---|
| `gi0_podium_` + `white`, `red`, `blue`, `purple` | Round stage for a car, 6 m, with a ring of light | 6.0 x 6.0 x 0.2 | 2,176 | 502 |
| `gi0_show_floor` | Tiled floor for a car, 3 x 6 m | 3.1 x 6.1 x 0.02 | 1,304 | 462 |
| `gi0_show_ramp` | Ramp for one front wheel, use two | 0.4 x 1.1 x 0.3 | 150 | 96 |
| `gi0_spec_board` | Info board beside a car | 0.5 x 0.4 x 1.4 | 480 | 191 |
| `gi0_rope_post` | Chrome post | 0.3 x 0.3 x 1.0 | 742 | 128 |
| `gi0_rope_2m` | Chrome post with 2 m of red rope | 2.1 x 0.3 x 1.0 | 1,090 | 210 |
| `gi0_belt_post` | Black post | 0.4 x 0.4 x 1.0 | 382 | 119 |
| `gi0_belt_2m` | Black post with 2 m of belt | 2.1 x 0.4 x 1.0 | 398 | 131 |
| `gi0_carpet` | Red carpet, 1.5 x 6 m | 1.5 x 6.0 x 0.01 | 200 | 325 |

### Light
| Name | What it is | Size (m) | Triangles | KB |
|---|---|---|---|---|
| `gi0_light_tower` | Truss tower with four stage lights | 1.5 x 0.9 x 3.1 | 4,920 | 984 |
| `gi0_led_tube_` + `white`, `red`, `blue`, `purple`, `green`, `amber` | Standing light tube, 1.3 m | 0.2 x 0.2 x 1.3 | 344 | 44 |
| `gi0_led_bar_` + `white`, `red`, `blue`, `purple`, `green`, `amber` | The same tube lying down | 1.3 x 0.2 x 0.08 | 372 | 59 |
| `gi0_softbox` | Photo light on a stand | 1.0 x 1.0 x 2.1 | 348 | 112 |

### Entrance and signs
| Name | What it is | Size (m) | Triangles | KB |
|---|---|---|---|---|
| `gi0_entrance_arch` | Arch for cars, 7.6 m wide and 4.4 m high inside | 9.1 x 1.5 x 5.7 | 7,644 | 1209 |
| `gi0_barrier_banner` | Crowd barrier with a printed cover | 2.2 x 0.6 x 1.1 | 948 | 149 |
| `gi0_sign_arrow` | Folding sign with an arrow | 0.6 x 0.5 x 1.1 | 112 | 167 |
| `gi0_sign_reserved` | Parking sign: reserved, show cars only | 0.5 x 0.3 x 1.2 | 244 | 212 |
| `gi0_rollup_rules` | Roll-up banner with the rules of the meet | 0.9 x 0.2 x 2.1 | 88 | 300 |
| `gi0_rollup_meet` | Roll-up banner | 0.9 x 0.2 x 2.1 | 88 | 300 |
| `gi0_flag_` + `black`, `white`, `red` | Feather flag, 3.9 m | 1.0 x 0.4 x 3.9 | 1,326 | 232 |

### Stands and stage
| Name | What it is | Size (m) | Triangles | KB |
|---|---|---|---|---|
| `gi0_tent_` + `black`, `white`, `red` | Folding tent, 3 x 3 m | 3.0 x 3.0 x 3.1 | 4,128 | 1453 |
| `gi0_table` | Table with a printed cloth | 1.8 x 0.8 x 0.7 | 86 | 141 |
| `gi0_table_trophies` | The same with three trophies | 1.8 x 0.8 x 1.4 | 3,238 | 667 |
| `gi0_trophy_` + `gold`, `silver`, `bronze` | Trophy: first, second, third place | 0.3 x 0.2 x 0.4 | 1,026 | 315 |
| `gi0_photo_wall` | Photo wall, 4 x 2 m, with two lamps | 4.1 x 1.3 x 2.5 | 1,546 | 435 |
| `gi0_led_wall` | LED wall, 3.2 x 1.8 m | 3.2 x 1.4 x 2.3 | 4,610 | 389 |
| `gi0_dj_booth` | DJ desk with a lit front | 1.7 x 0.7 x 1.3 | 1,324 | 569 |
| `gi0_speaker` | Loudspeaker on a tripod | 0.9 x 0.9 x 2.0 | 432 | 409 |
| `gi0_cable_ramp` | Cable protector, cars drive over it | 0.9 x 0.5 x 0.07 | 76 | 130 |

### Car care
| Name | What it is | Size (m) | Triangles | KB |
|---|---|---|---|---|
| `gi0_wheel_rack` | Rack with four wheels | 1.5 x 0.4 x 1.6 | 6,974 | 1370 |
| `gi0_wheel` | Single wheel | 0.7 x 0.4 x 0.7 | 1,876 | 541 |
| `gi0_detail_cart` | Trolley with cleaning gear | 0.8 x 0.5 x 1.1 | 2,326 | 995 |
| `gi0_wash_buckets` | Two wash buckets on rollers | 0.8 x 0.3 x 0.4 | 1,668 | 595 |
| `gi0_pressure_washer` | Pressure washer | 0.5 x 0.4 x 1.1 | 1,404 | 1341 |

## How it was made
All shapes and graphics are our own, written as code with the help of AI and baked in Blender. Nothing is taken from another pack, and there are no real brands on anything.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Car meet]`, or email gi0rgi087gaming@gmail.com. All about it on our website, with questions and answers: [gi0rgi0gaming.com](https://gi0rgi0gaming.com/gh/car-meet).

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
Free for every server, also one with a store. Please don't sell the objects or upload them elsewhere as your own. The Lua files are MIT. See `LICENSE`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
