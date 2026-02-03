fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'M1'
description 'Cyberpunk Bio-Mods'
version '1.4.0'

ui_page 'html/index.html'

files {
  'html/index.html',
  'html/style.css',
  'html/script.js',
  'html/assets/*.png'
}

client_scripts {
  'client/client.lua'
}

server_scripts {
  'server/server.lua'
}

dependencies {
  'ox_inventory',
  'es_extended'
}
