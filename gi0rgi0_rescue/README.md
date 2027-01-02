# gi0rgi0_rescue: he is trapped in his car, and somebody has to get him out by hand

**Works on Qbox, QBCore and ESX.** The script finds out by itself which one your server runs.

A hard crash. The driver sits in a smoking car and cannot open the door. He beats against the window, and everybody near hears it. Whoever stops takes the emergency hammer, breaks the window in three hits and pulls him out.

- **Everything is seen:** the fist at the window, the hammer in his hand, the glass that breaks, the door that opens, the driver who is pulled out in the helper's arms.
- **Only after a really hard crash.** 90 km/h have to be lost at one blow. Kerbs, jumps and small bumps never count, and nobody is trapped more than once in 20 minutes.
- **It never keeps anybody.** The driver can always get out by himself: after 15 seconds when nobody is near, after 45 when somebody could help. Under water, in a fire, or when somebody aims at him, at once.
- **Your belt script decides first.** Whoever it throws through the windscreen lies on the road as before, and is not trapped. Whoever stays in his seat is, with a belt or without one.
- **Unconscious drivers too.** If your ambulance script says that he is down, somebody pulls him out and can drag him up to 15 metres away from the car. Reviving him stays with your ambulance script. ESX's own `esx_death` wakes him beside his car, so there nobody is left to pull out.
- **It works however the car lies:** on its wheels, on its roof, on its side, at a wall. If the window is broken already, the helper bends the door open.
- **Everybody can help,** or only the jobs that you choose, with an item or without one.
- **For Qbox, QBCore and ESX.** No database, no library.
- **Nothing runs while nobody is trapped,** apart from a look at the speed of your own car.

It speaks the language of your txAdmin: English, French, German, Spanish, Portuguese, Italian, Dutch, Polish and Turkish.

Version 1.0.0. Tested in the game on Qbox, QBCore and ESX with GTA V Legacy. If you find an issue with loads of players at the same time, tell us and we'll adjust it.

## The first question for you: robbers
Robbers crash most. Should a robber be trapped in front of the police? By default he is not: while a police siren is on within 100 metres nobody is trapped, and whoever is trapped can get out at once when a police car comes near. If you want it the other way round, write `Config.Chase = true`.

An ambulance or a fire engine with its siren on comes to help, so it lets nobody out. The three of the game are known. An addon vehicle is known by whoever drives it: his job is an ambulance job, or stands in `Config.Jobs` and is no police. If your medics drive one without such a job, or you have no framework, write the name of its model into `Config.HelpCars`.

## Install
1. Download `gi0rgi0_rescue-1.0.0.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page and put the `gi0rgi0_rescue` folder in your server's `resources` folder. Keep the name of the folder.
2. Add `ensure gi0rgi0_rescue` to `server.cfg`.
3. Restart the server. It needs OneSync. With txAdmin that is on, unless you have switched it off.

Then type `/trapped test`: a crashed car with a driver of the game stands ahead of you, and you can help him. `/trapped test asleep` is the same with an unconscious one.

## What to press

| Who | What |
|---|---|
| the driver | E calls for help: his fist beats against the window, and a mark stands over his car for five seconds. G, held for two seconds, frees him when his time is up. The seconds stand in the corner of the screen |
| the helper | E at the window. A ring closes three times: press E when it is closed. Then hold E to pull him out: he comes as long as you hold it. Whoever walks away stops |
| whoever drags somebody | the keys for walking, E lets him go |

If the car lies on its side, the way in is the windscreen, and the driver comes out there too. Two people can help at the same time, one at each side.

## Settings
Everything stands in `config.lua`, each with a line that explains it: how hard a crash has to be, how often, who can help, the item, how long the driver waits, which cars and which places are left out, the command and the language.

**Who can help:** with `Config.Everyone = false` only the jobs in `Config.Jobs`, and whoever has a permission: `add_ace group.firefighter rescue.help allow` in `server.cfg`. The group needs its people too, one line for each: `add_principal identifier.fivem:1234567 group.firefighter`. This works without a framework.

**An item:** `Config.Item = 'emergency_hammer'`, or any other name that your inventory knows. You have to add it to your inventory yourself. It is needed to break glass and not used up. A door is bent open without it.

**How long an unconscious driver waits:** `Config.Unconscious`, 45 seconds. If your ambulance needs longer to get there, write a higher number, up to 900. If somebody is at his car by then, he stays a little longer. Whoever is awake is never held for more than three minutes.

**Races:** put your race track into `Config.NotHere`, or let your race script say so, see below.

**Staff** are your admins who may use all commands. For others, one line in `server.cfg`: `add_ace group.mod rescue.staff allow`. On QBCore the rank "admin" needs a line of its own: `add_ace qbcore.admin rescue.staff allow`. `/trapped me` traps you, `/trapped 12` player 12, `/trapped off` lets everybody out.

**Other words or another language:** `texts.lua`. Copy a block, change the two letters to those of txAdmin and translate it. Leave `%d` and `%s` as they are, a number and the command come there. You are welcome to send it to us.

## For your other scripts
On the server:

```lua
exports.gi0rgi0_rescue:Pause(player, true)                 -- he is in a race or in a robbery: no crash traps him until you say false
exports.gi0rgi0_rescue:Pause(player, false)
local ok, why = exports.gi0rgi0_rescue:Trap(player)        -- traps him, whatever has happened
if exports.gi0rgi0_rescue:IsTrapped(player) then
    exports.gi0rgi0_rescue:Free(player)                    -- it is over, he can get out as always
