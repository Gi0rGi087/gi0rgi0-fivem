Config = {}

-- The command that opens the panel. Staff also take signs away with it: /roadsign clear (all of them), /roadsign clear 50 (those within 50 metres).
Config.Command = 'roadsign'

-- A key that does the same, for example 'F10'. '' = none. Players can change it: GTA settings, Key Bindings, FiveM.
-- Choose it before you open: players who have joined before keep the first key they got.
Config.Key = ''

-- 'auto' = the language of txAdmin. Or 'en', 'fr', 'de', 'es', 'pt', 'it', 'nl', 'pl', 'tr'. More languages: texts.lua
Config.Language = 'auto'

-- Who may put up signs, and change and pack up those of others: players with one of these jobs (Qbox, QBCore, ESX). The number is the lowest grade.
-- Also whoever has the permission "roadsign.use", for example in server.cfg: add_ace group.roadworks roadsign.use allow (who belongs to the group: README)
Config.Jobs = { police = 0, sheriff = 0, bcso = 0, sasp = 0, ambulance = 0, mechanic = 0, tow = 0 }

-- true = everybody may put up signs. Players without one of the jobs above then change and pack up only their own.
Config.Everyone = false

-- Staff may do everything, and can keep a sign after a restart. That is whoever has the permission "roadsign.staff", and every admin who may use
-- all commands (add_ace group.admin command allow).

-- How many signs one player may have at the same time. Staff have no limit.
Config.PerPlayer = 4

-- How many signs may stand on the server in all.
Config.Total = 60

-- How many minutes the signs of a player stay after he has left. 0 = until the server restarts. Signs that staff keep always stay.
Config.RemoveAfter = 30

-- Words that nobody may write. Capitals, spaces, dots and accents make no difference, nor do numbers and other signs in the place of a letter: 'fuck' also
-- finds "F.U C K", "FUCK1NG", "F*CK", "F€CK" and "FUUUCK". A word is found inside longer ones too. If that hits harmless texts, write it with a space
-- where a word has to begin or to end: ' hitler' also finds HITLERS, but not the Turkish ŞEHİTLER, and ' ass ' finds only ASS, not PASS and ASSIST. The
-- longer forms, 'fucking' and so on, are there for "FUC KING". Add what your server does not want to read, in its language, and take out what troubles it:
-- PAKI, KIKE, COON, CHINK, SPIC and FAG are slurs in English, but in other languages they can be a name or a harmless word.
Config.BadWords = {
    'fuck', 'fucking', 'fucker', 'motherfucker', ' shit', ' shitty', 'bullshit', 'bitch', 'bitches', 'asshole', ' ass ', ' cunt ', ' cunts ', ' porn ', ' porno ', ' pornos ', ' pornogra', ' pornstar',
    ' merde ', ' merdes ', 'putain', 'hurensohn', 'arschloch', 'mierda', ' puta ', ' putas ', 'caralho', ' cazzo ', ' kanker ', 'kurwa', 'orospu',
    'nigger', ' nigga', ' neger ', ' nazi ', ' nazis ', 'neonazi', ' hitler', 'heil hitler', 'sieg heil', ' kkk ', 'ku klux klan', 'white power', 'white pride', ' 1488 ', 'faggot', ' fag ', ' fags ',
    ' coon ', ' coons ', ' spic ', ' spics ', ' gook ', ' gooks ', ' chink ', ' chinks ', ' paki ', ' pakis ', ' kike ', ' kikes ', ' beaner ', ' beaners ', 'wetback', ' raghead', 'towelhead', 'retarded',
}

-- Tampering: every player may change the text of a sign after so many seconds of work on it, for example 20. You know the photos: "ZOMBIES AHEAD".
-- false = nobody. The words above are forbidden here too, the server console says who it was, and signs that staff keep are safe.
Config.Tamper = false

-- The game's own cars slow down near a sign: within so many metres, to so many km/h. Every sign has a switch for it. false = never.
Config.SlowTraffic = { radius = 45.0, speed = 30 }

-- How many seconds a page stays when a sign has more than one.
Config.PageTime = 3

-- How bright the letters are at night, from 0.2 to 1. By day they are as bright as they can be.
Config.Night = 0.5

-- At a sign: 'auto' = with ox_target or qb-target the player picks from its list, otherwise a hint says E and G. false = always the hint.
Config.Target = 'auto'

-- Your own ready messages. They stand before ours, which are in texts.lua. Up to three lines, and if you like an arrow ('left', 'right', 'both', 'up',
-- 'run_left', 'run_right') and a colour ('amber', 'white', 'red', 'green').
Config.Messages = {
    -- { 'LSPD', 'CHECKPOINT', arrow = 'left', colour = 'white' },
}
