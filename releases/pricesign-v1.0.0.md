# Price Sign 1.0.0 (free)

A tall LED sign at each of the 27 petrol stations of the map, and it shows what the pumps charge. It takes the price from the petrol script that you already have. Works with Qbox, QBCore, ESX or no framework.

![The sign at a petrol station in the evening](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/pricesign/evening.jpg)

- Reads ox_fuel, qb-fuel, LegacyFuel, cc-fuel, ps-fuel, cdn-fuel, lc_fuel, mnr_fuel and pixel-fuelco without any setting
- With one more line in your petrol script every station can have a price of its own, and its pumps charge what the sign says
- Change a price at the sign: one line blinks, and the digits go up and down while you hold a key
- Prices that move by themselves, if you want it
- Up to four lines, two sizes, your own name or picture at the top
- Beside a petrol script that it cannot read it shows the prices from its settings, and nobody can change them
- `Set`, `SetAll`, `Get`, `List`, `Price` and an event for your other scripts
- Nine languages, taken from your txAdmin

Install: put the folder `gi0rgi0_pricesign` into `resources`, add `ensure gi0rgi0_pricesign` to `server.cfg` above your petrol script, and restart the server. It needs OneSync. Everything else is in the README.

Tested in the game on 24 December 2026 on Qbox with ox_fuel, on QBCore with qb-fuel and on ESX, with GTA V Legacy and one player, not yet on GTA V Enhanced. Cars were filled up only with ox_fuel. The other petrol scripts run with their own code in our automatic tests.

Licence: MIT for the code. The signs (the 3D objects) are free to use on every server, but not for resale.
Questions: [Discord](https://discord.gg/ZjPdwwHEvv) or gi0rgi087gaming@gmail.com

This product is not approved, sponsored, or endorsed by Rockstar Games.
