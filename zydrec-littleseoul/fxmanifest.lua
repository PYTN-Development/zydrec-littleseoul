fx_version 'cerulean'
games {'gta5'}
this_is_a_map 'yes'
lua54 'yes'

author 'Zydrec' -- discord for support: https://discord.gg/zhjdFVVAWG
version '1.2.1' -- upped version for portal.cfx.re but no changes
description 'Apartments located in Little Seoul'

server_script 'version_check.lua'

client_scripts {
	'config.lua', -- Do not delete or else interiors won't load.
	'client.lua'  -- Do not delete or else interiors won't load.
}

-- hopefully i opensourced it right, if not then just get it from github.
escrow_ignore {
    '**'
}