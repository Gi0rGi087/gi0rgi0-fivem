# Changelog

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
