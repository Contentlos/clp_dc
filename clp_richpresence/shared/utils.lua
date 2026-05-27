-- =============================================================================
--  shared/utils.lua
--  Placeholder Engine, Debug-Logger, Safe-Access Helfer.
-- =============================================================================

CLP = CLP or {}
CLP.Utils = CLP.Utils or {}

local RESOURCE = 'clp_richpresence'

-- -----------------------------------------------------------------------------
--  Debug Print
-- -----------------------------------------------------------------------------

function CLP.Utils.Debug(msg, ...)
    if not Config or not Config.Debug then return end
    if select('#', ...) > 0 then
        msg = string.format(msg, ...)
    end
    print(('[%s] %s'):format(RESOURCE, msg))
end

function CLP.Utils.Warn(msg, ...)
    if select('#', ...) > 0 then
        msg = string.format(msg, ...)
    end
    print(('[%s] [WARN] %s'):format(RESOURCE, msg))
end

-- -----------------------------------------------------------------------------
--  Safe Table Access – holt verschachtelte Werte, ohne bei nil zu crashen
--  Bsp.: CLP.Utils.Get(playerData, 'job', 'grade_label')
-- -----------------------------------------------------------------------------

function CLP.Utils.Get(tbl, ...)
    local current = tbl
    for i = 1, select('#', ...) do
        if type(current) ~= 'table' then return nil end
        current = current[select(i, ...)]
    end
    return current
end

-- -----------------------------------------------------------------------------
--  String-Sanitizer für Discord (keine kontrollzeichen, Länge begrenzen)
-- -----------------------------------------------------------------------------

function CLP.Utils.Sanitize(str, maxLen)
    if str == nil then return '' end
    if type(str) ~= 'string' then str = tostring(str) end
    -- Discord lässt zwar viel zu, aber Steuerzeichen raus
    str = str:gsub('[%z\1-\31\127]', '')
    if maxLen and #str > maxLen then
        str = str:sub(1, maxLen)
    end
    return str
end

-- -----------------------------------------------------------------------------
--  URL-Validierung (für Buttons)
-- -----------------------------------------------------------------------------

function CLP.Utils.IsValidButtonUrl(url)
    if type(url) ~= 'string' or url == '' then return false end
    -- Discord erlaubt https:// und das fivem://-Schema
    return url:match('^https://') ~= nil
        or url:match('^http://')  ~= nil
        or url:match('^fivem://') ~= nil
end

-- -----------------------------------------------------------------------------
--  Placeholder Engine
--  ReplacePlaceholders("{name} | {jobLabel}", { name = "Max", jobLabel = "Cop" })
-- -----------------------------------------------------------------------------

local function resolveMissing()
    local mode = (Config and Config.MissingPlaceholderBehavior) or 'unknown'
    if mode == 'empty' then
        return ''
    elseif mode == 'keep' then
        return nil -- Signal an die Hauptfunktion: Platzhalter beibehalten
    end
    return (Config and Config.UnknownLabel) or 'Unbekannt'
end

function CLP.Utils.ReplacePlaceholders(template, data)
    if type(template) ~= 'string' then return '' end
    data = data or {}
    return (template:gsub('{([%w_]+)}', function(key)
        local value = data[key]
        if value == nil or value == '' then
            local fallback = resolveMissing()
            if fallback == nil then
                return '{' .. key .. '}'
            end
            return fallback
        end
        return tostring(value)
    end))
end

-- -----------------------------------------------------------------------------
--  Tiefer Tabellen-Vergleich (für Presence-Cache, gegen unnötige Updates)
-- -----------------------------------------------------------------------------

function CLP.Utils.DeepEqual(a, b)
    if a == b then return true end
    if type(a) ~= 'table' or type(b) ~= 'table' then return false end
    for k, v in pairs(a) do
        if not CLP.Utils.DeepEqual(v, b[k]) then return false end
    end
    for k, _ in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

-- -----------------------------------------------------------------------------
--  Flache Kopie + Merge (Preset-Overrides anwenden, ohne Original zu verändern)
-- -----------------------------------------------------------------------------

function CLP.Utils.ShallowCopy(tbl)
    if type(tbl) ~= 'table' then return tbl end
    local copy = {}
    for k, v in pairs(tbl) do copy[k] = v end
    return copy
end
