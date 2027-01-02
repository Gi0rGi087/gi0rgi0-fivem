# gi0rgi0_roofsign: Roof Sign, a lit sign with your own words on the roof of any car

**Works on Qbox, QBCore and ESX, and without a framework.** The script finds out by itself which one your server runs.

TAXI. PIZZA. JUST MARRIED. Or what you like. Get into a car, type `/roofsign`, and every letter appears on its roof while you write.

![PIZZA on the roof of a small white car, in the evening](../media/roofsign/pizza.jpg)

- **Any car with a roof, nothing to set up.** The script measures the roof itself, so there is no list of cars to keep. We measured the roofs of all 650 cars of the game: it finds a place on 626. The others have none: roadsters, buggies, tractors, karts.
- **Your words, in one or two lines.** Three shapes, eight colours for the sign and eight for the letters. The letters get as large as the text allows, with accents, Greek and Cyrillic, a heart and a star.
- **Or one command:** `/roofsign taxi` puts a ready sign on, once more takes it off. TAXI, PIZZA, DRIVING SCHOOL, DELIVERY, SECURITY and JUST MARRIED are there in the language of your server, and you add your own.
- **It has a light, and the light has a switch.** A taxi that is free has it lit. Your taxi script can switch it too.
- **You read it from 30 metres,** by day and at night.
- **All players see the same,** also those who join later.
- **The sign belongs to the car.** The server knows it by the number plate: when the car comes out of the garage, the sign is back. No database.
- **No framework needed.** On Qbox, QBCore and ESX the job can decide who may use it.
- **Easy on the server and on everybody's PC.** While no car has a sign, nothing runs in a player's game. The server has one short look every two seconds at who sits at a wheel, as soon as there is a sign to remember. With 27 signs side by side in front of the camera our test PC had 144 FPS, without them 156.

| | |
|---|---|
| ![The panel, and the sign that shows every letter](../media/roofsign/panel.jpg) | ![Three taxis at night, their signs are lit](../media/roofsign/taxi.jpg) |
| ![Two pictures of a white limousine: JUST MARRIED, and later JUST DIVORCED](../media/roofsign/married.jpg) | ![DRIVING SCHOOL, and the car stands on the bonnet of a police car](../media/roofsign/school.jpg) |
| ![The same sign dark and lit](../media/roofsign/light.jpg) | ![27 cars with signs, each one says something else](../media/roofsign/street.jpg) |

It speaks the language of your txAdmin: English, French, German, Spanish, Portuguese, Italian, Dutch, Polish and Turkish.

Version 1.0.0. Tested in the game on Qbox, QBCore and ESX (GTA V Legacy, FXServer 38435): the panel, the commands and the light, words that belong to a job, with the job and without it, the garage, the script started again while cars with signs stand there, and a car that burns out. On Qbox also the three signs on 37 cars, small, low and tall, by day and at night, from 3 to 30 metres, at 180 km/h and in a jump, a convertible that opens and closes, and the roofs of all 650 cars. About 1,500 automatic tests check the rest: the rules of the server on Qbox, QBCore and ESX, the panel in a browser at six screen sizes, several players who do anything at any moment, and players who join later. Made for GTA V Legacy. If you find an issue with an add-on car, or with loads of players at the same time, tell us and we'll adjust it.

