fx_version 'cerulean'
game 'gta5'

name 'gi0rgi0_restart'
author 'Gi0rGi0'
description 'Restart Clock: players see how long it is until the restart, and when it is cancelled'
version '1.0.1'

server_scripts { 'config.lua', 'texts.lua', 'server.lua' }
client_script 'client.lua'

ui_page 'html/index.html'
files { 'html/index.html', 'html/sign.css', 'html/sign.js', 'html/*.woff2' }
