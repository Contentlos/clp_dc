-- =============================================================================
--  client/bridge.lua
--  Erkennt ESX Legacy automatisch. Wenn nicht vorhanden -> Standalone Fallback.
--  Keine harten Dependencies, keine nil-Crashes.
-- =============================================================================

CLP = CLP or {}
CLP.Bridge = CLP.Bridge or {}

local ESX = nil
local hasESX = false
local playerData = nil

-- -----------------------------------------------------------------------------
--  ESX Detection
-- -----------------------------------------------------------------------------

local function tryGetESX()
    -- Standardweg für ESX Legacy 1.10+
    local ok, obj = pcall(function()
        return exports['es_extended']:getSharedObject()
    end)
    if ok and obj then return obj end

    -- Älterer Weg (für ältere Forks)
    local fallback
    local triggered = TriggerEvent('esx:getSharedObject', function(o) fallback = o end)
    if fallback then return fallback end

    return nil
end

local function detectESX()
    if GetResourceState('es_extended') ~= 'started' then
        hasESX = false
        return
    end

    ESX = tryGetESX()
    if ESX then
        hasESX = true
        CLP.Utils.Debug(L('esx_detected'))
        -- Initial PlayerData ziehen
        local ok, data = pcall(function() return ESX.GetPlayerData() end)
        if ok and data and data.job then
            playerData = data
        end

        RegisterNetEvent('esx:playerLoaded', function(xPlayer)
            playerData = xPlayer
            CLP.Utils.Debug('ESX playerLoaded')
        end)

        RegisterNetEvent('esx:setJob', function(job)
            if playerData then
                playerData.job = job
            else
                playerData = { job = job }
            end
            CLP.Utils.Debug('ESX setJob: %s', job and job.name or '?')
        end)
    else
        hasESX = false
        CLP.Utils.Debug(L('esx_not_detected'))
    end
end

CreateThread(function()
    -- Kurze Wartezeit, damit es_extended hochfahren kann.
    Wait(2000)
    detectESX()
end)

-- -----------------------------------------------------------------------------
--  Public API
-- -----------------------------------------------------------------------------

function CLP.Bridge.HasESX()
    return hasESX
end

function CLP.Bridge.GetPlayerName()
    if hasESX and playerData then
        local name = CLP.Utils.Get(playerData, 'name')
                  or CLP.Utils.Get(playerData, 'firstName')
        if name and name ~= '' then return name end
    end
    -- Standalone
    return GetPlayerName(PlayerId()) or 'Spieler'
end

function CLP.Bridge.GetJob()
    if hasESX and playerData and playerData.job then
        local j = playerData.job
        return {
            name        = j.name        or '',
            label       = j.label       or '',
            grade       = j.grade       or 0,
            gradeLabel  = j.grade_label or j.gradeLabel or '',
            gradeName   = j.grade_name  or j.gradeName  or ''
        }
    end
    return nil
end

function CLP.Bridge.GetServerId()
    return GetPlayerServerId(PlayerId())
end
