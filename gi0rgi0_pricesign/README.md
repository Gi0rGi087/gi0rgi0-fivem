# gi0rgi0_pricesign — Price Sign: a sign at every petrol station that shows what the pumps charge

**Works on Qbox, QBCore and ESX, and without a framework.** The script finds out by itself which one your server runs.

A tall LED sign stands at each of the 27 petrol stations of the map. It takes the price from the petrol script that you already have, and players read it from the road before they stop.

![The sign at a petrol station in the evening](../media/pricesign/evening.jpg)

- **It works with your petrol script.** ox_fuel, qb-fuel, LegacyFuel, cc-fuel, ps-fuel, cdn-fuel, lc_fuel, mnr_fuel and pixel-fuelco are read without any setting. Others can tell the signs their prices.
- **With these nine the sign never says anything other than what the pumps charge.** Where the pumps have one price for everything, the sign shows that one. Beside a petrol script that we cannot read, nobody can change a price: see "Your petrol script".
- **One more line in your petrol script, and every station can have a price of its own.** Somebody sets it at the sign, or the prices move by themselves (`Config.Market`). The pumps charge what the sign says, and it can be cheaper at the next station.
- **You change a price at the sign.** No menu: the camera goes in front of it, one line blinks, and the digits go up and down while you hold a key. Everybody sees them run to the new price at the same moment.
- **Prices that move by themselves, if you want it** (`Config.Market`): a little up or down every half hour, at every station in another way.
- **Up to four lines:** regular, plus, premium, diesel, electric and kerosene, in red, green, amber or white, with your own names if you like.
- **Two sizes,** 5.9 metres and half of that, readable from both sides. On our test PC the digits of the tall one could be read 120 metres away, by day and at night. At the top stands our picture, your own name, or a picture of yours.
- **No framework needed, no database, no item.** On Qbox, QBCore and ESX a job can decide who changes the prices. ox_target and qb-target are used if they are there.
- **Easy on your server.** The picture of a sign is drawn only when a price changes. While no sign is near, the script looks around once a second and does nothing else. On our test PC the game drew 182 pictures a second without a sign, 177 with eight of them in sight, and 174 while their digits ran.

| | |
|---|---|
| ![Somebody changes a price at the sign](../media/pricesign/change.jpg) | ![Nine of the 27 petrol stations, each with its own prices](../media/pricesign/map.jpg) |
| ![The same sign in the city at night](../media/pricesign/night.jpg) | ![Our picture at the top, and three names of owners](../media/pricesign/names.jpg) |

In the pictures no petrol script runs. Then the signs show the four lines of `Config.Lines`, and the stations were given different prices. With ox_fuel as it is installed every sign shows one line, REGULAR 10.00. With the line from "Your petrol script" it shows three, at first the same ones everywhere: REGULAR 10.00, PLUS 11.45 and DIESEL 9.22. ELECTRIC is there only if your petrol script sells electricity.

It speaks the language of your txAdmin: English, French, German, Spanish, Portuguese, Italian, Dutch, Polish and Turkish.

Version 1.0.1. Tested in the game on Qbox, QBCore and ESX on 24 December 2026, with version 1.0.0 (GTA V Legacy). On all three: changing a price at the sign and with the command, putting a sign up and packing it up, jobs and their grades, the script stopped and started again, a petrol script that it cannot read, and a sign far from all stations. On Qbox (FXServer 38435, ox_target) also all 27 signs at their petrol stations, a tour of the whole map, turning, both sizes, handcuffs, a name and a picture of an owner at the top, the digits from 5 to 120 metres by day and at night, and three cars that were filled up with ox_fuel for the price on the sign. On QBCore with qb-target the sign shows the price of qb-fuel, and handcuffs count there too. More than 1,000 automatic tests check the rest, also what 1.0.1 repairs: the rules of the server on Qbox, QBCore and ESX, several players at once, and the petrol scripts named here with their own code, in the version of December 2026. Made for GTA V Legacy. In the game we used the pumps of ox_fuel. If you find an issue with the pumps of another petrol script, or with loads of players at the same time, tell us and we'll adjust it.

