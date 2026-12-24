fx_version 'cerulean'
game 'gta5'

name 'gi0rgi0_stickers'
author 'Gi0rGi0'
description 'Car Stickers: your own PNG files on the body of cars, put on with one click'
version '1.0.0'

-- The server looks where players and cars are, and that needs OneSync (on by default).
dependency '/onesync'

shared_scripts { 'config.lua', 'texts.lua', 'settings.lua', 'sticker.lua' }
server_scripts { 'bridge.lua', 'pictures.lua', 'server.lua' }
client_scripts { 'client.lua', 'metal.lua', 'place.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/strip.css', 'html/strip.js', 'pictures/*.png', 'pictures/**/*.png' }
