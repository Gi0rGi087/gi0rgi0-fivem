# Roof Siren 1.0.1 (free)

**Fixed**
- `Config.Jobs`: a grade that was a word (`grade = 'boss'`) gave the siren to everybody with this job, and a colour with a name in front (`colour = 'red'`) turned into blue. Now such a job gets no siren until the line is right, and the server console says which one it is.
- The console also names a command of two words, a key that is none, a language that there is not, and a percent sign that a translation program has broken in `texts.lua`.
- `Config.Sound = 'false'` and `Config.Arm = 'false'`, in quotation marks, switched them on. Now that is off as well.
- After Qbox, QBCore or ESX had been started again, the first press of the key was refused.
- If FiveM lost the first answer of the server while somebody joined, he had no keys and saw no sirens until he joined again.
- A car that was taken away at the wrong moment could end the server's look for burnt-out cars until the next restart.

**To update:** replace the folder, then put your own `config.lua` back, and `texts.lua` if you have changed it, and restart the server. The objects have not changed, so your players download nothing again.

![The arm and the siren](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/roofsiren/arm.jpg)

New here? One key at the wheel: the window goes down, an arm comes out and puts a flashing siren on the roof. Another key, and it wails. The script measures the roof itself, so there is no list of cars to keep. Works with Qbox, QBCore, ESX or no framework. Put the folder `gi0rgi0_roofsiren` into `resources`, add `ensure gi0rgi0_roofsiren` to `server.cfg` and restart the server. It needs OneSync. Then get into a car as an admin or with one of the jobs, and press J. Everything else is in the README.

Tested in the game on Qbox, QBCore and ESX with GTA V Legacy.

**[Film](https://youtu.be/IigK9kmfl7Y)** | **[Website](https://gi0rgi0gaming.com/gh/roof-siren)** | **[All free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem)** | **[Store](https://gi0rgi0.tebex.store)** | **[Discord](https://discord.gg/ZjPdwwHEvv)**

Support: [Discord](https://discord.gg/ZjPdwwHEvv), an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) with `[Roof Siren]` in its title, or gi0rgi087gaming@gmail.com
Licence: MIT for the code. The 3D objects are free on every server, but not for resale.

This product is not approved, sponsored, or endorsed by Rockstar Games.
