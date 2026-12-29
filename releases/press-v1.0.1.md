# Press Conference 1.0.1 (free)

**Fixed**
- An object could be missing for half a minute, for example the wall, and the F8 console asked whether the folder "stream" is complete, although it was. That happened to whoever walked away, or pressed Backspace, before the game had loaded the object, and came back more than a minute later. Now it stands there as soon as the game has it.
- A look with a logo that is not in the folder `pictures`: in the picture of the television camera an empty box stood beside the name. Now the name stands there without it.
- On ESX an admin could not send a speaker away from the lectern: he read nothing there, and E did nothing. ESX gives him his rights only with his character, and the script had asked for them before that. Now it looks again when his character is loaded, and after `/setgroup`.
- The lines above the map stood in the picture of the television camera, exactly where the name of the speaker is. As long as somebody looks through the camera they are hidden now.

**To update:** replace the folder, then put your own `config.lua` and your files in `pictures` back (and `texts.lua`, `layout.lua` and `bridge.lua`, if you have changed them), and restart the server. The objects have not changed, so your players download nothing again.

![The chief at the lectern, the rows, the photographers and the television cameras](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/press/cover.jpg)

New here? Type one command, and a press conference stands there: a wall with your logo, a lectern with microphones, flags, up to 40 chairs, lights and television cameras that your players can look through. At the lectern your voice carries further. The same command takes it all away. Put the folder `gi0rgi0_press` into `resources`, add `ensure gi0rgi0_press` to `server.cfg` after your framework and pma-voice, and restart the server. It needs OneSync. Then type `/press` as an admin or with one of the jobs. Qbox, QBCore, ESX or no framework. Everything else is in the README.

Tested in the game on Qbox, QBCore and ESX with version 1.0.0 and GTA V Legacy. If you find an issue with the voice, or with loads of players at the same time, tell us and we'll adjust it. The people in the pictures are not part of it.

More in **[Press Conference Pro](https://gi0rgi0.tebex.store/package/7912294)** (USD 9.99): one command puts up a stage with your logo, and it is live on every television of the city. Nine stages, and your own.

**[Film](https://youtu.be/toafcufsm7I)** | **[Website](https://gi0rgi0gaming.com/gh/press-conference)** | **[All free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem)** | **[Store](https://gi0rgi0.tebex.store)** | **[Discord](https://discord.gg/ZjPdwwHEvv)**

Licence: MIT for the code. The 3D objects and emblems are free to use on every server, but not for resale.
Questions: [Discord](https://discord.gg/ZjPdwwHEvv) or gi0rgi087gaming@gmail.com

This product is not approved, sponsored, or endorsed by Rockstar Games.
