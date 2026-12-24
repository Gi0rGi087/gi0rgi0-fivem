fx_version 'cerulean'
game 'gta5'

name 'gi0rgi0_roadsign'
author 'Gi0rGi0'
description 'LED road sign: put one on the street, type your own text, and every player reads it'
version '1.0.2'

-- The server looks where a player stands, and that needs OneSync (on by default).
dependency '/onesync'

shared_scripts { 'config.lua', 'texts.lua', 'settings.lua', 'letters.lua', 'picture.lua', 'pages.lua' }
server_scripts { 'words.lua', 'bridge.lua', 'server.lua' }
client_scripts { 'client.lua', 'near.lua', 'place.lua', 'panel.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/panel.css', 'html/panel.js', 'stream/gi0_roadsign.ytyp' }

-- The type file tells the game that the objects exist.
data_file 'DLC_ITYP_REQUEST' 'stream/gi0_roadsign.ytyp'
