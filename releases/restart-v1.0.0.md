# Restart Clock 1.0.0 (free)

txAdmin tells your players about a restart in a box that is gone after a few seconds. This is the clock that stays, and when an admin cancels the restart, it says so. Standalone, no framework needed.

![The clock in the last minute](https://raw.githubusercontent.com/Gi0rGi087/gi0rgi0-fivem/main/media/restart/last-minute.jpg)

- A sign 30 and 15 minutes before, a small clock for the last five minutes, a large sign in the last minute, a black screen at the end
- Whoever joins late sees it too
- Nine languages, taken from your txAdmin
- `IsSoon(15)` for your other scripts, so that no robbery starts shortly before a restart

Install: put the folder `gi0rgi0_restart` into `resources`, add `ensure gi0rgi0_restart` to `server.cfg` and restart the server. To try it, type `restartclock 2` in the server console: nothing restarts. Everything else is in the README.

Tested on GTA V Legacy with txAdmin 8.1.2, not on Enhanced.
