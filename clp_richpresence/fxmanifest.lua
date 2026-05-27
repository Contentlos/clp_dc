-- =============================================================================
--  clp_richpresence
--  Discord Rich Presence System für FiveM
--  Standalone + ESX Legacy Auto-Bridge
-- =============================================================================

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'clp'
description 'Modulares Discord Rich Presence System für FiveM (Standalone + ESX Legacy)'
version '1.0.0'

shared_scripts {
    'config.lua',
    'shared/locales.lua',
    'shared/utils.lua'
}

client_scripts {
    'client/bridge.lua',
    'client/zones.lua',
    'client/presence.lua',
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

-- Exports (Client)
-- exports['clp_richpresence']:SetCustomStatus(status)
-- exports['clp_richpresence']:ClearCustomStatus()
-- exports['clp_richpresence']:SetPreset(presetName)
-- exports['clp_richpresence']:GetCurrentPresenceData()
-- exports['clp_richpresence']:SetPrivacy(enabled)