## Install
1. Download `gi0rgi0_pricesign-1.0.1.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page and put the `gi0rgi0_pricesign` folder in your server's `resources` folder. Keep the name of the folder.
2. Add `ensure gi0rgi0_pricesign` to `server.cfg`, above the line that starts your petrol script. Is that one started with a whole folder, for example `ensure [ox]`? Then above that line.
3. Restart the server. It needs OneSync. With txAdmin that is on, unless you have switched it off.

The server console then says which petrol script it has found, and `pricesign` in the console lists every station with its prices.

## Your petrol script

| Petrol script | The signs show | With the line below |
|---|---|---|
| ox_fuel (Qbox has it), LegacyFuel, cc-fuel, ps-fuel | its one price | every kind of petrol and every station can have a price of its own |
| qb-fuel (QBCore has it) | its one price | the same, but it needs a second line |
| cdn-fuel | its price, and the one for electric cars. If players own the stations: the price of every owner | the same, also at its chargers. Not needed if players own the stations |
| lc_fuel, also with lc_gas_stations | its prices for every kind that has a line in `Config.Lines`, also those of every owner. Premium has none at first. Of its two prices for electricity: the one for fast charging | not needed |
| pixel-fuelco | the price of every station | not needed |
| mnr_fuel | its one price | not possible |
| no petrol script | the prices from `Config.Lines` | not needed |

The new price of an owner is on the sign after 30 seconds at the latest.

**A petrol script that is not in this list.** We cannot read its prices. The signs show `Config.Lines`, and nobody can change a price: not at the sign, not with a command, and `Config.Market` does not move them, because the pumps would not charge it. The server console says so at the start and names the script. So write the price of your pumps into `Config.Lines`.

- Is it one from the list with another name? Write that name into `config.lua`: `Config.Petrol = 'my_fuel'`.
- Is it no petrol script at all? Write `Config.Petrol = false`. We take everything for one that has fuel, petrol, gasoline or gas station in its name.
- Can its maker or you change it? See "For your other scripts".

**The line.** Open `fxmanifest.lua` in the folder of your petrol script and write this at the end:

```lua
shared_script '@gi0rgi0_pricesign/pump.lua'
```

Restart the server. From now on the petrol script asks the sign for the price whenever somebody fills up. No other file of it changes. Where no station is near, and while our script does not run, it charges its own price.

Regular then costs what your petrol script says. The other kinds stand to it as in `Config.Lines`: if diesel is a tenth cheaper there, it is a tenth cheaper at your stations. A sports car takes plus and a truck takes diesel, see `Config.Takes`. All stations begin with the same prices. They differ as soon as somebody changes one, or with `Config.Market`.

**qb-fuel** works out the money on the server, so it needs a second line. In its file `server/main.lua`, replace the first of these two with the second:

```lua
local finalPrice = litres * Config.FuelPrice
local finalPrice = math.ceil(litres * (GetResourceState('gi0rgi0_pricesign') == 'started' and exports.gi0rgi0_pricesign:Price(src) or Config.FuelPrice))
```

What a vehicle takes, its server hears from the game of the player, and so it is with the litres of qb-fuel.

**Whole dollars.** ox_fuel knows no cents. 10 litres at 1.79 are 17.90, and the player pays 18.

## Who may do what
Without a change: your admins put signs up and change prices, nobody else.

| You want | Do this |
|---|---|
| players with a job may change the prices, at every station | `Config.Jobs = { mechanic = 3 }` in `config.lua`. The number is the lowest grade |
| people without such a job, or you have no framework | `add_ace group.petrol pricesign.use allow` in `server.cfg` |
| staff who are not admins with all commands | `add_ace group.mod pricesign.staff allow` in `server.cfg`. On QBCore the rank "admin" needs a line of its own: `add_ace qbcore.admin pricesign.staff allow` |

If the group is new, it needs its people too, one line for each in `server.cfg`: `add_principal identifier.fivem:1234567 group.petrol`.

At a sign a price can go from 0.7 times to 1.5 times the normal one (`Config.Least`, `Config.Most`). Nobody can do anything at a sign while he is dead, in last stand, handcuffed or in a vehicle. The server console writes down who has changed which price.

## What to press

| Where | Keys |
|---|---|
| at a sign | E changes the prices. Staff hold G to pack it up. With a target script both are in its list: look at a line of prices or at a post. A sign with only one line has it 4 metres up, so stand about 3 metres away |
| while you change a price | left and right arrow keys or the mouse wheel: the price, faster the longer you hold. Up and down: another line. G: the normal price. Enter: done. Backspace or Esc: all stays as it was |
| while you carry a sign | look where it should stand, turn it with the mouse wheel or the left and right arrow keys, G makes it tall or small, Enter puts it up, Backspace or Esc stops. It is red where it cannot stand |

## For your staff

| Command | What it does |
|---|---|
| `/pricesign`, `/pricesign small` | puts up a tall or a small sign |
| `/pricesign set diesel 1.55` | a price at the station where you stand. With the id of a station or `all` behind it: there, or everywhere. Without a price: the normal one again |
| `/pricesign reset` | all prices are the normal ones again |
| `/pricesign clear` | takes away the signs that staff have put up. Those from the start that somebody has packed up stand again |
| `/pricesign clear 50` | takes away every sign within 50 metres |

In the server console it is `pricesign`, without the slash. Alone it lists all stations with their ids and prices.

Signs and prices stay after a restart. A sign more than 90 metres away from all stations makes a station of its own, with its own prices. It goes with its last sign.

A pump belongs to the nearest station or sign within 90 metres. A station keeps its prices when you pack its sign up, so its pumps go on charging them.

## Settings
All in `config.lua`, each with a line that explains it. The most used ones:

```lua
Config.Lines = {                                          -- from the top to the bottom, up to four
    { fuel = 'regular', price = 1.79, colour = 'red', name = 'E10' },
    { fuel = 'diesel', price = 1.65, colour = 'green' },
}
Config.Unit = '€/L'
Config.Name = 'GROVE FUEL'                                -- at the top, in the place of our picture
Config.Market = { every = 30, step = 0.04 }               -- every 30 minutes, 4 percent at most
Config.Ready = false                                      -- no signs from the start, only those that staff put up
```

Take out the lines that your stations do not sell. A price from your petrol script counts more than the one in `Config.Lines`. Numbers have a point and no comma: 1.79. If something in `config.lua` cannot be used, the server console says what, and what counts until then.

**A picture of your own at the top:** `pictures/README.txt` says how large it has to be.

**Where the signs stand from the start:** `stations.lua`. You have rebuilt petrol stations, and a sign is in the way? Hold G at it, and put up another one with `/pricesign`.

**Other words or another language:** `texts.lua`. Copy a block, change the two letters to those of txAdmin and translate it. Leave `%s` and `%d` as they are, a name or a number comes there. You are welcome to send it to us.

## For your other scripts
On the server. As with all exports, a call is an error while our script does not run, so ask first:

```lua
if GetResourceState('gi0rgi0_pricesign') ~= 'started' then return end
exports.gi0rgi0_pricesign:Set('grove', 'diesel', 1.55)
exports.gi0rgi0_pricesign:SetAll({ { coords = vector3(-70.7, -1761.5, 28.5), prices = { regular = 1.99, diesel = 1.75 } } })
local price = exports.gi0rgi0_pricesign:Get('grove', 'regular')
local stations = exports.gi0rgi0_pricesign:List()
local pays = exports.gi0rgi0_pricesign:Price(player)
```

- **Set** wants the id of a station, a point near it or `'all'`. Without a price it is the normal one again. It returns `true`, or `false` and the reason: `'no_station'`, `'no_line'`, `'no_price'`, or for example `'from_ox_fuel'`: the prices come from that script, and its pumps do not ask the signs.
- **SetAll** is for a petrol script that has prices of its own: a list of places with their prices. It returns how many of these stations we know.
- **Get** returns a price or `false`, **List** all stations with id, name, x, y, z and prices.
- **Price** is what this player pays for a litre where he stands, for the vehicle that he has driven, or `false` if there is no station.
- The limits of `Config.Least` and `Config.Most` do not count here. What a script has set goes when that script stops, and stays when ours starts again.

An event tells you about every change, for a log of your own:

```lua
AddEventHandler('gi0rgi0_pricesign:changed', function(station, prices, player)
    print(station, json.encode(prices), player)           -- player: 0 = a script, the server, or the prices have moved by themselves
end)
```

Use `AddEventHandler` as shown and not `RegisterNetEvent`, or players could write into your log.

**You have written your own petrol script?** Ask the sign in the game of the player, and write `Config.Petrol = false` into our `config.lua`: then prices can be changed. This is the price for the vehicle that he has driven last. 2.0 stands for your own price, far from every station and while our script does not run:

```lua
local price = GetResourceState('gi0rgi0_pricesign') == 'started' and exports.gi0rgi0_pricesign:Price() or 2.0
```

`Price(false, 'electric')` is the price of one kind, for a charger for example, or `false` if the sign does not have it.

**msk_fuel** keeps its prices to itself, but it can tell them to the signs. In its file `server/business/stations.lua`, write this line at the end of the function `Stations.ClientPayload`, above `return out`:

```lua
if GetResourceState('gi0rgi0_pricesign') == 'started' then exports.gi0rgi0_pricesign:SetAll(out) end
```

The signs show them from its start on and after every change. Changing them stays its own business.

**LNS_Fuel and ND_Fuel** cannot be read, and closed scripts cannot either. Their makers can call `SetAll` as msk_fuel does.

**Your own framework?** `bridge.lua` asks for the job of a player. It is short, and you can change it.

## Good to know
- The game has price signs of its own, painted on the large signs of its petrol brands. They stay as they are. Only the small one at Grove Street goes while ours stands in its place.
- There is room for four digits: 1.79, 12.50, 125.0 or 1250.
- Up to four stations near one player can show different prices. The map has no place with more.
- An electric car pays the price of electric where the sign has such a line, otherwise that of regular. With ox_fuel, qb-fuel and the others that sell no electricity there is none.
- A sign is solid, and it stands in every routing bucket, so players in other "dimensions" see it too.
- Nobody can type anything on a sign. What stands on it comes from `config.lua` and from your petrol script.
- Rockstar's rules for FiveM forbid real brands and advertising for real companies. That is true for the name and the picture at the top as well.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Price Sign]`, or email gi0rgi087gaming@gmail.com. All about it on our website, with questions and answers: [gi0rgi0gaming.com](https://gi0rgi0gaming.com/gh/gas-price-sign).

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
The code is MIT. The signs (the 3D objects in `stream`) are free on every server and in your own maps, but not for resale. Both stand in `LICENSE`. The letters on the signs come from the font Fira Sans Condensed and are under the SIL Open Font License, see `LETTERS-LICENSE.txt`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
