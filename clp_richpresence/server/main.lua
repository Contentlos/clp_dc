-- =============================================================================
--  server/main.lua
--  Liefert Spielerzahl und Uptime an Clients. Bewusst minimalistisch.
--  Kein Pollen vom Server an alle Clients – Client fragt nach Bedarf an.
-- =============================================================================

local startTime = os.time()

local function getOnlineCount()
    -- GetNumPlayerIndices liefert die aktuelle Spielerzahl
    return GetNumPlayerIndices()
end

local function getUptimeSeconds()
    return os.time() - startTime
end

-- Client fordert Stats an (Intervall ist Client-seitig konfiguriert).
RegisterNetEvent('clp_richpresence:requestStats', function()
    local src = source
    if not src or src == 0 then return end

    TriggerClientEvent('clp_richpresence:stats', src, {
        players = getOnlineCount(),
        uptime  = getUptimeSeconds()
    })
end)

-- Optionaler Server-Export für andere Resourcen.
exports('GetOnlinePlayers', getOnlineCount)
exports('GetUptimeSeconds', getUptimeSeconds)

-- Boot-Log
AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    if Config and Config.Debug then
        print(('[clp_richpresence] Server bereit. Maximal: %s Spieler.'):format(tostring(Config.MaxPlayers or '?')))
    end
end)
