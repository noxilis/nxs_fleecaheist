fx_version 'cerulean'
game 'gta5'

author 'Assistant'
description 'Braquage banque ESX Legacy (ox_lib, cooldown, police check, minijeu)'
version '1.1.0'

shared_script 'config.lua'

client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'server.lua'
}
