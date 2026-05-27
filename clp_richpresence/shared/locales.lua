-- =============================================================================
--  shared/locales.lua – Übersetzungen
-- =============================================================================

Locales = Locales or {}

Locales.de = {
    -- Allgemein
    resource_ready          = 'clp_richpresence ist bereit',
    esx_detected            = 'ESX erkannt',
    esx_not_detected        = 'ESX nicht erkannt – Standalone-Modus aktiv',
    preset_loaded           = 'Preset geladen: %s',
    preset_unknown          = 'Unbekanntes Preset: %s',
    presence_updated        = 'Presence aktualisiert',
    player_status           = 'Spielerstatus: %s',
    zone_detected           = 'Zone: %s',

    -- Commands
    cmd_presence_status     = '^3[clp_richpresence]^0 Aktives Preset: ^2%s^0 | Status: ^2%s^0 | Presence: ^2%s^0',
    cmd_preset_changed      = '^3[clp_richpresence]^0 Preset gewechselt zu: ^2%s^0',
    cmd_preset_invalid      = '^1[clp_richpresence]^0 Unbekanntes Preset: ^1%s^0',
    cmd_preset_forbidden    = '^1[clp_richpresence]^0 Du darfst dein Preset nicht selbst ändern.',
    cmd_privacy_on          = '^3[clp_richpresence]^0 Privacy-Modus ^2aktiviert^0. Deine Daten werden ausgeblendet.',
    cmd_privacy_off         = '^3[clp_richpresence]^0 Privacy-Modus ^1deaktiviert^0.',

    -- Fehler
    error_no_appid          = 'Keine Discord Application ID konfiguriert (Config.DiscordAppId).',
    error_no_preset         = 'Kein Preset zum Anwenden vorhanden.',
    error_invalid_button    = 'Ungültiger Button (Label/URL fehlt).'
}

-- Hilfsfunktion: Übersetzung mit String-Format-Support
function L(key, ...)
    local locale = (Config and Config.Locale) or 'de'
    local table  = Locales[locale] or Locales.de
    local text   = table[key]
    if not text then return key end
    if select('#', ...) > 0 then
        return string.format(text, ...)
    end
    return text
end
