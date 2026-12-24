fx_version 'cerulean'
game 'gta5'

name 'gi0rgi0_pricesign'
author 'Gi0rGi0'
description 'Price Sign: the sign at the petrol station that shows the real price in LED digits'
version '1.0.0'

-- The server looks where a player stands, and that needs OneSync (on by default).
dependency '/onesync'

shared_scripts { 'config.lua', 'texts.lua', 'settings.lua', 'prices.lua' }
server_scripts { 'letters.lua', 'print.lua', 'stations.lua', 'petrol.lua', 'bridge.lua', 'server.lua' }
client_scripts { 'objects.lua', 'digits.lua', 'letters.lua', 'print.lua', 'client.lua', 'place.lua', 'change.lua', 'near.lua' }

-- pump.lua is for your petrol script (README). The type file tells the game that the objects exist.
files { 'pump.lua', 'pictures/*.png', 'stream/gi0_pricesign.ytyp' }
data_file 'DLC_ITYP_REQUEST' 'stream/gi0_pricesign.ytyp'
