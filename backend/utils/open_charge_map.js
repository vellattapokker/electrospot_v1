/**
 * Open Charge Map API Wrapper
 * 
 * Provides EV charging station search using the Open Charge Map global database.
 * Supports point-based and route-based searches.
 */

const OCM_API_KEY = process.env.OCM_API_KEY;
const BASE_URL = 'https://api.openchargemap.io/v3/poi/';

/**
 * Search for EV charging stations near a specific point.
 * @param {number} lat - Latitude
 * @param {number} lng - Longitude
 * @param {number} radius_km - Search radius in km (default: 10)
 * @param {number} maxResults - Max results (default: 20)
 * @returns {Array} Array of station objects
 */
async function getStationsNearPoint(lat, lng, radius_km = 10, maxResults = 20) {
    if (!OCM_API_KEY) {
        console.warn('⚠️ OCM_API_KEY not set. Get a free key at https://openchargemap.org/site/develop/api');
        return [];
    }

    const params = new URLSearchParams({
        output: 'json',
        latitude: lat.toString(),
        longitude: lng.toString(),
        distance: radius_km.toString(),
        distanceunit: 'km',
        maxresults: maxResults.toString(),
        compact: 'true',
        verbose: 'false',
        // Filter: operational stations only
        statustype: '50', // 50 = operational
    });

    const url = `${BASE_URL}?${params.toString()}`;

    const response = await fetch(url, {
        headers: {
            'X-API-Key': OCM_API_KEY,
            'User-Agent': 'ElectroSpot-EV-App/1.0',
        },
    });
    if (!response.ok) {
        console.error(`OCM API error (${response.status}):`, await response.text());
        return [];
    }

    const data = await response.json();
    return data.map(normalizeStation).filter(Boolean);
}


/**
 * Search for EV charging stations along a route.
 * Uses bounding box approximation along route segments.
 * @param {object} routeGeometry - GeoJSON LineString geometry from Mapbox
 * @param {number} searchRadius_km - Search radius around the route (default: 5)
 * @param {number} maxResults - Max results (default: 50)
 * @returns {Array} Array of station objects
 */
async function getStationsAlongRoute(routeGeometry, searchRadius_km = 5, maxResults = 50) {
    // Sample points along the route to search around
    const coords = routeGeometry.coordinates;
    if (!coords || coords.length === 0) return [];

    // Sample every ~50km along the route
    const samplePoints = [];
    let accumulated = 0;
    const SAMPLE_INTERVAL = 50000; // 50km in meters

    samplePoints.push({ lat: coords[0][1], lng: coords[0][0] });

    for (let i = 1; i < coords.length; i++) {
        const d = haversineDistance(
            coords[i - 1][1], coords[i - 1][0],
            coords[i][1], coords[i][0]
        );
        accumulated += d;

        if (accumulated >= SAMPLE_INTERVAL) {
            samplePoints.push({ lat: coords[i][1], lng: coords[i][0] });
            accumulated = 0;
        }
    }

    // Always include the last point
    const lastCoord = coords[coords.length - 1];
    samplePoints.push({ lat: lastCoord[1], lng: lastCoord[0] });

    // Query OCM for each sample point and deduplicate
    const allStations = new Map();

    const searchPromises = samplePoints.map(point =>
        getStationsNearPoint(point.lat, point.lng, searchRadius_km, 15)
    );

    const results = await Promise.allSettled(searchPromises);

    for (const result of results) {
        if (result.status === 'fulfilled') {
            for (const station of result.value) {
                if (!allStations.has(station.ocm_id)) {
                    allStations.set(station.ocm_id, station);
                }
            }
        }
    }

    // Sort by power output (fastest chargers first)
    const stations = Array.from(allStations.values());
    stations.sort((a, b) => (b.power_kw || 0) - (a.power_kw || 0));

    return stations.slice(0, maxResults);
}

/**
 * Normalize an OCM station object into our internal format.
 */
function normalizeStation(raw) {
    if (!raw || !raw.AddressInfo) return null;

    const addr = raw.AddressInfo;
    const connections = raw.Connections || [];

    // Find the highest power connection
    let maxPower = 0;
    let connectorType = 'Unknown';
    for (const conn of connections) {
        const power = conn.PowerKW || 0;
        if (power > maxPower) {
            maxPower = power;
            connectorType = conn.ConnectionType?.Title || 'Unknown';
        }
    }

    return {
        ocm_id: raw.ID,
        name: addr.Title || `Station #${raw.ID}`,
        address: [addr.AddressLine1, addr.Town, addr.StateOrProvince].filter(Boolean).join(', '),
        lat: addr.Latitude,
        lng: addr.Longitude,
        power_kw: maxPower,
        connector_type: connectorType,
        num_points: raw.NumberOfPoints || connections.length || 1,
        operator: raw.OperatorInfo?.Title || 'Unknown',
        is_fast_charger: maxPower >= 22,
        usage_cost: raw.UsageCost || 'Unknown',
        status: raw.StatusType?.Title || 'Unknown',
    };
}

/**
 * Haversine distance in meters.
 */
function haversineDistance(lat1, lon1, lat2, lon2) {
    const R = 6371000;
    const toRad = (d) => d * Math.PI / 180;
    const dLat = toRad(lat2 - lat1);
    const dLon = toRad(lon2 - lon1);
    const a = Math.sin(dLat / 2) ** 2 +
        Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLon / 2) ** 2;
    return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

module.exports = { getStationsNearPoint, getStationsAlongRoute };
