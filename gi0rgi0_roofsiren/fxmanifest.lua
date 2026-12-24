fx_version 'cerulean'
game 'gta5'

name 'gi0rgi0_roofsiren'
author 'Gi0rGi0'
description 'Roof Siren: an arm out of the window puts a flashing siren on the roof of any car'
version '1.0.1'

-- The server looks who sits in which car, and that needs OneSync (on by default).
dependency '/onesync'

shared_scripts { 'config.lua', 'texts.lua', 'siren.lua' }
server_scripts { 'bridge.lua', 'server.lua' }
client_scripts { 'client.lua', 'roof.lua', 'hand.lua' }

files { 'stream/gi0_roofsiren.ytyp' }

-- The type file tells the game that the objects exist.
data_file 'DLC_ITYP_REQUEST' 'stream/gi0_roofsiren.ytyp'
