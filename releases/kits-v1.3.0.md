# Item Kits 1.3.0 (free)

A player who is dead, in last stand or handcuffed cannot claim the starter kit any more. If your server wants that, two settings allow it: `Config.ClaimWhileDead` and `Config.ClaimWhileHandcuffed`. Staff can always give a kit.

The script asks what your server already knows, on Qbox, QBCore and ESX. For another medical or police script there are two small functions in `server/bridge.lua`.

**To update:** replace the folder, then put your own `config.lua` and `locales/en.lua` back, and restart the server. If you changed `server/bridge.lua`, copy your changes into the new one. Nothing changes in the database.

Tested in the game on Qbox, QBCore and ESX Legacy; the versions are in the README. Not on GTA V Enhanced.
