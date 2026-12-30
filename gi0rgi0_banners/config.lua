Config = {}

-- The command. An admin stands in a street and types /banners: the script finds the lamp posts and shows the banners, for him only, until he presses Enter.
-- /banners off takes them down, /banners on hangs them up again. /banners set christmas shows a set at once, /banners set auto goes by the date again.
Config.Command = 'banners'

-- 'auto' = the language of txAdmin. Or 'en', 'fr', 'de', 'es', 'pt', 'it', 'nl', 'pl', 'tr'. More languages: texts.lua
Config.Language = 'auto'

-- Who may do that: every admin who may use all commands (add_ace group.admin command allow), and whoever has the permission "banners.use", for example
-- in server.cfg: add_ace group.mod banners.use allow
-- Also players with one of these jobs (Qbox, QBCore, ESX), the number is the lowest grade: { mayor = 0, police = 4 }. Empty = no job may.
Config.Jobs = {}

-- Your own pictures: files in the folder "pictures", PNG or JPG, up to eight. They take turns from lamp to lamp, and hang whenever no season is on.
-- No spaces and no accents in their names: my_logo.png.
-- The best size is 576 x 1536 pixels. Any other shape works as well: a square logo comes into the middle, on a ground in its own colour.
Config.Pictures = { 'own_1.png', 'own_2.png', 'own_3.png' }

-- The seasons, each with its first and its last day. Their pictures are the files christmas_1, christmas_2 and so on in the folder "pictures".
-- false = not this one, for example summer = false. Easter moves every year, so it is counted from Easter Sunday; 'orthodox easter' is that of the
-- eastern churches. A season of your own needs a line here and pictures with its name: birthday = { '3 May', '5 May' } shows birthday_1.png and so on.
-- racenight = true has no date: racenight_1.png hangs when somebody types /banners racenight, or when one of your scripts asks for it (README).
Config.Seasons = {
    valentine = { '7 February', '15 February' },
    easter = { 'easter - 10', 'easter + 1' },
    summer = { '21 June', '31 August' },
    halloween = { '17 October', '1 November' },
    christmas = { '1 December', '2 January' },
}

-- The clock of your server machine says which day it is. Does it stand in another time zone than your players? So many hours are added, for example 2 or -5.
-- It is a fixed number: where your players have summer time and the machine has not, change it with the clocks.
Config.ClockShift = 0

-- How many metres of the street get banners: half of them to each side of the place where the admin stands.
Config.Length = 300

-- From how many metres the players see the banners: 50 to 1000.
Config.Distance = 350

-- More posts that may carry banners: the names of the lamp posts in a map that you have added, for example { 'my_map_lamp_01' }. Those of the game are known.
Config.Posts = {}

-- Words that may not stand in a name that somebody gives, for example in that of a season. Capitals, spaces, dots and accents make no difference, nor do
-- numbers, marks and "fancy" letters in the place of a letter: 'fuck' also finds "F.U C K", "FUCK1NG" and "F*CK". A word is found inside longer ones too. If
-- that hits harmless names, write it with a space before and after: ' ass ' forbids ASS, but not PASS and GRASS. All these are only examples: add what your server
-- does not want to read, in its language.
Config.BadWords = {
    'fuck', 'fucking', 'fucker', 'motherfucker', 'shit', 'shitty', 'bitch', 'bitches', 'asshole', ' ass ', 'porn', 'hitler',
    'merde', 'putain', 'hurensohn', 'arschloch', 'mierda', ' puta ', 'caralho', 'cazzo', 'kanker', 'kurwa', 'orospu',
}
