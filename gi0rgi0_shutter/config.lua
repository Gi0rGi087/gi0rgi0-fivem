Config = {}

-- The command for staff, one word. It puts up a new shutter, or opens the settings of the one that they stand at.
Config.Command = 'shutter'

-- Staff are those with the permission "shutter.staff", for example in server.cfg: add_ace group.admin shutter.staff allow
-- and every admin who may use all commands (add_ace group.admin command allow).

-- 'auto' = the language of txAdmin. Or 'en', 'fr', 'de', 'es', 'pt', 'it', 'nl', 'pl', 'tr'. More languages: texts.lua
Config.Language = 'auto'

-- At a shutter a hint says E. If ox_target or qb-target runs on your server, the target eye offers the same: 'auto' = both, 'only' = only the eye and no hint,
-- false = only the hint.
Config.Target = 'auto'

-- How many shutters may hang on the server in all.
Config.Total = 100

-- Opening hours by the real clock count with the clock of the machine that your server runs on. Does it stand in another time zone? Then write here how
-- many hours have to be added, or with a minus how many have to be taken away: -6
Config.ClockHours = 0
