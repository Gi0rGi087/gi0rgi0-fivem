Config = {}

-- The command. /roofsign opens the panel, /roofsign taxi puts a ready sign on the roof (once more, and it is off again), /roofsign HOT DOGS your own words,
-- /roofsign light switches its light, /roofsign off takes it off. Staff take signs away with it: /roofsign clear (all of them), /roofsign clear 50
-- (those within 50 metres).
Config.Command = 'roofsign'

-- Keys, for example 'F9'. '' = none to begin with. In both cases every player can choose his own: GTA settings, Key Bindings, FiveM.
-- Choose them before you open: players who have joined before keep the first key they got.
Config.Key = ''                                        -- opens the panel
Config.LightKey = ''                                   -- switches the light in the sign on and off: a taxi that is free has it lit

-- 'auto' = the language of txAdmin. Or 'en', 'fr', 'de', 'es', 'pt', 'it', 'nl', 'pl', 'tr'. More languages: texts.lua
Config.Language = 'auto'

-- true = everybody at the wheel may put a sign on that car. false = only players with one of the jobs below.
Config.Everyone = true

-- Who may do it if not everybody may (Qbox, QBCore, ESX). The number is the lowest grade.
-- Also whoever has the permission "roofsign.use", for example in server.cfg: add_ace group.drivers roofsign.use allow (who belongs to the group: README)
Config.Jobs = { taxi = 0, mechanic = 0, tow = 0, trucker = 0, reporter = 0 }

-- Words that only some jobs may write, whoever else may use signs. Each line has some words and the jobs that may write them. Remove what you don't need.
-- How the words are compared: see Config.BadWords.
Config.OnlyFor = {
    { 'police', 'polizei', 'policia', 'polizia', 'policja', 'politie', ' polis ', 'sheriff', ' lspd ', ' bcso ', ' sasp ', ' swat ', ' fib ', jobs = { 'police', 'sheriff', 'bcso', 'sasp' } },
    { 'ambulance', 'ambulanz', 'ambulancia', 'ambulans', ' ems ', 'paramedic', jobs = { 'ambulance' } },
    -- { ' taxi ', jobs = { 'taxi' } },
}

-- Staff may do everything. That is whoever has the permission "roofsign.staff", and every admin who may use all commands
-- (add_ace group.admin command allow).

-- For how many days the server remembers a sign with the number plate of the car. When the car comes out of the garage and somebody takes the wheel, the
-- sign is back. The days count from the last time that it was seen. 0 = the sign is gone with the car. It remembers up to 10 cars of each player, and 5,000
-- altogether.
Config.Remember = 30

-- Words that nobody may write. Capitals, spaces, dots and accents make no difference, nor do numbers and other signs in the place of a letter: 'fuck' also
-- finds "F.U C K", "FUCK1NG", "F*CK", "F♥CK" and "FUUUCK". A word is found inside longer ones too. If that hits harmless texts, write it with a space
-- where a word has to begin or to end: ' hitler' also finds HITLERS, but not the Turkish ŞEHİTLER, and ' ass ' finds only ASS, not PASS and ASSIST. The
-- longer forms, 'fucking' and so on, are there for "FUC KING". Add what your server does not want to read, in its language, and take out what troubles it:
-- PAKI, KIKE, COON, CHINK, SPIC and FAG are slurs in English, but in other languages they can be a name or a harmless word.
Config.BadWords = {
    'fuck', 'fucking', 'fucker', 'motherfucker', ' shit', ' shitty', 'bullshit', 'bitch', 'bitches', 'asshole', ' ass ', ' cunt ', ' cunts ', ' porn ', ' porno ', ' pornos ', ' pornogra', ' pornstar',
    ' merde ', ' merdes ', 'putain', 'hurensohn', 'arschloch', 'mierda', ' puta ', ' putas ', 'caralho', ' cazzo ', ' kanker ', 'kurwa', 'orospu',
    'nigger', ' nigga', ' neger ', ' nazi ', ' nazis ', 'neonazi', ' hitler', 'heil hitler', 'sieg heil', ' kkk ', 'ku klux klan', 'white power', 'white pride', ' 1488 ', 'faggot', ' fag ', ' fags ',
    ' coon ', ' coons ', ' spic ', ' spics ', ' gook ', ' gooks ', ' chink ', ' chinks ', ' paki ', ' pakis ', ' kike ', ' kikes ', ' beaner ', ' beaners ', 'wetback', ' raghead', 'towelhead', 'retarded',
}

-- Your own ready signs. The name goes with the command (/roofsign burger), then come one or two lines, and if you like a shape ('classic', 'wedge',
-- 'wide') and colours for the sign and for the letters: 'white', 'yellow', 'orange', 'red', 'pink', 'green', 'blue', 'black'.
-- Ours are taxi, pizza, school, delivery, security and married. Take one away with: pizza = false
Config.Signs = {
    -- burger = { 'BURGERS', '24 HOURS', shape = 'wedge', colour = 'yellow', letters = 'red' },
}

-- How bright a lit sign is at night, from 0.2 to 1. By day it is as bright as it can be. The brighter it is, the greyer its black letters look.
Config.Night = 0.5
