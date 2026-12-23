# Gi0rGi0 Item Kits

Give players bundles of items in one go. Staff hand out any kit with a command, and every player can claim one starter kit, once.

Works on **Qbox**, **QBCore** and **ESX Legacy**, with **ox_inventory**, **qb-inventory** or **ESX's own inventory**. The script finds which one your server runs.

See it: [the starter kit in the game](https://youtu.be/7vTVSOqdpBA).

![Staff giving a kit](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/kits/kits-staff-give.jpg)

## Features

- `/givekit [server id] [kit]`: staff give any kit from the config to a player. `/givekit [kit]` gives it to yourself.
- `/starterkit`: a player claims the starter kit once. By default once per character; one setting makes it once per account.
- All or nothing: the script checks that every item fits before giving any, and takes back what it gave if one item fails.
- No double claims: the claim is saved in the database before the items are given, so two quick commands cannot claim twice.
- Clear messages: wrong kit name, unknown player, full inventory, already claimed.
- Mistakes named at start: the server console says which kit has an unknown item or a wrong count.
- Server-side only: no client script, nothing runs while nobody uses a command.

## Requirements

- Qbox (qbx_core), QBCore (qb-core) or ESX Legacy (es_extended)
- ox_inventory, qb-inventory, or ESX's own inventory
- oxmysql (all three frameworks already ship it)

## Install

1. Download the newest Item Kits ZIP from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page or from https://gi0rgi0.tebex.store, and put its `gi0rgi0_kits` folder in your `resources` folder.
2. In `server.cfg`, start it after your framework and inventory:
   ```
   ensure gi0rgi0_kits
   ```
3. Give staff the command, if your admin group does not already allow all commands:
   ```
   add_ace group.admin command.givekit allow
   ```
   On QBCore, write `qbcore.admin` instead of `group.admin` (or `qbcore.mod`, to include moderators).
4. Restart the server. The console shows `[gi0rgi0_kits] ready: qbox with ox inventory` (or `qbcore with qb inventory`, `esx with esx inventory`).

The claims table (`gi0rgi0_kit_claims`) is created on first start.

## Configure

Everything is in `config.lua`, with a comment on each setting.

```lua
Config.Kits = {
    starter = {
        label = 'Starter kit',
        items = {
            { name = 'phone', count = 1 },
            { name = 'bandage', count = 2 },
        },
    },
}
```

- Item names must exist in your inventory: `ox_inventory/data/items.lua`, `qb-core/shared/items.lua`, or ESX's `items` database table. They differ: water is `water` on ox_inventory and ESX, and `water_bottle` on QBCore.
- `Config.ClaimPer = 'character'` or `'account'`.
- `Config.StarterCommand = false` turns the player claim off.
- Every message is in `locales/en.lua`, to reword or translate.

## Good to know

- ESX's default carry limit is 24 kg (Qbox: 85 kg, QBCore: 120 kg). A large kit can be refused on ESX with "not enough room" where it fits elsewhere.
- QBCore: ps-inventory, lj-inventory and other inventories built on qb-inventory use the same functions, so they should work, but we have not tried them in the game. For a different inventory, adapt `server/bridge.lua`.
- With ox_inventory and on QBCore, weapons are items like any other: `{ name = 'WEAPON_NIGHTSTICK', count = 1 }`. ESX's own inventory keeps weapons apart from items, so kits cannot hold them there.
- `/givekit` does not use up a player's own claim: they can still claim the same kit themselves.
- With `Config.ClaimPer = 'character'`, a player who deletes a character and makes a new one can claim the starter kit again. If your players can delete characters, `'account'` stops that.
- To let a player claim again, delete their row in `gi0rgi0_kit_claims`.

## Tested

22 December 2026, with a player in the game, on FXServer build 38435 and GTA V Legacy:

- Qbox (qbx_core 1.24.1) with ox_inventory 2.48.3
- QBCore (qb-core 1.3.0) with qb-inventory 2.2.3
- ESX Legacy 1.16.3 with ox_inventory 2.48.3
- ESX Legacy 1.16.3 with ESX's own inventory
- ESX Legacy 1.10.10 with ESX's own inventory

Every ESX Legacy release from 1.3 to 1.16.4, and QBCore as it was from June 2022 to December 2026, also pass our automated tests.

Only in the automated tests: QBCore with ox_inventory (from before August 2024, when ox_inventory dropped QBCore), and two players claiming at the same moment.

Not tested: GTA V Enhanced, and other inventories made for QBCore.

## Support

Bug reports and questions: open an issue on GitHub (start the title with [Kits]), or email gi0rgi087gaming@gmail.com.

## Paid edition

The paid edition adds a claim menu (command, key or NPC), cooldown kits, job and VIP kits, money in kits, four languages that each player can pick, a claim log and a reset command: https://gi0rgi0.tebex.store

## Licence

MIT. See `LICENSE`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
