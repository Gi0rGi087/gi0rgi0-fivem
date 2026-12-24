Config = {}

-- The command that puts up a press conference in front of you, and takes yours away again. /press small and /press large begin with that size.
-- /press off takes away the one beside you, also that of a colleague with the same job. Staff take away all of them with /press clear.
-- '' = no command, then only other scripts can do it (README).
Config.Command = 'press'

-- 'auto' = the language of txAdmin. Or 'en', 'fr', 'de', 'es', 'pt', 'it', 'nl', 'pl', 'tr'. More languages: texts.lua
Config.Language = 'auto'

-- Who may put one up: players with one of these jobs (Qbox, QBCore, ESX). The number is the lowest grade.
-- Also whoever has the permission "press.use", for example in server.cfg: add_ace group.mayor press.use allow (who belongs to the group: README)
Config.Jobs = { police = 0, sheriff = 0, bcso = 0, sasp = 0, ambulance = 0, government = 0, mayor = 0, judge = 0, reporter = 0 }

-- true = everybody may put one up.
Config.Everyone = false

-- Staff may take away every press conference and send everybody away from a lectern. That is whoever has the permission "press.staff", and every admin
-- who may use all commands (add_ace group.admin command allow).

-- Who may speak at the lectern: 'everybody', or 'jobs' = only those who may put one up. Whoever has put it up sends a speaker away with E.
-- The chairs and the cameras are for everybody.
Config.Speakers = 'everybody'

-- How far the voice at the lectern reaches, in metres. The last third of it gets quieter and quieter. Those who have set their own voice to "whisper"
-- hear the speaker too. 0 = the script leaves all voices alone.
Config.Reach = 30

-- How loud he is in the whole room, in per cent. 100 = as if he stood right beside you.
Config.Volume = 80

-- true = he sounds as from loudspeakers. false = his voice stays as it is, only louder.
Config.Loudspeakers = true

-- The size that comes first: 'small' (wall, lectern, two flags: 4 x 2.4 metres) or 'large' (with stage, chairs, lights, cameras: 8.9 x 9.3 metres).
-- He can still change it before he puts it up.
Config.Size = 'large'

-- The large one: how many rows of chairs (0 to 5), and how many chairs in a row (2 to 8). With all 40 it is 11.2 metres deep.
Config.Rows = 3
Config.Chairs = 6

-- How many may stand on the server at the same time. Those of other scripts do not count.
Config.Total = 4

-- After so many hours it goes away by itself. 0 = never. If whoever has put it up leaves the server, it stays for five more minutes.
-- After a restart of the server it is gone in any case.
Config.Hours = 3

-- Whoever looks through a television camera sees at the bottom who is speaking: the name of the character and his job. false = no names.
Config.Names = true

-- At the lectern, a chair, a camera: 'auto' = with ox_target or qb-target the player picks from its list, otherwise a hint says E.
-- false = always the hint.
Config.Target = 'auto'

-- YOUR LOGO. What the wall, the lectern and the flag on the right show. The job of whoever puts it up decides, "other" is for everybody else.
--   name     stands under the logo, on the wall and on the lectern. '' = only the logo
--   colour   the background: # and six digits, as in every drawing program
--   letters  the colour of the words. Leave it out: white or black, whichever is easier to read
--   logo     a file in the folder "pictures": PNG (best with a transparent background), SVG, JPG or WebP. '' = only the name.
--            Letters, digits, - and _ for its name: the game cannot load one with a space or an accent
-- You have a finished picture? wall = 'mywall.png' (one tile of the pattern, 1024 x 768, it repeats three times), lectern = 'mylectern.png'
-- (512 x 512), flag = 'myflag.png' (512 x 768). It takes the place of the drawn one.
-- Another job with the same look: sheriff = 'police'
Config.Looks = {
    police     = { name = 'Police Department', colour = '#14294b', logo = 'police.svg' },
    ambulance  = { name = 'Medical Center', colour = '#8c1d24', logo = 'medical.svg' },
    government = { name = 'City Hall', colour = '#1f4a3a', logo = 'cityhall.svg' },
    reporter   = { name = 'News', colour = '#262a33', logo = 'press.svg' },
    other      = { name = 'Press Conference', colour = '#262a33', logo = 'press.svg' },
    sheriff = 'police', bcso = 'police', sasp = 'police', mayor = 'government', judge = 'government',
}

-- The flag on the left is the same at every press conference: that of your server.
Config.Flag = { colour = '#e9e4d6', logo = 'city.svg' }
