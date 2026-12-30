fx_version 'cerulean'
game 'gta5'

name 'gi0rgi0_flashmob'
author 'Gi0rGi0'
description 'Flash mob: one command, and the whole street dances in step with you'
version '1.0.1'
url 'https://gi0rgi0gaming.com/scripts/flash-mob'

-- The server looks where a player stands, and that needs OneSync (on by default).
dependency '/onesync'

shared_scripts { 'config.lua', 'texts.lua', 'dances.lua', 'plan.lua', 'settings.lua' }
server_scripts { 'music.lua', 'songs.lua', 'bridge.lua', 'server.lua' }
client_scripts { 'client.lua', 'clock.lua', 'sound.lua', 'menu.lua', 'speaker.lua', 'crew.lua', 'street.lua', 'dance.lua' }

ui_page 'html/index.html'
files {
    'html/*.html', 'html/*.css', 'html/*.js', 'html/*.ttf', 'stream/gi0_flashmob.ytyp',
    'music/*.ogg', 'music/electro/*.ogg', 'music/house/*.ogg', 'music/rnb/*.ogg', 'music/disco/*.ogg', 'music/hiphop/*.ogg',
}

-- The type file tells the game that the loudspeaker exists.
data_file 'DLC_ITYP_REQUEST' 'stream/gi0_flashmob.ytyp'
