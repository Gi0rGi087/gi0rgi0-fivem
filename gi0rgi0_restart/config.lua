Config = {}

-- Minutes before a restart at which a card shows for a few seconds. txAdmin warns at 30, 15 and 10. {} = no cards.
Config.Cards = { 30, 15 }

-- From how many minutes on the clock stays on the screen. More than 5 is not wise with txAdmin: only from 5 on it confirms the time every minute.
Config.Clock = 5

-- 'auto' = the language of txAdmin. Or 'en', 'fr', 'de', 'es', 'pt', 'it', 'nl', 'pl', 'tr'. More languages: texts.lua
Config.Language = 'auto'

-- How loud the tones are, from 0 to 1. 0 = no sound.
Config.Volume = 0.25

-- The screen goes black in the last three seconds.
Config.Fade = true

-- 'auto' = at the top, or below the box of txAdmin as long as that one is switched on. Or a number: percent of the screen's height, 84 at most.
Config.Top = 'auto'

-- Only if something other than txAdmin restarts your server: when it does so, for example { '06:00', '18:00' }.
-- In the server's own time, which is UTC on many rented servers. The server console prints it when this script starts.
Config.Times = {}

-- The same by hand: /restartclock 10 says that the server restarts in 10 minutes, /restartclock stop takes it back. It shows the clock, it does not restart anything.
-- Admins only: whoever has "command.restartclock" (group.admin usually has every command). '' = no command.
Config.Command = 'restartclock'
