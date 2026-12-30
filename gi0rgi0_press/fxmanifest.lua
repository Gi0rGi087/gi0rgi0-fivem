fx_version 'cerulean'
game 'gta5'

name 'gi0rgi0_press'
author 'Gi0rGi0'
description 'Press conference: one command, a whole room with your logo, and a lectern where your voice carries'
version '1.0.2'
url 'https://gi0rgi0gaming.com/scripts/press-conference'

-- The server looks where a player stands, and that needs OneSync (on by default).
dependency '/onesync'

shared_scripts { 'config.lua', 'texts.lua', 'layout.lua', 'settings.lua', 'plan.lua', 'looks.lua' }
server_scripts { 'bridge.lua', 'server.lua' }
client_scripts { 'keys.lua', 'room.lua', 'pictures.lua', 'voice.lua', 'client.lua', 'near.lua', 'film.lua', 'people.lua', 'place.lua' }

ui_page 'html/index.html'
files { 'html/*.html', 'html/*.css', 'html/*.js', 'html/*.ttf', 'pictures/*', 'stream/gi0_press.ytyp' }

-- The type file tells the game that the objects exist.
data_file 'DLC_ITYP_REQUEST' 'stream/gi0_press.ytyp'
