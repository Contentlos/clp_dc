-- =============================================================================
--  client/main.lua
--  Initialisierung, Threads, Status-Detection, Commands, Exports.
-- =============================================================================

CLP = CLP or {}

-- -----------------------------------------------------------------------------
--  Status-Detection: Was macht der Spieler gerade?
-- -----------------------------------------------------------------------------

local function detectStatusKey()
    local ped = PlayerPedId()
    if not ped or ped == 0 then return 'default' end

    if IsEntityDead(ped) or IsPlayerDead(PlayerId()) then
        return 'dead'
    end

    if IsPedSwimming(ped) or IsPedSwimmingUnderWater(ped) then
        return 'swimming'
    end

    local veh = GetVehiclePedIsIn(ped, false)
    if veh and veh ~= 0 then
        local class = GetVehicleClass(veh)
        -- 15 = Helicopters, 16 = Planes
        if class == 15 or class == 16 then
            return 'flying'
        end
        -- 14 = Boats
        if class == 14 then
            return 'boating'
        end
        local driver = GetPedInVehicleSeat(veh, -1)
        if driver == ped then
            return 'driving'
        else
            return 'passenger'
        end
    end

    -- Im Dienst: ESX-Job-Match auf Duty-Presets (police/ems/mechanic)
    local job = CLP.Bridge.GetJob()
    if job and job.name and Config.JobPresets and Config.JobPresets[job.name] then
        return 'duty'
    end

    if IsPedArmed(ped, 7) then -- 7 = all weapon types
        return 'armed'
    end

    return 'walking'
end

-- -----------------------------------------------------------------------------
--  Update-Trigger
-- -----------------------------------------------------------------------------

local function applyPresence()
    local ok, err = pcall(CLP.Presence.Apply)
    if not ok then
        CLP.Utils.Warn('Presence-Update fehlgeschlagen: %s', tostring(err))
    end
end

-- Server liefert die Online-Spielerzahl (kein 24/7-Spam, intervallgesteuert)
local function requestPlayerCount()
    TriggerServerEvent('clp_richpresence:requestStats')
end

RegisterNetEvent('clp_richpresence:stats', function(stats)
    if type(stats) ~= 'table' then return end
    if type(stats.players) == 'number' then
        CLP.Presence.SetOnlineCount(stats.players)
    end
    if type(stats.uptime) == 'number' then
        CLP.Presence.SetUptime(stats.uptime)
    end
end)

-- -----------------------------------------------------------------------------
--  Init
-- -----------------------------------------------------------------------------

CreateThread(function()
    -- Kleine Anlaufzeit, damit Bridge & Resourcen bereit sind.
    Wait(3000)

    CLP.Utils.Debug(L('resource_ready'))
    CLP.Utils.Debug(L('preset_loaded', CLP.Presence.GetActivePresetKey() or '-'))

    requestPlayerCount()
    Wait(500)
    applyPresence()
end)

-- -----------------------------------------------------------------------------
--  Status-Thread (häufig, billig)
-- -----------------------------------------------------------------------------

CreateThread(function()
    local lastStatus
    while true do
        local key = detectStatusKey()
        if key ~= lastStatus then
            CLP.Presence.SetStatusKey(key)
            CLP.Utils.Debug(L('player_status', key))
            lastStatus = key
            -- Cache leeren, damit nächster Apply-Aufruf den neuen Status setzt
            CLP.Presence.InvalidateCache()
        end
        Wait(Config.StatusCheckInterval or 5000)
    end
end)

-- -----------------------------------------------------------------------------
--  Zonen-Debug-Thread (nur Logging, Zone wird in Apply selbst gelesen)
-- -----------------------------------------------------------------------------

CreateThread(function()
    if not Config.Debug then return end
    local lastZone
    while true do
        local ped = PlayerPedId()
        local zone = CLP.Zones.GetZoneLabel(GetEntityCoords(ped))
        if zone and zone ~= lastZone then
            CLP.Utils.Debug(L('zone_detected', zone))
            lastZone = zone
        end
        Wait(Config.ZoneCheckInterval or 10000)
    end
end)