end
```

If **Trap** cannot do it, it returns `false` and why: `'no_player'`, `'no_driver'` (he does not sit at the wheel of a car) or `'already'`. `TrapCar(vehicle, asleep)` does the same with a person of the game at the wheel, for a mission. `vehicle` is the car as the server knows it, `asleep` is `true` for an unconscious driver. It is over by itself after three minutes, with an unconscious driver after `Config.Unconscious`, also in a mission. Then you can call `TrapCar` again.

Two events tell you what happens:

```lua
AddEventHandler('gi0rgi0_rescue:began', function(driver, vehicle)
    print(driver, vehicle)                -- vehicle: the network number of the car. driver: 0 = a person of the game
end)
AddEventHandler('gi0rgi0_rescue:out', function(driver, helper, seconds, how)
    print(driver, helper, seconds, how)   -- helper: 0 = nobody. how: 'pulled', 'self', 'water', 'fire', 'left_car', 'moved', 'gone', 'left', 'nobody', 'time' or 'staff'
end)
```

Use `AddEventHandler` as shown and not `RegisterNetEvent`, or players could send them too.

**Do you want to pay the helper?** Then only for `'pulled'`, only when `driver` is not 0, and with a limit for each day. Otherwise two friends crash into a wall all evening.

**Your own framework?** `bridge.lua` asks for the job of a player. It is short, and you can change it.

## Good to know
- The driver keeps his camera, phone, radio, voice, chat and inventory. Only driving, weapons and the door are taken from him, in every moment anew. So nothing stays behind if another script takes him out, or if this one is stopped.
- Whoever has driven into somebody, stops within twelve metres of him and has trapped him that way cannot do it again for six hours. If he drives on, the 20 minutes protect the other one.
- F at the door pulls a driver out of his car in the game. Not this one: as long as he is trapped, the key does nothing at his seat.
- Dead people, people who may not help and staff whom nobody can see do not count as somebody who could help.
- While he sits there the broken engine does not catch fire, and the car does not explode by itself. For that an engine that is nearly dead gets a third of its health back, and keeps it. If the car burns all the same, he gets out at once.
- A person who is awake is never dragged. That would be a kidnapping with one key.
- An unconscious driver to whom nobody comes stays in his seat after his time, and your ambulance script goes on as if this one were not there.
- Motorbikes, open cars, police and rescue cars, cars without doors and convertibles with their roof down are left out. Passengers are never trapped.
- Every player's own game notices his crash. Whoever changes his game can trap only himself.
- Every other damage to the car is that of your server. If a script makes cars that nothing can hurt, nobody is trapped in them.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Get Him Out]`, or email gi0rgi087gaming@gmail.com.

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
The code is MIT. The hammer in `stream`, the sounds in `html/sounds` and the pictures are free on every server, but not for resale. Both stand in `LICENSE`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
