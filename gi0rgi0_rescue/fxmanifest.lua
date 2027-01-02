fx_version 'cerulean'
game 'gta5'

name 'gi0rgi0_rescue'
author 'Gi0rGi0'
description 'Get Him Out: after a hard crash the driver is trapped, and whoever is near gets him out by hand'
version '1.0.0'
url 'https://gi0rgi0gaming.com/scripts/get-him-out'

-- The server looks who sits in which car and who stands beside it, and that needs OneSync (on by default).
dependency '/onesync'

shared_scripts { 'config.lua', 'texts.lua', 'settings.lua' }
server_scripts { 'bridge.lua', 'server.lua' }
client_scripts { 'sound.lua', 'client.lua', 'where.lua', 'out.lua', 'crash.lua', 'trapped.lua', 'helper.lua', 'try.lua' }

-- The page has nothing to show. It plays the sounds.
ui_page 'html/index.html'
files { 'pictures/*.png', 'html/index.html', 'html/sound.js', 'html/sounds/*.ogg', 'stream/gi0_rescue.ytyp' }

-- The type file tells the game that the hammer exists.
data_file 'DLC_ITYP_REQUEST' 'stream/gi0_rescue.ytyp'
