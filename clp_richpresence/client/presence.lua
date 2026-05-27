-- =============================================================================
--  client/presence.lua
--  Baut Placeholder-Daten, wendet Template an, setzt Discord Rich Presence.
--  Cache verhindert redundante Native-Calls.
-- =============================================================================

CLP = CLP or {}
CLP.Presence = CLP.Presence or {}

local lastApplied = nil

-- -----------------------------------------------------------------------------
--  Preset Resolver – berücksichtigt JobPresets und override durch SetPreset
-- -----------------------------------------------------------------------------

local currentPresetKey  = nil
local clientOverrideKey = nil    -- vom Spieler via Command/Export gesetzt

function CLP.Presence.SetPresetOverride(name)
    if not name then
        clientOverrideKey = nil
        return true
    end
    if not Config.Presets[name] then
        return false
    end
    clientOverrideKey = name
    return true
end

function CLP.Presence.GetActivePresetKey()
    -- 1) Client-Override (Command/Export)
    if clientOverrideKey and Config.Presets[clientOverrideKey] then
        return clientOverrideKey
    end

    -- 2) Job-basiertes Preset
    local job = CLP.Bridge.GetJob()
    if job and job.name and Config.JobPresets and Config.JobPresets[job.name] then
        local mapped = Config.JobPresets[job.name]
        if Config.Presets[mapped] then return mapped end
    end

    -- 3) Default aus Config
    if Config.Presets[Config.ActivePreset] then
        return Config.ActivePreset
    end

    -- 4) Fallback: erstes Preset, das es gibt
    for k, _ in pairs(Config.Presets or {}) do return k end

    return nil
end

-- -----------------------------------------------------------------------------
--  Daten-Sammler
-- -----------------------------------------------------------------------------

local function getServerName()
    local profile = Config.ActiveServerProfile and Config.ServerProfiles and Config.ServerProfiles[Config.ActiveServerProfile]
    if profile and profile.serverName then return profile.serverName end
    return Config.ServerName or 'FiveM Server'
end

local function getMaxPlayers()
    local profile = Config.ActiveServerProfile and Config.ServerProfiles and Config.ServerProfiles[Config.ActiveServerProfile]
    if profile and profile.maxPlayers then return profile.maxPlayers end
    return Config.MaxPlayers or 32
end

-- Wird vom Server geliefert (cached, siehe main.lua)
CLP.Presence._onlineCount = 1
CLP.Presence._uptime      = 0

function CLP.Presence.SetOnlineCount(n)
    if type(n) == 'number' then
        CLP.Presence._onlineCount = n
    end
end

function CLP.Presence.SetUptime(n)
    if type(n) == 'number' then
        CLP.Presence._uptime = n
    end
end

-- Status-Wert wird in main.lua gesetzt (Detection)
CLP.Presence._statusKey = 'default'
function CLP.Presence.SetStatusKey(key) CLP.Presence._statusKey = key or 'default' end

-- Custom Status (z.B. von anderen Resourcen via Export)
CLP.Presence._customStatus = nil
function CLP.Presence.SetCustomStatus(s) CLP.Presence._customStatus = s end
function CLP.Presence.ClearCustomStatus() CLP.Presence._customStatus = nil end

-- Privacy
CLP.Presence._privacy = false
function CLP.Presence.SetPrivacy(b) CLP.Presence._privacy = b and true or false end
function CLP.Presence.IsPrivacy() return CLP.Presence._privacy end

-- -----------------------------------------------------------------------------
--  Status-Text auflösen (mit Placeholder-Replacement im Status selbst)
-- -----------------------------------------------------------------------------

local function buildStatusText(data)
    if CLP.Presence._customStatus and CLP.Presence._customStatus ~= '' then
        return CLP.Utils.ReplacePlaceholders(CLP.Presence._customStatus, data)
    end
    local key = CLP.Presence._statusKey or 'default'
    local raw = (Config.StatusTexts and Config.StatusTexts[key]) or Config.StatusTexts.default or ''
    return CLP.Utils.ReplacePlaceholders(raw, data)
end

-- -----------------------------------------------------------------------------
--  Daten-Tabelle für Platzhalter zusammenbauen
-- -----------------------------------------------------------------------------

local function buildData()
    local ped         = PlayerPedId()
    local coords      = GetEntityCoords(ped)
    local serverName  = getServerName()
    local maxPlayers  = getMaxPlayers()
    local players     = CLP.Presence._onlineCount or 1

    local name = CLP.Bridge.GetPlayerName() or 'Spieler'
    local job  = CLP.Bridge.GetJob() or {}
    local zone = CLP.Zones.GetZoneLabel(coords)
    local street = CLP.Zones.GetStreet(coords)

    local data = {
        serverName    = serverName,
        id            = CLP.Bridge.GetServerId(),
        name          = name,
        players       = players,
        maxPlayers    = maxPlayers,
        job           = job.name or '',
        jobLabel      = job.label or '',
        jobGrade      = job.grade or '',
        jobGradeLabel = job.gradeLabel or '',
        zone          = zone or '',
        street        = street or '',
        ping          = GetPlayerPing(PlayerId()) or 0,
        uptime        = CLP.Presence._uptime or 0
    }

    -- Privacy-Anwendung MUSS vor der Status-Auflösung passieren, damit
    -- Platzhalter im Status-Text die maskierten Werte sehen.
    if CLP.Presence._privacy and Config.Privacy then
        if Config.Privacy.hideName   then data.name = Config.Privacy.nameLabel or 'Anonym' end
        if Config.Privacy.hideJob then
            data.job            = ''
            data.jobLabel       = Config.Privacy.jobLabel or 'Privat'
            data.jobGrade       = ''
            data.jobGradeLabel  = ''
        end
        if Config.Privacy.hideZone   then
            data.zone   = Config.Privacy.zoneLabel or 'Privat'
            data.street = Config.Privacy.zoneLabel or 'Privat'
        end
    end

    -- Status (kann selbst Platzhalter enthalten – mit maskierten Daten auflösen)
    data.status = buildStatusText(data)

    if CLP.Presence._privacy and Config.Privacy and Config.Privacy.hideStatus then
        data.status = ''
    end

    return data
