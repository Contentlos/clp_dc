-- =============================================================================
--  client/zones.lua
--  Standort-Erkennung: Custom Zone -> GTA Zone -> Straßenname.
-- =============================================================================

CLP = CLP or {}
CLP.Zones = CLP.Zones or {}

-- GTA-Zone-Codes -> menschenlesbare Namen
-- (Auszug der häufigsten Zonen, die GET_NAME_OF_ZONE liefert)
local ZONE_NAMES = {
    AIRP        = 'Los Santos International Airport',
    ALAMO       = 'Alamo Sea',
    ALTA        = 'Alta',
    ARMYB       = 'Fort Zancudo',
    BANHAMC     = 'Banham Canyon Dr.',
    BANNING     = 'Banning',
    BEACH       = 'Vespucci Beach',
    BHAMCA      = 'Banham Canyon',
    BRADP       = 'Braddock Pass',
    BRADT       = 'Braddock Tunnel',
    BURTON      = 'Burton',
    CALAFB      = 'Calafia Bridge',
    CANNY       = 'Raton Canyon',
    CCREAK      = 'Cassidy Creek',
    CHAMH       = 'Chamberlain Hills',
    CHIL        = 'Vinewood Hills',
    CHU         = 'Chumash',
    CMSW        = 'Chiliad Mountain State Wilderness',
    CYPRE       = 'Cypress Flats',
    DAVIS       = 'Davis',
    DELBE       = 'Del Perro Beach',
    DELPE       = 'Del Perro',
    DELSOL      = 'La Puerta',
    DESRT       = 'Grand Senora Desert',
    DOWNT       = 'Downtown',
    DTVINE      = 'Downtown Vinewood',
    EAST_V      = 'East Vinewood',
    EBURO       = 'El Burro Heights',
    ELGORL      = 'El Gordo Lighthouse',
    ELYSIAN     = 'Elysian Island',
    GALFISH     = 'Galilee',
    GOLF        = 'GWC and Golfing Society',
    GRAPES      = 'Grapeseed',
    GREATC      = 'Great Chaparral',
    HARMO       = 'Harmony',
    HAWICK      = 'Hawick',
    HORS        = 'Vinewood Racetrack',
    HUMLAB      = 'Humane Labs and Research',
    JAIL        = 'Bolingbroke Penitentiary',
    KOREAT      = 'Little Seoul',
    LACT        = 'Land Act Reservoir',
    LAGO        = 'Lago Zancudo',
    LDAM        = 'Land Act Dam',
    LEGSQU      = 'Legion Square',
    LMESA       = 'La Mesa',
    LOSPUER     = 'La Puerta',
    MIRR        = 'Mirror Park',
    MORN        = 'Morningwood',
    MOVIE       = 'Richards Majestic',
    MTCHIL      = 'Mount Chiliad',
    MTGORDO     = 'Mount Gordo',
    MTJOSE      = 'Mount Josiah',
    MURRI       = 'Murrieta Heights',
    NCHU        = 'North Chumash',
    NOOSE       = 'N.O.O.S.E.',
    OCEANA      = 'Pacific Ocean',
    PALCOV      = 'Paleto Cove',
    PALETO      = 'Paleto Bay',
    PALFOR      = 'Paleto Forest',
    PALHIGH     = 'Palomino Highlands',
    PALMPOW     = 'Palmer-Taylor Power Station',
    PBLUFF      = 'Pacific Bluffs',
    PBOX        = 'Pillbox Hill',
    PROCOB      = 'Procopio Beach',
    RANCHO      = 'Rancho',
    RGLEN       = 'Richman Glen',
    RICHM       = 'Richman',
    ROCKF       = 'Rockford Hills',
    RTRAK       = 'Redwood Lights Track',
    SANAND      = 'San Andreas',
    SANCHIA     = 'San Chianski Mountain Range',
    SANDY       = 'Sandy Shores',
    SKID        = 'Mission Row',
    SLAB        = 'Stab City',
    STAD        = 'Maze Bank Arena',
    STRAW       = 'Strawberry',
    TATAMO      = 'Tataviam Mountains',
    TERMINA     = 'Terminal',
    TEXTI       = 'Textile City',
    TONGVAH     = 'Tongva Hills',
    TONGVAV     = 'Tongva Valley',
    VCANA       = 'Vespucci Canals',
    VESP        = 'Vespucci',
    VINE        = 'Vinewood',
    WINDF       = 'Ron Alternates Wind Farm',
    WVINE       = 'West Vinewood',
    ZANCUDO     = 'Zancudo River',
    ZP_ORT      = 'Port of South Los Santos',
    ZQ_UAR      = 'Davis Quartz'
}

-- -----------------------------------------------------------------------------
--  Custom Zone Detection
-- -----------------------------------------------------------------------------

local function getCustomZone(coords)
    local zones = Config and Config.CustomZones
    if type(zones) ~= 'table' then return nil end

    for i = 1, #zones do
        local z = zones[i]
        if z and z.coords and z.radius then
            local d = #(coords - z.coords)
            if d <= z.radius then
                return z.label
            end
        end
    end
    return nil
end

-- -----------------------------------------------------------------------------
--  GTA Zone / Street Detection
-- -----------------------------------------------------------------------------

local function getGtaZone(coords)
    local code = GetNameOfZone(coords.x, coords.y, coords.z)
    if not code then return nil end
    return ZONE_NAMES[code] or code
end

local function getStreetName(coords)
    local streetHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    if streetHash and streetHash ~= 0 then
        local name = GetStreetNameFromHashKey(streetHash)
        if name and name ~= '' then return name end
    end
    return nil
end

-- -----------------------------------------------------------------------------
--  Public API
-- -----------------------------------------------------------------------------

-- Liefert das beste verfügbare Zonenlabel.
function CLP.Zones.GetZoneLabel(coords)
    if not coords then
        local ped = PlayerPedId()
        coords = GetEntityCoords(ped)
    end

    local custom = getCustomZone(coords)
    if custom then return custom end

    local zone = getGtaZone(coords)
    if zone then return zone end

    local street = getStreetName(coords)
    if street then return street end

    return nil
end

function CLP.Zones.GetStreet(coords)
    if not coords then
        local ped = PlayerPedId()
        coords = GetEntityCoords(ped)
    end
    return getStreetName(coords)
end
