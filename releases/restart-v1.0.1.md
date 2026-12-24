# Restart Clock 1.0.1 (free)

**Fixed:** a language written in capitals in `config.lua`, for example `Config.Language = 'FR'`, gave English. Now it does not matter how you write it.

**To update:** replace the folder, then put your own `config.lua` and `texts.lua` back. If you use `Config.Language = 'auto'`, nothing changes for you.

![The clock in the last minute](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/restart/last-minute.jpg)

New here? txAdmin tells your players about a restart in a box that is gone after a few seconds. This is the clock that stays, and when an admin cancels the restart, it says so. Standalone, no framework needed. Put the folder `gi0rgi0_restart` into `resources`, add `ensure gi0rgi0_restart` to `server.cfg` and restart the server. To try it, type `restartclock 2` in the server console: nothing restarts. Everything else is in the README.

Tested on GTA V Legacy with txAdmin 8.1.2, not on Enhanced.
