fx_version 'cerulean'
games {'gta5'}
this_is_a_map 'yes'
lua54 'yes'

author 'Zydrec (original creator) & PYTN (fork author and maintainer)'
version '1.2.1'
description 'Apartments located in Little Seoul'

server_script 'version_check.lua'

client_scripts {
	'config.lua', -- Do not delete or else interiors won't load.
	'client.lua'  -- Do not delete or else interiors won't load.
}