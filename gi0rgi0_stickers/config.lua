Config = {}

-- The command: stand beside a car, look at it and type /stickers. And /stickers clear takes all of them off that car. '' = no command.
Config.Command = 'stickers'

-- A key that does the same, for example 'F9'. '' = none. Players can change it: GTA settings, Key Bindings, FiveM.
-- Choose it before you open: players who have joined before keep the first key they got.
Config.Key = ''

-- An item that does the same when a player uses it, for example 'stickers' (Qbox, QBCore, ESX). It has to exist in your inventory already, and it is
-- not used up. '' = none.
Config.Item = ''

-- 'auto' = the language of txAdmin. Or 'en', 'fr', 'de', 'es', 'pt', 'it', 'nl', 'pl', 'tr'. More languages: texts.lua
Config.Language = 'auto'

-- Who may put stickers on every car, and take them off: players with one of these jobs (Qbox, QBCore, ESX). The number is the lowest grade.
-- Also whoever has the permission "stickers.use", for example in server.cfg: add_ace group.tuners stickers.use allow
Config.Jobs = { mechanic = 0 }

-- true = every player may do it on his own car, the one that his character owns (Qbox, QBCore, ESX). Without a framework: the car that he was the last to drive.
Config.OwnCar = true

-- true = everybody on every car.
Config.Everyone = false

-- Staff may do everything. That is whoever has the permission "stickers.staff", and every admin who may use all commands (add_ace group.admin command allow).

-- How many stickers one car can have.
Config.PerCar = 8

-- How small and how large a sticker can be: metres along its longer side.
Config.Smallest = 0.08
Config.Largest = 3.0

-- true = the stickers on players' cars are kept with the number plate: they are there again after a restart, and when the car comes out of the garage.
-- false = they are gone when the car is gone.
Config.Keep = true

-- The stickers of a car that nobody has seen for so many days are forgotten. 0 = never.
Config.Forget = 90

-- From how many metres players see the stickers.
Config.Distance = 120

-- Only if another script (graffiti, another sticker script) shows our pictures, or we show the ones of that script: the game has numbers for such pictures,
-- and two scripts must not use the same. Write the numbers of the other script here, and we leave them alone, for example { 10000, 10001 }.
Config.LeaveFree = {}
