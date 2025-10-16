fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'fplock'
author 'Bert'
description 'First-person camera lock with /fp [on|off], export IsFirstPersonLocked()'
version 'v1.1.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'server.lua'
}
