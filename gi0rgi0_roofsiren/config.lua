Config = {}

-- The key, for the driver and whoever sits beside him. Tap: the siren goes on the roof and flashes. Tap again: the flashing stops and starts. Hold: he takes
-- it off. '' = no key. Players can change it: GTA settings, Key Bindings, FiveM. Choose it before you open: who has joined before keeps the first key he got.
Config.Key = 'J'

-- The key for the sound. Tap: on. Tap again: off. It works as soon as the siren is on the roof. '' = no key.
Config.SoundKey = 'U'

-- The command does the same: /roofsiren, with a colour /roofsiren red, the sound /roofsiren sound, and /roofsiren off takes it away. '' = no command.
Config.Command = 'roofsiren'

-- 'auto' = the language of txAdmin. Or 'en', 'fr', 'de', 'es', 'pt', 'it', 'nl', 'pl', 'tr'. More languages: texts.lua
Config.Language = 'auto'

-- Who may use it, and in which colours: 'blue', 'red', 'amber', 'green', 'white' (Qbox, QBCore, ESX). The key takes the first colour, the others come
-- with the command. grade = the lowest grade, for example detective = { 'blue', grade = 2 }.
-- Also whoever has the permission "roofsiren.use", in every colour. For example in server.cfg: add_ace group.undercover roofsiren.use allow
Config.Jobs = {
    police = { 'blue', 'red' }, sheriff = { 'blue', 'red' }, bcso = { 'blue', 'red' }, sasp = { 'blue', 'red' },
    ambulance = { 'red', 'blue' },
    mechanic = { 'amber' }, tow = { 'amber' },
}

-- Colours that every player may use, for example { 'amber' }. false = none.
Config.Everyone = false

-- Which colours have a sound, and which one: 'wail', 'yelp' or 'warning', the sirens of the game's own police cars. false = no sound at all.
-- Or a sound of a pack that you have, with the name of its set: blue = { 'SIREN_ALPHA', 'DLC_WMSERVERSIRENS_SOUNDSET' }
Config.Sound = { blue = 'wail', red = 'wail' }

-- How it flashes: 'single', 'double', 'triple', or a rhythm of your own in milliseconds: on, off, on, off ... All players see the same flash.
Config.Flash = 'double'

-- The arm out of the window. false = the siren is just there.
Config.Arm = true
