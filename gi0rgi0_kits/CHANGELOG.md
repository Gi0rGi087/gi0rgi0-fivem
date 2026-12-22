# Changelog

## 1.2.0 (22 December 2026)

Both editions:
- New: QBCore, with its own inventory (qb-inventory) or with ox_inventory.
- Fixed: with ox_inventory, a kit that failed halfway could take back the player's own copy of something that does not stack, such as a weapon with attachments, and leave the new one. The script now takes back exactly what it gave. This was rare, because it checks for room first.
- The example kits only use items that every framework has.

Paid edition:
- The NPC also works with qb-target.

## 1.1.3 (22 December 2026)

Paid edition only; nothing changed in the free edition.

- The message after a claim now has its own place at the bottom of the menu. Before, it pushed the menu apart for four seconds, and buttons moved away under the mouse.
- The "Press E" prompt at the NPC, used on servers without ox_target, costs the player's game less.

## 1.1.2 (22 December 2026)

Paid edition only; nothing changed in the free edition.

- The claim menu now works with the mouse as well as the keyboard: a cursor appears, and kits, the language list and the close button can be clicked.
- The menu keeps its size relative to the screen; it was small on 1440p and 4K.
- The menu no longer opens on top of GTA's pause menu.
- The NPC wears the same clothes for every player.
- The example kits come translated into all four languages.
- README: what happens when you change the menu key after players have joined.

## 1.1.1 (22 December 2026)

Update if you run ESX.

Both editions:
- Fixed: on ESX before 1.15 with ESX's own inventory, a player kept the first item of a kit while the script reported a failure, and could repeat the claim.
- Fixed: after a server start, kits could be refused as "an item this server does not have" until the script was restarted, if ESX was still loading its items. Items added while the server runs are now found too.
- Fixed: the script now waits for Qbox or ESX if it starts before them.
- "Not enough room" is now said when ox_inventory has no free slot left, instead of a general failure.
- Fixed: `Config.ClaimPer = 'account'` on ESX 1.7 to 1.10 with several characters per player, where ESX shortens the column that holds the owner. Claims saved per account by an older version are not carried over.
- The console names a wrong item count or an unknown starter kit at start, and prints the framework's own error if giving a kit fails.
- A player's claims are limited to two a second.

Paid edition:
- Fixed: with ox_inventory and every slot taken, a kit's cash could be reported as given and not arrive. The whole kit is now refused with "not enough room".
- Fixed: on ESX, deleting a character also deleted its rows in the claim log. The log now keeps them.
- The console names a wrong cooldown, job list or amount of money at start.

## 1.1.0 (21 December 2026)

Both editions:
- Messages moved to `locales/`; kit names and descriptions can be one text per language.
- If the framework errors while giving, everything already given is taken back.

Paid edition (new):
- Claim menu by command, key or NPC; keyboard controls.
- Cooldown kits, job kits with a minimum grade, ACE-permission kits, cash and bank money in kits.
- English, French, German and Spanish, chosen per player and kept after reconnecting.
- Claim log table and `/resetkit [server id] [kit or all]`.

## 1.0.0 (21 December 2026)

First release.

- Staff command `/givekit [server id] [kit]`; `/givekit [kit]` gives it to yourself.
- A player who already claimed is told so before any space check.
- One-time starter kit claim `/starterkit`, per character or per account.
- Qbox and ESX Legacy; ox_inventory and ESX's own inventory, detected automatically.
- All-or-nothing giving; claims saved before giving; start-up check for unknown items.