-- -----------------------------------------------------------------------------
--  Haupt-Update-Thread (Discord-freundlich, langsam)
-- -----------------------------------------------------------------------------

CreateThread(function()
    while true do
        Wait(Config.UpdateInterval or 60000)
        requestPlayerCount()
        Wait(500)
        applyPresence()
    end
end)

-- -----------------------------------------------------------------------------
--  Rotation-Thread (rotiert Templates innerhalb eines Presets)
-- -----------------------------------------------------------------------------

CreateThread(function()
    local interval = Config.RotationInterval or 0
    if interval <= 0 then return end
    while true do
        Wait(interval)
        if CLP.Presence.AdvanceRotation() then
            CLP.Presence.InvalidateCache()
            applyPresence()
        end
    end
end)

-- -----------------------------------------------------------------------------
--  Commands
-- -----------------------------------------------------------------------------

RegisterCommand('presence', function()
    local data = CLP.Presence.GetCurrentData()
    TriggerEvent('chat:addMessage', {
        args = { L('cmd_presence_status',
            data.preset or '-',
            data.status or '-',
            (data.snapshot and data.snapshot.presence) or '-'
        )}
    })
end, false)

RegisterCommand('presencepreset', function(_, args)
    if not Config.AllowClientPresetChange then
        TriggerEvent('chat:addMessage', { args = { L('cmd_preset_forbidden') } })
        return
    end
    local name = args and args[1]
    if not name or not Config.Presets[name] then
        TriggerEvent('chat:addMessage', { args = { L('cmd_preset_invalid', tostring(name)) } })
        return
    end
    CLP.Presence.SetPresetOverride(name)
    CLP.Presence.InvalidateCache()
    applyPresence()
    TriggerEvent('chat:addMessage', { args = { L('cmd_preset_changed', name) } })
end, false)

RegisterCommand('presenceprivacy', function()
    local newVal = not CLP.Presence.IsPrivacy()
    CLP.Presence.SetPrivacy(newVal)
    CLP.Presence.InvalidateCache()
    applyPresence()
    if newVal then
        TriggerEvent('chat:addMessage', { args = { L('cmd_privacy_on') } })
    else
        TriggerEvent('chat:addMessage', { args = { L('cmd_privacy_off') } })
    end
end, false)

-- Suggestions (zeigt Commands im Chat-Autocomplete)
TriggerEvent('chat:addSuggestion', '/presence', 'Zeigt aktuelle Rich Presence Informationen.')
TriggerEvent('chat:addSuggestion', '/presencepreset', 'Setzt lokal ein Preset.', {
    { name = 'preset', help = 'z.B. default, cyberpunk, hardcore, police, ems, mechanic, minimal' }
})
TriggerEvent('chat:addSuggestion', '/presenceprivacy', 'Aktiviert/deaktiviert den Privacy-Modus.')

-- -----------------------------------------------------------------------------
--  Exports (für andere Resourcen)
-- -----------------------------------------------------------------------------

exports('SetCustomStatus', function(status)
    CLP.Presence.SetCustomStatus(status)
    CLP.Presence.InvalidateCache()
    applyPresence()
end)

exports('ClearCustomStatus', function()
    CLP.Presence.ClearCustomStatus()
    CLP.Presence.InvalidateCache()
    applyPresence()
end)

exports('SetPreset', function(preset)
    local ok = CLP.Presence.SetPresetOverride(preset)
    if ok then
        CLP.Presence.InvalidateCache()
        applyPresence()
    end
    return ok
end)

exports('GetCurrentPresenceData', function()
    return CLP.Presence.GetCurrentData()
end)

exports('SetPrivacy', function(enabled)
    CLP.Presence.SetPrivacy(enabled)
    CLP.Presence.InvalidateCache()
    applyPresence()
end)

-- -----------------------------------------------------------------------------
--  Sauberer Stop (Presence freigeben)
-- -----------------------------------------------------------------------------

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    -- Nichts hartes zu cleanen – Discord räumt Presence beim Disconnect selbst.
end)
