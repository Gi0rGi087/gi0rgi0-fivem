Config = {}

-- The command that puts up a complete car meet where you stand, and takes it away again.
-- Admins only: whoever has "command.carmeet" (group.admin usually has every command). '' = no command, only the objects.
Config.Command = 'carmeet'

-- A meet that stands from the start, for example by the river, where our night pictures were taken: Config.Place = vector4(673.0, -1474.0, 8.73, 15.0)
-- The server console prints this line whenever you put one up: copy it over the line below. What stands where: layout.lua
-- If it also prints Config.Without = { 24 }, objects are left out there, because a lamp post or a tree stands in their place.
-- The numbers count the objects in layout.lua, 1 is the first. After a change in layout.lua put the meet up again for new numbers.
Config.Place = nil

-- From how many metres players see it. More than 200 changes little: the objects themselves end between 60 and 260 metres.
Config.Distance = 150

-- The LED wall can show a web page instead of a picture, for example your website or the list of the show cars.
-- No advertising for other companies: Rockstar's rules for FiveM forbid it.
-- Leave it empty for the picture. The page runs in the game of every player within 80 metres of a wall, so use only pages that you trust.
Config.ScreenPage = ''
