# Item Kits 1.3.1 (free)

**Fixed**
- A kit whose items were written in another way than in our example told the player "You received", gave nothing, and his one claim was used up. `items = 'water'`, `{ water = 3 }` and `{ { 'water', 3 } }` are understood now, and a kit with nothing in it cannot be claimed.
- A limit under a name that the script does not know, for example `job`, did nothing, so the kit was for everybody. The console now names every unknown word in a kit. If it looks like a limit, only staff can give this kit until you have corrected it. (Kits for jobs, permissions and with a cooldown are in the paid edition.)
- After a restart of ESX or QBCore every kit was refused until this script was started again too.
- `Config.StaffCommand = false` stopped the script with an error. Now it means: no such command.
- The console names every line in `config.lua` that cannot be used, and says what counts until then. `'false'` in quotation marks counted as true, now it is false.
- One wrong percent sign in `locales/en.lua` could swallow a message. The console names it.

**To update:** replace the folder, then put your own `config.lua` and `locales/en.lua` back, and restart the server. If you changed `server/bridge.lua`, copy your changes into the new one. Nothing changes in the database. Then look at the server console once: it names mistakes in your kits that nobody told you about before.

![Staff giving a kit](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/kits/kits-staff-give.jpg)

New here? Staff give any bundle of items with `/givekit`, and every player can claim one starter kit with `/starterkit`. For Qbox, QBCore and ESX Legacy, with ox_inventory, qb-inventory or ESX's own inventory. Put the folder `gi0rgi0_kits` into `resources`, add `ensure gi0rgi0_kits` to `server.cfg` after your framework and inventory, and restart the server. Everything else is in the README.

Tested in the game on Qbox, QBCore and ESX Legacy; the versions are in the README.

More in **[Item Kits Pro](https://gi0rgi0.tebex.store/package/7898993)** (USD 7.99): a claim menu with pictures: daily and weekly kits, for jobs and VIPs, with items and money.

**[Film](https://youtu.be/69azWFk2mEQ)** | **[Website](https://gi0rgi0gaming.com/gh/item-kits)** | **[All free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem)** | **[Store](https://gi0rgi0.tebex.store)** | **[Discord](https://discord.gg/ZjPdwwHEvv)**

Support: [Discord](https://discord.gg/ZjPdwwHEvv), an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) with `[Kits]` in its title, or gi0rgi087gaming@gmail.com
Licence: MIT

This product is not approved, sponsored, or endorsed by Rockstar Games.
