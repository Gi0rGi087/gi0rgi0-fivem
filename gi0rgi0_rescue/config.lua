Config = {}

-- true = whoever crashes hard enough is trapped in his car. false = nobody is, only the command below and your other scripts trap somebody.
Config.Crash = true

-- So many km/h have to be lost at one blow. 90 is a container at 90 km/h. A lower number traps people more often. A kerb never does, whatever stands here.
Config.Speed = 90

-- So many minutes have to pass before the same player can be trapped again. 0 = every hard crash.
Config.Pause = 20

-- The first question for you: robbers crash most. Should a robber be trapped in front of the police?
-- false = nobody is trapped while a police siren is on within 100 metres, and whoever is trapped can get out at once when one comes near. true = sirens do not matter.
Config.Chase = false

-- Sirens that come to help and not to arrest. An addon ambulance or fire engine counts by itself when the job of whoever drives it is an ambulance job, or stands in Config.Jobs
-- below and is no police. So you need this list only for vehicles that people drive without such a job: names of models.
Config.HelpCars = { 'ambulance', 'firetruk', 'lguard' }

-- Who can help: true = every player. false = only these jobs, with their lowest grade (Qbox, QBCore, ESX), and whoever has the permission "rescue.help".
-- For example in server.cfg: add_ace group.firefighter rescue.help allow
Config.Everyone = true
Config.Jobs = { fire = 0, ambulance = 0, police = 0 }

-- An item that somebody needs to break glass, for example 'emergency_hammer'. It is not used up. false = everybody has a hammer. A door is bent open without it.
Config.Item = false

-- The driver can always get out by himself: after so many seconds when nobody is within 60 metres, and after so many when somebody could help.
Config.AloneAfter = 15
Config.FreeAfter = 45

-- An unconscious driver waits for so many seconds, up to 900, then he is left to your ambulance script. If your ambulance needs longer to get there, write a higher number.
Config.Unconscious = 45

-- Vehicles in which nobody is trapped: class numbers and names of models. 8 = motorbikes, 13 = bicycles, 14 = boats, 15 = helicopters, 16 = planes, 18 = police, fire and
-- ambulance, 19 = army, 21 = trains, 22 = racing cars. The names are open cars. A convertible whose roof is down and a car without doors never count.
Config.NotIn = { 8, 13, 14, 15, 16, 18, 19, 21, 22, 'bodhi2', 'kalahari', 'locust', 'mamba', 'manana', 'peyote', 'raptor', 'sm722', 'stinger' }

-- Places where nobody is trapped, for example a race track: Config.NotHere = { { x = 1130.0, y = 3180.0, radius = 400 } }
Config.NotHere = {}

-- The command for staff, one word: /trapped me, /trapped 12 (the number of a player), /trapped off (lets everybody out), /trapped test (a crashed car with a driver of the
-- game, to try it alone). Staff are those with the permission "rescue.staff" and every admin who may use all commands. '' = no command.
Config.Command = 'trapped'

-- 'auto' = the language of txAdmin. Or 'en', 'fr', 'de', 'es', 'pt', 'it', 'nl', 'pl', 'tr'. More languages: texts.lua
Config.Language = 'auto'