## Install
1. Download `gi0rgi0_roofsign-1.0.0.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page and put the `gi0rgi0_roofsign` folder in your server's `resources` folder. Keep the name of the folder.
2. Add `ensure gi0rgi0_roofsign` to `server.cfg`.
3. Restart the server. It needs OneSync. With txAdmin that is on, unless you have switched it off.

Then get into a car and type `/roofsign`.

## What to type

| Command | What happens |
|---|---|
| `/roofsign` | opens the panel: shape, words, colours, light. The car has to stand |
| `/roofsign taxi` | a ready sign. Once more, and it is off. The others: `pizza`, `school`, `delivery`, `security`, `married`, and yours |
| `/roofsign hot dogs` | your own words, in the shape and the colours that you had last. The same words once more, and the sign is off. `/roofsign hot dogs \| 24 hours` says where the second line begins |
| `/roofsign light` | the light goes off, and on again |
| `/roofsign off` | takes the sign off |

Only the driver can do that. Everything but the panel also works while he drives.

The panel and the light can have a key each. There is none to begin with: you choose them with `Config.Key` and `Config.LightKey`, or every player for himself in the GTA settings, Key Bindings, FiveM.

In the panel you need no mouse: Enter goes to the next line and then to the button, Tab and the arrow keys reach everything else, Esc closes. The words of a line are marked when you come to it, so you simply type over them.

## Who may use it
Without a change: everybody at the wheel of a car.

| You want | Do this |
|---|---|
| only some jobs | `Config.Everyone = false`, and the jobs with their lowest grade in `Config.Jobs` |
| also people without such a job, or you have no framework | `add_ace group.drivers roofsign.use allow` in `server.cfg` |
| words that only some jobs may write | `Config.OnlyFor`. As it comes, POLICE and AMBULANCE in nine languages, SHERIFF and a few more belong to those jobs, and to your staff |
| staff who are not admins with all commands | `add_ace group.mod roofsign.staff allow` in `server.cfg`. On QBCore the rank "admin" needs a line of its own: `add_ace qbcore.admin roofsign.staff allow` |

If the group is new, it needs its people too, one line for each in `server.cfg`: `add_principal identifier.fivem:1234567 group.drivers`.

**You are staff yourself.** An admin who may use all commands may put a sign on whatever his job is, and may write POLICE. So test your rules with a player who is no admin. Only the forbidden words hold for everybody.

Whoever sits at the wheel may always switch the light and take the sign off, whoever has put it there. Nobody can do anything while he is dead, in last stand or handcuffed.

## For your staff
- `/roofsign clear` takes the signs off all cars, `/roofsign clear 50` those within 50 metres. They do not come back out of the garage either. In the server console: `roofsign` lists them, `roofsign clear` takes them away. For all other players `/roofsign clear` takes only their own sign off.
- **The server console names the writer of every sign:** `Morgan (3) put a sign on 46EEK572: HOT / DOGS`.
- **Words that nobody may write:** `Config.BadWords`. It also finds `F.U C K`, `FUCK1NG`, `F*CK` and `F♥CK`, and leaves SHIITAKE and SCUNTHORPE alone. The list that comes with it has the worst swear words and words of hate, most of them English. No list finds everything: add what your server does not want to read, in its language.

## Settings
All in `config.lua`, each with a line that explains it: command, keys, language, who may use it, words that are not allowed, how many days the server remembers a sign, how bright it is at night. If something in it cannot be used, the server console has a line that says what.

**Your own ready signs:**

```lua
Config.Signs = {
    burger = { 'BURGERS', '24 HOURS', shape = 'wedge', colour = 'yellow', letters = 'red' },
    pizza = false,                                     -- ours, taken away
}
```

They stand first in the panel, and `/roofsign burger` puts this one on. Shapes: `'classic'`, `'wedge'`, `'wide'`. Colours: `'white'`, `'yellow'`, `'orange'`, `'red'`, `'pink'`, `'green'`, `'blue'`, `'black'`.

**Other words or another language:** `texts.lua`. Copy a block, change the two letters to those of txAdmin and translate it. Leave `%s` and `%d` as they are, the command or a number comes there. You are welcome to send it to us. A ready sign whose word is too long for its shape in your language gets the light box or a second line. If that does not help, the English word stands there, and the server console says so.

## For your other scripts
On the server, with the car as an entity:

```lua
exports.gi0rgi0_roofsign:Put(car, 'taxi')                                                              -- a ready sign
exports.gi0rgi0_roofsign:Put(car, { 'HOT', 'DOGS' }, { shape = 'wedge', colour = 'red', letters = 'white' })      -- your own words
exports.gi0rgi0_roofsign:Light(car, false)             -- a customer gets in: the light goes off. true = on
local sign = exports.gi0rgi0_roofsign:Get(car)         -- { shape = 'wedge', lines = { 'HOT', 'DOGS' }, colour = 'red', letters = 'white', light = false }, or nothing
exports.gi0rgi0_roofsign:Remove(car)
```

- **Put** wants the name of a ready sign, a text, or two lines of at most 24 letters each, fewer if they are wide. The last part can be left out: `shape`, `colour`, `letters`, `light` (`false` = dark) and `remember` (`true` = the server knows the sign again by the number plate, as if a player had put it there). It returns `true`, or `false` and the reason: `'no_car'`, `'no_roof'` (a motorbike, a boat), `'too_long'`, `'empty'` or `'bad_word'`. The server cannot see roofs: on a roadster it returns `true`, and nobody sees a sign.
- **Light** and **Remove** return `false` if the car has no sign.
- Rights do not count here, the forbidden words do.

An event tells you about every change:

```lua
AddEventHandler('gi0rgi0_roofsign:changed', function(net, what, player, sign)
    print(net, what, player, sign and table.concat(sign.lines, ' / '))
end)
```

`net` is the network number of the car. `what` is `'put'`, `'write'` (another sign in its place, `sign.light` says whether it is lit), `'on'`, `'off'` (only the light has changed), `'remove'`, `'gone'` (the car is deleted or burnt out) or `'back'` (the car has come out of the garage). `player` 0 is a script or the server. Use `AddEventHandler` as shown and not `RegisterNetEvent`, or players could send it too.

**Your own framework?** `bridge.lua` asks for the job of a player. It is short, and you can change it.

## Good to know
- Near a player eight different signs of each shape can be read at the same time. Equal ones count as one, so a street full of taxis is no problem. A ninth one shows plain plastic until he comes nearer, like three on the picture with the 27 cars.
- On a convertible the sign disappears while the roof is open.
- The sign stands about 40 centimetres behind the driver's seat, in the middle. A [Roof Siren](https://github.com/Gi0rGi087/gi0rgi0-fivem/tree/main/gi0rgi0_roofsiren) of ours has room beside it.
- The taxi of the game often has a sign or a long board of its own on the roof. That is an extra of this car, and ours does not see it: both would stand in the same place. Switch that extra off, or put our sign on any other car.
- You can start the script again while everybody drives. All signs are back within a second, on every car that is still there.
- The server knows a car by plate and model. The same plate on another model is another car and does not get the sign. Two cars of the same model with the same plate are one car for it.
- It remembers up to 10 cars of each player and 5,000 altogether. When a player puts a sign on an eleventh car, the server forgets the one of his cars that it has not seen for the longest time. The sign on that car stays until the garage.
- The sign has capital letters only. If a letter is missing, the panel says so.
- Rockstar's rules for FiveM forbid advertising for real companies in the game. That is true for roof signs as well.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Roof Sign]`, or email gi0rgi087gaming@gmail.com. All about it on our website, with questions and answers: [gi0rgi0gaming.com](https://gi0rgi0gaming.com/gh/roof-sign).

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
The code is MIT. The signs (the 3D objects in `stream`) are free on every server and in your own maps, but not for resale. Both stand in `LICENSE`. The letters come from the font Roboto and are under the SIL Open Font License, see `LETTERS-LICENSE.txt`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