end

-- -----------------------------------------------------------------------------
--  Template-Resolver (mit Rotation, falls preset.templates definiert)
-- -----------------------------------------------------------------------------

local rotationIndex = 1
local lastRotationKey = nil

local function getTemplate(preset)
    -- Privacy-Override-Template
    if CLP.Presence._privacy and Config.Privacy and Config.Privacy.forceTemplate then
        return Config.Privacy.forceTemplate
    end

    if type(preset.templates) == 'table' and #preset.templates > 0 then
        return preset.templates[rotationIndex] or preset.templates[1]
    end
    return preset.template or ''
end

function CLP.Presence.AdvanceRotation()
    local key = CLP.Presence.GetActivePresetKey()
    local preset = key and Config.Presets[key]
    if not preset or type(preset.templates) ~= 'table' or #preset.templates < 2 then
        return false
    end
    -- Reset, falls Preset gewechselt wurde
    if lastRotationKey ~= key then
        rotationIndex   = 0
        lastRotationKey = key
    end
    rotationIndex = (rotationIndex % #preset.templates) + 1
    return true
end

-- -----------------------------------------------------------------------------
--  Buttons zusammenstellen (Preset > Config)
-- -----------------------------------------------------------------------------

local function buildButtons(preset)
    local src = (preset and preset.buttons) or Config.Buttons or {}
    local result = {}
    for i = 1, math.min(2, #src) do
        local b = src[i]
        if b and b.enabled ~= false then
            if CLP.Utils.IsValidButtonUrl(b.url) and type(b.label) == 'string' and b.label ~= '' then
                result[#result + 1] = {
                    label = CLP.Utils.Sanitize(b.label, 32),
                    url   = b.url
                }
            else
                CLP.Utils.Warn(L('error_invalid_button'))
            end
        end
    end
    return result
end

-- -----------------------------------------------------------------------------
--  Hauptfunktion: Presence anwenden
-- -----------------------------------------------------------------------------

function CLP.Presence.Apply()
    if not Config.DiscordAppId or Config.DiscordAppId == 0 then
        CLP.Utils.Warn(L('error_no_appid'))
        return false
    end

    local key = CLP.Presence.GetActivePresetKey()
    local preset = key and Config.Presets[key]
    if not preset then
        CLP.Utils.Warn(L('error_no_preset'))
        return false
    end
    currentPresetKey = key

    local data       = buildData()
    local template   = getTemplate(preset)
    local presenceTx = CLP.Utils.ReplacePlaceholders(template, data)

    local largeAsset = preset.largeAsset
    local largeText  = CLP.Utils.ReplacePlaceholders(preset.largeText or '', data)
    local smallAsset = preset.smallAsset
    local smallText  = CLP.Utils.ReplacePlaceholders(preset.smallText or '', data)

    local buttons    = buildButtons(preset)

    -- Cache-Build
    local snapshot = {
        appId      = Config.DiscordAppId,
        presence   = presenceTx,
        largeAsset = largeAsset,
        largeText  = largeText,
        smallAsset = smallAsset,
        smallText  = smallText,
        buttons    = buttons
    }

    if lastApplied and CLP.Utils.DeepEqual(snapshot, lastApplied) then
        return false -- nix geändert, keine Native-Calls
    end

    -- Natives sind in FiveM Client global verfügbar
    SetDiscordAppId(Config.DiscordAppId)

    if largeAsset and largeAsset ~= '' then
        SetDiscordRichPresenceAsset(largeAsset)
        if largeText and largeText ~= '' then
            SetDiscordRichPresenceAssetText(CLP.Utils.Sanitize(largeText, 128))
        end
    end

    if smallAsset and smallAsset ~= '' then
        SetDiscordRichPresenceAssetSmall(smallAsset)
        if smallText and smallText ~= '' then
            SetDiscordRichPresenceAssetSmallText(CLP.Utils.Sanitize(smallText, 128))
        end
    end

    SetRichPresence(CLP.Utils.Sanitize(presenceTx, 128))

    -- Buttons: Discord erlaubt 0–2
    for i = 1, 2 do
        local b = buttons[i]
        if b then
            SetDiscordRichPresenceAction(i - 1, b.label, b.url)
        end
    end

    lastApplied = snapshot
    CLP.Utils.Debug(L('presence_updated'))
    CLP.Utils.Debug('  -> %s', presenceTx)
    return true
end

-- Aktuelle Presence-Daten für Exporte/Debug
function CLP.Presence.GetCurrentData()
    return {
        preset   = currentPresetKey,
        snapshot = lastApplied and CLP.Utils.ShallowCopy(lastApplied) or nil,
        privacy  = CLP.Presence._privacy,
        status   = CLP.Presence._statusKey,
        customStatus = CLP.Presence._customStatus
    }
end

-- Cache zurücksetzen (z.B. nach Preset-Wechsel, damit Update sofort wirkt)
function CLP.Presence.InvalidateCache()
    lastApplied = nil
end
