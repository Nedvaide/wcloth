fx_version 'cerulean'
game 'gta5'

name 'warni_clothes'
author 'Twarni'


lua54 'yes'

shared_scripts {
   -- '@ox_lib/init.lua' -- si tu l’utilises, sinon commente
}

server_scripts {
    '@mysql-async/lib/MySQL.lua', -- ou oxmysql, adapte
    'server/sv_clothes.lua'
}

client_scripts {
    'client/cl_clothes.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js'
}
