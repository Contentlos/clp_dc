-- =============================================================================
--  clp_richpresence – config.lua
--  Zentrale Konfiguration. Hier wird alles eingestellt.
-- =============================================================================

Config = {}

-- -----------------------------------------------------------------------------
--  Allgemein
-- -----------------------------------------------------------------------------

-- Debug-Modus: schreibt saubere [clp_richpresence] Logs in die F8-Konsole.
-- In Produktion ausschalten.
Config.Debug = false

-- Locale (Schlüssel aus shared/locales.lua)
Config.Locale = 'de'

-- Discord Application ID (im Discord Developer Portal erstellt)
-- WICHTIG: Diese ID muss als number eingetragen werden, ohne Anführungszeichen.
Config.DiscordAppId = 123456789012345678

-- -----------------------------------------------------------------------------
--  Server-Branding
-- -----------------------------------------------------------------------------

-- Aktiv genutzter Server-Profil-Key (siehe Config.ServerProfiles)
-- Wenn nil oder unbekannt, werden die direkten Werte unten benutzt.
Config.ActiveServerProfile = 'default'

-- Direkte Server-Werte (Fallback, falls kein Profil aktiv)
Config.ServerName = 'Noun City RP'
Config.MaxPlayers = 128

-- Mehrere Server-Profile (Multi-Server Branding)
-- So kannst du dieselbe Resource für mehrere Server nutzen.
Config.ServerProfiles = {
    default = {
        serverName = 'Noun City RP',
        maxPlayers = 128
    },
    test = {
        serverName = 'Noun City RP – Testserver',
        maxPlayers = 32
    },
    event = {
        serverName = 'Noun City RP – Event Night',
        maxPlayers = 200
    }
}

-- -----------------------------------------------------------------------------
--  Update-Verhalten
-- -----------------------------------------------------------------------------

-- Hauptintervall für Rich Presence Aktualisierungen (ms).
-- Discord respektiert Updates erst alle ~15s zuverlässig – kein Spam-Modus.
Config.UpdateInterval = 60000

-- Wie oft der Status (zu Fuß / Auto / Heli / etc.) geprüft wird (ms).
-- Status-Detection ist günstig, darf öfter laufen.
Config.StatusCheckInterval = 5000

-- Wie oft Zone/Straße neu ermittelt werden (ms).
Config.ZoneCheckInterval = 10000

-- Rotation: Wenn ein Preset mehrere `templates` definiert,
-- wird zwischen ihnen rotiert. Intervall in ms.
-- Auf 0 setzen, um Rotation komplett zu deaktivieren.
Config.RotationInterval = 120000

-- -----------------------------------------------------------------------------
--  Verhalten bei fehlenden Daten
-- -----------------------------------------------------------------------------

-- Wenn ein Platzhalter im Template nicht aufgelöst werden kann:
--  'empty'   -> leerer String
--  'unknown' -> ersetzt durch Config.UnknownLabel
--  'keep'    -> Platzhalter bleibt stehen (nur Debug, nicht empfohlen)
Config.MissingPlaceholderBehavior = 'unknown'
Config.UnknownLabel = 'Unbekannt'

-- -----------------------------------------------------------------------------
--  Discord Buttons (max. 2, Discord-Limit)
-- -----------------------------------------------------------------------------

Config.Buttons = {
    {
        enabled = true,
        label = 'Discord beitreten',
        url = 'https://discord.gg/deinserver'
    },
    {
        enabled = true,
        label = 'Server joinen',
        url = 'fivem://connect/127.0.0.1:30120'
    }
}

-- -----------------------------------------------------------------------------
--  Aktives Preset
-- -----------------------------------------------------------------------------

-- Standard-Preset, das beim Start angewendet wird.
-- Kann durch JobPresets, /presencepreset und exports['clp_richpresence']:SetPreset überschrieben werden.
Config.ActivePreset = 'default'

-- Erlaubt dem Spieler, sein lokales Preset per Befehl zu ändern?
Config.AllowClientPresetChange = true

-- -----------------------------------------------------------------------------
--  Job-basierte Presets (automatisches Matching)
--  Wird ein passender Job erkannt, wird das zugeordnete Preset gewählt.
-- -----------------------------------------------------------------------------

Config.JobPresets = {
    police       = 'police',
    sheriff      = 'police',
    statepolice  = 'police',
    ambulance    = 'ems',
    doctor       = 'ems',
    mechanic     = 'mechanic',
    tuner        = 'mechanic'
    -- Alle anderen Jobs nutzen Config.ActivePreset (bzw. das vom Spieler gewählte).
}

-- -----------------------------------------------------------------------------
--  Presets
--  Jedes Preset darf eigene Assets, Texte, Templates und Buttons haben.
--  `template`  -> einzelnes Template
--  `templates` -> Liste, zwischen denen rotiert wird (überschreibt `template`)
-- -----------------------------------------------------------------------------

