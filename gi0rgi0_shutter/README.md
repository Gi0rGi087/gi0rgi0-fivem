# gi0rgi0_shutter: a steel roller shutter that players pull down by hand

**Works on Qbox, QBCore and ESX, and without a framework.** The script finds out by itself which one your server runs.

One key in front of the shop. He reaches up, takes the rail with both hands and pulls the shutter down behind him or in front of him. It rattles, lands with a bang, and the shop is shut. On the steel stands your own picture.

- **You see him do it.** The rail comes down with his hands. He pushes it up over his head again, from inside or from outside.
- **You hear it.** By hand the slats rattle as long and as fast as the rail moves, and it lands with a bang. If it closes by itself, a motor runs.
- **Your own picture on it:** the name of the shop, a colour, a picture file, or all of them. It is painted on the slats and worn like the steel below. Two graffiti are in the folder already.
- **Shut means shut:** nobody walks in, no car drives in. Open means free, for a truck too.
- **Nobody gets caught.** If a player, an NPC or a car is under it, it stops above him and goes up again.
- **It fits itself.** You look at the opening, and a see-through shutter measures it: from 1.2 to 8 metres wide and from 1.8 to 5 metres high.
- **Opening hours,** if you like: it opens and closes by itself, by the hour of the game or by the real clock.
- **You say who may use it,** for each shutter: everybody, jobs and gangs from a grade on, or only staff. Whoever is inside can always get out, unless you switch that off.
- **No framework needed, no database, no library, no item.** On Qbox, QBCore and ESX the job counts. ox_target and qb-target are used if they are there.
- **All players see the same,** also those who join later. After a restart everything hangs as it did, open or shut.
- **Easy on your server.** While no shutter hangs, nothing runs. With twelve of them in sight, our test PC showed 153 FPS instead of 167, and 147 while all twelve moved.

It speaks the language of your txAdmin: English, French, German, Spanish, Portuguese, Italian, Dutch, Polish and Turkish.

Version 1.0.3. Tested in the game on Qbox, QBCore and ESX, most of it with version 1.0.0 (GTA V Legacy, FXServer 38435), with ox_target, with qb-target and without either. On all three: the key, a player, an NPC, somebody who lies there and a car under it, a real shop with command and panel, from the street and from inside, and who may use it (jobs, grades, staff, from inside only, in handcuffs). On Qbox also: all eight sounds in full length and from up to 24 metres, bare steel, colours, names and own pictures by day and at night, a car and a truck against a closed one, a truck through an open one, opening hours, two more shops, twelve at once, a restart of the script while he stands there, and a way of 1.2 kilometres and back. How a door is measured was new in 1.0.1 and was tested on ESX: six doors, each from three places in the street and from two inside. More than 1,000 automatic tests check the rest, also what 1.0.2 repairs: the rules of the server on Qbox, QBCore and ESX, three players who do anything at any moment, players who join while it moves, and the panel in a browser at several screen sizes. If you find an issue with loads of players at the same time, tell us and we'll adjust it.

