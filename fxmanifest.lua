fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'vvil_billing'
description 'Lets job members send invoices to nearby players through the sky_phone billing app, and pays the money into the job account'
author 'Virtual Village'
version '1.0.0'
repository 'https://github.com/YabusameR/vvil_billing'

shared_scripts { '@ox_lib/init.lua', 'config.lua', 'locales.lua' }
client_script 'client.lua'
server_scripts { '@oxmysql/lib/MySQL.lua', 'bridge.lua', 'server.lua' }

dependencies { 'ox_lib', 'oxmysql', 'sky_phone' }