Config.Presets = {

    default = {
        largeAsset = 'logo',
        largeText  = '{serverName}',
        smallAsset = 'small_logo',
        smallText  = 'Hardcore Roleplay',
        template   = '{serverName} | ID: {id} | {players}/{maxPlayers} Spieler'
    },

    cyberpunk = {
        largeAsset = 'cyber_logo',
        largeText  = '{serverName} – Neon District',
        smallAsset = 'pulse',
        smallText  = '{status}',
        templates  = {
            '⚡ {name} | {jobLabel} | {players}/{maxPlayers} online',
            '⚡ Neon Streets | {zone} | {players}/{maxPlayers}',
            '⚡ {status} | Verbunden mit {serverName}'
        }
    },

    hardcore = {
        largeAsset = 'rp_logo',
        largeText  = 'Realistisches Hardcore RP',
        smallAsset = 'status',
        smallText  = '{zone}',
        template   = '{name} lebt in {serverName} | ID: {id}'
    },

    police = {
        largeAsset = 'police',
        largeText  = 'Government Service',
        smallAsset = 'badge',
        smallText  = '{jobGradeLabel}',
        template   = '👮 {name} | {jobLabel} | Dienststatus aktiv',
        buttons = {
            {
                enabled = true,
                label = 'Karriere starten',
                url = 'https://discord.gg/deinserver'
            }
        }
    },

    ems = {
        largeAsset = 'ems',
        largeText  = 'Medical Department',
        smallAsset = 'heartbeat',
        smallText  = '{status}',
        template   = '🚑 {name} | {jobGradeLabel} | {players}/{maxPlayers}'
    },

    mechanic = {
        largeAsset = 'mechanic',
        largeText  = 'Werkstattdienst',
        smallAsset = 'wrench',
        smallText  = '{jobGradeLabel}',
        template   = '🔧 {name} | {jobLabel} | Standort: {zone}'
    },

    underground = {
        largeAsset = 'underground',
        largeText  = '{serverName}',
        smallAsset = 'street',
        smallText  = 'Unterwegs in der Stadt',
        templates  = {
            'Unterwegs in der Stadt | {players}/{maxPlayers}',
            'Irgendwo in {zone}',
            'Verbunden mit {serverName}'
        }
    },

    minimal = {
        largeAsset = 'logo',
        largeText  = '{serverName}',
        smallAsset = nil,
        smallText  = nil,
        template   = '{serverName} | {players}/{maxPlayers} Spieler'
    }
}

-- -----------------------------------------------------------------------------
--  Custom Zones (überschreiben GTA-Zonen, wenn Spieler im Radius ist)
-- -----------------------------------------------------------------------------

Config.CustomZones = {
    {
        label  = 'Pillbox Medical Center',
        coords = vector3(306.0, -590.0, 43.0),
        radius = 100.0
    },
    {
        label  = 'Red Circle Nightclub',
        coords = vector3(-561.0, 286.0, 82.0),
        radius = 90.0
    },
    {
        label  = 'Mechaniker Werkstatt',
        coords = vector3(-211.0, -1324.0, 30.0),
        radius = 80.0
    }
}

-- -----------------------------------------------------------------------------
--  Status-Texte (frei überschreibbar)
--  Platzhalter wie {jobLabel} werden auch hier ersetzt.
-- -----------------------------------------------------------------------------

Config.StatusTexts = {
    walking   = 'Zu Fuß unterwegs',
    driving   = 'Fährt durch die Stadt',
    passenger = 'Als Beifahrer unterwegs',
    flying    = 'In der Luft unterwegs',
    boating   = 'Auf dem Wasser unterwegs',
    swimming  = 'Im Wasser',
    dead      = 'Bewusstlos',
    armed     = 'Bewaffnet unterwegs',
    duty      = 'Im Dienst als {jobLabel}',
    default   = 'Erkundet die Stadt'
}

-- -----------------------------------------------------------------------------
--  Privacy Mode
--  Spieler kann mit /presenceprivacy private Daten ausblenden lassen.
-- -----------------------------------------------------------------------------

Config.Privacy = {
    -- Daten, die im Privacy-Modus ausgeblendet werden
    hideName     = true,
    hideJob      = true,
    hideZone     = true,
    hideStatus   = false,
    -- Ersatzwerte
    nameLabel    = 'Anonym',
    jobLabel     = 'Privat',
    zoneLabel    = 'Privat',
    -- Template, das im Privacy-Modus IMMER genutzt wird (override)
    -- Auf false setzen, wenn nur Werte ersetzt werden sollen.
    forceTemplate = '{serverName} | {players}/{maxPlayers} Spieler'
}