## Install
1. Download `gi0rgi0_shutter-1.0.3.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page and put the `gi0rgi0_shutter` folder in your server's `resources` folder. Keep the name of the folder.
2. Add `ensure gi0rgi0_shutter` to `server.cfg`.
3. Restart the server. It needs OneSync. With txAdmin that is on, unless you have switched it off.

Then stand in front of an opening and type `/shutter`.

## What to press

| Where | What |
|---|---|
| at a shutter | E pulls it down or pushes it up. A hint in the corner of the screen says so. If ox_target or qb-target runs on your server, the target eye offers the same: look at the box, at a rail or at the ground between them. `Config.Target` switches one of the two off |
| anywhere, as staff | `/shutter` puts one up, or opens the settings of the one that you stand at |

## Put one up
Staff are your admins who may use all commands. For others, one line in `server.cfg`: `add_ace group.mod shutter.staff allow`. On QBCore the rank "admin" needs a line of its own: `add_ace qbcore.admin shutter.staff allow`.

1. **The place.** `/shutter` shows a see-through shutter in the opening that you look at. If you stand in the shop, it hangs at the same place as from the street. The keys stand at the bottom of the screen.

| Keys | What happens |
|---|---|
| look around | it goes to the opening that you look at, and fits itself |
| arrow keys | move it: one tap is a centimetre, longer is faster |
| Ctrl and arrow keys | wider, narrower, higher, lower |
| Shift and arrow up, down | the whole shutter up or down |
| mouse wheel | turn it, with Shift only a little |
| Space | it fits itself again |
| G | between the sides of the opening, or before the wall |
| Enter | the place is right |
| Backspace or Esc | stop |

If the see-through shutter does not sit in the opening, look at it from the other side, or set it with the keys.

2. **The panel.** Colour, picture, name of the shop, who may use it, opening hours. The shutter in front of you shows everything at once. Then "Put it up".
3. **Inside and outside.** The picture looks to the street, and the side behind it is inside: from there everybody can push the shutter up. The script finds out by itself on which side the shop is. At a gate in a yard there is no shop on either side: there the picture looks at you. The panel says on which side you stand, and "Turn it round" changes it.

`/shutter` at a shutter that hangs already opens the same panel: change it, give it another place or take it away.

In the server console `shutter` lists all of them, and `shutter remove 3` takes one away.

## Your own pictures
Put a PNG, JPG, WebP or GIF file into the folder `pictures` and restart the script (`ensure gi0rgi0_shutter`) or the server. Then it is one of the tiles in the panel. This needs FXServer 12078 (December 2024) or newer.

- **A picture without a transparent edge** covers the whole shutter. What does not fit is cut off at the sides or at the top and bottom, so keep words away from the edge. A garage door is about twice as wide as high, a shop door about as wide as high.
- **A drawing or a logo with a transparent edge** stands in the middle, as large as it can be, and the steel or the colour shows around it.
- About 1500 pixels wide is enough. A GIF stands still.
- The name of the file: letters, numbers, `-` and `_`. The game cannot load a file with a space or an accent in its name. If a picture cannot be used, the server console says why when the script starts.

The six shutters nearest to a player show their pictures, up to 90 metres away. Others are bare steel until he comes nearer.

## Settings
Four things stand in `config.lua`, each with a line that explains it: the command, the language, whether the target eye is used, and how many shutters may hang on the server (100). The fifth is for servers in another time zone, if you use opening hours by the real clock. Everything else stands in the panel.

**No framework?** Then "Jobs" in the panel means a permission: write any word without a space there, for example `baker`, and in `server.cfg` `add_ace group.bakers shutter.baker allow`. The group needs its people too, one line for each: `add_principal identifier.fivem:1234567 group.bakers`. This works on Qbox, QBCore and ESX as well, beside the jobs.

**Other words or another language:** `texts.lua`. Copy a block, change the two letters to those of txAdmin and translate it. Leave `%.2f` as it is, a number comes there. You are welcome to send it to us.

## For your other scripts
On the server. A shutter has a number, and a name if you write one in the panel. Both work:

```lua
exports.gi0rgi0_shutter:Close('jewel store')               -- it comes down by itself, and everybody hears it
exports.gi0rgi0_shutter:Open('jewel store')
local shutter = exports.gi0rgi0_shutter:Get('jewel store') -- shutter.shut, shutter.moving, shutter.x, .y, .z, .text, .who and more
for _, one in ipairs(exports.gi0rgi0_shutter:List()) do
    print(one.id, one.name, one.shut)
end
```

**Open** and **Close** return `true`, and **Get** the shutter. If there is no such one, all three return `false` and `'gone'`. Rights do not count here.

An event tells you about every change:

```lua
AddEventHandler('gi0rgi0_shutter:changed', function(number, what, player, name)
    print(number, what, player, name)     -- what: 'open', 'shut', 'blocked', 'put', 'change' or 'remove'. player: 0 = no player
end)
```

`'open'` and `'shut'` come when it has arrived, `'blocked'` when somebody or something was under it. `player` is who did it, or who stood under it. It is 0 for a script, the console, the opening hours, an NPC or a car. Use `AddEventHandler` as shown and not `RegisterNetEvent`, or players could send it too.

**Your own framework?** `bridge.lua` asks for the job of a player. It is short, and you can change it.

## Good to know
- A weapon in his hand goes away before he takes hold of it, also one of ox_inventory. He takes it out again himself.
- It hangs in the world like any object, also in front of a door of the game. That door behaves as before.
- NPCs do not know that a shop is shut. They stop at the shutter, on foot and by car, but they do not look for another way.
- With opening hours it does not come down while a car stands in the opening. It tries again until the car is gone. If somebody pushes it up after that, it stays open until the next evening.
- Cars and NPCs that a script creates for each player alone (not networked) do not stop it, because the server cannot see them.
- It has no key as an item, and nobody can break it open. A robbery script can open it, see above.
- The list of your shutters lies in the folder `db` of your server, beside `resources`. If you move the server, copy that folder too.
- The hour of the game is a matter of the players' games, so the script asks a few of them. While nobody is on the server, the opening hours by the hour of the game wait.
- A shutter hangs in every routing bucket, so players in other "dimensions" see it too.
- Rockstar's rules for FiveM forbid advertising for real companies in the game. That is true for shutters as well.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Roller Shutter]`, or email gi0rgi087gaming@gmail.com. All about it on our website, with questions and answers: [gi0rgi0gaming.com](https://gi0rgi0gaming.com/gh/roller-shutter).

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
The code is MIT. The shutter (the 3D objects and movements in `stream`, the sounds in `html/sounds`) and the two graffiti are free on every server and in your own maps, but not for resale. Both stand in `LICENSE`. The letters on the shutters are the font Bungee, under the SIL Open Font License, see `FONT-LICENSE.txt`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
