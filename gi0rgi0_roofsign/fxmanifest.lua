fx_version 'cerulean'
game 'gta5'

name 'gi0rgi0_roofsign'
author 'Gi0rGi0'
description 'Roof Sign: a lit sign with your own words on the roof of any car'
version '1.0.0'

-- The server looks who sits in which car, and that needs OneSync (on by default).
dependency '/onesync'

shared_scripts { 'config.lua', 'texts.lua', 'settings.lua', 'signs.lua', 'letters.lua', 'paint.lua' }
server_scripts { 'words.lua', 'bridge.lua', 'memory.lua', 'server.lua' }
client_scripts { 'roof.lua', 'client.lua', 'panel.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/panel.css', 'html/panel.js', 'html/letters.woff2', 'stream/gi0_roofsign.ytyp' }

-- The type file tells the game that the objects exist.
data_file 'DLC_ITYP_REQUEST' 'stream/gi0_roofsign.ytyp'
