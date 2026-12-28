fx_version 'cerulean'
game 'gta5'

name 'gi0rgi0_shutter'
author 'Gi0rGi0'
description 'Roller shutter: pull it down by hand and the shop is shut, with your own picture on it'
version '1.0.3'

-- The server looks where a player stands, and that needs OneSync (on by default).
dependency '/onesync'

shared_scripts { 'config.lua', 'texts.lua', 'moves.lua' }
server_scripts { 'bridge.lua', 'server.lua', 'hours.lua' }
client_scripts { 'sound.lua', 'client.lua', 'curtain.lua', 'paint.lua', 'fit.lua', 'near.lua', 'place.lua', 'panel.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/panel.css', 'html/panel.js', 'html/paint.js', 'html/sound.js', 'html/*.woff2', 'html/sounds/*.ogg', 'pictures/*', 'stream/gi0_shutter.ytyp' }

-- The type file tells the game that the objects exist.
data_file 'DLC_ITYP_REQUEST' 'stream/gi0_shutter.ytyp'
