fx_version 'cerulean'
game 'gta5'

author 'Gi0rGi0'
description 'Item kits: give kits by staff command; players claim a starter kit once'
version '1.1.1'

shared_scripts {
    'config.lua',
    'shared/locale.lua',
    'locales/en.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/bridge.lua',
    'server/main.lua',
}

dependency 'oxmysql'
