fx_version 'cerulean'
game 'gta5'

name 'gi0rgi0_banners'
author 'Gi0rGi0'
description 'Street Banners: your own pictures on the lamp posts of a street, and they change with the season'
version '1.0.2'
url 'https://gi0rgi0gaming.com/scripts/street-banners'

-- The server looks where a player stands, and that needs OneSync (on by default).
dependency '/onesync'

shared_scripts { 'config.lua', 'texts.lua', 'street.lua' }
server_scripts { 'bridge.lua', 'words.lua', 'calendar.lua', 'sets.lua', 'server.lua' }
client_scripts { 'client.lua', 'pictures.lua', 'road.lua', 'find.lua', 'choose.lua' }

ui_page 'html/page.html'
files { 'html/page.html', 'html/page.css', 'html/page.js', 'pictures/*', 'stream/gi0_banners.ytyp' }

-- The type file tells the game that the objects exist.
data_file 'DLC_ITYP_REQUEST' 'stream/gi0_banners.ytyp'

