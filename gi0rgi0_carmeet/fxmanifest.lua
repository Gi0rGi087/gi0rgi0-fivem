fx_version 'cerulean'
game 'gta5'

name 'gi0rgi0_carmeet'
author 'Gi0rGi0'
description 'Objects for car meets and car shows, and a command that puts up a complete meet'
version '1.0.3'

-- Where the meet stands reaches the players through the shared state, and that needs OneSync (on by default).
dependency '/onesync'

-- The type file tells the game that the objects exist.
files {
    'stream/gi0_carmeet.ytyp',
    'pictures/*.png',
}
data_file 'DLC_ITYP_REQUEST' 'stream/gi0_carmeet.ytyp'

shared_scripts {
    'config.lua',
    'layout.lua',
}
client_scripts {
    'objects.lua',
    'client.lua',
    'meet.lua',
}
server_scripts { 'objects.lua', 'server.lua' }
