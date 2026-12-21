# Gi0rGi0 Item Kits

Give players bundles of items in one go. Staff hand out any kit with a command, and every player can claim one starter kit, once.

Works on **Qbox** and **ESX Legacy**, with **ox_inventory** or **ESX's own inventory**. The script finds which one your server runs.

![Staff giving a kit](../media/kits/kits-staff-give.jpg)

## Features

- `/givekit [server id] [kit]`: staff give any kit from the config to a player. `/givekit [kit]` gives it to yourself.
- `/starterkit`: a player claims the starter kit once. By default once per character; one setting makes it once per account.
- All or nothing: the script checks that every item fits before giving any, and takes back what it gave if one item fails.
- No double claims: the claim is saved in the database before the items are given, so two quick commands cannot claim twice.
- Clear messages: wrong kit name, unknown player, full inventory, already claimed.
- Typos caught at start: the server console names any kit item your inventory does not have.
- Server-side only: no client script, nothing runs while nobody uses a command.

## Requirements

- Qbox (qbx_core) or ESX Legacy (es_extended)
- ox_inventory, or ESX's own inventory
- oxmysql (both frameworks already ship it)

## Install

1. Download `gi0rgi0_kits-1.1.0-free.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page (or Code, then Download ZIP, and take the `gi0rgi0_kits` folder), and put the `gi0rgi0_kits` folder in your `resources` folder.
2. In `server.cfg`, start it after your framework and inventory:
   ```
   ensure gi0rgi0_kits
   ```
3. Give staff the command, if your admin group does not already allow all commands:
   ```
   add_ace group.admin command.givekit allow
   ```
4. Restart the server. The console shows `[gi0rgi0_kits] ready: qbox with ox inventory` (or `esx with esx inventory`).

The claims table (`gi0rgi0_kit_claims`) is created on first start.

## Configure

Everything is in `config.lua`, with a comment on each setting.

```lua
Config.Kits = {
    starter = {
        label = 'Starter kit',
        items = {
            { name = 'water', count = 3 },
            { name = 'bandage', count = 2 },
        },
    },
}
```

- Item names must exist in your inventory: `ox_inventory/data/items.lua`, or ESX's `items` database table.
- `Config.ClaimPer = 'character'` or `'account'`.
- `Config.StarterCommand = false` turns the player claim off.
- Every message is in `locales/en.lua`, to reword or translate.

## Good to know

- ESX's default carry limit is 24 kg (Qbox: 85 kg). A large kit can be refused on ESX with "not enough room" where it fits on Qbox.
- To let a player claim again, delete their row in `gi0rgi0_kit_claims`.

## Tested

21 December 2026, FXServer build 38435, txAdmin 8.1.2, GTA V Legacy:

- Qbox (qbx_core 1.24.1) with ox_inventory 2.48.3
- ESX Legacy 1.16.3 with esx_inventory 1.16.3

Not yet tested: QBCore, ESX with ox_inventory.

## Support

Bug reports and questions: open an issue on GitHub (start the title with [Kits]), or email gi0rgi087gaming@gmail.com.

## Paid edition

The paid edition adds a claim menu (command, key or NPC), cooldown kits, job and VIP kits, money in kits, four languages that each player can pick, a claim log and a reset command: https://gi0rgi0.tebex.store

## Licence

MIT. See `LICENSE`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
