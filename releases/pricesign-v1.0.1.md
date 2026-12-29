# Price Sign 1.0.1 (free)

**Fixed**
- While somebody joins a server with many scripts, FiveM can lose the question with which his game asks for the signs. Then he saw none, and a pump with our line charged him the petrol script's own price, until he joined again. Now his game asks again until the server has answered.
- qb-fuel, and your own scripts that ask `Price(player)` on the server: if the message about his vehicle got lost in the same way, a truck paid the price of regular and not that of diesel.
- After Qbox, QBCore or ESX had been started again, the first question of a player with a job was refused.

**To update:** replace the folder, then put your own `config.lua` and your picture in `pictures` back, and `stations.lua` and `texts.lua` if you have changed them, and restart the server. The line in your petrol script stays as it is. Signs and prices stay, the server keeps them outside of this folder. The objects have not changed, so your players download nothing again.

![The sign at a petrol station in the evening](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/pricesign/evening.jpg)

New here? A tall LED sign stands at each of the 27 petrol stations of the map, and it shows what the pumps charge. It takes the price from the petrol script that you already have: ox_fuel, qb-fuel, LegacyFuel, cc-fuel, ps-fuel, cdn-fuel, lc_fuel, mnr_fuel or pixel-fuelco. With one more line in that script every station can have a price of its own. Works with Qbox, QBCore, ESX or no framework. Put the folder `gi0rgi0_pricesign` into `resources`, add `ensure gi0rgi0_pricesign` to `server.cfg` above your petrol script, and restart the server. It needs OneSync. Everything else is in the README.

Tested in the game on 24 December 2026 on Qbox with ox_fuel, on QBCore with qb-fuel and on ESX, with version 1.0.0, GTA V Legacy. Cars were filled up only with ox_fuel. What 1.0.1 repairs and the other petrol scripts are played in our automatic tests.

**[Film](https://youtu.be/EIypRtqEOcI)** | **[Website](https://gi0rgi0gaming.com/gh/gas-price-sign)** | **[All free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem)** | **[Store](https://gi0rgi0.tebex.store)** | **[Discord](https://discord.gg/ZjPdwwHEvv)**

Licence: MIT for the code. The signs (the 3D objects) are free to use on every server, but not for resale.
Questions: [Discord](https://discord.gg/ZjPdwwHEvv) or gi0rgi087gaming@gmail.com

This product is not approved, sponsored, or endorsed by Rockstar Games.
