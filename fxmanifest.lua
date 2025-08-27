fx_version 'cerulean'
lua54 'yes'
use_experimental_fxv2_oal 'yes'
game 'gta5'

name 'mad-cane'
version '29.3.892'
description 'canes canes and more canes'
author 'MadCap'

dependencies {
    'ox_lib'
}

shared_scripts {
    '@ox_lib/init.lua',
}

client_scripts {
    'bridge/**/client.lua',
    'client.lua'
}

server_scripts {
    'server.lua'
}

files {
    'config.lua'
}
