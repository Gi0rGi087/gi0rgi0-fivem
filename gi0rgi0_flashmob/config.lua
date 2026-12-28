Config = {}

-- The command. /flashmob opens a small menu: choose the music, and the street dances with you. The same command ends it. /flashmob house begins at once, with
-- the music of that style. /flashmob volume 40 is for the ears of whoever types it, 0 = no music. For staff: /flashmob clear ends all of them.
-- '' = no command, then only other scripts can start one (README).
Config.Command = 'flashmob'

-- A key that does the same as the command, for example 'F10'. '' = none. Players can change it: GTA settings, Key Bindings, FiveM.
-- Choose it before you open: players who have joined before keep the first key they got.
Config.Key = ''

-- 'auto' = the language of txAdmin. Or 'en', 'fr', 'de', 'es', 'pt', 'it', 'nl', 'pl', 'tr'. More languages: texts.lua
Config.Language = 'auto'

-- WHO -----------------------------------------------------------------------------------------------------------------------------
-- true = everybody may start one. false = only the jobs below, whoever has the permission "flashmob.use", and staff.
-- Everybody may join in any case.
Config.Everyone = true

-- Only with Config.Everyone = false: players with one of these jobs (Qbox, QBCore, ESX). The number is the lowest grade, for example { dj = 0, police = 3 }
Config.Jobs = {}

-- Staff start one anywhere and without a pause, and end those of others. That is whoever has the permission "flashmob.staff", and every admin who may use all
-- commands (add_ace group.admin command allow).

-- WHERE ---------------------------------------------------------------------------------------------------------------------------
-- Nobody starts one within so many metres of these points: x, y, z, metres. Stand somewhere and type /coords or look into your admin menu for the numbers.
Config.NotHere = {
    { 298.0, -584.0, 43.0, 70 },                       -- Pillbox Hill Medical Center
    { 441.0, -982.0, 30.0, 70 },                       -- police, Mission Row
    { 306.0, -1435.0, 30.0, 70 },                      -- Central Los Santos Medical Center
    { -455.0, -340.0, 34.0, 80 },                      -- Mount Zonah Medical Center
    { -1095.0, -825.0, 19.0, 80 },                     -- police, Vespucci
    { 366.0, -1602.0, 29.0, 70 },                      -- sheriff, Davis
    { 637.0, 1.0, 82.0, 60 },                          -- police, Vinewood
    { 826.0, -1290.0, 28.0, 60 },                      -- police, La Mesa
    { -561.0, -133.0, 38.0, 60 },                      -- police, Rockford Hills
    { 1839.0, 3673.0, 34.0, 60 },                      -- medical centre, Sandy Shores
    { 1853.0, 3687.0, 34.0, 50 },                      -- sheriff, Sandy Shores
    { -247.0, 6331.0, 32.0, 50 },                      -- medical centre, Paleto Bay
    { -448.0, 6013.0, 31.0, 50 },                      -- sheriff, Paleto Bay
}

-- As soon as one place stands in this list, a flash mob is possible only there. For example { 195.0, -934.0, 30.0, 80 }, which is Legion Square.
Config.OnlyHere = {}

-- HOW OFTEN -----------------------------------------------------------------------------------------------------------------------
-- How many minutes one lasts. Whoever has started it can end it earlier.
Config.Minutes = 3

-- How many minutes a player waits after their own before they can start the next one. 0 = no pause.
Config.Pause = 5

-- How many minutes nobody starts one where one has just been (within Config.Apart). 0 = at once.
Config.Rest = 1

-- How many may run on the server at the same time, and how many metres have to be between two, so that nobody hears two songs at once.
Config.Total = 3
Config.Apart = 160

-- HOW MANY ------------------------------------------------------------------------------------------------------------------------
-- How many people of the game dance at most, from 0 to 120. Players who join do not count.
Config.Dancers = 40

-- true = where fewer people are on the street, others come around the corner and join. false = only those who are there already.
Config.Extras = true

-- MUSIC ---------------------------------------------------------------------------------------------------------------------------
-- How far it can be heard, in metres, and how loud it is beside the loudspeaker, in per cent. Players can make it softer for themselves, or switch it off.
Config.Reach = 70
Config.Volume = 70                                     -- 50 if people have to talk over it, for example where players stream

-- The small loudspeaker on the ground, and its light that beats with the music. false = without.
Config.Speaker = true
Config.Light = true
