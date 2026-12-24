Config = {}

-- Numbers have a point and no comma: 1.79. If something in here cannot be used, the server console says what, and what counts until then.

-- The lines of a sign, from the top to the bottom. Up to four are shown: the first four that have a price.
-- fuel: 'regular', 'plus', 'premium', 'diesel', 'electric' or 'kerosene'. price: what it costs as long as no petrol script says something else.
-- colour of the digits: 'red', 'green', 'amber' or 'white'. The name comes in the language of the server; for your own write name = 'SUPER E10'.
Config.Lines = {
    { fuel = 'regular', price = 1.79, colour = 'red' },
    { fuel = 'plus', price = 2.05, colour = 'red' },
    { fuel = 'diesel', price = 1.65, colour = 'green' },
    { fuel = 'electric', price = 0.42, colour = 'amber', unit = '$/kWh' },
}

-- What stands small under every name: '$/L', '€/L', 'per litre', '$/gal'. '' = nothing. A line can have a unit of its own, see above.
Config.Unit = '$/L'

-- Digits after the point, from 0 to 3. There is room for four digits in all: a large price gets fewer after the point by itself.
Config.Decimals = 2

-- What stands at the top: '' = our picture with the pump. Or your own name, for example 'GROVE FUEL', and the colour behind it.
-- You have a picture of your own? Put it into the folder "pictures".
Config.Name = ''
Config.NameColour = '3B1A6E'

-- 'auto' = the prices of your petrol script, if it is one from our list (README, "Your petrol script"). It has another name on your server? Then write that name:
-- Config.Petrol = 'my_fuel'. false = you have none, or one that asks the signs: always the prices from Config.Lines.
-- Beside a petrol script that we cannot read the signs show Config.Lines, and nobody can change a price: the pumps would not charge it.
Config.Petrol = 'auto'

-- Prices that move by themselves, at every station in another way. every: minutes between two moves. step: how much a price moves at most, 0.04 = 4 percent.
-- false = they stay. Prices that somebody has set by hand always stay. It works where the pumps charge what the sign says (README).
Config.Market = false
-- Config.Market = { every = 30, step = 0.04 }

-- How far a price may go from the normal one, by itself or when somebody changes it at the sign: from 0.7 times to 1.5 times.
Config.Least, Config.Most = 0.7, 1.5

-- true = a tall sign stands at every petrol station of the map from the first start. false = signs stand only where staff put them.
Config.Ready = true

-- Who may change the prices at a sign, at every station: players with one of these jobs (Qbox, QBCore, ESX). The number is the lowest grade: { mechanic = 3 }
-- Also whoever has the permission "pricesign.use", for example in server.cfg: add_ace group.petrol pricesign.use allow
Config.Jobs = {}

-- Staff put signs up, pack them up and change every price. That is whoever has the permission "pricesign.staff", and every admin who may use
-- all commands (add_ace group.admin command allow).

-- The command of the staff, one word: /pricesign puts up a tall sign, /pricesign small a small one. All the others are in the README. '' = none.
Config.Command = 'pricesign'

-- 'auto' = the language of txAdmin. Or 'en', 'fr', 'de', 'es', 'pt', 'it', 'nl', 'pl', 'tr'. More languages: texts.lua
Config.Language = 'auto'

-- How bright the digits are at night, from 0.2 to 1. By day they are as bright as they can be.
Config.Night = 0.6

-- At a sign: 'auto' = with ox_target or qb-target the player picks from its list, otherwise a hint says E and G. false = always the hint.
Config.Target = 'auto'

-- What a vehicle takes. This counts only if your petrol script asks the sign for the price (README, "Your petrol script"). The numbers are the classes of
-- the game: 6 sports cars, 7 super cars, 22 racing cars, 10 industrial, 11 utility, 12 vans, 20 commercial. Electric cars take 'electric', all others
-- 'regular'. If a station does not have it, the price of 'regular' counts.
Config.Takes = { plus = { 6, 7, 22 }, diesel = { 10, 11, 12, 20 } }
